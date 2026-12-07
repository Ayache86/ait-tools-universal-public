@echo off
rem AIT-Tools Suite Universal - Bruno Ayache - RC3
rem Revisao conservadora: nao altera QUIC, DNS, MTU, IPv6, offloads ou firewall.
setlocal EnableExtensions DisableDelayedExpansion
chcp 65001 >nul
set "EDITION=Universal"
set "VERSION=1.1.0-RC3"
title AIT-Tools Suite - %EDITION% - %VERSION%
color 0A
call :NeedAdmin
if errorlevel 1 (
 echo Clique com o botao direito no BAT e escolha Executar como administrador.
 pause
 exit /b 1
) 
set "ROOT=%ProgramData%\AIT-Tools\%EDITION%"
if not exist "%ROOT%\Logs" mkdir "%ROOT%\Logs" 2>nul
if not exist "%ROOT%\Logs" (
 echo ERRO: nao foi possivel criar a pasta de logs em %ROOT%.
 pause
 exit /b 1
)
for /f %%I in ('powershell.exe -NoProfile -Command "Get-Date -Format yyyyMMdd_HHmmss"') do set "STAMP=%%I"
if not defined STAMP set "STAMP=execucao"
set "LOG=%ROOT%\Logs\AIT_%EDITION%_%COMPUTERNAME%_%RANDOM%_%STAMP%.txt"
>"%LOG%" echo AIT-Tools Suite - %EDITION% - %VERSION%
if errorlevel 1 (
 echo ERRO: nao foi possivel iniciar o log.
 pause
 exit /b 1
)
>>"%LOG%" echo Inicio: %DATE% %TIME% ^| Host: %COMPUTERNAME% ^| Usuario: %USERNAME%
>>"%LOG%" echo ===============================================================
call :Log "Privilegios administrativos detectados."
call :Log "Arquivo de log inicializado."
:MAIN
cls
echo ===========================================================
echo AIT-Tools Suite - %EDITION% - %VERSION%
echo Autor: Bruno Ayache ^| 2026
echo Computador: %COMPUTERNAME%
echo ===========================================================
echo [1] Universal Support Toolkit
echo [2] Windows Maintenance
echo [3] Visualizar todos os logs
echo [4] System and Network Diagnostics
echo [0] Sair
echo.
choice /c 12340 /n /m "Opcao: "
if errorlevel 255 goto MAIN
if errorlevel 5 goto END
if errorlevel 4 goto DIAG
if errorlevel 3 goto VIEWLOGS
if errorlevel 2 goto MAINT
if errorlevel 1 goto TOOLKIT
goto MAIN

:TOOLKIT
cls
echo ================== TOOLKIT ==================
echo [1] Inventario do equipamento
echo [2] Instalar aplicativos essenciais (WinGet)
echo [3] Abrir Aplicativos instalados
echo [4] Atualizar aplicativos (WinGet)
echo [5] Abrir Windows Update
echo [6] Pesquisar drivers oficiais (somente verificacao)
echo [7] Aplicar drivers (acao autorizada)
echo [8] Abrir Creative Cloud (instalacao opcional)
echo [9] Remocao assistida de aplicativos (manual)
echo [0] Voltar
echo.
choice /c 1234567890 /n /m "Opcao: "
if errorlevel 255 goto TOOLKIT
if errorlevel 10 goto MAIN
if errorlevel 9 (call :RemoveApps & goto TOOLKIT)
if errorlevel 8 (call :CreativeCloud & goto TOOLKIT)
if errorlevel 7 (call :DriverApply & goto TOOLKIT)
if errorlevel 6 (call :DriverScan & goto TOOLKIT)
if errorlevel 5 (call :WindowsUpdate & goto TOOLKIT)
if errorlevel 4 (call :UpgradeApps & goto TOOLKIT)
if errorlevel 3 (call :OpenApps & goto TOOLKIT)
if errorlevel 2 (call :InstallApps & goto TOOLKIT)
if errorlevel 1 (call :Inventory & goto TOOLKIT)
goto TOOLKIT

