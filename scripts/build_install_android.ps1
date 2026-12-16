param(
    [string]$DeviceSerial
)

$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
Set-Location -LiteralPath $projectRoot

if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
    throw 'Flutter is not on PATH.'
}
if (-not (Get-Command adb -ErrorAction SilentlyContinue)) {
    throw 'ADB is not on PATH. Install Android platform-tools or add them to PATH.'
}

$deviceLines = @(& adb devices | Select-Object -Skip 1 | Where-Object { $_.Trim() })
$readyDevices = @(
    foreach ($line in $deviceLines) {
        $parts = $line.Trim() -split '\s+'
        if ($parts.Count -ge 2 -and $parts[1] -eq 'device') {
            $parts[0]
        }
    }
)

if ($DeviceSerial) {
    if ($readyDevices -notcontains $DeviceSerial) {
        throw "Device '$DeviceSerial' is not connected and authorized. Check the USB debugging prompt on the phone."
    }
    $serial = $DeviceSerial
} elseif ($readyDevices.Count -eq 1) {
    $serial = $readyDevices[0]
} elseif ($readyDevices.Count -eq 0) {
    throw 'No authorized Android device found. Connect it by USB, enable USB debugging, and accept the authorization prompt.'
} else {
    throw "More than one Android device is connected. Rerun with -DeviceSerial <serial>. Devices: $($readyDevices -join ', ')"
}

$abis = (& adb -s $serial shell getprop ro.product.cpu.abilist).Trim() -split ','
if ($LASTEXITCODE -ne 0 -or -not $abis) {
    throw "Could not read supported CPU architectures from device '$serial'."
}

$packageMatch = Select-String -Path 'android/app/build.gradle.kts' -Pattern '^\s*applicationId\s*=\s*"([^"]+)"' | Select-Object -First 1
if (-not $packageMatch) {
    throw 'Could not find applicationId in android/app/build.gradle.kts.'
}
$packageId = $packageMatch.Matches[0].Groups[1].Value

Write-Host "Building split release APKs for device $serial ($($abis -join ', '))..."
& flutter build apk --release --split-per-abi
if ($LASTEXITCODE -ne 0) {
    throw 'Flutter APK build failed.'
}

$apkDirectory = Join-Path $projectRoot 'build/app/outputs/flutter-apk'
$apkPath = $null
foreach ($abi in $abis) {
    $candidate = Join-Path $apkDirectory "app-$abi-release.apk"
    if (Test-Path -LiteralPath $candidate) {
        $apkPath = $candidate
        break
    }
}
if (-not $apkPath) {
    throw "No APK matching the device ABIs was produced in '$apkDirectory'."
}

Write-Host "Installing $(Split-Path -Leaf $apkPath) on $serial..."
& adb -s $serial install -r $apkPath
if ($LASTEXITCODE -ne 0) {
    throw 'ADB could not install the APK. If the error mentions signatures, the installed app was signed with a different key.'
}

Write-Host 'Launching the app...'
& adb -s $serial shell monkey -p $packageId 1 | Out-Null
if ($LASTEXITCODE -ne 0) {
    throw "APK installed, but Android could not launch package '$packageId'."
}

Write-Host "Done. Installed $apkPath on $serial."
