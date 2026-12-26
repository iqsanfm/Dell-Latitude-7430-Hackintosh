# BIOS settings (Dell Latitude 7430, BIOS 1.41.0)

Press **F2** at the Dell logo to enter the BIOS. **F12** opens the one-time boot menu.

## Required

| Menu | Option | Value | Why |
| --- | --- | --- | --- |
| Boot Configuration | Secure Boot | **Disabled** | OpenCore is not signed |
| Storage | SATA/NVMe Operation | **AHCI/NVMe** (not RAID/VMD) | macOS does not recognise Intel VMD |
| Performance | C-States Control | **Enabled** | When disabled, MSR 0xE2 keeps the CPU in C0/C1 and package C-states stay at 0%, which drains the battery |
| Power | Lid Switch | **Enabled** | When disabled, macOS gets no lid events at all |
| Pre-boot Behavior | Fastboot | **Thorough** | Fully initialises USB and the keyboard at every boot |

## Notes

- **DVMT Pre-Allocated** cannot be changed on this laptop (fixed at 60 MB). The config therefore uses `-igfxdvmt` with `framebuffer-patch-enable` and `framebuffer-stolenmem` in `DeviceProperties`, as the WhateverXe guide describes.
- **CFG Lock** stays locked. The config uses the `AppleXcpmCfgLock = true` quirk.
- Check the table again after a **BIOS update** or a **CMOS reset**. I have found Lid Switch and C-States Control disabled before, and the symptoms look like driver bugs.
