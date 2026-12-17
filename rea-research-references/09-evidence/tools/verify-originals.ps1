$base = 'C:\CODES\Campus-Project\TAB\lokara\reverse-engineering-anything\00-reference-apks'
Get-ChildItem -Path $base -Recurse -Filter *.xapk | ForEach-Object {
  $h = (Get-FileHash -Algorithm SHA256 $_.FullName).Hash.ToLower()
  Write-Output ($($_.FullName -replace [regex]::Escape($base + '\'), '')) + '  ' + $h
}
