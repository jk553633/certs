# Common helpers for certificate generation scripts.
# Dot-source only; do not run directly. ASCII-only for Windows PowerShell 5.1 compatibility.

$ErrorActionPreference = 'Stop'

$script:CertRoot = 'F:\Certs'
$script:DefaultEmail = 'xiazhe@llsmat.com'
$script:DefaultSubjectBase = '/C=CN/ST=HuBei/L=WuHan/O=LLSMAT/OU=LLSMAT-A01'

function Get-OpenSslPath {
    $gitOpenssl = 'C:\Program Files\Git\usr\bin\openssl.exe'
    if (Test-Path $gitOpenssl) { return $gitOpenssl }
    $cmd = Get-Command openssl -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    throw 'openssl.exe not found. Install Git for Windows or add openssl to PATH.'
}

function Get-KeytoolPath {
    if ($env:JAVA_HOME -and (Test-Path (Join-Path $env:JAVA_HOME 'bin\keytool.exe'))) {
        return (Join-Path $env:JAVA_HOME 'bin\keytool.exe')
    }
    $candidates = @()
    $jdkDirs = Get-ChildItem 'C:\Program Files\Java\jdk-*' -Directory -ErrorAction SilentlyContinue
    foreach ($dir in $jdkDirs) {
        $candidate = Join-Path $dir.FullName 'bin\keytool.exe'
        if (Test-Path $candidate) { $candidates += $candidate }
    }
    if ($candidates.Count -gt 0) {
        $sorted = @($candidates | Sort-Object -Descending)
        return $sorted[0]
    }
    $cmd = Get-Command keytool -ErrorAction SilentlyContinue
    if ($cmd) { return $cmd.Source }
    throw 'keytool.exe not found. Set JAVA_HOME or add keytool to PATH.'
}

function New-RandomPassword {
    param([int]$Length = 32)
    $bytes = New-Object byte[] $Length
    $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
    try { $rng.GetBytes($bytes) } finally { $rng.Dispose() }
    $alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789'
    $chars = @()
    for ($i = 0; $i -lt $Length; $i++) {
        $chars += $alphabet[$bytes[$i] % $alphabet.Length]
    }
    return (-join $chars)
}

function Get-Subject {
    param(
        [Parameter(Mandatory = $true)][string]$CommonName,
        [string]$Base = $script:DefaultSubjectBase,
        [string]$Email = $script:DefaultEmail
    )
    return "$Base/CN=$CommonName/emailAddress=$Email"
}

function Assert-PathAbsent {
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [switch]$Force
    )
    if (-not (Test-Path -LiteralPath $Path)) { return }
    if ($Force) {
        Remove-Item -LiteralPath $Path -Force
        return
    }
    throw "Refusing to overwrite existing path: $Path (use -Force to replace)"
}

function Write-TextFileAscii {
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [Parameter(Mandatory = $true)][string]$Content
    )
    [System.IO.File]::WriteAllText($Path, $Content, [System.Text.Encoding]::ASCII)
}

function Invoke-NativeChecked {
    param(
        [Parameter(Mandatory = $true)][string]$FilePath,
        [string[]]$Arguments = @()
    )
    & $FilePath @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "Command failed (exit $LASTEXITCODE): $FilePath $($Arguments -join ' ')"
    }
}

function Get-FileSha256 {
    param([Parameter(Mandatory = $true)][string]$Path)
    return (Get-FileHash -Algorithm SHA256 -LiteralPath $Path).Hash.ToLowerInvariant()
}

function Update-CertChecksumManifest {
    param([string]$Root = $script:CertRoot)
    $manifest = Join-Path $Root 'SHA256SUMS.txt'
    $lines = @()
    foreach ($dirName in @('llsmat.com', 'android', 'electron')) {
        $dir = Join-Path $Root $dirName
        if (-not (Test-Path -LiteralPath $dir)) { continue }
        $files = Get-ChildItem -LiteralPath $dir -File | Sort-Object Name
        foreach ($file in $files) {
            $relative = "$dirName/$($file.Name)"
            $lines += "$(Get-FileSha256 -Path $file.FullName)  $relative"
        }
    }
    [System.IO.File]::WriteAllLines($manifest, $lines, [System.Text.Encoding]::ASCII)
    Write-Host "Updated checksum manifest: $manifest"
}
