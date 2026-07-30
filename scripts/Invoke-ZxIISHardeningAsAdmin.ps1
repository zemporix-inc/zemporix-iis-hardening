[CmdletBinding()]
param(
    [string]$Site = 'Default Web Site',
    [string]$Baseline = 'iis-balanced',
    [string[]]$IncludeControl,
    [switch]$WhatIfMode
)

$ErrorActionPreference = 'Stop'
$modulePath = Join-Path (Split-Path $PSScriptRoot -Parent) 'Zemporix.IISHardening.psd1'

if ($PSVersionTable.Platform -and $PSVersionTable.Platform -ne 'Win32NT') {
    throw 'Bu yardımcı script yalnızca Windows ve IIS üzerinde çalışır.'
}

if (-not (Test-Path $modulePath)) {
    throw "IIS hardening modülü bulunamadı: $modulePath"
}

function Test-ZxCurrentProcessIsAdministrator {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = [Security.Principal.WindowsPrincipal]::new($identity)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

$UserName = 'aslan.balkupu'
$Password = 'REDACTED'

if ($Password -eq 'REDACTED') {
    $securePassword = Read-Host "$UserName hesabının parolasını girin" -AsSecureString
} else {
    $securePassword = ConvertTo-SecureString $Password -AsPlainText -Force
}

$credential = [PSCredential]::new($UserName, $securePassword)
$controlLiteral = if ($IncludeControl) {
    "@('" + (($IncludeControl | ForEach-Object { $_ -replace "'", "''" }) -join "','") + "')"
} else {
    '@()'
}
$whatIfLiteral = if ($WhatIfMode) { '$true' } else { '$false' }

$childCommand = @"
Import-Module '$($modulePath -replace "'", "''")' -Force
`$identity = [Security.Principal.WindowsIdentity]::GetCurrent()
`$principal = [Security.Principal.WindowsPrincipal]::new(`$identity)
if (-not `$principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw '$UserName hesabı yönetici belirtecine sahip değil. UAC veya grup üyeliğini kontrol edin.'
}
`$params = @{
    Site = '$($Site -replace "'", "''")'
    Baseline = '$($Baseline -replace "'", "''")'
}
`$controls = $controlLiteral
if (`$controls.Count -gt 0) { `$params.IncludeControl = `$controls }
Invoke-ZxIISHardening @params -WhatIf:$whatIfLiteral
"@

if (Test-ZxCurrentProcessIsAdministrator -and
    [Security.Principal.WindowsIdentity]::GetCurrent().Name -match "\\$([regex]::Escape($UserName))$") {
    & ([scriptblock]::Create($childCommand))
    return
}

$encodedCommand = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($childCommand))
$powerShellExecutable = if (Get-Command pwsh.exe -ErrorAction SilentlyContinue) {
    'pwsh.exe'
} else {
    'powershell.exe'
}

$process = Start-Process -FilePath $powerShellExecutable `
    -Credential $credential `
    -ArgumentList '-NoProfile', '-EncodedCommand', $encodedCommand `
    -Wait `
    -PassThru

if ($process.ExitCode -ne 0) {
    throw "Yönetici IIS hardening süreci $($process.ExitCode) çıkış koduyla tamamlandı."
}
