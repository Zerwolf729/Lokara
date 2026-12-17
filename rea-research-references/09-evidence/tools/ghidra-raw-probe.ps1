param(
  [string]$InputFile,
  [string]$OutDir,
  [string]$ProjName = "kom-probe"
)

$ErrorActionPreference = "Stop"
$ghidraSupport = "$env:LOCALAPPDATA\ghidra\support\analyzeHeadless"
$projPath = Join-Path $OutDir "$ProjName.gpr"

& $ghidraSupport $OutDir $ProjName -process $InputFile -overwrite -deleteProject -import $InputFile