:MAINT
cls
echo =============== WINDOWS MAINTENANCE ===============
echo [1] Diagnostico de integridade (DISM ScanHealth + SFC VerifyOnly)
echo [2] Reparacao DISM RestoreHealth + SFC Scannow
echo [3] Limpeza de Disco (assistida)
echo [4] Limpeza conservadora de temporarios antigos
echo [5] Avaliacao de desempenho (WinSAT)
echo [6] Atualizar cache de icones (IE4UINIT)
echo [7] Abrir otimizacao de unidades
echo [8] Manutencao completa (DISM + SFC + CHKDSK scan + TEMP)
echo [9] Verificar disco do Windows (CHKDSK scan)
echo [A] Verificar reinicializacao pendente
echo [0] Voltar
echo.
choice /c 123456789A0 /n /m "Opcao: "
if errorlevel 255 goto MAINT
if errorlevel 11 goto MAIN
if errorlevel 10 (call :Pending & call :Hold & goto MAINT)
if errorlevel 9 (call :CheckDisk & call :Hold & goto MAINT)
if errorlevel 8 (call :FullMaintenance & goto MAINT)
if errorlevel 7 (call :Optimize & goto MAINT)
if errorlevel 6 (call :IconCache & goto MAINT)
if errorlevel 5 (call :WinSat & goto MAINT)
if errorlevel 4 (call :TempCleanup & goto MAINT)
if errorlevel 3 (call :DiskCleanup & goto MAINT)
if errorlevel 2 (call :Repair & goto MAINT)
if errorlevel 1 (call :HealthCheck & goto MAINT)
goto MAINT

:DIAG
cls
echo =============== SYSTEM AND NETWORK DIAGNOSTICS ===============
echo [1] Diagnostico de hardware e desempenho
echo [2] Diagnostico de rede (somente consulta)
echo [3] Testes HTTPS IPv4 e IPv6 (curl)
echo [4] Diagnostico geral (1 + 2 + 3)
echo [5] Abrir log da sessao
echo [0] Voltar
choice /c 123450 /n /m "Opcao: "
if errorlevel 255 goto DIAG
if errorlevel 6 goto MAIN
if errorlevel 5 (start "" notepad.exe "%LOG%" & goto DIAG)
if errorlevel 4 (call :SystemDiag & call :NetworkDiag & call :HttpDiag & call :Hold & goto DIAG)
if errorlevel 3 (call :HttpDiag & call :Hold & goto DIAG)
if errorlevel 2 (call :NetworkDiag & call :Hold & goto DIAG)
if errorlevel 1 (call :SystemDiag & call :Hold & goto DIAG)
goto DIAG

:Log
>>"%LOG%" echo [%DATE% %TIME%] %~1
echo [LOG] %~1
echo [LOG] Atualizado: %LOG%
exit /b 0
:Invalid
echo Opcao invalida.
timeout /t 2 >nul
exit /b 0
:Hold
echo.
pause
exit /b 0
:NeedAdmin
powershell.exe -NoProfile -Command "if (([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) { exit 0 } else { exit 1 }" >nul 2>&1
exit /b %ERRORLEVEL%

:NeedWinget
where winget >nul 2>&1
if errorlevel 1 (
 call :Log "BLOQUEADO: WinGet nao encontrado. Instale/atualize App Installer."
 exit /b 1
)
exit /b 0
:Inventory
call :SystemDiag
call :Hold
exit /b 0

