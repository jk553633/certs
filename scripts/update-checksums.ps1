# Regenerate F:\Certs\SHA256SUMS.txt from all managed certificate directories.

param([string]$Root = 'F:\Certs')

. (Join-Path $PSScriptRoot 'lib\common.ps1')
Update-CertChecksumManifest -Root $Root
