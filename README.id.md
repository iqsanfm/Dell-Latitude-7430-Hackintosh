# Dell Latitude 7430 Hackintosh

[English](README.md) | **Bahasa Indonesia**

EFI OpenCore untuk Dell Latitude 7430 (Core i7-1265U, Iris Xe) dengan macOS Tahoe 26.7.3. Akselerasi grafis, Wi-Fi, Bluetooth, sleep, dan layar eksternal sudah jalan.

Setup ini dulu saya pakai sehari-hari. Nomor serial dan sisa debug sudah saya hapus sebelum di-upload. Sejak 26 Desember 2026 laptop saya sendiri sedang mencoba driver grafis lain, [XeGfx](docs/XEGFX.md). EFI di repo ini tetap memakai WhateverXe karena HDMI belum jalan di XeGfx.

> [!WARNING]
> SMBIOS di `config.plist` kosong. [Buat punyamu sendiri](docs/POST-INSTALL.md#1-smbios) sebelum boot pertama.

## Yang sudah jalan

| Fitur | Status | Catatan |
| --- | --- | --- |
| Grafis (Metal 2) | Jalan | Butuh paket WhateverXe Graphics, dipasang [setelah macOS](docs/POST-INSTALL.md#2-grafis-whateverxe-graphics) |
| HDMI dan USB-C ke HDMI | Jalan | 1080p bersama layar internal. [Jangan restart saat hub USB-C tercolok](docs/MASALAH.md#layar-tanpa-akselerasi-setelah-restart-dengan-hub-usb-c) |
| Brightness dan tombolnya | Jalan | |
| Wi-Fi | Jalan | Wi-Fi 6, sekitar 345 Mbps di 5 GHz. Kadang [perlu dipancing saat boot](docs/MASALAH.md#wi-fi-tidak-nyala-setelah-boot) |
| Bluetooth, AirDrop | Jalan | |
| Speaker, headphone, mikrofon | Jalan | VoodooHDA, [dipasang di macOS](docs/POST-INSTALL.md#3-audio-voodoohda), tidak ada di EFI |
| Apple Music | Jalan | Butuh patch *fairplay*, sudah ada di EFI ini. Tanpa perbaikan kecil, saat pertama dibuka setelah boot bisa [macet 30 detik](docs/MASALAH.md#apple-music-macet-saat-pertama-dibuka) |
| Trackpad dan gesture | Jalan | Sentuhan tak sengaja saat mengetik diabaikan |
| Keyboard | Jalan | |
| Webcam | Jalan | |
| Baterai, suhu, putaran kipas | Jalan | Putaran kipas dibaca SMCDellDDV, kext yang dibuat untuk laptop ini |
| Mode kipas | Jalan | Optimized, Cool, Quiet, atau Performance, diganti dari macOS. Bisa mengikuti charger. [Pemasangan opsional](docs/POST-INSTALL.md#8-mode-kipas-opsional) |
| Sleep | Jalan | Tutup lid untuk tidur, buka untuk bangun. Semalaman di baterai turun sekitar 1,5% per jam. [Hasil tes](docs/SLEEP.md) |
| Restart dan shut down | Jalan | |
| Analisis foto di latar belakang | Matikan | `mediaanalysisd` bisa [membuat GPU hang](docs/MASALAH.md#gpu-hang-saat-laptop-idle) |

## Hardware

| | |
| --- | --- |
| Model | Dell Latitude 7430, BIOS 1.41.0 |
| CPU | Intel Core i7-1265U, 2 P-core dan 8 E-core |
| GPU | Intel Iris Xe (`8086:46A8`) |
| RAM | 32 GB |
| Layar | 14", 1920×1080 |
| SSD | NVMe SK hynix, 512 GB |
| Wi-Fi dan Bluetooth | Intel AX211 |
| SMBIOS | `MacBookPro16,2` |

EFI ini mengganti seluruh DSDT dengan versi khusus model ini, dites di BIOS 1.41.0. Jangan dipakai mentah-mentah di laptop lain. Kalau versi BIOS-mu berbeda, baca dulu [docs/ACPI.md](docs/ACPI.md).

## Versi utama

| | |
| --- | --- |
| macOS | Tahoe 26.7.3 (25G342) |
| OpenCore | 1.0.8 |
| WhateverXe | 0.9.0 dengan empat [patch](docs/KEXTS.md#kext-yang-dimodifikasi) |
| ForbiddenItlwm | 0.7.0-beta.4 |
| S0ixStandby | 0.6.29 |

Semua kext, versi, dan sumbernya ada di [docs/KEXTS.md](docs/KEXTS.md).

## Cara pasang

1. Atur BIOS sesuai [docs/BIOS.md](docs/BIOS.md).
2. Buat SMBIOS, lalu isi ke `EFI/OC/config.plist` ([caranya](docs/POST-INSTALL.md#1-smbios)).
3. Salin folder `EFI` ke partisi EFI flashdisk. Tekan F12 saat laptop menyala, lalu boot dari flashdisk itu.
4. Kalau sudah lancar, salin foldernya ke partisi EFI di SSD internal.
5. Ikuti [docs/POST-INSTALL.md](docs/POST-INSTALL.md) untuk grafis, audio, Wi-Fi, dan sleep.

Simpan satu flashdisk berisi EFI yang sudah terbukti jalan dan Recovery macOS. Kalau EFI internal rusak, tekan F12 dan boot dari flashdisk itu.

## Dokumentasi

| Halaman | Isi |
| --- | --- |
| [BIOS](docs/BIOS.md) | Pengaturan BIOS yang wajib |
| [Setelah instalasi](docs/POST-INSTALL.md) | SMBIOS, paket grafis, audio, Wi-Fi, pengaturan daya |
| [Masalah yang diketahui](docs/MASALAH.md) | Gejala, penyebab, dan solusinya |
| [Sleep](docs/SLEEP.md) | Cara kerja dan hasil tes |
| [XeGfx](docs/XEGFX.md) | Driver grafis eksperimental: hasil, kekurangan, cara pindah |
| [Kext](docs/KEXTS.md) | Versi, sumber, patch |
| [Boot-args](docs/BOOT-ARGS.md) | Fungsi setiap boot-arg |
| [ACPI](docs/ACPI.md) | SSDT dan patch |

## Isi repo

```
EFI/                   Salin ini ke partisi EFI
ACPI-src/              Source SSDT
patches/               Perubahan pada kext buatan orang lain
src/SMCDellDDV/        Source kext pembaca kipas dan suhu
src/DellThermalMode/   Source kext mode kipas
tools/wifi-boot/       Menyalakan ulang Wi-Fi kalau gagal saat boot
tools/kipas/           Aplikasi menu bar mode kipas dan CPU, plus layanan kipas
tools/passd-awal/      Mencegah Music macet saat pertama dibuka
docs/                  Dokumentasi bahasa Indonesia, versi Inggris di docs/en/
```

## Kredit

EFI ini bergantung pada karya acidanthera (OpenCore, Lilu, VirtualSMC, VoodooPS2), b00t0x (WhateverXe), retropineaple (ForbiddenItlwm), labrouss (S0ixStandby), rodgod-rr (IntelHybridCores, XeGfx), tim VoodooI2C, 1Revenger1 (VoodooRMI), zxystd (IntelBluetoothFirmware), dan dhinakg (USBToolBox). Setiap kext tetap memakai lisensi pembuatnya. Tautannya ada di [docs/KEXTS.md](docs/KEXTS.md).
