# Dell Latitude 7430 — OpenCore EFI (macOS Tahoe)

EFI OpenCore untuk **Dell Latitude 7430** (Intel Core i7-1265U, Alder Lake-P) yang menjalankan **macOS Tahoe 26.7.3**.
Isinya sama dengan EFI yang dipakai sehari-hari di laptop ini. Sebelum di-upload, data pribadi (SMBIOS) dan sisa debug sudah dibersihkan.

> [!WARNING]
> **SMBIOS di `config.plist` sengaja dikosongkan.** Kamu wajib membuat serial sendiri sebelum boot.
> Caranya ada di [docs/POST-INSTALL.md](docs/POST-INSTALL.md#1-smbios).

## Spesifikasi

| Komponen | Detail |
| --- | --- |
| Model | Dell Latitude 7430, BIOS 1.41.0 |
| CPU | Intel Core i7-1265U (2P + 8E core, 12 thread) |
| iGPU | Intel Iris Xe Graphics (`8086:46A8`), DVMT 60 MB |
| RAM | 32 GB |
| Layar | 14" 1920×1080 eDP |
| Penyimpanan | NVMe SK hynix 512 GB |
| Wi-Fi / BT | Intel AX211 (CNVi) |
| Audio | Realtek (codec HDA) |
| Trackpad | Synaptics (I2C/RMI) |
| Keyboard | PS/2 |
| SMBIOS | `MacBookPro16,2` |

## Versi

| Komponen | Versi |
| --- | --- |
| macOS | Tahoe 26.7.3 (25G342) |
| OpenCore | 1.0.8 RELEASE |
| Lilu | 1.7.3 |
| WhateverXe | 0.8.7 + patch `csb-resync` + `blsmooth` + `fairplay` |
| ForbiddenItlwm | 0.7.0-beta.3 |
| S0ixStandby | 0.6.29 |

Daftar lengkap ada di [docs/KEXTS.md](docs/KEXTS.md).

## Status

| Fitur | Status | Catatan |
| --- | --- | --- |
| Akselerasi grafis (Metal, Core Animation) | ✅ | WhateverXe + paket **WhateverXe Graphics** (dipasang setelah instalasi) |
| Brightness layar + tombol | ✅ | BrightnessKeys |
| Wi-Fi | ✅ | ForbiddenItlwm, Wi-Fi 6 (`itlwm_he=1`), ~345/348 Mbps di 5 GHz. Kadang tidak nyala sendiri saat boot (bug upstream), lihat [Masalah](docs/MASALAH.md#wi-fi-tidak-nyala-setelah-boot) |
| AirDrop / AWDL | ✅ | Pakai set flag `-itlawdl*` dari ForbiddenItlwm |
| Bluetooth (termasuk TWS/audio) | ✅ | IntelBluetoothFirmware + BlueToolFixup + BTLEAdvFixup |
| Apple Music (streaming, FairPlay) | ✅ | Butuh patch WhateverXe *fairplay*: tanpa patch, lagu diputar tapi tidak bersuara (WhateverXe #48). Lihat [Masalah](docs/MASALAH.md#apple-music-tidak-bersuara) |
| Audio (speaker, headphone, mic) | ✅ | VoodooHDA di `/Library/Extensions`, **tidak** ada di EFI |
| Trackpad + gesture | ✅ | VoodooI2C + VoodooRMI (patch *dwt*: sentuhan tak sengaja saat mengetik diabaikan) |
| Keyboard | ✅ | VoodooPS2 (patch *shutfix*: keyboard tetap jalan di BIOS/picker setelah Restart) |
| Baterai | ✅ | SMCBatteryManager |
| Sensor suhu + RPM kipas | ✅ | SMCProcessor + **SMCDellDDV** (kext buatan sendiri) |
| Lid (tutup → layar mati) | ✅ | Opsi BIOS **Lid Switch** wajib Enabled |
| Hemat daya idle (S0ix / package C-state) | ✅ | S0ixStandby Deep Idle + SSDT-DEEPIDLE. Opsi BIOS **C-States Control** wajib Enabled |
| Scheduler P-core / E-core | ✅ | IntelHybridCores (`hcpower=4,2`) |
| Restart / Shut Down | ✅ | |
| Sleep (tidur) | 🧪 | **Eksperimental.** Deep Idle + bangun lewat RTC/tombol power sudah jalan tanpa panic, dan dengan spoof CPUID Ice Lake S0ix tercapai 97–99,9 % (±0,9 W saat sleep 30 menit). Tutup lid → sleep dan buka lid → bangun juga jalan (`SSDT-LIDPRW0`). Sleep berjam-jam belum dites, jadi default tetap dimatikan. Lihat [docs/SLEEP.md](docs/SLEEP.md) |
| Webcam | ✅ | Integrated Webcam FHD (UVC, USB `0C45:6A18`), jalan tanpa kext tambahan. Foto dan video di Photo Booth sudah dites |
| Layar eksternal (HDMI / USB-C) | ✅ | HDMI bawaan dan USB-C→HDMI jalan bersama layar internal (1080p + 1080p, Metal 2), baik dicolok setelah desktop maupun sejak laptop menyala. Restart dengan hub USB-C tercolok membuat grafis tanpa akselerasi, lihat [Masalah](docs/MASALAH.md#layar-tanpa-akselerasi-setelah-restart-dengan-hub-usb-c) |

## Struktur repo

```
EFI/                 EFI siap pakai (BOOT + OC), salin ke partisi EFI
ACPI-src/            Source .dsl dari semua SSDT di EFI/OC/ACPI
src/SMCDellDDV/      Source + skrip build kext SMCDellDDV
patches/             Patch yang dipakai pada kext upstream (VoodooPS2, VoodooInput, VoodooGPIO, VoodooRMI, WhateverXe)
tools/wifi-boot/     LaunchDaemon: nyalakan ulang Wi-Fi kalau firmware gagal start saat boot
docs/                Dokumentasi
```

## Cara pakai

1. Atur BIOS sesuai [docs/BIOS.md](docs/BIOS.md).
2. Buat SMBIOS sendiri dan isi ke `EFI/OC/config.plist` ([docs/POST-INSTALL.md](docs/POST-INSTALL.md#1-smbios)).
3. Salin folder `EFI` ke partisi EFI flashdisk, lalu **uji dulu dari flashdisk** (F12 → pilih flashdisk).
4. Setelah boot lancar, salin ke partisi EFI di NVMe internal.
5. Ikuti langkah setelah instalasi di [docs/POST-INSTALL.md](docs/POST-INSTALL.md): paket grafis WhateverXe, audio, dan penjaga Wi-Fi.

> [!TIP]
> Simpan selalu satu flashdisk berisi EFI yang sudah terbukti jalan, plus recovery macOS. Kalau EFI internal rusak,
> tinggal F12 → flashdisk.

## Dokumentasi

| File | Isi |
| --- | --- |
| [docs/BIOS.md](docs/BIOS.md) | Pengaturan BIOS yang wajib |
| [docs/KEXTS.md](docs/KEXTS.md) | Daftar kext, fungsinya, sumbernya, dan kext yang dimodifikasi |
| [docs/ACPI.md](docs/ACPI.md) | SSDT dan patch ACPI |
| [docs/BOOT-ARGS.md](docs/BOOT-ARGS.md) | Penjelasan setiap boot-arg, plus flag debug opsional |
| [docs/POST-INSTALL.md](docs/POST-INSTALL.md) | SMBIOS, paket grafis, audio, penjaga Wi-Fi, `pmset` |
| [docs/SLEEP.md](docs/SLEEP.md) | Status sleep, spoof CPUID Ice Lake, cara mencoba |
| [docs/MASALAH.md](docs/MASALAH.md) | Masalah yang diketahui dan solusinya |

## Kredit

Semua kext pihak ketiga tetap milik pembuatnya masing-masing, dengan lisensinya sendiri. Daftar dan tautannya ada di
[docs/KEXTS.md](docs/KEXTS.md). Terima kasih khusus untuk acidanthera (OpenCore, Lilu, VirtualSMC, VoodooPS2),
b00t0x (WhateverXe), retropineaple (ForbiddenItlwm), labrouss (S0ixStandby), rodgod-rr (IntelHybridCores),
tim VoodooI2C, 1Revenger1 (VoodooRMI), zxystd (IntelBluetoothFirmware), dan dhinakg (USBToolBox).
