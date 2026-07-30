Describe 'IIS hardening paketi' {
 It 'manifest ayrıştırılabilir' {
  $data=Import-PowerShellDataFile "$PSScriptRoot/../Zemporix.IISHardening.psd1"
  $data.CompanyName|Should -Be 'zemporix-inc'
 }
 It 'baseline en az sekiz kontrol içerir' {
  $b=Get-Content "$PSScriptRoot/../baselines/iis-balanced.json" -Raw|ConvertFrom-Json
  $b.controls.Count|Should -BeGreaterOrEqual 8
 }
 It 'yönetici başlatıcısı IIS modülüne göre hazırlanmıştır' {
  $launcher=Get-Content "$PSScriptRoot/../scripts/Invoke-ZxIISHardeningAsAdmin.ps1" -Raw
  $launcher|Should -Match 'Zemporix\.IISHardening\.psd1'
  $launcher|Should -Match 'Invoke-ZxIISHardening'
  $launcher|Should -Not -Match 'WindowsHardening'
 }
}
