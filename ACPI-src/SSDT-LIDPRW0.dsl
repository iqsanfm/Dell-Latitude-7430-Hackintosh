/*
 * SSDT-LIDPRW0 — Dell Latitude 7430: lid membangunkan dari Deep Idle (S0ixStandby).
 * Pola upstream S0ixStandby docs/PBTN-PRW0.md (Dell G15 5530: PRW0 untuk lid; Latitude 3420: PBTN).
 * LID0._PRW firmware = PPRW() -> GPE 0x18 (acpi-wake-gpe 24), tidak di-arm macOS saat Deep Idle
 * (tes 2026-12-08: "Wake GPEs armed during halt" = 0x69, 0x6d; buka lid -> EC GPE 0x6e ter-latch tapi CPU tak bangun).
 * PRW0 = paket wake S0 yang dibaca AppleACPIPlatform (acpi-wake-s0-gpe): EC GPE 0x6E, S3.
 * _PRW firmware tidak diubah. OS lain tidak membaca PRW0.
 */
DefinitionBlock ("", "SSDT", 2, "DELL", "LIDPRW0", 0x00000001)
{
    External (\_SB.LID0, DeviceObj)

    Scope (\_SB.LID0)
    {
        Name (PRW0, Package (0x02) { 0x6E, 0x03 })
    }
}
