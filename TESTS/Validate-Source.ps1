$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$name = 'AIT-Tools_Suite_Universal_V1_1_RC3.bat'
$src = Join-Path $root "SRC\$name"
$release = Join-Path $root "RELEASES\$name"
$expected = ((Get-Content (Join-Path $root 'RELEASES\SHA256SUMS.txt') -Raw).Trim() -split '\s+')[0]
foreach ($p in @($src,$release)) {
    if ((Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash -ine $expected) { throw "Hash mismatch: $p" }
}
$lines = Get-Content -LiteralPath $src
$labels = @{}
foreach ($line in $lines) {
    if ($line -match '^\s*:([A-Za-z][A-Za-z0-9_]*)\s*$') {
        if ($labels.ContainsKey($Matches[1])) { throw "Duplicate label: $($Matches[1])" }
        $labels[$Matches[1]] = $true
    }
}
# Ignore embedded PowerShell and free-form strings; check actual CMD call/goto references.
foreach ($line in $lines) {
    if ($line -match '^\s*(rem\b|echo\b|powershell\.exe\b)') { continue }
    foreach ($m in [regex]::Matches($line,'(?i)\b(?:goto\s+:?|call\s+:)([a-z][a-z0-9_]*)\b')) {
        if (-not $labels.ContainsKey($m.Groups[1].Value)) { throw "Missing label: $($m.Groups[1].Value)" }
    }
}
$count = 0
foreach ($line in $lines) {
    if ($line -match '(?i)powershell\.exe\s+-NoProfile\s+-Command\s+"([^"]*)"') {
        $code = $Matches[1]
        $tokens = $null; $errors = $null
        [void][System.Management.Automation.Language.Parser]::ParseInput($code,[ref]$tokens,[ref]$errors)
        if ($errors.Count -gt 0) { throw "Embedded PowerShell parse failure: $($errors | Out-String)" }
        $count++
    }
}
if ($count -eq 0) { throw 'No embedded PowerShell expressions found.' }
Write-Host "PASS: $($labels.Count) labels; $count PowerShell expressions; release SHA256 verified. BAT not executed."
