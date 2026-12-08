# Generate an Android app signing keystore (PKCS12 content, .jks extension).
# All certificate generation MUST go through scripts in this directory.

param(
    [Parameter(Mandatory = $true)][string]$AppName,
    [string]$OutputDir = 'F:\Certs\android',
    [string]$Alias = 'key0',
    [string]$StorePassword,
    [string]$KeyPassword,
    [int]$Validity = 10000,
    [int]$KeyBits = 2048,
    [string]$DName = 'O=LLSMAT',
    [switch]$Force
)

. (Join-Path $PSScriptRoot 'lib\common.ps1')

$keytool = Get-KeytoolPath
if (-not (Test-Path -LiteralPath $OutputDir)) {
    New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null
}

$store = Join-Path $OutputDir "$AppName.jks"
Assert-PathAbsent -Path $store -Force:$Force

if (-not $StorePassword) {
    $StorePassword = New-RandomPassword 32
    Write-Host "Generated store password: $StorePassword" -ForegroundColor Yellow
}
# PKCS12 keystores use one password for both store and key entries.
if (-not $KeyPassword) { $KeyPassword = $StorePassword }

Invoke-NativeChecked $keytool @('-genkeypair', '-alias', $Alias, '-keyalg', 'RSA', `
    '-keysize', "$KeyBits", '-validity', "$Validity", '-storetype', 'PKCS12', `
    '-keystore', $store, '-storepass', $StorePassword, '-keypass', $KeyPassword, `
    '-dname', $DName)

& $keytool -list -v -keystore $store -storepass $StorePassword
Update-CertChecksumManifest
Write-Host "Android keystore generated: $store"
Write-Host "Record alias, passwords and fingerprint in F:\Certs\README.md."
