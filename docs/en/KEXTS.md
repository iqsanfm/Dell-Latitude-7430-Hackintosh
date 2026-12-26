# Kexts

The table follows the order of `Kernel > Add` in `config.plist`. The order matters: Lilu and VirtualSMC must load before their plugins.

## List

| Kext | Version | What it does | Source |
| --- | --- | --- | --- |
| Lilu | 1.7.3 | Base for all the plugins | [acidanthera/Lilu](https://github.com/acidanthera/Lilu) |
| AMFIAnchor | 0.1.2 | Lets AMFI stay on with WhateverXe Graphics | [b00t0x/AMFIAnchor](https://github.com/b00t0x/AMFIAnchor) |
| AMFIAnchorInjector | 1.0.0 | WhateverXe-Graphics certificate | [b00t0x/AMFIAnchor](https://github.com/b00t0x/AMFIAnchor) |
| WhateverXe | 0.9.0 | Iris Xe acceleration (Alder Lake-P) | [b00t0x/WhateverXe](https://github.com/b00t0x/WhateverXe) + **patches** |
| IntelBluetoothFirmware | 2.5.1 | AX211 Bluetooth firmware | [OpenIntelWireless/IntelBluetoothFirmware](https://github.com/OpenIntelWireless/IntelBluetoothFirmware) |
| BlueToolFixup | 2.7.3 | Third-party Bluetooth on macOS 12 and later | [acidanthera/BrcmPatchRAM](https://github.com/acidanthera/BrcmPatchRAM) |
| BTLEAdvFixup | 0.9.13 | BLE advertising (AirDrop, Handoff) | [retropineaple/ForbiddenItlwm](https://github.com/retropineaple/ForbiddenItlwm) |
| VirtualSMC | 1.3.8 | SMC emulation | [acidanthera/VirtualSMC](https://github.com/acidanthera/VirtualSMC) |
| BrightnessKeys | 1.0.3 | Brightness keys | [acidanthera/BrightnessKeys](https://github.com/acidanthera/BrightnessKeys) |
| RestrictEvents | 1.1.7 | CPU name in About This Mac, small patches | [acidanthera/RestrictEvents](https://github.com/acidanthera/RestrictEvents) |
| SMCBatteryManager | 1.3.8 | Battery | VirtualSMC |
| SMCProcessor | 1.3.8 | CPU temperature sensors | VirtualSMC |
| **SMCDellDDV** | 1.0.8 | Fan speed and Dell temperature sensors | **Written for this laptop**, source in [`src/SMCDellDDV`](../../src/SMCDellDDV) |
| VoodooGPIO | 1.2 | GPIO for Tiger/Alder Lake-LP | [VoodooI2C/VoodooGPIO](https://github.com/VoodooI2C/VoodooGPIO) + **patch** |
| VoodooI2CServices | 1.0 | VoodooI2C services | [VoodooI2C/VoodooI2C](https://github.com/VoodooI2C/VoodooI2C) |
| VoodooInput | 1.1.7 | Multitouch | [acidanthera/VoodooInput](https://github.com/acidanthera/VoodooInput) + **patch** |
| VoodooI2C | 2.9.1 | I2C bus | [VoodooI2C/VoodooI2C](https://github.com/VoodooI2C/VoodooI2C) |
| VoodooRMI + RMII2C | 1.4.3 | Synaptics RMI trackpad over I2C | [VoodooSMBus/VoodooRMI](https://github.com/VoodooSMBus/VoodooRMI) + **patch** |
| VoodooI2CHID | 1.0 | I2C HID devices | VoodooI2C |
| VoodooPS2Controller (+ Keyboard, Mouse, Trackpad) | 2.3.8 | PS/2 keyboard | [acidanthera/VoodooPS2](https://github.com/acidanthera/VoodooPS2) + **patch** |
| XHCI-unsupported | 0.9.2 | 600-series USB controller | [RehabMan/OS-X-USB-Inject-All](https://github.com/RehabMan/OS-X-USB-Inject-All) |
| NVMeFix | 1.1.4 | APST (power saving) for the SK hynix NVMe. Turn it off with `-nvmefoff` | [acidanthera/NVMeFix](https://github.com/acidanthera/NVMeFix) |
| USBToolBox + UTBDefault | 1.2.0 / 1.0 | USB map | [USBToolBox/kext](https://github.com/USBToolBox/kext) |
| ForbiddenItlwm | 0.7.0-beta.4 | Intel AX211 Wi-Fi and AirDrop (AWDL) | [retropineaple/ForbiddenItlwm](https://github.com/retropineaple/ForbiddenItlwm) |
| S0ixStandby | 0.6.29 | S0ix / Deep Idle (pre-release) | [labrouss/S0ixStandby](https://github.com/labrouss/S0ixStandby) |
| IntelHybridCores | 0.2.0 | P-core / E-core scheduler (MIT licence) | [rodgod-rr/IntelHybridCores](https://github.com/rodgod-rr/IntelHybridCores) |
| **DellThermalMode** | 0.1.0 | Switches Dell's fan mode | **Written for this laptop**, source in [`src/DellThermalMode`](../../src/DellThermalMode) |

Kexts outside the EFI, installed in macOS (see [POST-INSTALL.md](POST-INSTALL.md)):

| Kext | Version | What it does |
| --- | --- | --- |
| WhateverXe Graphics (`AppleIntelTGLCompat` and the TGL driver) | pkg 0.4.6 | Apple's graphics driver for Iris Xe, from the WhateverXe-Graphics `.pkg` |
| VoodooHDA | 3.6.8 | Audio (speakers, headphones, microphone) |

## Modified kexts

These binaries in `EFI/OC/Kexts` are built from upstream plus the patches in [`patches/`](../../patches). Some patch descriptions are in Indonesian.

| Kext | Patch | Upstream base | What it changes |
| --- | --- | --- | --- |
| VoodooPS2Controller 2.3.8 | [`VoodooPS2-shutfix.patch`](../../patches/VoodooPS2-shutfix.patch) | `acidanthera/VoodooPS2@7eab4a3` | After a **restart** from macOS, the keyboard was dead in the BIOS and the OpenCore picker. The patch restores the 8042 state and forces a full PCH reset (`outb 0xCF9, 0x0E`), so the keyboard and the BIOS brightness return to normal |
| VoodooInput 1.1.7 (inside VoodooI2C) | [`VoodooInput-jumpfix.patch`](../../patches/VoodooInput-jumpfix.patch) | `acidanthera/VoodooInput@d897813` | Transducer ID rotation and a teleport guard against a jumping cursor. The main cause turned out to be SMCDellDDV's polling (fixed in 1.0.5). The patch stays because it does no harm |
| WhateverXe 0.9.0 | [`WhateverXe-csb-resync.patch`](../../patches/WhateverXe-csb-resync.patch) | `b00t0x/WhateverXe@6a92835` | By brandonedley (commit `a854010`, not in a release yet). Adds `-wex-s0-csb-resync`: saves the GPU's execlist CSB state on the way into Deep Idle and syncs it again on wake, without a GT reset. Every WhateverXe sleep test on this laptop used it |
| WhateverXe 0.9.0 | [`WhateverXe-blsmooth.patch`](../../patches/WhateverXe-blsmooth.patch) | on top of `csb-resync` | Local patch. macOS changes brightness by a full step per key press. This makes the change gradual through a kernel worker and does not hold up the caller. **Off by default**. Turn it on with `-wexblsmooth` (16 steps of 8 ms) or without a restart: `sudo sysctl debug.wexblsteps=16`. `debug.wexblms` sets the delay (1 to 50 ms) |
| WhateverXe 0.9.0 | [`WhateverXe-fairplay.patch`](../../patches/WhateverXe-fairplay.patch) | on top of `blsmooth` | Local patch, using NootedGreen's method. With `-disablegfxfirmware`, Apple Music has no sound (FairPlay -15842, `ME not loaded`, upstream #48). The patch puts `hwgva-id` = `Mac-0000000000000000` in the device tree root and changes the `board-id` string that AppleGVA reads in the dyld shared cache to `hwgva-id`, so FairPlay takes the software path. **On by default** when `-disablegfxfirmware` is set. `-wexnohwgvaid` turns it off, `-wexhwgvaid` forces it on. Check it with `sysctl debug.wexgvapatched`. It has a [side effect on HEVC decoding](KNOWN-ISSUES.md#apple-music-has-no-sound) |
| WhateverXe 0.9.0 | [`WhateverXe-noccs.patch`](../../patches/WhateverXe-noccs.patch) | on top of `fairplay` | Port of skmaiti2050's commit `bd5940e` (upstream #163). `-wex-noccs` turns off the Compute Command Streamer. It does **not** prevent the GPU hang from `mediaanalysisd` ([KNOWN-ISSUES.md](KNOWN-ISSUES.md#gpu-hang-while-the-laptop-is-idle)). It stays because this 0.9.0 build was tested with the flag |
| VoodooRMI 1.4.3 | [`VoodooRMI-dwt.patch`](../../patches/VoodooRMI-dwt.patch) | `VoodooSMBus/VoodooRMI@83868f0` | Disable-while-typing in the style of libinput. Touches that **start** within 200 ms of a key press (500 ms while typing continuously) are ignored, so they do not become taps or cursor movement. Modifiers, Tab, Caps Lock, the F keys and the arrows do not trigger it. A touch is released if it started after the last key press and moves more than 1.5% of the trackpad's width. Boot arguments: `-rmidwtoff` (off), `rmidwt1=<ms>`, `rmidwt2=<ms>`, `rmidwtmove=<per mille of the width>` |
| VoodooGPIO 1.2 | [`VoodooGPIO-tigerlakelp-start.patch`](../../patches/VoodooGPIO-tigerlakelp-start.patch) | `VoodooI2C/VoodooGPIO@717ab2a` | Fixes the Tiger Lake-LP `start()`, so that it works on the `INTC1055` pin controller (Alder Lake-P) |

I ran this WhateverXe 0.9.0 build on my laptop from 15 to 22 December 2026. Upstream's tests: 231 passed, 0 failed. Metal, Apple Music and waking with the lid work. There was one GPU restart in that time (21 December).

## SMCDellDDV

A **read-only** VirtualSMC plugin. It reads the fan speed and temperature sensors from Dell's "DDV" WMI method (`\_SB.AMWV.WMDV`) and publishes them as SMC keys (`F0Ac`, `TA0P`, `TA1P`, `TMA1`, `TZ0C`, `TZ1C`). It never writes fan controls.

- It has its own workloop. On a shared one, the ACPI reads (85 to 200 ms) make the I2C trackpad jump.
- The first poll waits 60 seconds after boot, so that it does not collide with Wi-Fi starting up.
- `-ddvoff` turns the kext off, `-ddvdbg` turns on its debug log.

To build it: `DEPS=/path/to/deps zsh src/SMCDellDDV/build.sh`. The `DEPS` folder must contain `MacKernelSDK/`, `Lilu/` and `VirtualSMC/`.

## DellThermalMode

Switches the same four modes as **Thermal Management** in the BIOS: Optimized, Cool, Quiet and Performance. It calls Dell's SMBIOS interface (`\_SB.AMW0.WMBA`, class 17, select 19), as `dell-pc` does on Linux. It sets a mode, not a fan speed.

- It does nothing until root asks for a mode, so it is safe to leave in the EFI if you do not use it.
- [`tools/kipas`](../../tools/kipas) contains the service and the menu bar app that use it ([setup](POST-INSTALL.md#8-fan-mode-optional)).
- I have only run it together with XeGfx so far, not with the WhateverXe setup in this repo. It does not touch the graphics driver.

To build it: `DEPS=/path/to/deps zsh src/DellThermalMode/build.sh`. The `DEPS` folder must contain `MacKernelSDK/`.

## Not included

- **BtIdle**: a private port that lets Intel USB Bluetooth suspend when idle (saves about 0.75 W). I do not distribute it because its source has no licence. Everything else works without it.
- Kexts that were disabled in my config (AppleALC, WhateverGreen, NootedGreen, itlwm and others).
