# ACPI

The `.dsl` source of every SSDT is in [`ACPI-src/`](../../ACPI-src), decompiled from the `.aml` files in the EFI.

## SSDTs (`ACPI > Add`)

| File | What it does |
| --- | --- |
| `MaLd0n.aml` | Patched DSDT from Olarila for the Latitude 7430. It replaces the original DSDT completely, so it **only suits a BIOS with the same DSDT** (tested on BIOS 1.41.0) |
| `SSDT-PLUG-ALT.aml` | Creates `Processor` objects for CPUs that the BIOS declares as `ACPI0007`, so that XCPM works |
| `SSDT-USB-Reset.aml` | Turns `RHUB` off under Darwin (`_STA = 0`), so that USBToolBox manages the ports |
| `SSDT-GPI0.aml` | Enables the `GPI0` GPIO controller for VoodooI2C. Needs the `_STA → XSTA` rename |
| `SSDT-XOSI.aml` | Emulates `_OSI("Windows 20xx")` under Darwin, which enables I2C and the trackpad |
| `SSDT-XPS-I2C.aml` | Redefines `I2C0`/`I2C1` and the `TPD0`/`TPL0` devices for VoodooI2C |
| `SSDT-DEEPIDLE.aml` | Makes `LPS0` and `LXEN` return `One`, so that S0ixStandby can enter Deep Idle |
| `SSDT-LIDPRW0.aml` | Adds `PRW0` (EC GPE `0x6E`) to `\_SB.LID0`, so that opening the lid wakes the laptop from Deep Idle (see below) |

## Patches (`ACPI > Patch`)

| Comment | What it does |
| --- | --- |
| GPI0 `_STA` to `XSTA` | For SSDT-GPI0 (DSDT only) |
| OSID to XSID | Must be applied **before** the `_OSI` rename |
| `_OSI` to `XOSI` | For SSDT-XOSI |
| I2C0/I2C1 `_ADR` to `XADR` | For SSDT-XPS-I2C |
| TPL0/TPD0 `_INI` to `XINI`, `_CRS` to `XCRS` | For SSDT-XPS-I2C |

## Path of a lid event (reference)

If lid events stop arriving, check the **Lid Switch** BIOS option first ([BIOS.md](BIOS.md)). This is the path in the DSDT:

```
EC _Q66 → NEVT → EV3(3) → \_SB.BTNV → GFX0.GLID (SSDT6, OpRegion IGDM) → Notify(LID0, 0x80)
```

No OpenCore patch touches this path.

## Waking from Deep Idle with the lid (`SSDT-LIDPRW0`)

The firmware's `_PRW` for `LID0` points to GPE `0x18` (`PPRW()`), which macOS does not arm in Deep Idle. Without this SSDT, closing the lid puts the laptop to sleep but opening it does not wake it: the EC GPE bit `0x6E` is latched, the CPU stays asleep, and you have to press the power button. Only GPEs `0x69` and `0x6D` are armed during the halt.

`SSDT-LIDPRW0` only adds a `PRW0` package, `{0x6E, 3}`. AppleACPIPlatform reads it as `acpi-wake-s0-gpe` (`110`) and then arms EC GPE `0x6E` in Deep Idle. The original `_PRW` is unchanged, and other operating systems do not read `PRW0`. The approach is the same as in S0ixStandby's [`docs/PBTN-PRW0.md`](https://github.com/labrouss/S0ixStandby/blob/main/docs/PBTN-PRW0.md). To check it after booting:

```sh
ioreg -rd1 -n LID0 | grep acpi-wake      # must show "acpi-wake-s0-gpe" = 110
```
