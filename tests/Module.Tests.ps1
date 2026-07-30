Describe 'IIS hardening paketi' {
 It 'manifest ayrıştırılabilir' {
  $data=Import-PowerShellDataFile "$PSScriptRoot/../Zemporix.IISHardening.psd1"
  $data.CompanyName|Should -Be 'zemporix-inc'
 }
 It 'baseline en az sekiz kontrol içerir' {
  $b=Get-Content "$PSScriptRoot/../baselines/iis-balanced.json" -Raw|ConvertFrom-Json
  $b.controls.Count|Should -BeGreaterOrEqual 8
 }
}
