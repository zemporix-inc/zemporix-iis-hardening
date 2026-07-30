function Get-ZxIISValue {
 param([pscustomobject]$Control,[string]$Site)
 switch($Control.type){
  'Configuration' {
   $psPath=if($Control.scope -eq 'Site'){"IIS:\Sites\$Site"}else{'MACHINE/WEBROOT/APPHOST'}
   return (Get-WebConfigurationProperty -PSPath $psPath -Filter $Control.filter -Name $Control.name).Value
  }
  'HeaderPresent' {
   $path="IIS:\Sites\$Site"
   $item=Get-WebConfigurationProperty -PSPath $path -Filter 'system.webServer/httpProtocol/customHeaders' -Name '.'
   return [bool]($item.Collection|Where-Object name -eq $Control.header)
  }
  'HttpsBinding' {
   return [bool](Get-WebBinding -Name $Site -Protocol https -ErrorAction SilentlyContinue)
  }
  default {throw "Bilinmeyen IIS kontrol türü: $($Control.type)"}
 }
}
