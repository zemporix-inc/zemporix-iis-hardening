@{
 RootModule='src/Zemporix.IISHardening.psm1'; ModuleVersion='1.0.0'
 GUID='4f24c700-946e-43d4-94bd-afba989b7503'; Author='zemporix-inc'; CompanyName='zemporix-inc'
 Copyright='(c) 2026 zemporix-inc. MIT License.'
 Description='IIS sunucuları ve siteleri için denetim ve hardening modülü.'
 PowerShellVersion='5.1'; RequiredModules=@('WebAdministration')
 FunctionsToExport=@('Test-ZxIISHardening','Invoke-ZxIISHardening','Backup-ZxIISConfiguration')
}
