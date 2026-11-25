# NetSpeed Teknisi App (`isp_technician_app`)

Aplikasi mobile lapangan untuk **Teknisi NetSpeed ISP** (`com.netspeed.technician`) berbasis **Flutter**, terhubung ke backend Laravel `/api/technician/*`.

## Fitur Utama

- **Login Khusus Teknisi / Admin**: autentikasi Sanctum (`/api/auth/login`) dengan pembatasan role `technician`/`admin` serta pengaturan URL server.
- **Dashboard & Daftar SPK Aktif**: ringkasan SPK aktif, PSB, selesai hari ini, serta akses cepat lapangan.
- **Detail Tugas & Diagnostik Lapangan**:
  - Mulai tugas (`in_progress`) & selesaikan tugas dengan input **Redaman OPM (dBm)** dan catatan penyelesaian.
  - Cek status koneksi PPPoE live (`/customers/{id}/live-status`), kontrol Wi-Fi & reboot ONT via GenieACS TR-069, chat WhatsApp pelanggan, dan buka koordinat di Google Maps.
- **Pool Tiket Gangguan**: daftar tiket open belum bertuan, klaim tiket 1-tap menjadi SPK perbaikan aktif, serta balas tiket.
- **Persetujuan Paket**: filter status (`pending`, `approved`, `rejected`, `all`) dan ACC / tolak pengajuan pendaftaran maupun upgrade paket pelanggan.
- **Pasang Baru (PSB) & Monitoring**: form instalasi pelanggan baru dengan cek port ODP terpakai/kosong secara real-time, aktivasi langsung ke MikroTik, serta monitoring router core & utilisasi ODP.
- **Riwayat & Profil Teknisi**: pencarian riwayat SPK selesai dan pembaruan password akun teknisi.

## Menjalankan & Menguji

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```
