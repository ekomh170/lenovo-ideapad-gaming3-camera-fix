@echo off
:: ============================================================
::  install-camera-autofix.cmd
::  Jalankan SEKALI saja (Run as administrator).
::  Mendaftarkan tugas otomatis: setiap login, kamera akan
::  di-deteksi-ulang sendiri tanpa perlu klik apa pun.
::
::  Untuk MEMBATALKAN nanti, jalankan (sebagai admin):
::     schtasks /Delete /TN "CameraAutoFix" /F
:: ============================================================

>nul 2>&1 net session
if not "%errorlevel%"=="0" (
    echo Meminta hak administrator...
    powershell -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

set "PS1=%~dp0camera-autofix.ps1"

if not exist "%PS1%" (
    echo ERROR: camera-autofix.ps1 tidak ditemukan di folder yang sama.
    echo Pastikan camera-autofix.ps1 ada di Desktop bersama file ini.
    pause
    exit /b 1
)

echo Mendaftarkan tugas otomatis "CameraAutoFix"...
schtasks /Create /TN "CameraAutoFix" /SC ONLOGON /RL HIGHEST /F ^
 /TR "powershell.exe -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File \"%PS1%\""

if "%errorlevel%"=="0" (
    echo.
    echo ============================================
    echo  SELESAI. Mulai sekarang kamera akan di-
    echo  deteksi-ulang otomatis setiap Anda login.
    echo  Tidak perlu lagi menjalankan setup.cmd
    echo  atau fix-camera.cmd secara manual.
    echo ============================================
    echo.
    echo Menjalankan sekali sekarang untuk tes...
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%PS1%"
    powershell -NoProfile -Command "Get-PnpDevice -PresentOnly -EA SilentlyContinue | Where-Object { $_.InstanceId -like '*VID_5986*' } | Select-Object Status, FriendlyName | Format-List"
) else (
    echo Gagal mendaftarkan tugas. Pastikan dijalankan sebagai administrator.
)
echo.
pause
