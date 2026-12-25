# Fails if the APKs of a release would not install over an earlier release, a file of the
# release is missing or stale, or the APKs differ in package, ABI or signing certificate.
# Run before publishing: powershell -File tool\check_version_codes.ps1
param([string]$Releases = "$env:USERPROFILE\Nagare-release")

$ErrorActionPreference = 'Stop'
$pubspec = Get-Content (Join-Path $PSScriptRoot '..\pubspec.yaml') -Raw
if ($pubspec -notmatch '(?m)^version: (\d+\.\d+\.\d+)\+(\d+)') { throw 'No version in pubspec.yaml' }
$version = [version]$Matches[1]
$code = [int]$Matches[2]

$tools = Get-ChildItem "$env:LOCALAPPDATA\Android\Sdk\build-tools" -Directory |
    Sort-Object Name | Select-Object -Last 1
if (-not $tools) { throw 'No build-tools in the Android SDK' }
$aapt = Join-Path $tools.FullName 'aapt2.exe'
$apksigner = Join-Path $tools.FullName 'apksigner.bat'

function Get-ApkInfo($apk) {
    $badging = (& $aapt dump badging $apk.FullName) -join "`n"
    if ($badging -notmatch "package: name='([^']+)' versionCode='(\d+)'") {
        throw "No package or versionCode in $($apk.Name)"
    }
    $info = @{ Package = $Matches[1]; Code = [int]$Matches[2]; Abis = '' }
    if ($badging -match "(?m)^native-code: (.+)$") {
        $info.Abis = (($Matches[1] -replace "'", '').Trim() -split ' ' | Sort-Object) -join ' '
    }
    $info
}

function Get-ApkSigner($apk) {
    $certs = (& $apksigner verify --print-certs $apk.FullName) -join "`n"
    if ($LASTEXITCODE -ne 0 -or $certs -notmatch 'certificate SHA-256 digest: ([0-9a-f]{64})') {
        throw "No valid signature in $($apk.Name)"
    }
    $Matches[1]
}

# The files of a release and the ABIs each one must hold.
$expected = [ordered]@{
    'arm64-v8a'   = 'arm64-v8a'
    'armeabi-v7a' = 'armeabi-v7a'
    'x86_64'      = 'x86_64'
    'universal'   = 'arm64-v8a armeabi-v7a x86_64'
}
# SHA-256 of the project's release certificate, as in the README.
$certificate = '1ce0fe5bdd9424ad9ed986271cb158d223644cf2c09a8e7181c262a8ae2e5a4b'

$errors = @()
$folder = Join-Path $Releases "$version"
$current = @(Get-ChildItem $folder -Filter *.apk)
$names = $expected.Keys | ForEach-Object { "Nagare-$version-android-$_.apk" }
$names | Where-Object { $current.Name -notcontains $_ } | ForEach-Object { $errors += "$_ is missing" }
$current | Where-Object { $names -notcontains $_.Name } |
    ForEach-Object { $errors += "$($_.Name) is not a file of this release" }
foreach ($apk in $current) {
    $info = Get-ApkInfo $apk
    $signer = Get-ApkSigner $apk
    Write-Output "$($apk.Name): $($info.Code), $($info.Package), [$($info.Abis)], cert $($signer.Substring(0, 8))"
    if ($info.Code -ne $code) { $errors += "$($apk.Name) has $($info.Code), pubspec.yaml says $code" }
    if ($info.Package -ne 'app.nagare.downloader') { $errors += "$($apk.Name) is $($info.Package)" }
    if ($signer -ne $certificate) { $errors += "$($apk.Name) is not signed with the release key" }
    $abis = $expected[($apk.BaseName -replace "^Nagare-$version-android-", '')]
    if ($abis -and $info.Abis -ne $abis) { $errors += "$($apk.Name) holds [$($info.Abis)], not [$abis]" }
}

$earlier = Get-ChildItem $Releases -Directory |
    Where-Object { $_.Name -match '^\d+\.\d+\.\d+$' -and [version]$_.Name -lt $version }
foreach ($apk in ($earlier | Get-ChildItem -Filter *.apk)) {
    $old = (Get-ApkInfo $apk).Code
    Write-Output "$($apk.Name): $old"
    if ($code -le $old) { $errors += "$code is not above $old of $($apk.Name)" }
}

if ($errors) {
    $errors | ForEach-Object { Write-Output "FAIL: $_" }
    exit 1
}
Write-Output 'OK'