:InstallApps
call :NeedAdmin || (call :Hold & exit /b 1)
call :NeedWinget || (call :Hold & exit /b 1)
echo Serao instalados/validados 8 aplicativos essenciais.
choice /c SN /m "Autoriza a instalacao pelo WinGet"
if not errorlevel 1 exit /b 0
if errorlevel 2 (call :Log "Instalacao cancelada" & exit /b 0)
call :InstallOne "AnyDeskSoftwareGmbH.AnyDesk" "AnyDesk"
call :InstallOne "Google.Chrome" "Google Chrome"
call :InstallOne "Google.GoogleDrive" "Google Drive"
call :InstallOne "geeksoftwareGmbH.PDF24Creator" "PDF24"
call :InstallOne "VideoLAN.VLC" "VLC"
call :InstallOne "RARLab.WinRAR" "WinRAR"
call :InstallOne "Adobe.Acrobat.Reader.64-bit" "Adobe Acrobat Reader"
call :InstallOne "Mozilla.Firefox" "Mozilla Firefox"
call :Log "Lote de instalacao finalizado; confira os resultados individuais"
call :Hold
exit /b 0
:InstallOne
call :Log "WinGet install: %~2 [%~1]"
winget install --id "%~1" --exact --source winget --silent --accept-package-agreements --accept-source-agreements >>"%LOG%" 2>&1
set "RC=%ERRORLEVEL%"
call :Log "Resultado %~2: exit code %RC%"
if not "%RC%"=="0" echo Falha ou acao pendente: %~2. Consulte o log.
exit /b 0
:OpenApps
call :Log "Abrindo Aplicativos instalados"
start "" ms-settings:appsfeatures
exit /b 0
:UpgradeApps
call :NeedAdmin || (call :Hold & exit /b 1)
call :NeedWinget || (call :Hold & exit /b 1)
echo As atualizacoes podem alterar aplicacoes existentes.
winget upgrade --source winget
echo Revise a lista acima antes de confirmar.
choice /c SN /m "Autoriza atualizar aplicativos disponiveis no WinGet"
if not errorlevel 1 exit /b 0
if errorlevel 2 (call :Log "Atualizacao WinGet cancelada" & exit /b 0)
call :Log "WinGet upgrade --all iniciado"
winget upgrade --all --source winget --accept-package-agreements --accept-source-agreements >>"%LOG%" 2>&1
set "RC=%ERRORLEVEL%"
call :Log "WinGet upgrade finalizado; exit code %RC%"
call :Hold
exit /b 0
:WindowsUpdate
call :Log "Abrindo configuracoes de Windows Update"
start "" ms-settings:windowsupdate
exit /b 0
:CreativeCloud
call :Log "Abrindo pagina oficial da Creative Cloud. Login e instalacao manuais."
start "" "https://creativecloud.adobe.com/apps/download/creative-cloud"
exit /b 0
:RemoveApps
call :Log "Remocao assistida: somente interface do Windows."
echo Nenhum aplicativo sera removido automaticamente.
echo Revise licencas, sincronizacao e politicas antes de desinstalar.
start "" ms-settings:appsfeatures
exit /b 0

:HealthCheck
call :Log "Diagnostico de integridade: DISM ScanHealth e SFC VerifyOnly"
call :Progress 0 2 "DISM ScanHealth"
call :RunNative dism.exe /Online /Cleanup-Image /ScanHealth
call :Progress 1 2 "SFC VerifyOnly"
call :RunNative sfc.exe /verifyonly
call :Progress 2 2 "Diagnostico encerrado"
call :Hold
exit /b 0

:Repair
choice /c SN /m "Executar reparacao DISM RestoreHealth e SFC Scannow"
if not errorlevel 1 exit /b 0
if errorlevel 2 (call :Log "Reparacao cancelada" & exit /b 0)
call :RepairCore
call :Hold
exit /b 0

:RepairCore
call :Progress 0 2 "DISM RestoreHealth"
call :RunNative dism.exe /Online /Cleanup-Image /RestoreHealth
if errorlevel 1 call :Log "DISM retornou codigo nao zero; confira o log antes de concluir."
call :Progress 1 2 "SFC Scannow"
call :RunNative sfc.exe /scannow
set "REPAIR_RC=%ERRORLEVEL%"
call :Progress 2 2 "Reparacao encerrada"
exit /b %REPAIR_RC%

:DiskCleanup
call :Log "Abrindo Limpeza de Disco interativa na unidade do Windows."
echo Revise os itens antes de confirmar. Nao selecione Downloads ou instalacoes anteriores se precisar deles.
start "" cleanmgr.exe /d %SystemDrive%
call :Hold
exit /b 0

