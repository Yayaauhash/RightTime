$ErrorActionPreference = 'Stop'

$projectRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$seedPath = Join-Path $env:TEMP ('campus-peer-tutoring-wrapper-' + [guid]::NewGuid().ToString('N'))
$androidPath = Join-Path $projectRoot 'android'

if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
    throw 'Flutter was not found on PATH. Install Flutter, reopen PowerShell, then run this script again.'
}

try {
    flutter create --platforms=android --project-name campus_wrapper_seed $seedPath
    if ($LASTEXITCODE -ne 0) {
        throw 'Flutter could not create a temporary Android wrapper scaffold.'
    }

    $seedAndroid = Join-Path $seedPath 'android'
    $wrapperPath = Join-Path $androidPath 'gradle\wrapper'
    New-Item -ItemType Directory -Path $wrapperPath -Force | Out-Null
    Copy-Item (Join-Path $seedAndroid 'gradlew') $androidPath -Force
    Copy-Item (Join-Path $seedAndroid 'gradlew.bat') $androidPath -Force
    Copy-Item (Join-Path $seedAndroid 'gradle\wrapper\gradle-wrapper.jar') $wrapperPath -Force
    Copy-Item (Join-Path $seedAndroid 'local.properties') $androidPath -Force
    Write-Host 'Android Gradle wrapper and local SDK paths are ready.'
} finally {
    if (Test-Path $seedPath) {
        Remove-Item $seedPath -Recurse -Force
    }
}