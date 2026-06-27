param(
    [string]$flag = ""
)

$yaml = Get-Content pubspec.yaml
$line = ($yaml | Select-String "^version:").ToString()

# version: 1.2.3+4
$ver = $line.Split(" ")[1]
$parts = $ver.Split("+")
$versionName = $parts[0]
$build = [int]$parts[1]

$nums = $versionName.Split(".")
$major = [int]$nums[0]
$minor = [int]$nums[1]
$patch = [int]$nums[2]

if ($flag -eq "major") {
    $major++
    $minor = 0
    $patch = 0
    $build = 1
    Write-Host "🔵 Major bump → $major.$minor.$patch+$build"
}
elseif ($flag -eq "minor") {
    $minor++
    $patch = 0
    $build = 1
    Write-Host "🟢 Minor bump → $major.$minor.$patch+$build"
}
else {
    $build++
    Write-Host "🟡 Build bump → $major.$minor.$patch+$build"
}

$newVersion = "version: $major.$minor.$patch+$build"

$yaml = $yaml -replace "^version:.*", $newVersion
$yaml | Set-Content pubspec.yaml

Write-Host "✓ Updated pubspec.yaml → $newVersion"
Write-Host "🚀 Building APK..."

flutter build apk --dart-define=API_URL=https://finflow.divyanshulohani.xyz/api

Write-Host "🎉 Build complete!"
