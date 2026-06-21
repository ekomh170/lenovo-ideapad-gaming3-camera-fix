# Fix Camera — Lenovo IdeaPad Gaming 3 (Windows 10)

Kumpulan script untuk memperbaiki kamera internal Lenovo IdeaPad Gaming 3 yang
sering error **"Device Descriptor Request Failed" / Code 43**, di mana kamera
muncul-hilang sendiri atau tidak terdeteksi sama sekali.

Pendekatannya **aman & reversible**: script hanya menghapus node USB yang gagal
(phantom device) lalu menyuruh Windows mendeteksi ulang hardware. **Tidak ada
file driver yang diubah.** Cocok untuk kasus koneksi kamera yang _marginal_
(kabel/modul agak longgar) sehingga kadang gagal lapor identitas ke USB.

> ⚠️ **Spesifik hardware.** Script ini di-hardcode untuk:
>
> - Kamera target: `USB\VID_5986&PID_212B`
> - Device gagal: `USB\VID_0000&PID_0002` (USB gagal lapor identitas)
> - Lokasi port: `6&277001A1&0&3`
>
> Kalau laptop kamu beda, sesuaikan dulu Hardware ID di dalam script
> (lihat [Menyesuaikan untuk laptop lain](#menyesuaikan-untuk-laptop-lain)).

---

## Isi Repo

| File                          | Fungsi                                                                                                                    |
| ----------------------------- | ------------------------------------------------------------------------------------------------------------------------- |
| `fix-camera.cmd`              | **Perbaikan manual sekali jalan.** Hapus node kamera yang gagal + scan ulang, tampilkan status sebelum/sesudah.           |
| `camera-autofix.ps1`          | Script inti yang dipanggil otomatis saat login. Coba sampai 8x sampai kamera Status = OK.                                 |
| `install-camera-autofix.cmd`  | **Jalankan sekali (as admin).** Mendaftarkan tugas otomatis (Task Scheduler) supaya kamera diperbaiki sendiri tiap login. |
| `watch-camera.cmd`            | Pemantau **live** untuk koneksi putus-nyambung. Berhenti begitu kamera terdeteksi OK.                                     |
| `camera-driver-installer.exe` | Installer driver kamera OEM (opsional, kalau driver belum/rusak terpasang).                                               |

---

## Cara Pakai

### Opsi A — Perbaiki sekali saja (paling simpel)

1. Klik kanan **`fix-camera.cmd` → Run as administrator**.
2. Tunggu sampai muncul **Status = OK** di bagian "SESUDAH".
3. Buka aplikasi **Camera** untuk tes.

### Opsi B — Auto-fix tiap login (set & lupakan)

Kalau kameranya sering ngambek tiap habis restart:

1. Klik kanan **`install-camera-autofix.cmd` → Run as administrator** (cukup sekali).
2. Selesai. Mulai sekarang kamera akan dideteksi-ulang otomatis setiap kamu login.

Untuk **membatalkan** auto-fix nanti, jalankan sebagai admin:

```bat
schtasks /Delete /TN "CameraAutoFix" /F
```

### Opsi C — Cari posisi kabel yang nyambung (kalau hardware longgar)

Kalau kamera benar-benar putus-nyambung karena kabel/fleksibel longgar:

1. Klik kanan **`watch-camera.cmd` → Run as administrator**.
2. Gerakkan layar pelan-pelan / tekan lembut bezel atas dekat kamera.
3. Begitu muncul **"KAMERA TERDETEKSI OK!"**, buka aplikasi Camera saat itu juga.

### (Opsional) Install ulang driver

Kalau setelah langkah di atas kamera terdeteksi tapi driver bermasalah,
jalankan **`camera-driver-installer.exe`** (Run as administrator) untuk memasang
ulang driver kamera OEM.

---

## Perintah Berguna untuk Cek & Troubleshooting

Jalankan di **PowerShell / CMD (Run as administrator)**.

```powershell
# Lihat semua perangkat kamera yang terdeteksi
Get-PnpDevice -Class Camera,Image | Format-Table Status,FriendlyName,InstanceId

# Lihat perangkat USB yang bermasalah (error/unknown)
Get-PnpDevice -PresentOnly | Where-Object Status -ne 'OK' |
  Format-Table Status,Class,FriendlyName,InstanceId

# Paksa Windows scan ulang hardware
pnputil /scan-devices

# Lihat driver kamera yang sudah ter-import ke Driver Store
pnputil /enum-drivers
```

---

## Kalau Kamera Tetap Tidak Muncul

Status `VID_0000&PID_0002` / "Device Descriptor Request Failed" yang **menetap**
artinya USB gagal lapor identitas — ini masalah **koneksi/hardware**, bukan
driver. Cek urut:

1. **Power-drain**: matikan laptop, cabut charger, tahan tombol power ±60 detik,
   nyalakan lagi, lalu jalankan `fix-camera.cmd`.
2. **Device Manager** → ada perangkat tanda seru kuning / "Unknown USB Device"?
   Klik kanan → **Uninstall device** → **Scan for hardware changes** / restart.
3. **Privacy switch / tombol Fn kamera** tidak dalam posisi mati.
4. **Settings → Privacy & security → Camera** → izin kamera aktif.
5. **BIOS/UEFI** → opsi "Integrated Camera" enabled.
6. Kalau setelah `watch-camera.cmd` kamera baru OK saat layar ditekan/digerakkan,
   berarti **kabel/modul kamera longgar** → kemungkinan perlu servis.

---

## Menyesuaikan untuk laptop lain

Hardware ID di atas spesifik untuk unit ini. Untuk laptop lain:

1. Cari Hardware ID kameramu:
   ```powershell
   Get-PnpDevice -Class Camera,Image | Format-List FriendlyName,InstanceId,Status
   ```
2. Ganti string `VID_5986&PID_212B`, `VID_0000&PID_0002`, dan `6&277001A1&0&3`
   di dalam `fix-camera.cmd`, `camera-autofix.ps1`, dan `watch-camera.cmd`
   sesuai hasil di atas.

---

> Catatan: Semua script hanya melakukan re-enumerasi perangkat (hapus node gagal +
> rescan) dan **tidak** memodifikasi/menghapus file driver sistem. Aman dijalankan
> berulang kali.
