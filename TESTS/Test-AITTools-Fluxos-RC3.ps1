# AIT-Tools Universal RC3 - static flow contract tests (Windows PowerShell 5.1)
# Reads BAT as text only. Never invokes BAT, cmd.exe, WinGet or repair commands.
[CmdletBinding()]
param([string]$ProjectRoot)
$ErrorActionPreference = 'Stop'
if ([string]::IsNullOrWhiteSpace($ProjectRoot)) {
    $ProjectRoot = Split-Path -Parent $PSScriptRoot
}
$root = (Resolve-Path -LiteralPath $ProjectRoot).ProviderPath
$dir = Join-Path $env:LOCALAPPDATA 'AIT-Tools\Homologacao'
[void](New-Item -ItemType Directory -Path $dir -Force)
$report = Join-Path $dir ('AIT-Fluxos-RC3_{0}_{1}.txt' -f (Get-Date -Format yyyyMMdd_HHmmss),$PID)
$results = New-Object 'System.Collections.Generic.List[object]'
function Say([string]$Message) {
    Write-Host $Message
    Add-Content -LiteralPath $report -Value $Message -Encoding UTF8
}
function Test-Result([string]$Id,[bool]$Ok,[string]$Detail) {
    $status = if ($Ok) { 'PASS' } else { 'FAIL' }
    $results.Add([pscustomobject]@{Id=$Id;Status=$status})
    Say ('[{0}] {1}: {2}' -f $status,$Id,$Detail)
}
function Test-Sequence([string[]]$Lines,[string[]]$Expected) {
    if ($Lines.Count -ne $Expected.Count) { return $false }
    for ($i=0; $i -lt $Expected.Count; $i++) {
        if ($Lines[$i].Trim() -cne $Expected[$i].Trim()) { return $false }
    }
    return $true
}
Say 'AIT-TOOLS RC3 - TESTES ESTATICOS DE FLUXOS - V1'
Say ('Data: ' + (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'))
Say 'Nenhum BAT ou comando administrativo sera executado.'
try {
    $file = Join-Path $root 'SRC\AIT-Tools_Suite_Universal_V1_1_RC3.bat'
    $release = Join-Path $root 'RELEASES\AIT-Tools_Suite_Universal_V1_1_RC3.bat'
    $reference = '6C028C39B1EDEED6D71740825F2AB941AE1F4A691E3ED5D7A32DD3B8F227399F'
    $hashOk = ((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -eq $reference) -and ((Get-FileHash -LiteralPath $release -Algorithm SHA256).Hash -eq $reference)
    Test-Result 'F00' $hashOk 'SRC e RELEASES devem corresponder a RC3 de referencia.'
    $blocks = @{}
    $label = 'HEADER'
    $blocks[$label] = New-Object 'System.Collections.Generic.List[string]'
    foreach ($line in (Get-Content -LiteralPath $file)) {
        if ($line -match '^:([A-Za-z][A-Za-z0-9_]*)\s*$') {
            $label = $Matches[1]
            if ($blocks.ContainsKey($label)) { throw 'Label duplicado.' }
            $blocks[$label] = New-Object 'System.Collections.Generic.List[string]'
        } elseif ($line.Trim()) { $blocks[$label].Add($line.Trim()) }
    }
    $menus = @(
        @{Name='MAIN'; Keys='12340'; Routes=@('goto TOOLKIT','goto MAINT','goto VIEWLOGS','goto DIAG','goto END')},
        @{Name='TOOLKIT'; Keys='1234567890'; Routes=@('(call :Inventory & goto TOOLKIT)','(call :InstallApps & goto TOOLKIT)','(call :OpenApps & goto TOOLKIT)','(call :UpgradeApps & goto TOOLKIT)','(call :WindowsUpdate & goto TOOLKIT)','(call :DriverScan & goto TOOLKIT)','(call :DriverApply & goto TOOLKIT)','(call :CreativeCloud & goto TOOLKIT)','(call :RemoveApps & goto TOOLKIT)','goto MAIN')},
        @{Name='MAINT'; Keys='123456789A0'; Routes=@('(call :HealthCheck & goto MAINT)','(call :Repair & goto MAINT)','(call :DiskCleanup & goto MAINT)','(call :TempCleanup & goto MAINT)','(call :WinSat & goto MAINT)','(call :IconCache & goto MAINT)','(call :Optimize & goto MAINT)','(call :FullMaintenance & goto MAINT)','(call :CheckDisk & call :Hold & goto MAINT)','(call :Pending & call :Hold & goto MAINT)','goto MAIN')},
        @{Name='DIAG'; Keys='123450'; Routes=@('(call :SystemDiag & call :Hold & goto DIAG)','(call :NetworkDiag & call :Hold & goto DIAG)','(call :HttpDiag & call :Hold & goto DIAG)','(call :SystemDiag & call :NetworkDiag & call :HttpDiag & call :Hold & goto DIAG)','(start "" notepad.exe "%LOG%" & goto DIAG)','goto MAIN')}
    )
    foreach ($menu in $menus) {
        $name = $menu.Name
        $body = @($blocks[$name] | ForEach-Object { $_ })
        $choice = @($body | Where-Object { $_ -match '^choice\s' })
        $expectedChoice = 'choice /c ' + $menu.Keys + ' /n /m "Opcao: "'
        Test-Result ($name+'-KEYS') (Test-Sequence $choice @($expectedChoice)) 'Teclas declaradas.'
        $dispatch = @($body | Where-Object { $_ -match '^(if errorlevel|goto)\s' })
        $expected = @('if errorlevel 255 goto '+$name)
        for ($i=$menu.Keys.Length; $i -ge 1; $i--) { $expected += ('if errorlevel {0} {1}' -f $i,$menu.Routes[$i-1]) }
        $expected += ('goto '+$name)
        Test-Result ($name+'-ORDER') (Test-Sequence $dispatch $expected) 'Ordem decrescente de errorlevel, erro 255 e retorno padrao.'
        for ($i=1; $i -le $menu.Keys.Length; $i++) {
            $lineExpected = 'if errorlevel {0} {1}' -f $i,$menu.Routes[$i-1]
            $ok = @($dispatch | Where-Object { $_ -ceq $lineExpected }).Count -eq 1
            foreach ($m in [regex]::Matches($menu.Routes[$i-1],'(?:call :|goto )([A-Za-z][A-Za-z0-9_]*)')) { $ok = $ok -and $blocks.ContainsKey($m.Groups[1].Value) }
            Test-Result ($name+'-'+$menu.Keys[$i-1]) $ok ('Rota esperada: '+$menu.Routes[$i-1])
        }
    }
    $gates = @(
        @{Name='InstallApps'; Action='call :InstallOne '},
        @{Name='UpgradeApps'; Action='winget upgrade --all '},
        @{Name='Repair'; Action='call :RepairCore'},
        @{Name='TempCleanup'; Action='call :TempCore'},
        @{Name='WinSat'; Action='call :RunNative winsat.exe formal'},
        @{Name='IconCache'; Action='call :RunNative ie4uinit.exe -ClearIconCache'},
        @{Name='DriverApply'; Action='start "" ms-settings:windowsupdate'},
        @{Name='FullMaintenance'; Action='call :Progress 0 7 '}
    )
    foreach ($gate in $gates) {
        $b = @($blocks[$gate.Name] | ForEach-Object { $_ })
        $choiceIndex=-1; $actionIndex=-1; $actionCount=0; $choiceCount=0
        for ($i=0; $i -lt $b.Count; $i++) {
            if ($b[$i] -match '^choice /c SN /m ') { $choiceIndex=$i; $choiceCount++ }
            if ($b[$i].StartsWith($gate.Action,[StringComparison]::OrdinalIgnoreCase)) { if ($actionIndex -lt 0) {$actionIndex=$i}; $actionCount++ }
        }
        $ok = ($choiceCount -eq 1 -and $choiceIndex -ge 0 -and $actionCount -ge 1 -and $actionIndex -gt ($choiceIndex+2))
        if ($ok) { $ok = ($b[$choiceIndex+1] -ceq 'if not errorlevel 1 exit /b 0') -and ($b[$choiceIndex+2] -match '^if errorlevel 2 \(call :Log .+ & exit /b 0\)$') }
        Test-Result ('CANCEL-'+$gate.Name) $ok 'Guardas de cancelamento antes da acao esperada (analise estatica).'
    }
    $h = $blocks['HEADER'] -join "`n"
    $adminGuard = $h -match '(?m)^call :NeedAdmin\nif errorlevel 1 \(\n[^\n]+\npause\nexit /b 1\n\)\nset "ROOT='
    $adminBody = $blocks['NeedAdmin'] -join "`n"
    Test-Result 'ADMIN-GUARD' ($adminGuard -and $adminBody.Contains('WindowsBuiltInRole]::Administrator') -and $adminBody.Contains('exit /b %ERRORLEVEL%')) 'Guarda administrativa antes de criar logs; nao testa bloqueio real.'
    $driver = $blocks['DriverScan'] -join "`n"
    Test-Result 'DRIVER-QUERY' ($driver -match '(?m)^call :RunNative pnputil\.exe /enum-drivers$') 'Consulta de drivers declarada no fluxo; nao executada.'
    Test-Result 'END' (@($blocks['END'] | Where-Object { $_ -ceq 'exit /b 0' }).Count -eq 1) 'Encerramento declarado.'
} catch {
    Test-Result 'ERRO-VALIDADOR' $false ('Falha ao ler ou analisar fonte: '+$_.Exception.GetType().Name)
}
Say '[PENDENTE] RUNTIME: execucao real de menus, cancelamentos e guarda sem administrador.'
Say '[PENDENTE] SAC: compatibilidade Smart App Control; nenhuma protecao alterada.'
Say '[PENDENTE] VM: instalacoes, atualizacoes, falhas simuladas e compatibilidade adicional.'
$pass = @($results | Where-Object Status -eq 'PASS').Count
$fail = @($results | Where-Object Status -eq 'FAIL').Count
Say ('RESUMO ESTATICO: PASS={0}; FAIL={1}' -f $pass,$fail)
Say 'Este teste valida contratos do texto RC3; nao executa nem homologa operacoes reais.'
Write-Host ('Relatorio: '+$report) -ForegroundColor Cyan
if ($fail -gt 0) { exit 1 }
exit 0