:TempCleanup
echo Remove somente arquivos avulsos com ultima alteracao superior a 7 dias no TEMP padrao do usuario.
echo Nao percorre subpastas, nao remove perfis de navegadores e ignora links/reparse points.
choice /c SN /m "Confirma limpeza conservadora de TEMP"
if not errorlevel 1 exit /b 0
if errorlevel 2 (call :Log "Limpeza TEMP cancelada" & exit /b 0)
call :TempCore
call :Hold
exit /b 0

:TempCore
call :Log "Limpeza conservadora de TEMP; sem recursao."
powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop'; try { $p=Join-Path $env:LOCALAPPDATA 'Temp'; $root=Get-Item -LiteralPath $p; if (-not $root.PSIsContainer) { throw 'TEMP invalido' }; for($a=$root;$null -ne $a;$a=$a.Parent){if($a.Attributes -band [IO.FileAttributes]::ReparsePoint){throw 'Caminho com reparse point; limpeza bloqueada'}}; if([IO.Path]::GetFullPath($env:TEMP).TrimEnd([char]92) -ine $root.FullName.TrimEnd([char]92)){throw 'TEMP diferente do caminho padrao; limpeza bloqueada'}; $n=0;$skip=0;$bytes=0;$done=0;$last=-1; $files=@(Get-ChildItem -LiteralPath $root.FullName -File -Force | Where-Object { $_.LastWriteTime -lt (Get-Date).AddDays(-7) -and -not ($_.Attributes -band [IO.FileAttributes]::ReparsePoint) }); foreach($f in $files){try { $len=$f.Length; Remove-Item -LiteralPath $f.FullName -Force -ErrorAction Stop; $n++;$bytes+=$len } catch {$skip++}; $done++;$pct=[int][math]::Floor(100*$done/$files.Count); if($pct -ne $last){Write-Host ('TEMP: {0}%% - {1}/{2} arquivos processados' -f $pct,$done,$files.Count);$last=$pct}}; if($files.Count -eq 0){Write-Host 'TEMP: nenhum arquivo elegivel'}; $msg='Removidos: {0}; ignorados por erro: {1}; bytes: {2}' -f $n,$skip,$bytes; Write-Host $msg; [IO.File]::AppendAllText($env:LOG,$msg+[Environment]::NewLine,[Text.UTF8Encoding]::new($false)); exit 0 } catch { $msg=[string]$_; Write-Host $msg -ForegroundColor Red; [IO.File]::AppendAllText($env:LOG,$msg+[Environment]::NewLine,[Text.UTF8Encoding]::new($false)); exit 1 }"
set "RC=%ERRORLEVEL%"
call :Log "Limpeza TEMP: exit code %RC%. Consulte o log."
exit /b %RC%

:WinSat
call :NeedAdmin || (call :Hold & exit /b 1)
choice /c SN /m "Executar avaliacao WinSAT (pode consumir recursos)"
if not errorlevel 1 exit /b 0
if errorlevel 2 (call :Log "WinSAT cancelado" & exit /b 0)
call :Log "WinSAT formal iniciado"
call :RunNative winsat.exe formal
set "RC=%ERRORLEVEL%"
call :Log "WinSAT concluido: exit code %RC%"
call :Hold
exit /b 0
:IconCache
choice /c SN /m "Atualizar cache de icones do Windows"
if not errorlevel 1 exit /b 0
if errorlevel 2 (call :Log "Cache de icones cancelado" & exit /b 0)
call :Log "IE4UINIT ClearIconCache"
call :RunNative ie4uinit.exe -ClearIconCache
set "RC=%ERRORLEVEL%"
call :Log "Cache de icones: exit code %RC%"
call :Hold
exit /b 0
:Optimize
call :Log "Abrindo otimizacao de unidades (acao manual)"
start "" dfrgui.exe
exit /b 0
:VIEWLOGS
call :Log "Abrindo pasta de logs"
start "" "%ROOT%\Logs"
goto MAIN
:END
call :Log "Fim da execucao"
echo Log desta sessao: %LOG%
endlocal
exit /b 0

