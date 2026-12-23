param([ValidatePattern('^v\d+\.\d+\.\d+(-(alpha|beta|rc)\.\d+)?$')][string]$Version = 'v1.0.0-alpha.1')
$ErrorActionPreference = 'Stop'
Set-Location "$PSScriptRoot\.."
$driver = 'work/WinDivert-2.2.2-A'
if ((Get-FileHash "$driver.zip").Hash -ne '63cb41763bb4b20f600b6de04e991a9c2be73279e317d4d82f237b150c5f3f15') { throw 'Archive mismatch' }
$stage = "work/stage-$([guid]::NewGuid())"
New-Item -ItemType Directory $stage | Out-Null
New-Item -ItemType Directory -Force dist | Out-Null
Expand-Archive "$driver.zip" "$stage/dependency"
$vendor = "$stage/dependency/WinDivert-2.2.2-A"
if ((Get-AuthenticodeSignature "$vendor/x64/WinDivert64.sys").Status -ne 'Valid') { throw 'Driver signature not verified' }
$bundle = "$stage/GoodbyeDPI-Lite"
New-Item -ItemType Directory $bundle | Out-Null
Copy-Item src/goodbyedpi.exe,"$vendor/x64/WinDivert.dll","$vendor/x64/WinDivert64.sys",scripts/*.cmd,LICENSE,README.md,BUILD.md,BENCHMARK.md,SECURITY.md,CONTRIBUTING.md,CHANGELOG.md,THIRD_PARTY_NOTICES.md,CLI.md $bundle
Copy-Item "$vendor/LICENSE" "$bundle/WinDivert-LICENSE.txt"
$zip = "GoodbyeDPI-Lite-$Version-x64.zip"
Compress-Archive -Path "$bundle/*" -DestinationPath "dist/$zip" -Force
$hash = (Get-FileHash "dist/$zip").Hash.ToLowerInvariant()
Set-Content "dist/$zip.sha256" "$hash  $zip" -Encoding ascii
Write-Output "$hash  $zip"
