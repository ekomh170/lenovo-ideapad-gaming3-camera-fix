@echo off
:: ============================================================
::  fix-camera.cmd
::  Re-enumerasi kamera yang error "Device Descriptor Request
::  Failed" (Code 43) pada Lenovo Ideapad.
::
::  Aman & reversible: hanya menghapus node device yang gagal
::  lalu menyuruh Windows mendeteksi ulang hardware. TIDAK
::  mengubah file driver apa pun.
:: ============================================================

:: --- minta hak administrator ---
>nul 2>&1 net session
if not "%errorlevel%"=="0" (
    echo Meminta hak administrator...
    powershell -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

echo.
echo ===== Status kamera SEBELUM =====
powershell -NoProfile -Command "Get-PnpDevice -ErrorAction SilentlyContinue | Where-Object { $_.InstanceId -like '*6&277001A1&0&3*' -or $_.InstanceId -like '*VID_5986&PID_212B*' -or $_.InstanceId -like '*VID_0000&PID_0002*' } | Select-Object Status, Problem, FriendlyName, InstanceId | Format-List"

echo.
echo ===== Menghapus node USB yang gagal + phantom kamera =====
for /f "delims=" %%i in ('powershell -NoProfile -Command "(Get-PnpDevice -ErrorAction SilentlyContinue | Where-Object { $_.InstanceId -like '*VID_0000&PID_0002*' -or $_.InstanceId -like '*VID_5986&PID_212B*' }).InstanceId"') do (
    echo   - %%i
    pnputil /remove-device "%%i" >nul 2>&1
)

echo.
echo ===== Scan ulang hardware =====
pnputil /scan-devices

timeout /t 4 /nobreak >nul

echo.
echo ===== Status kamera SESUDAH =====
powershell -NoProfile -Command "Get-PnpDevice -PresentOnly -ErrorAction SilentlyContinue | Where-Object { $_.Class -in 'Camera','Image' -or $_.InstanceId -like '*6&277001A1&0&3*' -or $_.InstanceId -like '*VID_5986*' } | Select-Object Status, Problem, FriendlyName, InstanceId | Format-List"

echo.
echo Jika kamera muncul dengan Status = OK, berhasil.
echo Jika masih "Device Descriptor Request Failed", lakukan
echo power-drain (matikan, cabut charger, tahan power 60 detik)
echo lalu jalankan script ini lagi. Bila tetap gagal, kemungkinan
echo besar kabel/modul kamera (perlu servis).
echo.
pause
