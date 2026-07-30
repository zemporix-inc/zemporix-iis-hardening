function Get-ZxIISBaseline {
 param([string]$Name)
 $root=Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
 $path=if(Test-Path $Name){$Name}else{Join-Path $root "baselines/$Name.json"}
 if(-not(Test-Path $path)){throw "IIS baseline bulunamadı: $Name"}
 Get-Content $path -Raw|ConvertFrom-Json
}
