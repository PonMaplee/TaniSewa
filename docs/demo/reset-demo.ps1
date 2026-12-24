# Reset data demo TaniSewa.
# Tutup aplikasi TaniSewa dulu sebelum menjalankan skrip ini.
$source = Join-Path $PSScriptRoot 'tanise_wa_demo.db'
$targetDir = Join-Path $env:APPDATA 'TaniSewa'
New-Item -ItemType Directory -Force -Path $targetDir | Out-Null
Copy-Item $source (Join-Path $targetDir 'tanise_wa.db') -Force
Write-Host 'Data demo TaniSewa sudah direset ke kondisi awal.'
