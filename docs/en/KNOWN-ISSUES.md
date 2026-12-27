# Known issues

## GPU hang while the laptop is idle

**Symptom:** the screen does not come back after you leave the laptop alone, or macOS restarts by itself. The log repeats `GPURestartSkipped`, followed by a *userspace watchdog timeout* panic from WindowServer.

**Cause:** `mediaanalysisd` analyses photos and images on the GPU while the Mac is idle, and that work hangs the GPU. The same case is reported in [WhateverXe #293](https://github.com/b00t0x/WhateverXe/issues/293), with no fix as of 26 December 2026. `-wex-noccs` does not prevent it.

**Fix:** turn the analysis off. The setting survives a restart.

```sh
for s in mediaanalysisd photoanalysisd; do
  launchctl disable gui/$(id -u)/com.apple.$s
  launchctl bootout gui/$(id -u)/com.apple.$s
done
```

`bootout` prints an error when the service is not running, which is harmless. Photos then stops recognising faces and grouping pictures. To turn it back on, replace `disable` with `enable`, remove the `bootout` line and restart.

## Wi-Fi does not start after boot

**Symptom:** Wi-Fi does not scan or connect after a boot. It works again after you turn it off and on in Control Center.

**Cause:** a ForbiddenItlwm bug (upstream issue #20). The firmware is not *ALIVE* when the interface is enabled, so `SCAN_MANAGER` stops.

**Fix:** install [`tools/wifi-boot`](../../tools/wifi-boot) ([POST-INSTALL.md](POST-INSTALL.md#4-wi-fi-watchdog-at-boot)).

## Slow Wi-Fi (download far below upload)

**Symptom:** uploads are normal, but downloads reach only tens of Mbps while another OS on the same laptop gets hundreds.

**Cause:** the `-itlawdlcoexmulti` mode makes the firmware split radio time between the AWDL channel and the router's channel.

**Fix:** remove `-itlawdlcoexmulti`, turn the mode off with `-itlawdlnocoexmulti`, and add `itlwm_he=1` for Wi-Fi 6. The config in this repo already does this. Measurements are in [BOOT-ARGS.md](BOOT-ARGS.md#wi-fi-speed).

## Apple Music has no sound

**Symptom:** an Apple Music stream appears to play, but there is no sound, or it stops before it starts. The log has `Gen75IntelGVAGetDriverParameter: ME not loaded` and FairPlay code `-15842`. Other audio is fine.

**Cause:** `-disablegfxfirmware` (required by WhateverXe on Alder Lake-P) disables the hardware key path (ME), but AppleGVA still picks that path because the SMBIOS board-id is on its list. Upstream issue: WhateverXe #48.

**Fix:** the WhateverXe *fairplay* patch ([KEXTS.md](KEXTS.md#modified-kexts)), which is on by default here. Music then logs `GVA info: KE not supported` and `GOT KEY RESPONSE`. The problem returns if you replace WhateverXe with an upstream build that lacks the patch.

**Side effect:** while the patch is active, the second and later HEVC decoding sessions (HEIC photos, H.265 video) fail to use the GPU. `VTDecoderXPCService` logs `GVA error: error initializing gpu library` and `Error creating the physical accelerator`, and macOS switches to software decoding. Pictures and video still look right (tested with HEIC up to 8256×5504 and HEVC 1080p in Preview and QuickTime). `-wexnohwgvaid` removes the error, but Music goes silent again.

## Apple Music freezes the first time you open it

**Symptom:** the first time Music opens after a boot, it freezes for up to 30 seconds. After that it opens normally.

**Cause:** Music saves its account, and that save waits for `passd` (Wallet). When `passd` starts, it looks for Apple's Secure Enclave service (AppleSSE) for 30 seconds, and this laptop does not have one. The log repeats `AppleSSE service not found, retrying...`, and then `accountsd` reports `Daemon save took 30.55`.

**Fix:** install [`tools/passd-awal`](../../tools/passd-awal). It starts `passd` once at login, so the wait happens in the background.

```sh
cd tools/passd-awal
zsh pasang.sh     # install, without sudo
zsh copot.sh      # remove
```

In the first boot with the fix, the account saves after opening Music took 0.04 seconds at most. The wait ended about 2 minutes after the boot, so Music may still freeze if you open it earlier than that. I have not tested that case.

## macOS update: the small (delta) update fails

**Symptom:** an update from System Settings fails with `MSU_ERR_FILESYSTEM_DOESNT_VERIFY` and `'/usr/sbin/bluetoothd' don't match bom`. macOS then offers the full update (about 18 GB).

**Cause:** BlueToolFixup and BTLEAdvFixup patch `bluetoothd` in memory through Lilu, so the updater's file check does not match its file list (BOM). The disk is still sealed and nothing is damaged.

**Fix:** use the full update. It worked from 26.7.1 to 26.7.3. The laptop restarts several times. Choose **macOS Installer** in the OpenCore picker for as long as that entry appears. BTLEAdvFixup's authors suggest booting once without `-btleadv` before an update. I have not tested that.

## Login screen freezes on the first boot after a macOS update

**Symptom:** on the first boot after the installer finishes, the login screen stops responding. The log repeats `IOAccelDisplayPipe::transaction_wait_gated Timeout ... last VBL was ... ago` and `GPURestartSkipped`, then WindowServer hits a watchdog timeout.

**Fix:** wait about 2 minutes. If it is still frozen, hold the power button and start again. The next boot is normal. I have only seen this on the first boot after the macOS Installer stage (twice), never on an ordinary boot.

## Long sleep on the charger is not tested

With WhateverXe and the `csb-resync` patch, sleep passed a whole night on battery. On the charger it has only been tested for 5 minutes. If the laptop hangs or wakes by itself while it charges with the lid closed, turn sleep off with `sudo pmset -a disablesleep 1`. Results are in [SLEEP.md](SLEEP.md).

## Wi-Fi reconnects about a minute after waking

**Better since ForbiddenItlwm 0.7.0 beta.3:** in the tests of 8 December 2026, Wi-Fi had an IP address 0 to 10 seconds after waking.

Before that (alpha.4 with WhateverXe 0.8.5), ForbiddenItlwm reported the interface as *OFF* for about 20 seconds and reconnected by itself within 40 to 60 seconds. If you still see this, wait, or turn Wi-Fi off and on in Control Center.

## macOS does not notice the lid

The **Lid Switch** BIOS option is disabled. Enable it. The SSDTs and kexts are not the cause.

## Package C-states stay at 0%, high power use

The **C-States Control** BIOS option is disabled. With it enabled, idle package C-states reach 86 to 89%.

## Keyboard dead in the BIOS or picker after a restart

Fixed by the VoodooPS2 *shutfix* patch ([KEXTS.md](KEXTS.md#modified-kexts)). If it returns after you replace VoodooPS2 with an upstream build, apply the patch again. Restarting from Linux does not cause it.

## The trackpad cursor jumps

SMCDellDDV's ACPI polling caused this while it used a shared workloop. SMCDellDDV 1.0.5 and later have their own. If the jumps return, test with `-ddvoff`.

## Corrupted internal EFI partition

On this laptop the EFI partition is shared with a Linux boot loader (limine). Once, after an `fsck`, kext files had turned into `FSCK0000.000`, which caused a kernel panic and a dead keyboard and trackpad. Check with `sudo fsck_msdos -n /dev/diskXsY` before and after you copy an EFI, and keep a backup on a USB stick.

## Sequoia on an external SSD panics with "nvme Command timeout Identify"

This happens when macOS 15 boots from another disk while the internal SK hynix NVMe is installed. The fix is to block `com.apple.iokit.IONVMeFamily` in `Kernel > Block` (Strategy `Disable`) **for kernel 24.x only**. This config does not have the block because it is meant for Tahoe only.

## No acceleration after a restart with a USB-C hub

**Symptom:** after a **restart** with a USB-C hub (to HDMI) plugged in, macOS runs on the fallback display driver: 7 MB of VRAM and no Metal. The built-in HDMI port is not affected.

**Cause:** not confirmed. The Type-C port may still be in DisplayPort mode from the previous boot, so WhateverXe's framebuffer does not start. WhateverXe issue #32 reports something similar on ADL-H.

**Fix:** **shut down** and start again instead of restarting. Starting from off with the hub plugged in works, and so does plugging it in once the desktop is up. WhateverXe 0.9.0 fixes booting with a USB-C display, but I have not repeated this case on that version.
