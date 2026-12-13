# AquaFeed IoT — Smart Fish Feeder App

Aplikasi Flutter untuk memantau dan mengontrol alat **Pakan Ikan Otomatis berbasis ESP32 + Sensor Ultrasonik HC-SR04 + Servo SG90** melalui Firebase Realtime Database (Spark Plan / Gratis).

## Fitur Utama
- **Animasi Tangki Pakan Real-Time:** Gelombang pakan naik-turun mulus dengan indikator visual berbeda saat **Penuh (`≥ 50%`)**, **Sedang (`20–49%`)**, dan **Menipis (`< 20%`, efek denyut merah & banner peringatan)**.
- **Beri Pakan Manual + Animasi Katup:** Kontrol bukaan servo langsung dari HP dengan preset takaran cepat (*Sedikit / Sedang / Banyak*) dan slider durasi (`200 ms – 5000 ms`).
- **Jadwal Pakan Otomatis (WIB):** Tambah, aktif/nonaktifkan, dan hapus jadwal makan rutin yang disinkronkan ke ESP32.
- **Mode Terang & Gelap:** Mengikuti tema sistem HP dan bisa diganti manual dari tombol di pojok kanan atas.

## Cara Install di HP Android (Untuk Teman-teman)
1. Buka tab **Releases** di repository GitHub ini.
2. Download file `app-release.apk` (atau `AquaFeed-IoT.apk`).
3. Buka file APK di HP Android lalu izinkan *"Install dari sumber tidak dikenal"* jika diminta.
4. Pastikan HP terhubung ke internet — aplikasi akan otomatis terhubung ke alat ESP32.

## Cara Menjalankan dari Source Code (Developer)
```bash
flutter pub get
flutter run
```

Untuk build ulang APK rilis:
```bash
flutter build apk --release
```
Output APK berada di `build/app/outputs/flutter-apk/app-release.apk`.
