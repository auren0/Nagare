# Fails if the APKs of a release would not install over an earlier release.
# Run before publishing: powershell -File tool\check_version_codes.ps1
param([string]$Releases = "$env:USERPROFILE\Nagare-release")

$ErrorActionPreference = 'Stop'
$pubspec = Get-Content (Join-Path $PSScriptRoot '..\pubspec.yaml') -Raw
if ($pubspec -notmatch '(?m)^version: (\d+\.\d+\.\d+)\+(\d+)') { throw 'No version in pubspec.yaml' }
$version = [version]$Matches[1]
$code = [int]$Matches[2]

$aapt = Get-ChildItem "$env:LOCALAPPDATA\Android\Sdk\build-tools\*\aapt2.exe" |
    Sort-Object FullName | Select-Object -Last 1
if (-not $aapt) { throw 'aapt2 not found in the Android SDK' }

function Get-ApkCode($apk) {
    $badging = (& $aapt.FullName dump badging $apk.FullName) -join "`n"
    if ($badging -notmatch "versionCode='(\d+)'") { throw "No versionCode in $($apk.Name)" }
    [int]$Matches[1]
}

$errors = @()
$current = @(Get-ChildItem (Join-Path $Releases "$version") -Filter *.apk)
if ($current.Count -eq 0) { throw "No APKs in $Releases\$version" }
foreach ($apk in $current) {
    $actual = Get-ApkCode $apk
    Write-Output "$($apk.Name): $actual"
    if ($actual -ne $code) { $errors += "$($apk.Name) has $actual, pubspec.yaml says $code" }
}

$earlier = Get-ChildItem $Releases -Directory |
    Where-Object { $_.Name -match '^\d+\.\d+\.\d+$' -and [version]$_.Name -lt $version }
foreach ($apk in ($earlier | Get-ChildItem -Filter *.apk)) {
    $old = Get-ApkCode $apk
    Write-Output "$($apk.Name): $old"
    if ($code -le $old) { $errors += "$code is not above $old of $($apk.Name)" }
}

if ($errors) {
    $errors | ForEach-Object { Write-Output "FAIL: $_" }
    exit 1
}
Write-Output 'OK'
