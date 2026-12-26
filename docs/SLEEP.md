# Sleep

Sleep di laptop ini berupa **Deep Idle** (S0ix / *modern standby*) lewat S0ixStandby, bukan S3. Statusnya per
10 Desember 2026: **masuk dan bangun dari sleep sudah jalan, termasuk tutup lid → sleep dan buka lid → bangun**, dan
lolos tes semalaman pakai baterai (7 jam 13 menit, turun ±1,5 % per jam). Sleep sekarang dipakai sehari-hari
(`pmset disablesleep 0`). Sleep lama dengan charger tercolok belum dites, lihat [di bawah](#belum-dites--masalah).

## Yang dibutuhkan

| Bagian | Isi |
| --- | --- |
| S0ixStandby 0.6.29 + `SSDT-DEEPIDLE` | Deep Idle (tipe sleep 7), boot-arg `-s0ixnogpureset` |
| WhateverXe 0.9.0 + patch [`csb-resync`](../patches/WhateverXe-csb-resync.patch) | GPU tetap hidup setelah bangun, boot-arg `-wex-s0-csb-resync` |
| `SSDT-LIDPRW0` | Buka lid membangunkan laptop dari Deep Idle ([ACPI.md](ACPI.md#lid-membangunkan-dari-deep-idle-ssdt-lidprw0)). Sejak S0ixStandby 0.6.29 tabel ini cukup tanpa `-s0ixecwake` (ikut dikirim upstream sebagai `SSDT-LID-PRW0`) |
| BIOS **Lid Switch** Enabled | Tanpa ini lid tidak terbaca sama sekali |
| **Spoof CPUID Ice Lake** | Supaya CPU bisa turun ke PC10 dan S0ix tercapai (lihat di bawah) |
| BIOS **C-States Control** Enabled | Tanpa ini package C-state selalu 0 % |

## Spoof CPUID: Comet Lake → Ice Lake

macOS tidak mengenal Alder Lake, jadi CPUID di-spoof lewat `Kernel > Emulate`. Dulu repo ini memakai Comet Lake.
Dengan Comet Lake, XCPM berhenti di core C6 saat Deep Idle, sehingga package hanya sampai **PC6** dan S0ix **0 %**.
Dokumentasi tes S0ixStandby (`TESTING.md`) melaporkan hal yang sama di Tiger Lake, dan dengan spoof Ice Lake angkanya
naik ke PC10 99 %. Di laptop ini (Alder Lake-P) hasilnya sama:

| `Kernel > Emulate` | `Cpuid1Data` | `Cpuid1Mask` |
| --- | --- | --- |
| Comet Lake (lama) | `VQYKAAAAgAAAAAAAAAAAAA==` | `/////wAA/wAAAAAAAAAAAA==` |
| **Ice Lake (sekarang)** | `5QYHAAAAgAAAAAAAAAAAAA==` | `/////wAA/wAAAAAAAAAAAA==` |

SMBIOS `MacBookPro16,2` memang model Ice Lake, jadi spoof ini cocok. Setelah diganti: CPU terbaca model 126
(`0x706E5`), tetap 10 core / 12 thread, XCPM aktif, frekuensi 400–4800 MHz, dan IntelHybridCores tetap jalan.

## Hasil tes

Semua tes memakai baterai, kecuali satu tes dengan charger tercolok. Tes Comet Lake dan Ice Lake pertama memakai
S0ixStandby 0.5.15 + WhateverXe 0.8.5, lalu WhateverXe 0.8.6. Tes 8 Desember memakai macOS 26.7.3, S0ixStandby 0.6.6 (dengan `-s0ixecwake`), WhateverXe 0.8.7,
ForbiddenItlwm 0.7.0 beta.3. Tes 9 Desember: sama, tapi S0ixStandby 0.6.29 tanpa `-s0ixecwake`.
Repo sekarang memakai WhateverXe 0.9.0 dan ForbiddenItlwm 0.7.0 beta.4. Dengan versi itu, tutup lid selama 18 menit (21 Desember)
masuk dan bangun normal, tapi angka S0ix-nya tidak dicatat.
Tes lid terakhir dan tes semalaman memakai build WhateverXe dengan patch `noccs` (mematikan Compute Command Streamer). Patch itu tidak menyentuh jalur sleep.

| CPUID | Jumlah tes | Bangun OK | S0ix (SLP_S0) | Package C-state | Core C-state |
| --- | --- | --- | --- | --- | --- |
| Comet Lake | 5 | 5/5 | 0 % | PC6 99 % | C6 99 %, CC7 0 % |
| **Ice Lake** | 12 | 12/12 | **96,1–99,9 %** | **PC10 96–99 %** | **CC7 99 %** |

Rincian tes Ice Lake:

| Tes | Lama | S0ix | PC10 | Catatan |
| --- | --- | --- | --- | --- |
| RTC, WEX 0.8.5 | 5 menit | 97,2 % | 97 % | Wi-Fi tersambung ±1 menit setelah bangun |
| RTC, WEX 0.8.5 | 30 menit | 99,5 % | 99 % | Baterai turun 30 mAh ≈ **0,9 W** (Comet Lake ±1,4 W) |
| RTC, WEX 0.8.6 | 5 menit | 99,9 % | 99 % | Tanpa error WhateverXe setelah bangun |
| RTC, 0.6.6 | 5 menit | 99,9 % | 99 % | Wi-Fi dapat IP 10 detik setelah bangun |
| Tutup lid, 0.6.6, **tanpa** `SSDT-LIDPRW0` | 15 menit | 99,9 % | 99 % | ±1,5 W. Buka lid **tidak** membangunkan, harus tombol power |
| Tutup lid, 0.6.6 + `SSDT-LIDPRW0` | 4 menit | 96,1 % | 96 % | Buka lid membangunkan (`Wake from Deep Idle due to LID0`, EC GPE 0x6E). Wi-Fi dapat IP 0 detik |
| Tanpa alarm, bangun lewat buka lid, 0.6.6 + `SSDT-LIDPRW0` | 94 menit | 99,9 % | 99 % | Baterai turun 75 mAh ≈ **0,73 W**. Wi-Fi dapat IP 3 detik |
| RTC, 0.6.6, **charger tercolok** | 5 menit | 99,9 % | 99 % | Masuk dan bangun normal, tidak hang. Wi-Fi dapat IP 0 detik |
| Tutup lid, 0.6.29 **tanpa** `-s0ixecwake` | 2 menit | 99,9 % | 99 % | Buka lid membangunkan (`due to LID0`). Wi-Fi dapat IP 10 detik |
| Sleep dari menu (lid terbuka), 0.6.29 tanpa `-s0ixecwake` | 1 menit | 99,8 % | 99 % | Tombol power ditekan singkat membangunkan. pmset tetap menulis `due to LID0`, karena tombol power juga lewat GPE EC 0x6E |
| Tutup lid, 0.6.29 + WEX `noccs` | 2 menit | 99,7 % | 99 % | Buka lid membangunkan. Wi-Fi dapat IP 0 detik |
| **Semalaman**, tutup lid, tanpa alarm, 0.6.29 + WEX `noccs` | **7 jam 13 menit** | 99,9 %\* | 99 %\* | Baterai 82 % → 71 % (2258 → 1954 mAh, 42 mAh/jam ≈ **0,65 W**, termasuk dark wake). Wi-Fi dapat IP 4 detik |

\* Angka S0ix dan PC10 dari S0ixStandby hanya untuk potongan tidur terakhir (setelah dark wake terakhir).

Tidak ada panic, GPU restart, atau hang. Di tes 94 menit dark wake cuma sekali: 45 detik tepat setelah mulai tidur,
lalu tidur lagi sampai lid dibuka. Di tes semalaman ada 8 dark wake: 6 jadwal pemeliharaan macOS (`RTC/Maintenance`,
kira-kira tiap jam, sama seperti di Mac asli), 1 jadwal `calaccessd`, dan 1 bangun 5 detik tanpa sebab tercatat
(`due to /`). Pola terakhir ini sesekali juga muncul sesaat setelah mulai tidur, lalu laptop tidur lagi sendiri.
Metal dan resolusi 1920×1080 tetap jalan setelah bangun. Setelah buka
lid, layar baru menyala 1–3 detik kemudian (panel, trackpad, dan keyboard PS/2 dinyalakan ulang).

Layar mati tanpa sleep (`displaysleep`) dengan WhateverXe 0.8.6 juga lolos: layar mati 15 detik, 60 detik, dan
3 menit, lalu menyala normal lagi (WindowServer tidak restart, tidak ada panic).

Yang bisa membangunkan: **buka lid** dan **tombol power** (tekan singkat). Tombol keyboard lain (mis. spasi) dan
trackpad **tidak** membangunkan. LED tombol power mati beberapa detik setelah layar gelap dan menyala lagi saat
bangun, tanpa SSDT tambahan.

## Belum dites / masalah

- Sleep lama dengan charger tercolok. Sejauh ini baru dites sekali (5 menit, lolos). Di Tiger Lake, data upstream
  menunjukkan sleep dengan charger tercolok kadang hang ketika masuk sleep.
- Daftar IP yang masih menyala saat halt tetap menyebut ISH dan CNVi. SLP_S0 tetap tercapai, tapi hanya sampai
  substate S0i2.0 (S0i3.0 0 %).

## Cara memakai

```sh
sudo pmset -a disablesleep 0      # izinkan sleep (tutup lid → sleep)
pmset sleepnow                    # tidur sekarang, atau: sudo pmset relative wake 300 && pmset sleepnow
sudo pmset -a disablesleep 1      # matikan lagi kalau bermasalah
```

Kalau `pmset -g` menunjukkan `sleep 0`, laptop hanya tidur saat lid ditutup atau lewat menu. Supaya juga tidur sendiri
saat idle, mis. 15 menit di baterai: `sudo pmset -b sleep 15`.

Hasil sleep terakhir bisa dilihat dengan `ioreg -rd1 -c S0ixStandby -w0` (tipe sleep, sumber bangun, blocker), atau
dengan skrip `macos/s0ix-status.sh` dari repo S0ixStandby (residency S0ix, PC10, dan core C-state).
Kalau setelah 8 menit layar tetap mati, tekan Caps Lock: kalau LED-nya menyala, sistem masih hidup, jadi tunggu
beberapa menit sebelum menahan tombol power.
