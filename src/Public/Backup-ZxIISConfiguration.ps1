function Backup-ZxIISConfiguration {
 [CmdletBinding()]
 param([string]$Name=("zemporix-"+(Get-Date -Format 'yyyyMMdd-HHmmss')))
 if($Name -notmatch '^[a-zA-Z0-9._-]+$'){throw 'Yedek adı geçersiz karakter içeriyor.'}
 Backup-WebConfiguration -Name $Name
 Get-ChildItem "$env:windir\System32\inetsrv\backup\$Name"
}