:DriverScan
call :Log "Inventario de drivers e fabricantes; nenhuma instalacao automatica"
call :Inventory
call :Log "Listando drivers instalados via pnputil"
call :RunNative pnputil.exe /enum-drivers
set "RC=%ERRORLEVEL%"
call :Log "pnputil enum-drivers: exit code %RC%"
echo Atualizacoes oficiais disponiveis pelo Windows Update ou fabricante.
call :Hold
exit /b 0
:DriverApply
call :Log "Atualizacao Universal: abrir Windows Update, sem instalacao automatica"
echo Esta edicao nao aplica drivers genericos automaticamente.
echo Windows Update pode oferecer drivers opcionais para revisao manual.
echo Para driver especifico, use o site oficial do fabricante.
choice /c SN /m "Abrir Windows Update para revisao manual"
if not errorlevel 1 exit /b 0
if errorlevel 2 (call :Log "Revisao de drivers cancelada" & exit /b 0)
start "" ms-settings:windowsupdate
call :Log "Windows Update aberto; nenhuma atualizacao iniciada pelo BAT"
call :Hold
exit /b 0

:RunNative
call :Log "Executando %* (saida nativa em tela e log)"
set "AIT_NATIVE=%*"
powershell.exe -NoProfile -Command "$ErrorActionPreference='Continue'; $parts=$env:AIT_NATIVE -split ' '; $exe=$parts[0]; $nativeArgs=@($parts | Select-Object -Skip 1); $utf8=[Text.UTF8Encoding]::new($false); try { $cmd=Get-Command $exe -CommandType Application -ErrorAction Stop; & $cmd.Source @nativeArgs 2>&1 | ForEach-Object { $line=([string]$_).Replace([string][char]0,''); if($line.Length -gt 0){ Write-Host $line; [IO.File]::AppendAllText($env:LOG,$line+[Environment]::NewLine,$utf8) } }; $rc=$LASTEXITCODE; if($null -eq $rc){$rc=1}; exit $rc } catch { $msg=[string]$_; Write-Host $msg -ForegroundColor Red; try { [IO.File]::AppendAllText($env:LOG,$msg+[Environment]::NewLine,$utf8) } catch {}; exit 1 }"
set "RC=%ERRORLEVEL%"
set "AIT_NATIVE="
call :Log "Codigo de saida: %RC%"
exit /b %RC%

:CheckDisk
call :Log "Verificando unidade do Windows; sem agendar reparo offline."
powershell.exe -NoProfile -Command "$v=Get-Volume -DriveLetter ($env:SystemDrive.TrimEnd(':')); if ($v.FileSystem -eq 'NTFS') { exit 0 }; exit 1" >nul 2>&1
if errorlevel 1 (call :Log "CHKDSK /scan ignorado: volume NTFS nao confirmado." & exit /b 1)
call :RunNative chkdsk.exe %SystemDrive% /scan
exit /b %ERRORLEVEL%

