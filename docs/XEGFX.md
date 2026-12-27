# XeGfx (eksperimental)

[XeGfx](https://github.com/rodgod-rr/XeGfx-intel-drivers) menggantikan WhateverXe dan driver Tiger Lake dari Apple dengan port i915 Linux dan Mesa. Pembuatnya menyebutnya kode riset: panic atau layar hitam bisa terjadi.

EFI di repo ini tidak memakainya. Halaman ini mencatat hasil XeGfx 0.3.0 di Latitude 7430 saya, dan apa saja yang harus diubah kalau mau mencoba.

## Hasil di laptop ini

| Tes | Hasil |
| --- | --- |
| Desktop | Metal 4, layar internal 1920×1080 |
| Chrome 159 | Canvas, WebGL, WebGPU, dan decode video memakai GPU (dites di 0.2.1-2) |
| YouTube 1080p60 di Chrome | Jalan, 45 dari 1.396 frame hilang (0.2.1-2) |
| Apple Music | Bersuara (0.2.1-2) |
| Mission Control | 0,3 sampai 0,4 detik pertama 10 sampai 20 fps, lalu 50 sampai 60 fps (0.2.1-2) |
| Tidur semalaman di baterai, dua kali | 9 jam 42 menit, 100% ke 89%, S0ix sekitar 98% dari waktu tidur. Lalu 8 jam 40 menit, 99% ke 89%, S0ix sekitar 99,7% |
| Tidur sambil dicas, hub USB tercolok | Dua kali, 6 sampai 7 menit, S0ix 99,9% |

## Masalah

- **Layar eksternal belum jalan.** HDMI dan USB-C ke HDMI tidak terdeteksi. Pengerjaannya ada di [issue #11](https://github.com/rodgod-rr/XeGfx-intel-drivers/issues/11).
- **Kadang terbangun sendiri** beberapa milidetik setelah tidur, lalu laptop mencoba tidur lagi. Tersangka utamanya boot-arg ForbiddenItlwm `-itlwmlidwake`: dengan boot-arg itu 4 dari 5 percobaan pertama gagal, dan setelah dilepas 12 dari 12 tidur berhasil. Itu bukan satu-satunya penyebab, karena beberapa kali terbangun sendiri sudah terjadi sebelum boot-arg itu dipasang. Repo ini tidak memakainya. Detailnya ada di [issue #9](https://github.com/rodgod-rr/XeGfx-intel-drivers/issues/9).
- **`mediaanalysisd` tetap harus mati.** Saat dites di 0.2.2-beta.1, kernel panic setelah sekitar 56 menit analisis foto. XeGfx tidak ada di backtrace dan penyebabnya belum terbukti. Lihat [cara mematikannya](MASALAH.md#gpu-hang-saat-laptop-idle).
- **Safari** men-decode video dengan CPU, kecuali `XeGfxWebKit.kext` (opsional) ditambahkan.

## Perubahan di EFI

Coba dulu di flashdisk, jangan sentuh EFI internal. Langkah resminya ada di [INSTALL.md](https://github.com/rodgod-rr/XeGfx-intel-drivers/blob/main/docs/INSTALL.md) milik XeGfx. Di laptop ini perubahannya:

| Tempat | Perubahan |
| --- | --- |
| `DeviceProperties`, `PciRoot(0x0)/Pci(0x2,0x0)` | Hapus semua properti, lalu isi `device-id` = `FFFF0000` (data) |
| `Kernel > Add` | Matikan WhateverXe |
| IntelHybridCores | Update ke 0.5.1 |
| S0ixStandby | Update ke 0.11.9 |
| `boot-args`, hapus | `-allow3d -disablegfxfirmware -igfxdvmt -wex-s0-csb-resync -wex-noccs` |
| `boot-args`, tambah | `-xegfxteste xegfxboot=1 -xefbsleep xeintelfbpower=229376` |

`-xefbsleep` mengizinkan sleep. `xeintelfbpower=229376` membuat display engine bisa masuk DC9. Tanpa itu, laptop ini tidak pernah mencapai S0ix dengan XeGfx.

IntelHybridCores 0.5.1 dan S0ixStandby 0.11.9 di sini baru dites bersama XeGfx. Karena itu EFI utama tetap memakai versi lama.

Drivernya sendiri dipasang di `/Library`, bukan di EFI. Kext-nya hanya cocok dengan device ID palsu `FFFF`, jadi EFI dengan WhateverXe tetap boot normal walau file XeGfx terpasang.

## AMFI tetap hidup

File XeGfx ditandatangani ad hoc, jadi AMFI menolaknya. Kalau AMFI dimatikan dengan `amfi_get_out_of_my_way=1`, drivernya jalan, tapi macOS menolak permintaan izin mikrofon dan kamera yang baru tanpa bertanya.

Solusinya, tandatangani driver dengan sertifikat yang dibuat di Mac-mu sendiri, lalu daftarkan lewat AMFIAnchor yang sudah ada di EFI ini. Aplikasi XeGfx Setup [bisa melakukannya](https://github.com/rodgod-rr/XeGfx-intel-drivers/blob/main/docs/APP.md#run-the-driver-with-amfi-on). Saya memakai skrip sendiri, dan dialog izin muncul lagi. Jangan pernah membagikan kunci privatnya, dan tandatangani ulang setiap driver di-update.

## Kembali ke WhateverXe

Boot dari EFI yang masih memakai WhateverXe. Flashdisk yang juga memakai XeGfx tidak menolong kalau yang rusak adalah drivernya, jadi simpan satu yang memakai WhateverXe. Untuk menghapus filenya juga, jalankan `sudo bash instalar.sh voltar` dari XeGfx.
