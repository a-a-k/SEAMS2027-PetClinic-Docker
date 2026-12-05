$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$package = Join-Path $PSScriptRoot 'package'
if (Test-Path -LiteralPath (Join-Path $package 'compose.yaml') -PathType Leaf) {
    return
}
if (Test-Path -LiteralPath $package) {
    throw 'The package directory exists without compose.yaml. Extract the release ZIP into that directory or move it aside and rerun Reproduce.cmd.'
}

$releaseUrl = 'https://github.com/a-a-k/SEAMS2027-PetClinic-Docker/releases/download/v1.0.0/SEAMS2027-PetClinic-Docker.zip'
$expectedHash = '4c195cac117344a3d84df75b0b136396a057393b7fff1b6def442af02429f1e7'
$stage = Join-Path $PSScriptRoot ('.package-install-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $stage | Out-Null
try {
    $archive = Join-Path $stage 'artifact.zip'
    Write-Host 'Downloading the PetClinic Docker package (1.46 GiB)...'
    Invoke-WebRequest -Uri $releaseUrl -UseBasicParsing -OutFile $archive

    $sha256 = [Security.Cryptography.SHA256]::Create()
    $stream = [IO.File]::OpenRead($archive)
    try {
        $actualHash = [BitConverter]::ToString($sha256.ComputeHash($stream)).Replace('-', '')
    } finally {
        $stream.Dispose()
        $sha256.Dispose()
    }
    if ($actualHash -ne $expectedHash) {
        throw 'The downloaded package failed the SHA-256 check.'
    }

    Write-Host 'Extracting the Docker package...'
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $extracted = Join-Path $stage 'extracted'
    [IO.Compression.ZipFile]::ExtractToDirectory($archive, $extracted)
    [IO.Directory]::Move($extracted, $package)
} finally {
    $stageFullPath = [IO.Path]::GetFullPath($stage)
    if ([IO.Path]::GetDirectoryName($stageFullPath) -eq [IO.Path]::GetFullPath($PSScriptRoot) -and
        [IO.Path]::GetFileName($stageFullPath) -match '^\.package-install-[0-9a-f]{32}$') {
        Remove-Item -LiteralPath $stageFullPath -Recurse -Force
    }
}
