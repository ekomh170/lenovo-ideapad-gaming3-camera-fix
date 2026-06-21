# ============================================================
#  camera-autofix.ps1
#  Dijalankan otomatis saat login (lewat Task Scheduler).
#  Memaksa Windows mendeteksi ulang kamera yang koneksinya
#  marginal (Code 43), mencoba beberapa kali sampai OK.
#  TIDAK mengubah file driver apa pun.
# ============================================================

for ($i = 0; $i -lt 8; $i++) {

    # Sudah OK? selesai.
    $ok = Get-PnpDevice -PresentOnly -ErrorAction SilentlyContinue |
          Where-Object { $_.InstanceId -like '*VID_5986&PID_212B*' -and $_.Status -eq 'OK' }
    if ($ok) { break }

    # Hapus node kamera yang gagal / phantom, lalu scan ulang.
    Get-PnpDevice -ErrorAction SilentlyContinue |
        Where-Object { $_.InstanceId -like '*VID_0000&PID_0002*' -or $_.InstanceId -like '*VID_5986&PID_212B*' } |
        ForEach-Object { & pnputil.exe /remove-device $_.InstanceId 2>$null | Out-Null }

    & pnputil.exe /scan-devices 2>$null | Out-Null
    Start-Sleep -Seconds 3
}
