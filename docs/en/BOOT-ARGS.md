# Boot arguments

The value of `boot-args` in `config.plist` (NVRAM `7C436110-AB2A-4BBB-A880-FE41995C9F82`):

```
-allow3d -disablegfxfirmware npci=0x2000 -s0ixnogpureset -btleadv -itlawdlcoexprobe -itlawdliface -itlawdlnativeup -itlawdlcoexrx -itlawdlcoextx -itlawdlcoexdata -itlawdlmitx -itlawdlelicit -itlawdlcaps -itlawdlsvcmerge -itlawdlawsync itlawdlintcoal=4 -itlawdlcoexbatx -itlawdlcoexpeerpause -itlawdlcoexbatrace itlawdltxqueue=4096 -btleadvbeta -igfxdvmt hcpower=4,2 itlwm_he=1 -itlawdlnocoexmulti -wex-s0-csb-resync -wex-noccs
```

## Graphics (WhateverXe)

| Flag | What it does |
| --- | --- |
| `-allow3d` | Required by WhateverXe: enables 3D acceleration |
| `-disablegfxfirmware` | Required by WhateverXe: does not load the GuC firmware |
| `-igfxdvmt` | The BIOS fixes DVMT at 60 MB, so stolen memory is patched through `DeviceProperties` |
| `-wexnohwgvaid` | Not set. Turns off the [`WhateverXe-fairplay`](../../patches/WhateverXe-fairplay.patch) patch, which is on by default with `-disablegfxfirmware` and gives Apple Music its sound. `-wexhwgvaid` forces the patch on |
| `-wex-s0-csb-resync` | Needs the [`WhateverXe-csb-resync`](../../patches/WhateverXe-csb-resync.patch) patch. Keeps the GPU's CSB state across a wake from Deep Idle (see [SLEEP.md](SLEEP.md)) |
| `-wex-noccs` | Needs the [`WhateverXe-noccs`](../../patches/WhateverXe-noccs.patch) patch. Turns off the Compute Command Streamer. It does not prevent the [GPU hang from `mediaanalysisd`](KNOWN-ISSUES.md#gpu-hang-while-the-laptop-is-idle) |

## System

| Flag | What it does |
| --- | --- |
| `npci=0x2000` | Prevents a hang during PCI configuration |
| `hcpower=4,2` | IntelHybridCores: mode 4 on battery, mode 2 on the charger. The optional [fan service](POST-INSTALL.md#8-fan-mode-optional) changes this to 4 on both |

## S0ixStandby

| Flag | What it does |
| --- | --- |
| `-s0ixnogpureset` | Never resets the iGPU on a wake from Deep Idle |

## Bluetooth LE and AirDrop (ForbiddenItlwm)

These flags are ForbiddenItlwm's **official tested set, except `-itlawdlcoexmulti`, which I left out on purpose** (see below). Without them AirDrop is off and ForbiddenItlwm behaves like plain AirportItlwm. Each flag is explained in ForbiddenItlwm's `docs/BOOT-FLAGS.md`.

| Flag | Summary |
| --- | --- |
| `-btleadv`, `-btleadvbeta` | Turn on BTLEAdvFixup, also on macOS versions not yet marked as compatible |
| `-itlawdlcoexprobe`, `-itlawdliface`, `-itlawdlnativeup` | Create the AWDL listener and the `awdl0` interface |
| `-itlawdlcoexrx`, `-itlawdlcoextx`, `-itlawdlcoexdata` | Receive and send AWDL frames on their own channel |
| `-itlawdlmitx`, `-itlawdlelicit`, `-itlawdlcaps`, `-itlawdlsvcmerge`, `-itlawdlawsync` | AWDL announcements, so that an iPhone sees the Mac |
| `-itlawdlcoexbatx`, `-itlawdlcoexpeerpause`, `-itlawdlcoexbatrace` | Block Ack and aggregation (Mac to iPhone speed) |
| `itlawdlintcoal=4`, `itlawdltxqueue=4096` | Latency and size of the `awdl0` send queue |

## Wi-Fi speed

| Flag | What it does |
| --- | --- |
| `itlwm_he=1` | Turns on 802.11ax (Wi-Fi 6) in ForbiddenItlwm. Off by default |

**`-itlawdlcoexmulti` is not used.** This mode has been **on by default** since ForbiddenItlwm 0.7.0-alpha.2, so it has to be turned off with `-itlawdlnocoexmulti`. It keeps an AWDL listener on its own channel (ch149, for example), and the firmware splits radio time between that channel and the router's. Frames from the router are lost while the radio is on the AWDL channel, so downloads slow down. Google speed test on 5 GHz (router on ch161, 80 MHz):

| Configuration | Download | Upload |
| --- | --- | --- |
| With `-itlawdlcoexmulti` (and `itlwm_he=1`) | 28 to 80 Mbps | 172 to 215 Mbps |
| Without `-itlawdlcoexmulti` (and `itlwm_he=1`) | 345 Mbps | 348 Mbps |
| For comparison: Linux on the same laptop | 396 Mbps | 312 Mbps |

`sudo ifconfig awdl0 down` does **not** help, because the listener is in the firmware. The side effect of leaving the mode off is that AirDrop may show up less often or run slower. If AirDrop matters more to you than speed, put the flag back.

About `itlwm_he=1`: ForbiddenItlwm's documentation says Wi-Fi can drop when AirDrop starts on some cards (AX201). Remove the flag if that happens to you.

## Debug flags (optional, not in the config)

I used these while debugging this laptop. Add them only when you need them.

| Flag | What it does |
| --- | --- |
| `-v` | Verbose (text) boot |
| `keepsyms=1` | Kernel symbols in panic reports |
| `debug=0x100` | Does not reboot right after a panic, so that you can read the message |
| `io=0x800` | Panics when a driver times out in `setPowerState`. The report names the driver |
| `-s0ixdbg` | Detailed S0ixStandby log |
| `-itllog` | ForbiddenItlwm's internal log in ioreg (`ITLAWDLLog`, hex). **It can contain network addresses**, so check it before you share it |
| `-ddvdbg` | SMCDellDDV debug log |
