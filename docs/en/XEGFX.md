# XeGfx (experimental)

[XeGfx](https://github.com/rodgod-rr/XeGfx-intel-drivers) replaces WhateverXe and Apple's Tiger Lake driver with a port of Linux's i915 and Mesa. Its author calls it research code: a panic or a black screen is possible.

The EFI in this repo does not use it. This page records what happened on my Latitude 7430 with XeGfx 0.3.0, and what has to change if you want to try it.

## Results on this laptop

| Test | Result |
| --- | --- |
| Desktop | Metal 4, built-in screen at 1920×1080 |
| Chrome 159 | Canvas, WebGL, WebGPU and video decoding use the GPU (tested on 0.2.1-2) |
| YouTube 1080p60 in Chrome | Plays, 45 of 1,396 frames dropped (0.2.1-2) |
| Apple Music | Plays with sound (0.2.1-2) |
| Mission Control | The first 0.3 to 0.4 s run at 10 to 20 fps, then 50 to 60 fps (0.2.1-2) |
| Two nights asleep on battery | 9 h 42 min, 100% to 89%, S0ix about 98% of the time asleep. Then 8 h 40 min, 99% to 89%, S0ix about 99.7% |
| Sleep on the charger, with a USB hub | Two sleeps of 6 to 7 minutes, S0ix 99.9% |

## Problems

- **No external display.** HDMI and USB-C to HDMI are not detected. The work is tracked in [issue #11](https://github.com/rodgod-rr/XeGfx-intel-drivers/issues/11).
- **Sleep sometimes ends by itself** after a few milliseconds, and the laptop then tries again. The main suspect is the ForbiddenItlwm boot argument `-itlwmlidwake`: with it, 4 of 5 first attempts failed, and after I removed it 12 of 12 sleeps worked. It is not the only cause, because a few early wakes happened before I added it. This repo does not use it. Details are in [issue #9](https://github.com/rodgod-rr/XeGfx-intel-drivers/issues/9).
- **Keep `mediaanalysisd` off.** During a test on 0.2.2-beta.1 the kernel panicked after about 56 minutes of photo analysis. XeGfx was not in the backtrace and the cause is not proven. See [how to turn it off](KNOWN-ISSUES.md#gpu-hang-while-the-laptop-is-idle).
- **Safari** decodes video on the CPU unless you add the optional `XeGfxWebKit.kext`.

## Changes to the EFI

Try this on a USB stick first and leave the internal EFI alone. The official steps are in XeGfx's [INSTALL.md](https://github.com/rodgod-rr/XeGfx-intel-drivers/blob/main/docs/INSTALL.md). On this laptop the changes were:

| Where | Change |
| --- | --- |
| `DeviceProperties`, `PciRoot(0x0)/Pci(0x2,0x0)` | Remove every property, then add `device-id` = `FFFF0000` (data) |
| `Kernel > Add` | Disable WhateverXe |
| IntelHybridCores | Update to 0.5.1 |
| S0ixStandby | Update to 0.11.9 |
| `boot-args`, remove | `-allow3d -disablegfxfirmware -igfxdvmt -wex-s0-csb-resync -wex-noccs` |
| `boot-args`, add | `-xegfxteste xegfxboot=1 -xefbsleep xeintelfbpower=229376` |

`-xefbsleep` allows sleep at all. `xeintelfbpower=229376` lets the display engine reach DC9. Without it, this laptop never reached S0ix with XeGfx.

IntelHybridCores 0.5.1 and S0ixStandby 0.11.9 have only been tested here together with XeGfx. That is why the main EFI keeps the older versions.

The driver itself goes in `/Library`, not in the EFI. The kexts only match the fake device ID `FFFF`, so an EFI with WhateverXe still boots normally with the files installed.

## Keep AMFI on

XeGfx's files are signed ad hoc, so AMFI rejects them. Turning AMFI off with `amfi_get_out_of_my_way=1` makes the driver load, but macOS then refuses new microphone and camera requests without asking.

The fix is to sign the driver with a certificate made on your own Mac and register it through AMFIAnchor, which is already in this EFI. The XeGfx Setup app [can do this](https://github.com/rodgod-rr/XeGfx-intel-drivers/blob/main/docs/APP.md#run-the-driver-with-amfi-on). I used my own scripts, and permission requests work again. Never share the private key, and sign again after every driver update.

## Going back

Boot from an EFI that still uses WhateverXe. A USB stick that also uses XeGfx does not help if the driver is what broke, so keep a WhateverXe one. To remove the files as well, run XeGfx's `sudo bash instalar.sh voltar`.
