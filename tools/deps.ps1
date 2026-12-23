param([switch]$Clang)
$ErrorActionPreference = 'Stop'
Set-Location "$PSScriptRoot\.."
New-Item -ItemType Directory -Force work | Out-Null
function Expand-Verified([string]$Name, [string]$Url, [string]$Digest) {
    $file = "work/$Name.zip"
    if (!(Test-Path $file)) { Invoke-WebRequest "$Url/$Name.zip" -OutFile $file }
    if ((Get-FileHash $file).Hash -ne $Digest) { throw "Checksum mismatch for $Name" }
    tar.exe -xf $file -C work
    if ($LASTEXITCODE) { throw "Extraction failed for $Name" }
}
Expand-Verified 'WinDivert-2.2.2-A' 'https://github.com/basil00/WinDivert/releases/download/v2.2.2' '63cb41763bb4b20f600b6de04e991a9c2be73279e317d4d82f237b150c5f3f15'
if ($Clang) {
    Expand-Verified 'llvm-mingw-20261215-ucrt-x86_64' 'https://github.com/mstorsjo/llvm-mingw/releases/download/20261215' '3a8a99a53ba23f48e8f9c41214e3170a97aeb1b0b7d9dd2eb4e2c514669a2797'
}
