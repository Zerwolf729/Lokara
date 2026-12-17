# Extract XAPK members into per-role extracted/<version>/apk-splits.
# Read-only on 00-reference-apks/**/original; writes only under extracted/.
Add-Type -AssemblyName System.IO.Compression.FileSystem

$base = 'C:\CODES\Campus-Project\TAB\lokara\reverse-engineering-anything\00-reference-apks'
$targets = @(
  @{ Dir = 'shopee-buyer';     Version = '3.87.12'; File = 'Shopee+Indonesia_3.87.12_APKPure.xapk' },
  @{ Dir = 'shopee-seller';    Version = '3.62.74'; File = 'Shopee+Seller+Center_3.62.74_APKPure.xapk' },
  @{ Dir = 'tokopedia-buyer';  Version = '45.4.5';  File = 'Tokopedia_45.4.5_APKPure.xapk' },
  @{ Dir = 'tokopedia-seller'; Version = '11.3.1';  File = 'TikTok+Shop+Seller+Center_11.3.1_APKPure.xapk' }
)

foreach ($t in $targets) {
  $src = Join-Path $base ((Join-Path $t.Dir 'original') + '\' + $t.File)
  $dest = Join-Path $base ((Join-Path $t.Dir ('extracted\' + $t.Version)) + '\apk-splits')
  if (-not (Test-Path -LiteralPath $src)) {
    Write-Output ("MISSING {0}" -f $src)
    continue
  }
  New-Item -ItemType Directory -Force -Path $dest | Out-Null
  [System.IO.Compression.ZipFile]::ExtractToDirectory($src, $dest)
  $count = (Get-ChildItem -LiteralPath $dest -File).Count
  Write-Output ("OK {0} -> {1} ({2} files)" -f $t.Dir, $dest, $count)
}