:FullMaintenance
cls
echo DISM RestoreHealth, SFC Scannow, CHKDSK scan e limpeza conservadora de TEMP.
echo Salve seu trabalho e feche aplicativos. O processo pode demorar.
echo Nenhum reset de rede, driver, firmware ou reinicio automatico sera realizado.
choice /c SN /m "Autoriza manutencao completa"
if not errorlevel 1 exit /b 0
if errorlevel 2 (call :Log "Manutencao cancelada" & exit /b 0)
call :Log "Manutencao completa: INICIO"
set "AIT_ISSUES=0"
call :Progress 0 7 "Inventario inicial"
call :SystemDiag
set "STEP_RC=%ERRORLEVEL%"
if not "%STEP_RC%"=="0" set /a AIT_ISSUES+=1 >nul
call :Log "Etapa 1/7 encerrada - Inventario inicial: codigo %STEP_RC%"
call :Progress 1 7 "DISM RestoreHealth"
call :RunNative dism.exe /Online /Cleanup-Image /RestoreHealth
set "STEP_RC=%ERRORLEVEL%"
if not "%STEP_RC%"=="0" set /a AIT_ISSUES+=1 >nul
call :Log "Etapa 2/7 encerrada - DISM RestoreHealth: codigo %STEP_RC%"
call :Progress 2 7 "SFC Scannow"
call :RunNative sfc.exe /scannow
set "STEP_RC=%ERRORLEVEL%"
if not "%STEP_RC%"=="0" set /a AIT_ISSUES+=1 >nul
call :Log "Etapa 3/7 encerrada - SFC Scannow: codigo %STEP_RC%"
call :Progress 3 7 "CHKDSK scan"
call :CheckDisk
set "STEP_RC=%ERRORLEVEL%"
if not "%STEP_RC%"=="0" set /a AIT_ISSUES+=1 >nul
call :Log "Etapa 4/7 encerrada - CHKDSK scan: codigo %STEP_RC%"
call :Progress 4 7 "Limpeza TEMP"
call :TempCore
set "STEP_RC=%ERRORLEVEL%"
if not "%STEP_RC%"=="0" set /a AIT_ISSUES+=1 >nul
call :Log "Etapa 5/7 encerrada - Limpeza TEMP: codigo %STEP_RC%"
call :Progress 5 7 "Reinicio pendente"
call :Pending
set "STEP_RC=%ERRORLEVEL%"
if not "%STEP_RC%"=="0" set /a AIT_ISSUES+=1 >nul
call :Log "Etapa 6/7 encerrada - Reinicio pendente: codigo %STEP_RC%"
call :Progress 6 7 "Inventario final"
call :SystemDiag
set "STEP_RC=%ERRORLEVEL%"
if not "%STEP_RC%"=="0" set /a AIT_ISSUES+=1 >nul
call :Log "Etapa 7/7 encerrada - Inventario final: codigo %STEP_RC%"
call :Progress 7 7 "Todas as etapas encerradas"
call :Log "Etapas com codigo nao zero ou ignoradas: %AIT_ISSUES%"
call :Log "Manutencao completa: FIM. 100%% indica etapas encerradas, nao sucesso; revise os resultados individuais."
call :Hold
exit /b 0

:Progress
setlocal
set /a "PCT=100*%~1/%~2" >nul
set /a "FILLED=PCT/5" >nul
set "BAR="
setlocal EnableDelayedExpansion
for /l %%I in (1,1,20) do (
 if %%I LEQ !FILLED! (set "BAR=!BAR!#") else (set "BAR=!BAR!-")
)
echo.
echo [!BAR!] !PCT!%% geral - %~1/%~2 etapas encerradas
call :Log "Proxima etapa / estado: %~3"
endlocal
endlocal
exit /b 0

:Pending
call :Log "Verificacao de indicadores comuns de reinicializacao pendente."
powershell.exe -NoProfile -Command "$paths=@('HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending','HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired'); foreach($p in $paths){[pscustomobject]@{Indicador=$p;Pendente=(Test-Path -LiteralPath $p)}}; $r=Get-ItemProperty -LiteralPath 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager' -Name PendingFileRenameOperations -ErrorAction SilentlyContinue; 'PendingFileRenameOperations: '+[bool]$r.PendingFileRenameOperations" >>"%LOG%" 2>&1
exit /b %ERRORLEVEL%

:SystemDiag
call :Log "Inventario e desempenho: inicio (0%%; consultas em andamento)."
powershell.exe -NoProfile -Command "$ErrorActionPreference='Continue'; '=== SISTEMA ==='; Get-CimInstance Win32_ComputerSystem | Select-Object Manufacturer,Model,SystemType,TotalPhysicalMemory | Format-List; Get-CimInstance Win32_BaseBoard | Select-Object Manufacturer,Product,Version | Format-List; Get-CimInstance Win32_OperatingSystem | Select-Object Caption,Version,BuildNumber,LastBootUpTime,@{N='RAM_Total_GB';E={[math]::Round($_.TotalVisibleMemorySize/1MB,2)}},@{N='RAM_Livre_GB';E={[math]::Round($_.FreePhysicalMemory/1MB,2)}} | Format-List; '=== CPU ==='; Get-CimInstance Win32_Processor | Select-Object Name,LoadPercentage,NumberOfCores,NumberOfLogicalProcessors | Format-List; '=== PROCESSOS (RAM) ==='; Get-Process | Sort-Object WorkingSet64 -Descending | Select-Object -First 15 ProcessName,Id,@{N='RAM_MB';E={[math]::Round($_.WorkingSet64/1MB,2)}} | Format-Table -AutoSize; '=== DISCOS ==='; Get-PhysicalDisk | Format-Table FriendlyName,MediaType,HealthStatus,OperationalStatus,Size -AutoSize; Get-Volume | Where-Object DriveLetter | Format-Table DriveLetter,FileSystem,HealthStatus,SizeRemaining,Size -AutoSize; '=== GPU ==='; Get-CimInstance Win32_VideoController | Select-Object Name,DriverVersion | Format-Table -AutoSize" >>"%LOG%" 2>&1
set "RC=%ERRORLEVEL%"
call :Log "Inventario encerrado (PowerShell exit code %RC%); etapa finalizada; consulte o log."
exit /b %RC%

