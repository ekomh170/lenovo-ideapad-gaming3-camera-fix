@echo off
:: ============================================================
::  watch-camera.cmd
::  Memantau kamera secara LIVE untuk koneksi yang putus-nyambung
::  (intermiten). Jalankan, lalu gerakkan/buka-tutup layar pelan
::  atau tekan lembut bezel atas dekat kamera. Begitu Status = OK,
::  berhenti -- saat itu kontak kabel sedang nyambung.
:: ============================================================

>nul 2>&1 net session
if not "%errorlevel%"=="0" (
    echo Meminta hak administrator...
    powershell -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

echo Memantau kamera... gerakkan layar pelan-pelan / tekan lembut
echo bezel atas dekat kamera. Tekan CTRL+C untuk berhenti.
echo.

:loop
pnputil /scan-devices >nul 2>&1
for /f "delims=" %%s in ('powershell -NoProfile -Command "$d = Get-PnpDevice -PresentOnly -ErrorAction SilentlyContinue | Where-Object { $_.InstanceId -like '*6&277001A1&0&3*' -or $_.InstanceId -like '*VID_5986*' -or $_.InstanceId -like '*VID_0000&PID_0002*' } | Select-Object -First 1; if ($d) { ('{0,-6} {1} {2}' -f $d.Status, $d.Problem, $d.FriendlyName) } else { 'Tidak ada device di port kamera' }"') do set "STAT=%%s"
echo [%time:~0,8%]  %STAT%
echo %STAT% | findstr /C:"OK" >nul && (
    echo.
    echo ============================================
    echo  KAMERA TERDETEKSI OK! Buka aplikasi Camera
    echo  SEKARANG selagi posisinya begini.
    echo ============================================
    echo.
    pause
    exit /b
)
timeout /t 3 /nobreak >nul
goto loop
