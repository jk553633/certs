# Generate a self-signed CA + server + client certificate chain for mTLS.
# All certificate generation MUST go through scripts in this directory.

param(
    [string]$Name = 'llsmat',
    [string]$OutputDir = 'F:\Certs\llsmat.com',
    [int]$Days = 3650,
    [int]$KeyBits = 2048,
    [ValidateSet('rsa', 'ec')][string]$ClientKeyType = 'rsa',
    [string]$P12Password,
    [switch]$ExportP12,
    [switch]$LegacyP12,
    [switch]$Force
)

. (Join-Path $PSScriptRoot 'lib\common.ps1')

$openssl = Get-OpenSslPath
if (-not (Test-Path -LiteralPath $OutputDir)) {
    New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null
}

$caKey = Join-Path $OutputDir 'ca.key'
$caPem = Join-Path $OutputDir 'ca.pem'
$serverKey = Join-Path $OutputDir 'server.key'
$serverCsr = Join-Path $OutputDir 'server.csr'
$serverPem = Join-Path $OutputDir 'server.pem'
$clientKey = Join-Path $OutputDir 'client.key'
$clientCsr = Join-Path $OutputDir 'client.csr'
$clientPem = Join-Path $OutputDir 'client.pem'
$clientP12 = Join-Path $OutputDir 'client.p12'
$serverExt = Join-Path $OutputDir 'server_ext.cnf'
$clientExt = Join-Path $OutputDir 'client_ext.cnf'

$targets = @($caKey, $caPem, $serverKey, $serverCsr, $serverPem,
             $clientKey, $clientCsr, $clientPem, $serverExt, $clientExt)
if ($ExportP12) { $targets += $clientP12 }
foreach ($target in $targets) { Assert-PathAbsent -Path $target -Force:$Force }

Write-TextFileAscii $serverExt "subjectAltName = DNS:server.$Name.com`n"
Write-TextFileAscii $clientExt "extendedKeyUsage = clientAuth`nkeyUsage = digitalSignature, keyEncipherment`n"

Push-Location $OutputDir
try {
    # 1. CA
    Invoke-NativeChecked $openssl @('genrsa', '-out', $caKey, "$KeyBits")
    Invoke-NativeChecked $openssl @('req', '-new', '-x509', '-sha256', '-days', "$Days", `
        '-key', $caKey, '-out', $caPem, '-subj', (Get-Subject "$Name.com"))

    # 2. Server
    Invoke-NativeChecked $openssl @('genrsa', '-out', $serverKey, "$KeyBits")
    Invoke-NativeChecked $openssl @('req', '-new', '-key', $serverKey, '-out', $serverCsr, `
        '-subj', (Get-Subject "server.$Name.com"))
    Invoke-NativeChecked $openssl @('x509', '-req', '-sha256', '-CA', $caPem, `
        '-CAkey', $caKey, '-CAcreateserial', '-days', "$Days", '-in', $serverCsr, `
        '-out', $serverPem, '-extfile', $serverExt)

    # 3. Client
    if ($ClientKeyType -eq 'ec') {
        Invoke-NativeChecked $openssl @('ecparam', '-genkey', '-name', 'secp384r1', '-out', $clientKey)
    } else {
        Invoke-NativeChecked $openssl @('genrsa', '-out', $clientKey, "$KeyBits")
    }
    Invoke-NativeChecked $openssl @('req', '-new', '-key', $clientKey, '-out', $clientCsr, `
        '-subj', (Get-Subject "client.$Name.com"))
    Invoke-NativeChecked $openssl @('x509', '-req', '-sha256', '-CA', $caPem, `
        '-CAkey', $caKey, '-CAcreateserial', '-days', "$Days", '-in', $clientCsr, `
        '-out', $clientPem, '-extfile', $clientExt)

    # 4. Optional PKCS#12 client bundle
    if ($ExportP12) {
        if (-not $P12Password) {
            $P12Password = New-RandomPassword 32
            Write-Host "Generated P12 password: $P12Password" -ForegroundColor Yellow
        }
        if ($LegacyP12) {
            $enc = @('-certpbe', 'PBE-SHA1-3DES', '-keypbe', 'PBE-SHA1-3DES', '-macalg', 'SHA1')
        } else {
            $enc = @('-certpbe', 'AES-256-CBC', '-keypbe', 'AES-256-CBC', '-macalg', 'sha256')
        }
        $p12Args = @('pkcs12', '-export', '-in', $clientPem, '-inkey', $clientKey, `
                     '-out', $clientP12, '-name', 'client') + $enc + @('-passout', "pass:$P12Password")
        Invoke-NativeChecked $openssl $p12Args
    }
} finally {
    Pop-Location
}

& $openssl x509 -in $serverPem -noout -subject -issuer -dates -fingerprint -sha256
& $openssl x509 -in $clientPem -noout -subject -issuer -dates -fingerprint -sha256
Update-CertChecksumManifest
Write-Host "mTLS certificate chain generated in: $OutputDir"
