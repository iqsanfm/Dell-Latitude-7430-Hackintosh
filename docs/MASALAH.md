# Masalah yang diketahui

## GPU hang saat laptop idle

**Gejala:** layar tidak mau menyala lagi setelah laptop ditinggal, atau macOS restart sendiri. Log berisi
`GPURestartSkipped` berulang, lalu laporan panic *userspace watchdog timeout* dari WindowServer.

**Penyebab:** `mediaanalysisd` menganalisis foto dan gambar di GPU saat Mac idle, dan beban itu membuat GPU hang. Kasus yang sama
dilaporkan di [WhateverXe #293](https://github.com/b00t0x/WhateverXe/issues/293), dan sampai 26 Desember 2026 belum ada perbaikannya.
Boot-arg `-wex-noccs` tidak mencegahnya.

**Solusi:** matikan analisisnya. Pengaturan ini tetap berlaku setelah restart.

```sh
for s in mediaanalysisd photoanalysisd; do
  launchctl disable gui/$(id -u)/com.apple.$s
  launchctl bootout gui/$(id -u)/com.apple.$s
done
```

`bootout` menampilkan error kalau layanannya memang sedang tidak jalan, dan itu tidak masalah. Akibatnya, Photos berhenti mengenali
wajah dan mengelompokkan foto. Untuk menyalakan lagi, ganti `disable` dengan `enable`, hapus baris `bootout`, lalu restart.

## Wi-Fi tidak nyala setelah boot

**Gejala:** Wi-Fi tidak scan atau tidak konek setelah boot. Normal lagi setelah dimatikan lalu dinyalakan dari Control Center.

**Penyebab:** bug ForbiddenItlwm (issue upstream #20). Firmware tidak *ALIVE* saat interface di-enable, sehingga
`SCAN_MANAGER` berhenti.

**Solusi:** pasang [`tools/wifi-boot`](../tools/wifi-boot) ([POST-INSTALL.md](POST-INSTALL.md#4-penjaga-wi-fi-saat-boot)).

## Wi-Fi lambat (download jauh di bawah upload)

**Gejala:** upload normal, tapi download cuma puluhan Mbps, padahal OS lain di laptop yang sama dapat ratusan.

**Penyebab:** boot-arg `-itlawdlcoexmulti` membuat firmware membagi waktu radio antara kanal AWDL dan kanal router.

**Solusi:** hapus `-itlawdlcoexmulti` dari boot-args, dan tambahkan `itlwm_he=1` untuk Wi-Fi 6. Config di repo ini
sudah begitu. Detail dan hasil ukurnya ada di [BOOT-ARGS.md](BOOT-ARGS.md#kecepatan-wi-fi).

## Apple Music tidak bersuara

**Gejala:** lagu Apple Music (streaming) terlihat diputar, tapi tidak ada suara atau berhenti sebelum mulai. Log
berisi `Gen75IntelGVAGetDriverParameter: ME not loaded` dan kode FairPlay `-15842`. Audio lain normal.

**Penyebab:** `-disablegfxfirmware` (wajib untuk WhateverXe di Alder Lake-P) membuat jalur kunci hardware (ME) tidak
jalan, tapi AppleGVA tetap memilih jalur itu karena board-id SMBIOS terdaftar. Issue upstream: WhateverXe #48.

**Solusi:** sudah diperbaiki oleh patch WhateverXe *fairplay* ([KEXTS.md](KEXTS.md#kext-yang-dimodifikasi)), aktif
otomatis. Di log, Music menulis `GVA info: KE not supported` lalu `GOT KEY RESPONSE`. Kalau WhateverXe diganti versi
upstream tanpa patch ini, masalahnya kembali.

**Efek samping patch:** selama patch aktif, decode HEVC (foto HEIC, video H.265) di sesi ke-2 dan seterusnya gagal
memakai GPU. Log `VTDecoderXPCService` berisi `GVA error: error initializing gpu library` dan `Error creating the
physical accelerator`, lalu macOS pindah ke decode software. Gambar dan video tetap tampil normal (dites HEIC sampai
8256×5504 dan HEVC 1080p di Preview dan QuickTime). Dengan `-wexnohwgvaid` error ini hilang, tapi Music bisu lagi.

## Apple Music macet saat pertama dibuka

**Gejala:** saat pertama dibuka setelah boot, Music macet sampai 30 detik. Setelah itu normal.

**Penyebab:** Music menyimpan akunnya, dan proses itu menunggu `passd` (Wallet). Saat baru jalan, `passd` mencari layanan Secure Enclave Apple (AppleSSE) selama 30 detik, padahal laptop ini tidak punya. Log mengulang `AppleSSE service not found, retrying...`, lalu `accountsd` menulis `Daemon save took 30.55`.

**Solusi:** pasang [`tools/passd-awal`](../tools/passd-awal). Skrip ini menyalakan `passd` sekali saat login, jadi waktu tunggunya habis di latar belakang.

```sh
cd tools/passd-awal
zsh pasang.sh     # pasang, tanpa sudo
zsh copot.sh      # copot
```

Di boot pertama dengan perbaikan ini, penyimpanan akun setelah Music dibuka paling lama 0,04 detik. Waktu tunggunya habis sekitar 2 menit setelah boot, jadi Music mungkin masih macet kalau dibuka sebelum itu. Kasus itu belum dites.

## Update macOS: update kecil (delta) gagal

**Gejala:** update dari System Settings gagal dengan `MSU_ERR_FILESYSTEM_DOESNT_VERIFY` dan pesan
`'/usr/sbin/bluetoothd' don't match bom`. Setelah itu macOS menawarkan update penuh (±18 GB).

**Penyebab:** BlueToolFixup/BTLEAdvFixup mem-patch `bluetoothd` di memori lewat Lilu, sehingga hasil cek file oleh
updater berbeda dengan daftar file (BOM). Disk tetap *sealed*, tidak ada yang rusak.

**Solusi:** pakai update penuh. Cara ini sudah berhasil untuk 26.7.1 → 26.7.3. Selama proses, laptop restart beberapa
kali; pilih entri **macOS Installer** di picker OpenCore selama entri itu masih muncul. Upstream BTLEAdvFixup
menyarankan boot sekali tanpa `-btleadv` sebelum update; cara ini belum dites di sini.

## Layar macet di login pada boot pertama setelah update macOS

**Gejala:** di boot pertama setelah installer selesai, layar login berhenti merespons. Log berisi
`IOAccelDisplayPipe::transaction_wait_gated Timeout ... last VBL was ... ago` dan `GPURestartSkipped` berulang, lalu
WindowServer kena *watchdog timeout*.

**Solusi:** tunggu sekitar 2 menit. Kalau tetap macet, tekan lama tombol power, lalu nyalakan lagi. Boot berikutnya normal.
Sejauh ini kejadian ini cuma muncul di boot pertama setelah tahap macOS Installer (2 kali), tidak pernah di boot biasa.

## Sleep dengan charger tercolok belum dites lama

Sleep (Deep Idle) dengan WhateverXe + patch `csb-resync` lolos tes semalaman pakai baterai. Dengan charger tercolok
baru dites 5 menit. Kalau laptop hang atau bangun sendiri saat ditutup sambil dicas, matikan sleep dengan
`sudo pmset -a disablesleep 1`. Status dan hasil tes ada di [SLEEP.md](SLEEP.md).

## Wi-Fi baru tersambung ±1 menit setelah bangun dari sleep

**Sudah membaik sejak ForbiddenItlwm 0.7.0 beta.3**: di tes 8 Desember 2026, Wi-Fi dapat IP 0–10 detik setelah bangun.

Dulu (alpha.4 / WhateverXe 0.8.5), ForbiddenItlwm melaporkan interface *OFF* selama ±20 detik, lalu tersambung sendiri
dalam 40–60 detik. Kalau masih terjadi, tunggu saja, atau matikan lalu nyalakan Wi-Fi dari Control Center.

## Lid tidak terbaca

Opsi BIOS **Lid Switch** dalam keadaan Disabled. Nyalakan di BIOS. Masalah ini bukan dari SSDT atau kext.

## Package C-state selalu 0% / boros daya

Opsi BIOS **C-States Control** dalam keadaan Disabled. Setelah dinyalakan, package C-state idle mencapai 86–89%.

## Keyboard mati di BIOS / picker setelah Restart

Sudah diperbaiki oleh VoodooPS2 *shutfix* ([KEXTS.md](KEXTS.md#kext-yang-dimodifikasi)). Kalau kembali muncul
setelah VoodooPS2 diganti versi upstream, pasang lagi patch-nya. Restart dari Linux tidak mengalami masalah ini.

## Kursor trackpad melompat

Penyebabnya polling ACPI SMCDellDDV yang memakai workloop bersama. Sudah diperbaiki sejak SMCDellDDV 1.0.5
(workloop sendiri). Kalau gejala ini kembali, tes dengan boot-arg `-ddvoff`.

## Partisi EFI internal korup

Di laptop ini, partisi EFI dipakai bersama bootloader Linux (limine). Pernah terjadi file kext berubah menjadi
`FSCK0000.000` setelah `fsck`, yang membuat kernel panic dan keyboard/trackpad mati. Cek dengan
`sudo fsck_msdos -n /dev/diskXsY` sebelum dan sesudah menyalin EFI, dan simpan selalu backup EFI di flashdisk.

## Sequoia di SSD eksternal panic "nvme Command timeout Identify"

Ini terjadi saat booting macOS 15 dari disk lain sementara NVMe SK hynix internal terpasang. Solusinya: di
`Kernel > Block`, blokir `com.apple.iokit.IONVMeFamily` (Strategy `Disable`) **khusus kernel 24.x**. Config ini tidak
memakai blok itu karena hanya ditujukan untuk Tahoe.

## Layar tanpa akselerasi setelah Restart dengan hub USB-C

**Gejala:** setelah **Restart** dengan hub USB-C (ke HDMI) tercolok, macOS jalan dengan driver layar darurat: VRAM
7 MB, tanpa Metal. HDMI bawaan tidak kena.

**Penyebab:** belum dipastikan. Kemungkinan port Type-C masih dalam mode DisplayPort dari boot sebelumnya, sehingga
framebuffer WhateverXe tidak mulai. Gejala serupa dilaporkan di WhateverXe issue #32 (ADL-H).

**Solusi:** pakai **Shut Down** lalu nyalakan lagi, bukan Restart. Menyalakan dari mati total dengan hub tercolok
normal. Hub juga aman dicolok setelah desktop muncul. WhateverXe 0.9.0 memperbaiki boot dengan layar USB-C, tapi kasus
ini belum dites ulang di versi itu.
