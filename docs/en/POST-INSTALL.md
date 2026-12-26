# After installation

## 1. SMBIOS

`PlatformInfo > Generic` is empty in this repo. Fill it with your own data:

1. Run [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS) and generate an SMBIOS for **`MacBookPro16,2`**.
2. Put it in `EFI/OC/config.plist`:

   | Key | Value |
   | --- | --- |
   | `SystemSerialNumber` | Serial from GenSMBIOS |
   | `MLB` | Board serial from GenSMBIOS |
   | `SystemUUID` | UUID from GenSMBIOS |
   | `ROM` | 6 bytes. The safest choice is the MAC address of your Wi-Fi (`en0`) without the colons |

3. Check the serial at [checkcoverage.apple.com](https://checkcoverage.apple.com). The right answer is that it is **not valid**. If it belongs to a real Mac, generate another one.

> [!CAUTION]
> Never commit or upload a `config.plist` that contains your SMBIOS.

## 2. Graphics: WhateverXe Graphics

Apple's graphics driver for Iris Xe is **not in the EFI**. It comes as a package:

1. Boot macOS with this EFI. You get a picture, but no acceleration yet.
2. Download the latest `.pkg` from [b00t0x/WhateverXe-Graphics](https://github.com/b00t0x/WhateverXe-Graphics/releases), install it and restart.
3. Check that `kmutil showloaded | grep -i TGL` lists `AppleIntelTGLCompat`, `AppleIntelTGLGraphics` and `AppleIntelTGLGraphicsFramebuffer`.

## 3. Audio: VoodooHDA

This setup does not use AppleALC. Audio runs on **VoodooHDA 3.6.8** in `/Library/Extensions`:

```sh
sudo cp -R VoodooHDA.kext /Library/Extensions/
sudo chown -R root:wheel /Library/Extensions/VoodooHDA.kext
sudo kmutil install --update-all
```

Then allow it in **System Settings → Privacy & Security** and restart.

## 4. Wi-Fi watchdog at boot

ForbiddenItlwm sometimes fails to start its firmware at boot (an upstream bug: `SSM_EVENT_FW_LOADED` never arrives), and Wi-Fi only works after you turn it off and on. [`tools/wifi-boot`](../../tools/wifi-boot) installs a LaunchDaemon that runs once per boot. It waits up to 240 seconds for that event. If the event does not arrive, it turns Wi-Fi off and on, at most twice.

```sh
cd tools/wifi-boot
sudo zsh pasang.sh     # install
sudo zsh copot.sh      # remove
```

The log is `/var/log/xe-wifi-boot.log`, and diagnostic snapshots go to `/var/log/xe-wifi-boot/`.

## 5. Power management

Sleep (Deep Idle) has passed a whole-night test ([SLEEP.md](SLEEP.md)):

```sh
sudo pmset -a disablesleep 0
sudo pmset -a hibernatemode 0 standby 0 powernap 0 tcpkeepalive 0
```

If sleep causes trouble on your laptop, turn it off with `sudo pmset -a disablesleep 1`. The screen still turns off by itself (`displaysleep`) and when you close the lid, and S0ixStandby keeps idle power low.

## 6. Background photo analysis

`mediaanalysisd` and `photoanalysisd` can hang the GPU while the laptop is idle. Turn both off. The commands and the side effects are in [KNOWN-ISSUES.md](KNOWN-ISSUES.md#gpu-hang-while-the-laptop-is-idle).

## 7. SIP

`csr-active-config` is set to `EF0F0000` (SIP partly disabled). Change it if you want SIP to be stricter. WhateverXe itself needs at least `03080000`.
