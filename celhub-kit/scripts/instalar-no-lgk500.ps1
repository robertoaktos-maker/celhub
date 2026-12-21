<#
.SYNOPSIS
  Instala o WebView 106.0.5249.126 (Android 6.0+) e o PhoneBox APK no LG K500
  via ADB usando os backups locais em E:\LGK500(phonebox)\apks\.
#>
$ErrorActionPreference = 'Stop'

$Root = $PSScriptRoot
$Adb = Join-Path $Root 'platform-tools\adb.exe'
$WebViewApk = Join-Path $Root 'apks\AndroidSystemWebView-106.0.5249.126-armeabi-v7a.apk'
$PhoneBoxApk = Get-ChildItem (Join-Path $Root 'apks') -Filter 'PhoneBox-*.apk' | Sort-Object Name -Descending | Select-Object -First 1

if (-not (Test-Path $Adb)) { throw "adb.exe nao encontrado em $Adb" }

Write-Host "`nVerificando celular conectado via USB ..." -ForegroundColor Cyan
& $Adb start-server | Out-Null
$devices = & $Adb devices | Where-Object { $_ -match "`tdevice$" }
if (-not $devices) {
    throw 'Nenhum celular autorizado detectado. Conecte o LG K500 com Depuracao USB ativa e aceite o aviso na tela.'
}
$serial = ($devices[0] -split "`t")[0].Trim()
Write-Host "OK  Dispositivo detectado: $serial" -ForegroundColor Green

$sdk = (& $Adb -s $serial shell getprop ro.build.version.sdk).Trim()
Write-Host "    Android API level: $sdk"

if ((Test-Path $WebViewApk) -and ([int]$sdk -eq 23)) {
    Write-Host "`nInstalando Android System WebView 106.0.5249.126 (Android 6.0) ..." -ForegroundColor Cyan
    & $Adb -s $serial push $WebViewApk /data/local/tmp/webview106.apk
    & $Adb -s $serial shell "chmod 644 /data/local/tmp/webview106.apk && pm install -r /data/local/tmp/webview106.apk; rm -f /data/local/tmp/webview106.apk"
}

if ($PhoneBoxApk) {
    Write-Host "`nInstalando $($PhoneBoxApk.Name) ..." -ForegroundColor Cyan
    & $Adb -s $serial install -r $PhoneBoxApk.FullName
}

Write-Host "`nAplicando otimizacoes de painel (brilho 45%, Nao Perturbe, animacoes 0.5x) ..." -ForegroundColor Cyan
& $Adb -s $serial shell "settings put system screen_brightness_mode 0; settings put system screen_brightness 115; settings put global zen_mode 1; settings put global window_animation_scale 0.5; settings put global transition_animation_scale 0.5; settings put global animator_duration_scale 0.5"

Write-Host "`nAbrindo PhoneBox no celular ..." -ForegroundColor Cyan
& $Adb -s $serial shell am start -n net.oxog.phonebox.deskpanel/.MainActivity
Write-Host "`nConcluido!" -ForegroundColor Green
