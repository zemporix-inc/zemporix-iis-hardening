function Test-ZxIISHardening {
 [CmdletBinding()]
 param([Parameter(Mandatory)][string]$Site,[string]$Baseline='iis-balanced')
 if(-not(Test-Path "IIS:\Sites\$Site")){throw "IIS sitesi bulunamadı: $Site"}
 $profile=Get-ZxIISBaseline $Baseline
 foreach($control in $profile.controls){
  try{
   $actual=Get-ZxIISValue $control $Site
   $pass=[string]$actual -eq [string]$control.expected
   [pscustomobject]@{Id=$control.id;Title=$control.title;Severity=$control.severity;
    Status=$(if($pass){'Pass'}else{'Fail'});Expected=$control.expected;Actual=$actual;
    Remediable=[bool]$control.remediable}
  }catch{
   [pscustomobject]@{Id=$control.id;Title=$control.title;Severity=$control.severity;
    Status='Error';Expected=$control.expected;Actual=$_.Exception.Message;Remediable=$false}
  }
 }
}
