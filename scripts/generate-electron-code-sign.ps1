# Generate a self-signed Windows Authenticode code-signing certificate and PFX.
# All certificate generation MUST go through scripts in this directory.

param(
    [string]$Name = 'auto-tile-code-sign',
    [string]$OutputDir = 'F:\Certs\electron',
    [int]$Days = 3650,
    [int]$KeyBits = 4096,
    [string]$Password,
    [string]$ExistingKey,
    [switch]$Force
)

. (Join-Path $PSScriptRoot 'lib\common.ps1')

$openssl = Get-OpenSslPath
if (-not (Test-Path -LiteralPath $OutputDir)) {
    New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null
}

$key = Join-Path $OutputDir "$Name.key"
$csr = Join-Path $OutputDir "$Name.csr"
$crt = Join-Path $OutputDir "$Name.crt"
$pfx = Join-Path $OutputDir "$Name.pfx"
$ext = Join-Path $OutputDir 'code_sign_ext.cnf'

$targets = @($csr, $crt, $pfx, $ext)
if (-not $ExistingKey) { $targets += $key }
foreach ($target in $targets) {
    Assert-PathAbsent -Path $target -Force:$Force
}

Write-TextFileAscii $ext "basicConstraints=critical,CA:FALSE`nkeyUsage=critical,digitalSignature`nextendedKeyUsage=critical,codeSigning`nsubjectKeyIdentifier=hash`n"

if ($ExistingKey) {
    if (-not (Test-Path -LiteralPath $ExistingKey)) { throw "Existing key not found: $ExistingKey" }
    $existingFull = (Resolve-Path -LiteralPath $ExistingKey).Path
    $keyFull = [System.IO.Path]::GetFullPath($key)
    if ($existingFull -ine $keyFull) {
        Copy-Item -LiteralPath $ExistingKey -Destination $key -Force
    }
    Write-Host "Reusing key: $ExistingKey"
} else {
    Invoke-NativeChecked $openssl @('genrsa', '-out', $key, "$KeyBits")
}

Invoke-NativeChecked $openssl @('req', '-new', '-sha256', '-key', $key, '-out', $csr, `
    '-subj', (Get-Subject 'LLSMAT Auto Tile'), `
    '-addext', 'extendedKeyUsage=codeSigning', `
    '-addext', 'keyUsage=digitalSignature')

Invoke-NativeChecked $openssl @('x509', '-req', '-in', $csr, '-signkey', $key, `
    '-out', $crt, '-days', "$Days", '-sha256', '-set_serial', '01', '-extfile', $ext)

if (-not $Password) {
    $Password = New-RandomPassword 32
    Write-Host "Generated PFX password: $Password" -ForegroundColor Yellow
}
Invoke-NativeChecked $openssl @('pkcs12', '-export', '-inkey', $key, '-in', $crt, `
    '-out', $pfx, '-name', 'LLSMAT Auto Tile', '-passout', "pass:$Password")

& $openssl x509 -in $crt -noout -subject -issuer -dates -fingerprint -sha256
& $openssl x509 -in $crt -noout -ext basicConstraints,keyUsage,extendedKeyUsage
Update-CertChecksumManifest
Write-Host "Self-signed code-signing certificate generated in: $OutputDir"
Write-Host "Record the PFX password in F:\Certs\README.md."