:NetworkDiag
call :Log "Rede: consultas e pings; nenhuma configuracao sera modificada."
powershell.exe -NoProfile -Command "$ErrorActionPreference='Continue'; '=== ADAPTADORES ==='; Get-NetAdapter | Format-Table Name,InterfaceDescription,Status,LinkSpeed,DriverVersion -AutoSize; '=== MTU ==='; Get-NetIPInterface | Where-Object ConnectionState -eq 'Connected' | Format-Table InterfaceAlias,AddressFamily,NlMtu,ConnectionState -AutoSize; '=== DNS ==='; Get-DnsClientServerAddress | Format-Table InterfaceAlias,AddressFamily,ServerAddresses -AutoSize; '=== ERROS DO ADAPTADOR ==='; Get-NetAdapterStatistics | Format-Table Name,ReceivedPacketErrors,OutboundPacketErrors,ReceivedDiscardedPackets,OutboundDiscardedPackets -AutoSize; '=== OFFLOAD ==='; Get-NetAdapterChecksumOffload | Format-List Name,*Enabled; Get-NetAdapterRsc | Format-List Name,IPv4Enabled,IPv6Enabled,IPv4OperationalState,IPv6OperationalState; '=== GATEWAYS ==='; $gw=Get-NetIPConfiguration | ForEach-Object {$_.IPv4DefaultGateway.NextHop} | Where-Object {$_} | Sort-Object -Unique; foreach($g in $gw){ping.exe -n 5 -w 1000 $g}" >>"%LOG%" 2>&1
call :RunNative netsh.exe interface udp show global
call :RunNative ping.exe -n 10 -w 1000 1.1.1.1
call :RunNative ping.exe -n 10 -w 1000 8.8.8.8
call :Log "Rede: fim. O log pode conter enderecos IP e informacoes locais."
exit /b 0

:HttpDiag
where curl.exe >nul 2>&1
if errorlevel 1 (call :Log "curl.exe indisponivel; teste HTTPS ignorado." & exit /b 1)
call :Log "HTTPS: comparacao TCP IPv4/IPv6; nao mede HTTP/3 nem o carregamento completo."
setlocal EnableDelayedExpansion
set /a "HTTP_DONE=0" >nul
for %%S in (www.facebook.com www.linkedin.com www.google.com www.youtube.com) do (
 for %%P in (-4 -6) do (
  echo Teste HTTPS %%S %%P - !HTTP_DONE!/8 encerrados
  echo === %%S %%P ===>>"%LOG%"
  curl.exe %%P --http1.1 -sS -o NUL --connect-timeout 8 --max-time 15 -w "IP=%%{remote_ip} DNS=%%{time_namelookup}s TCP=%%{time_connect}s TLS=%%{time_appconnect}s TTFB=%%{time_starttransfer}s TOTAL=%%{time_total}s HTTP=%%{http_code}\n" "https://%%S/" >>"%LOG%" 2>&1
  set /a "HTTP_DONE+=1, HTTP_PCT=100*HTTP_DONE/8" >nul
  echo HTTPS: !HTTP_PCT!%% - !HTTP_DONE!/8 tentativas encerradas
 )
)
endlocal
call :Log "HTTPS: testes encerrados. HTTP diferente de 200 pode ser resposta normal do servidor."
exit /b 0
