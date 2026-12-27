# Dell Latitude 7430 Hackintosh

**English** | [Bahasa Indonesia](README.id.md)

OpenCore EFI for the Dell Latitude 7430 (Core i7-1265U, Iris Xe) on macOS Tahoe 26.7.3. Graphics acceleration, Wi-Fi, Bluetooth, sleep and external displays work.

I used this setup as my daily EFI, then removed my serial numbers and the debug leftovers before uploading it. Since 26 December 2026 my own laptop has been testing another graphics driver, [XeGfx](docs/en/XEGFX.md). The EFI in this repo stays on WhateverXe because HDMI does not work with XeGfx yet.

> [!WARNING]
> The SMBIOS fields in `config.plist` are empty. [Generate your own](docs/en/POST-INSTALL.md#1-smbios) before the first boot.

## What works

| Feature | Status | Notes |
| --- | --- | --- |
| Graphics (Metal 2) | Works | Needs the WhateverXe Graphics package, installed [after macOS](docs/en/POST-INSTALL.md#2-graphics-whateverxe-graphics) |
| HDMI and USB-C to HDMI | Works | 1080p next to the built-in screen. [Do not restart with a USB-C hub plugged in](docs/en/KNOWN-ISSUES.md#no-acceleration-after-a-restart-with-a-usb-c-hub) |
| Brightness and its keys | Works | |
| Wi-Fi | Works | Wi-Fi 6, about 345 Mbps on 5 GHz. Sometimes [needs a nudge at boot](docs/en/KNOWN-ISSUES.md#wi-fi-does-not-start-after-boot) |
| Bluetooth, AirDrop | Works | |
| Speakers, headphones, microphone | Works | VoodooHDA, [installed in macOS](docs/en/POST-INSTALL.md#3-audio-voodoohda) and not part of the EFI |
| Apple Music | Works | Needs the *fairplay* patch, already in this EFI. The first launch after a boot can [freeze for 30 seconds](docs/en/KNOWN-ISSUES.md#apple-music-freezes-the-first-time-you-open-it) without a small fix |
| Trackpad and gestures | Works | Ignores accidental touches while you type |
| Keyboard | Works | |
| Webcam | Works | |
| Battery, temperatures, fan speed | Works | Fan speed comes from SMCDellDDV, a kext written for this laptop |
| Fan mode | Works | Optimized, Cool, Quiet or Performance, switched from macOS. Can follow the charger. [Optional setup](docs/en/POST-INSTALL.md#8-fan-mode-optional) |
| Sleep | Works | Close the lid to sleep, open it to wake. One night on battery used about 1.5% per hour. [Test results](docs/en/SLEEP.md) |
| Restart and shut down | Works | |
| Background photo analysis | Turn it off | `mediaanalysisd` can [hang the GPU](docs/en/KNOWN-ISSUES.md#gpu-hang-while-the-laptop-is-idle) |

## Hardware

| | |
| --- | --- |
| Model | Dell Latitude 7430, BIOS 1.41.0 |
| CPU | Intel Core i7-1265U, 2 P-cores and 8 E-cores |
| GPU | Intel Iris Xe (`8086:46A8`) |
| Memory | 32 GB |
| Display | 14", 1920×1080 |
| SSD | SK hynix NVMe, 512 GB |
| Wi-Fi and Bluetooth | Intel AX211 |
| SMBIOS | `MacBookPro16,2` |

The EFI replaces the whole DSDT with one made for this model, tested on BIOS 1.41.0. Do not use it as is on another laptop. Check [docs/en/ACPI.md](docs/en/ACPI.md) if your BIOS version is different.

## Main versions

| | |
| --- | --- |
| macOS | Tahoe 26.7.3 (25G342) |
| OpenCore | 1.0.8 |
| WhateverXe | 0.9.0 with four [patches](docs/en/KEXTS.md#modified-kexts) |
| ForbiddenItlwm | 0.7.0-beta.4 |
| S0ixStandby | 0.6.29 |

See [docs/en/KEXTS.md](docs/en/KEXTS.md) for every kext, its version and its source.

## Installation

1. Set up the BIOS as described in [docs/en/BIOS.md](docs/en/BIOS.md).
2. Generate an SMBIOS and put it in `EFI/OC/config.plist` ([how to](docs/en/POST-INSTALL.md#1-smbios)).
3. Copy the `EFI` folder to the EFI partition of a USB stick. Press F12 at startup and boot from the stick.
4. When that works, copy the folder to the EFI partition of the internal SSD.
5. Follow [docs/en/POST-INSTALL.md](docs/en/POST-INSTALL.md) for graphics, audio, Wi-Fi and sleep.

Keep a USB stick with a working EFI and macOS Recovery. If the internal EFI breaks, press F12 and boot from the stick.

## Documentation

| Page | What it covers |
| --- | --- |
| [BIOS](docs/en/BIOS.md) | Required BIOS settings |
| [After installation](docs/en/POST-INSTALL.md) | SMBIOS, graphics package, audio, Wi-Fi, power settings |
| [Known issues](docs/en/KNOWN-ISSUES.md) | Symptoms, causes and fixes |
| [Sleep](docs/en/SLEEP.md) | How it works, and test results |
| [XeGfx](docs/en/XEGFX.md) | The experimental graphics driver: results, limits, how to switch |
| [Kexts](docs/en/KEXTS.md) | Versions, sources, patches |
| [Boot arguments](docs/en/BOOT-ARGS.md) | What each one does |
| [ACPI](docs/en/ACPI.md) | SSDTs and patches |

## Repository layout

```
EFI/                   Copy this to the EFI partition
ACPI-src/              Source of the SSDTs
patches/               Changes made to other people's kexts
src/SMCDellDDV/        Source of the fan and temperature kext
src/DellThermalMode/   Source of the fan mode kext
tools/wifi-boot/       Restarts Wi-Fi when it fails at boot
tools/kipas/           Fan and CPU mode menu bar app, with a fan service
tools/passd-awal/      Stops Music freezing the first time it opens
docs/                  Documentation in Indonesian, English in docs/en/
```

## Credits

This EFI depends on work by acidanthera (OpenCore, Lilu, VirtualSMC, VoodooPS2), b00t0x (WhateverXe), retropineaple (ForbiddenItlwm), labrouss (S0ixStandby), rodgod-rr (IntelHybridCores, XeGfx), the VoodooI2C team, 1Revenger1 (VoodooRMI), zxystd (IntelBluetoothFirmware) and dhinakg (USBToolBox). Each kext keeps its author's licence. Links are in [docs/en/KEXTS.md](docs/en/KEXTS.md).
