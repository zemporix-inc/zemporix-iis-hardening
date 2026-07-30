function Invoke-ZxIISHardening {
 [CmdletBinding(SupportsShouldProcess,ConfirmImpact='High')]
 param([Parameter(Mandatory)][string]$Site,[string]$Baseline='iis-balanced',[string[]]$IncludeControl)
 $profile=Get-ZxIISBaseline $Baseline
 $failed=Test-ZxIISHardening -Site $Site -Baseline $Baseline|Where-Object Status -eq Fail
 if($IncludeControl){$failed=$failed|Where-Object Id -in $IncludeControl}
 foreach($finding in $failed){
  $control=$profile.controls|Where-Object id -eq $finding.Id
  if(-not $control.remediable){Write-Warning "$($control.id) yalnızca denetim: atlandı.";continue}
  if(-not $PSCmdlet.ShouldProcess("$Site/$($control.id)",'IIS ayarını uygula')){continue}
  $psPath=if($control.scope -eq 'Site'){"IIS:\Sites\$Site"}else{'MACHINE/WEBROOT/APPHOST'}
  if($control.type -eq 'Configuration'){
   Set-WebConfigurationProperty -PSPath $psPath -Filter $control.filter -Name $control.name -Value $control.expected
  }elseif($control.type -eq 'HeaderPresent'){
   Add-WebConfigurationProperty -PSPath $psPath -Filter 'system.webServer/httpProtocol/customHeaders' `
    -Name '.' -Value @{name=$control.header;value=$control.value}
  }
 }
 Test-ZxIISHardening -Site $Site -Baseline $Baseline
}
