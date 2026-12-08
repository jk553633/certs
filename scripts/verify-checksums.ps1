# Verify every entry in F:\Certs\SHA256SUMS.txt.

param([string]$Root = 'F:\Certs')

. (Join-Path $PSScriptRoot 'lib\common.ps1')

$manifest = Join-Path $Root 'SHA256SUMS.txt'
if (-not (Test-Path -LiteralPath $manifest)) { throw "Manifest not found: $manifest" }

$failures = 0
$checked = 0
foreach ($line in (Get-Content -LiteralPath $manifest)) {
    if ($line -match '^([0-9a-fA-F]{64})\s{2}(.+)$') {
        $expected = $Matches[1].ToLowerInvariant()
        $relative = $Matches[2]
        $full = Join-Path $Root $relative
        $checked++
        if (-not (Test-Path -LiteralPath $full)) {
            Write-Host "MISSING  $relative"
            $failures++
            continue
        }
        $actual = Get-FileSha256 -Path $full
        if ($actual -eq $expected) {
            Write-Host "OK       $relative"
        } else {
            Write-Host "MISMATCH $relative"
            $failures++
        }
    }
}

Write-Host "Checked $checked entries, $failures failure(s)."
if ($failures -gt 0) { exit 1 }
