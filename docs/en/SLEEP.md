# Sleep

Sleep on this laptop is **Deep Idle** (S0ix, or modern standby) through S0ixStandby, not S3. Closing the lid puts the laptop to sleep and opening it wakes it. It passed a whole night on battery: 7 h 13 min, about 1.5% per hour. Long sleep on the charger is [not tested](#not-tested-and-open-points).

This page covers the WhateverXe setup in this repo. Sleep with XeGfx is in [XEGFX.md](XEGFX.md).

## What it needs

| Part | Details |
| --- | --- |
| S0ixStandby 0.6.29 + `SSDT-DEEPIDLE` | Deep Idle (sleep type 7), boot argument `-s0ixnogpureset` |
| WhateverXe 0.9.0 + the [`csb-resync`](../../patches/WhateverXe-csb-resync.patch) patch | Keeps the GPU working after a wake, boot argument `-wex-s0-csb-resync` |
| `SSDT-LIDPRW0` | Opening the lid wakes the laptop from Deep Idle ([ACPI.md](ACPI.md#waking-from-deep-idle-with-the-lid-ssdt-lidprw0)). Since S0ixStandby 0.6.29 it works without `-s0ixecwake` (upstream ships it as `SSDT-LID-PRW0`) |
| BIOS **Lid Switch** enabled | Without it the lid is not detected at all |
| **Ice Lake CPUID spoof** | Lets the CPU reach PC10 and S0ix (see below) |
| BIOS **C-States Control** enabled | Without it package C-states stay at 0% |

## CPUID spoof: Comet Lake to Ice Lake

macOS does not know Alder Lake, so `Kernel > Emulate` spoofs the CPUID. This repo used Comet Lake at first. With Comet Lake, XCPM stops at core C6 in Deep Idle, so the package only reaches **PC6** and S0ix stays at **0%**. S0ixStandby's test notes (`TESTING.md`) report the same on Tiger Lake, where an Ice Lake spoof brought it to PC10 99%. The result is the same on this Alder Lake-P laptop:

| `Kernel > Emulate` | `Cpuid1Data` | `Cpuid1Mask` |
| --- | --- | --- |
| Comet Lake (old) | `VQYKAAAAgAAAAAAAAAAAAA==` | `/////wAA/wAAAAAAAAAAAA==` |
| **Ice Lake (now)** | `5QYHAAAAgAAAAAAAAAAAAA==` | `/////wAA/wAAAAAAAAAAAA==` |

The `MacBookPro16,2` SMBIOS is an Ice Lake model, so the spoof fits. After the change the CPU reads as model 126 (`0x706E5`), still with 10 cores and 12 threads, XCPM is active, the frequency ranges from 400 to 4800 MHz, and IntelHybridCores still works.

## Test results

All tests ran on battery, except one on the charger. The Comet Lake tests and the first Ice Lake tests used S0ixStandby 0.5.15 with WhateverXe 0.8.5, then 0.8.6. The tests of 8 December used macOS 26.7.3, S0ixStandby 0.6.6 (with `-s0ixecwake`), WhateverXe 0.8.7 and ForbiddenItlwm 0.7.0 beta.3. The tests of 9 December used the same, but with S0ixStandby 0.6.29 and no `-s0ixecwake`. The last lid test and the whole-night test used a WhateverXe build with the `noccs` patch, which does not touch the sleep path.

The repo now has WhateverXe 0.9.0 and ForbiddenItlwm 0.7.0 beta.4. With those, one 18-minute lid sleep (21 December) went in and woke normally, but I did not record its S0ix figures.

| CPUID | Tests | Woke fine | S0ix (SLP_S0) | Package C-state | Core C-state |
| --- | --- | --- | --- | --- | --- |
| Comet Lake | 5 | 5/5 | 0% | PC6 99% | C6 99%, CC7 0% |
| **Ice Lake** | 12 | 12/12 | **96.1 to 99.9%** | **PC10 96 to 99%** | **CC7 99%** |

The Ice Lake tests in detail (WEX is WhateverXe, the other version numbers are S0ixStandby):

| Test | Length | S0ix | PC10 | Notes |
| --- | --- | --- | --- | --- |
| RTC, WEX 0.8.5 | 5 min | 97.2% | 97% | Wi-Fi connected about 1 minute after waking |
| RTC, WEX 0.8.5 | 30 min | 99.5% | 99% | Battery down 30 mAh, about **0.9 W** (Comet Lake about 1.4 W) |
| RTC, WEX 0.8.6 | 5 min | 99.9% | 99% | No WhateverXe errors after waking |
| RTC, 0.6.6 | 5 min | 99.9% | 99% | Wi-Fi had an IP 10 seconds after waking |
| Lid closed, 0.6.6, **without** `SSDT-LIDPRW0` | 15 min | 99.9% | 99% | About 1.5 W. Opening the lid did **not** wake it, only the power button did |
| Lid closed, 0.6.6 + `SSDT-LIDPRW0` | 4 min | 96.1% | 96% | Opening the lid woke it (`Wake from Deep Idle due to LID0`, EC GPE 0x6E). Wi-Fi had an IP at once |
| No alarm, woken by the lid, 0.6.6 + `SSDT-LIDPRW0` | 94 min | 99.9% | 99% | Battery down 75 mAh, about **0.73 W**. Wi-Fi had an IP after 3 seconds |
| RTC, 0.6.6, **on the charger** | 5 min | 99.9% | 99% | Went in and woke normally, no hang. Wi-Fi had an IP at once |
| Lid closed, 0.6.29 **without** `-s0ixecwake` | 2 min | 99.9% | 99% | Opening the lid woke it (`due to LID0`). Wi-Fi had an IP after 10 seconds |
| Sleep from the menu, lid open, 0.6.29 without `-s0ixecwake` | 1 min | 99.8% | 99% | A short press of the power button woke it. pmset still says `due to LID0`, because the button also uses EC GPE 0x6E |
| Lid closed, 0.6.29 + WEX `noccs` | 2 min | 99.7% | 99% | Opening the lid woke it. Wi-Fi had an IP at once |
| **Whole night**, lid closed, no alarm, 0.6.29 + WEX `noccs` | **7 h 13 min** | 99.9%\* | 99%\* | Battery 82% to 71% (2258 to 1954 mAh, 42 mAh per hour, about **0.65 W** including dark wakes). Wi-Fi had an IP after 4 seconds |

\* S0ixStandby's S0ix and PC10 figures only cover the last stretch of sleep, after the last dark wake.

There were no panics, GPU restarts or hangs. The 94-minute test had one dark wake: 45 seconds, right after it fell asleep. The whole night had 8: 6 for scheduled macOS maintenance (`RTC/Maintenance`, about every hour, as on a real Mac), 1 for `calaccessd`, and 1 of 5 seconds with no recorded cause (`due to /`). That last kind also shows up now and then right after falling asleep, and the laptop then goes back to sleep by itself.

Metal and 1920×1080 still work after a wake. The screen lights up 1 to 3 seconds after you open the lid, while the panel, trackpad and PS/2 keyboard start again.

Turning only the screen off (`displaysleep`) also works with WhateverXe 0.8.6: 15 seconds, 60 seconds and 3 minutes, with no WindowServer restart and no panic.

**Opening the lid** and a short press of the **power button** wake the laptop. Other keys (the space bar, for example) and the trackpad do **not**. The power button's LED turns off a few seconds after the screen and lights up again on wake, with no extra SSDT.

## Not tested and open points

- Long sleep on the charger. It has one test so far (5 minutes, passed). Upstream's Tiger Lake data shows that sleep on the charger sometimes hangs on the way in.
- The list of blocks still powered during the halt always names ISH and CNVi. SLP_S0 is reached anyway, but only as far as substate S0i2.0 (S0i3.0 stays at 0%).

## How to use it

```sh
sudo pmset -a disablesleep 0      # allow sleep (closing the lid sleeps)
pmset sleepnow                    # sleep now, or: sudo pmset relative wake 300 && pmset sleepnow
sudo pmset -a disablesleep 1      # turn it off again if it causes trouble
```

If `pmset -g` shows `sleep 0`, the laptop only sleeps when you close the lid or use the menu. To make it also sleep when idle, for example after 15 minutes on battery: `sudo pmset -b sleep 15`.

`ioreg -rd1 -c S0ixStandby -w0` shows the last sleep (type, wake source, blockers). S0ixStandby's `macos/s0ix-status.sh` script shows S0ix residency, PC10 and core C-states.

If the screen is still dark after 8 minutes, press Caps Lock. If its LED lights up, the system is alive, so wait a few minutes before you hold the power button.
