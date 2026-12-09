# OrangeFox Recovery for Nothing CMF Phone 2 Pro (Galaga)

Unofficial OrangeFox 14.1 recovery for the Nothing CMF Phone 2 Pro (`Galaga`, model `A001`, MediaTek MT6878). The device has no recovery partition, so recovery is packed into `vendor_boot` while the stock platform fragment is kept for normal boot.

## Device specifications

| | |
|---|---|
| SoC | MediaTek Dimensity 7300 Pro (MT6878) |
| CPU | 4 x 2.5 GHz Cortex-A78 + 4 x 2.0 GHz Cortex-A55 |
| GPU | Mali-G615 MC2 |
| RAM / storage | 8 GB / 128-256 GB, microSD (hybrid SIM slot) |
| Display | 1080 x 2392, 6.77 in, 60/120 Hz |
| Battery | 5000 mAh |
| Shipped | Android 15, NothingOS 3.2 |
| Current | Android 16, NothingOS 4.1, `B4.1-261028-1604` |
| Vendor | Android 14, SDK 34 |

## 📌 Status

Almost everything works (UI/touch, decrypt, backup/restore, ADB/MTP/sideload, microSD/USB OTG). Still needs thorough testing before flashing ROMs.

## ⚡ Flash

Recovery ships as the `recovery` fragment of `vendor_boot`. The zip and the image use the same basename, and only the extension differs.

### ADB sideload (zip)

Use this when recovery is already installed and booted.

```bash
adb reboot recovery
adb sideload OrangeFox-R12.0_1-Unofficial-Galaga.zip
```

### Fastboot (img)

Use this to install or replace recovery from the bootloader. The bootloader must be unlocked.

```bash
adb reboot bootloader
fastboot flash vendor_boot OrangeFox-R12.0_1-Unofficial-Galaga.img
fastboot reboot recovery
```

## 📝 Notes

- Before flashing a ROM, wipe `super` (or do the required clean flash flow); otherwise sideloading can fail.
- Only safe slot images are exposed. Firmware and identity partitions are intentionally not listed.
- `FRP` appears only in Wipe > Advanced Wipe (no backup, no flash) and maps to `/dev/block/by-name/frp`.
- Keep `/metadata` on f2fs and never reformat the Trustonic SFS.
- The AVB footer is a zero-salt test footer; unlocked bootloaders warn and continue.
- Vibration is a known OrangeFox 14.1 issue.

## ❓ FAQ

**Q: Do I need to wipe `super` before flashing a ROM?**
A: Yes. Do a proper `super` wipe/clean flash flow before flashing/sideloading a ROM, otherwise sideloading can fail.

**Q: Should I back up NT / critical partitions?**
A: Yes, always. Keep a backup of Nothing NT/NTPI firmware and critical partitions (`nvram`, `nvcfg`, `nvdata`, `persist`, `proinfo`, etc.) in case of brick or device issues.

**Q: Device shows "Press Power Button To Boot" and won't boot normally?**
A: Boot to fastboot and run `fastboot oem cdms fix` (or the equivalent CDMS fix command for your bootloader), then reboot.

## Credits

- OrangeFox Recovery Project and TeamWin
- Nothing for the kernel source and firmware
