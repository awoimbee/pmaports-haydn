# Flashing the phosh image (runbook)

Images built 2026-11-29 with `pmbootstrap install --single-partition`
(UI `phosh`, kernel `linux-postmarketos-qcom-sm8350` 7.3.0-r0):

| File | Contents | Size |
|---|---|---|
| `images/pmos/boot.img` | kernel + empty ramdisk (Android v3) | 16.8 MiB |
| `images/pmos/vendor_boot.img` | initramfs + haydn DTB + cmdline (v3, stock-style addresses `0x8000/0x1000000/0x1f00000`) | 13.6 MiB |
| `images/pmos/xiaomi-haydn.img` | ext4 rootfs, label `pmOS_root`, UUID `9cdf2586-f9da-46b7-a07c-e854a0962cf7` | 3093 MiB |

Checksums: `images/pmos/SHA256SUMS`. Verify before flashing. The same set
without `panic=5` (`vendor_boot-safe.img`) and the kernel/modules used for the
in-place 7.3.0 update are in the same directory.

### Last in-place kernel update (2026-11-30 00:19)

`boot-new.img` (2026-11-30 00:19, sha256 `efd98b28…`) and
`vendor_boot-safe.img` (same timestamp) were flashed to `boot_a` /
`vendor_boot_a` together with `modules.tar.gz`. If that kernel does not come
up, recover without reflashing the rootfs:

```sh
# previous known-good kernel (2026-11-29 22:57) and matching DTB
fastboot flash boot images/pmos/boot.img
fastboot flash vendor_boot images/pmos/vendor_boot.img
fastboot set_active a
```

The phone was unplugged / unreachable right after that flash, so it is
unverified; treat `boot.img` above as the fallback.

Target partitions (never touch anything else):

| Partition | Node | Size |
|---|---|---|
| `boot_a` | `/dev/sde12` | 96 MiB |
| `vendor_boot_a` | `/dev/sde23` | 48 MiB |
| `userdata` | `/dev/sda34` | 112.7 GiB |

**Writing `userdata` destroys the Android user data. The owner approved this
target; still confirm before the write.**

## Pre-flight (from the running mainline shell)

```sh
grep -E 'sda34|sde12|sde23' /proc/partitions
blockdev --getsize64 /dev/sda34    # must print 121007757312
```

`dd`/`fastboot` must only ever target those three nodes/names.

## Path A — no key combo (preferred while the board is loose)

1. Test the new kernel/initramfs first (no rootfs touched yet):

   ```powershell
   cd C:\Users\Arthur\Documents\haydn-pma
   .\scripts\windows\deploy.ps1 -Kind vendor_boot -Image .\images\pmos\vendor_boot.img -NoReboot
   .\scripts\windows\deploy.ps1 -Kind boot        -Image .\images\pmos\boot.img
   ```

   The phone reboots into the new initramfs. It cannot find `pmOS_root` yet,
   so it drops to the debug shell (USB ACM / 172.16.42.1).

2. Sanity-check from that shell:

   ```sh
   uname -r                       # 7.3.0
   zcat /proc/config.gz | grep -E 'FOCALTECH|EA8079|SPI_QCOM_GENI'
   cat /sys/class/drm/card0-DSI-1/status    # connected
   ```

3. Serve the rootfs image on the Windows side:

   ```powershell
   .\scripts\windows\serve-file-exact.ps1 -File .\images\pmos\xiaomi-haydn.img -MaxRequests 2
   ```

4. On the phone, stream it straight into `userdata` (no 3 GB temp file):

   ```sh
   wget -q -O - http://172.16.42.2:8000/root | dd of=/dev/sda34 bs=1048576 conv=fsync
   sync
   ```

   (BusyBox `wget -O -` writes to stdout. If that ever fails, fall back to
   fastboot — a 3 GB temp file in the initramfs is not a good idea.)

5. Verify on the phone, **before rebooting**: hash exactly the image length
   from the partition and compare with `SHA256SUMS`:

   ```sh
   SIZE=3228565504            # stat -c %s images/pmos/xiaomi-haydn.img
   head -c $SIZE /dev/sda34 | sha256sum
   ```

   If it does not match, repeat step 4 (the partition is not usable until it
   does).

6. `reboot`.

## Path B — fastboot (needs Power + Vol-Down; press the board)

```powershell
fastboot devices
fastboot flash userdata      .\images\pmos\xiaomi-haydn.img
fastboot flash boot_a        .\images\pmos\boot.img
fastboot flash vendor_boot_a .\images\pmos\vendor_boot.img
fastboot reboot
```

Do **not** run `fastboot -w`, `fastboot erase`, or touch `vbmeta`/`dtbo`;
they are already in a working state.

## First boot

Expect the Xiaomi logo, the kernel log, then phosh's greeter/lock screen.

```sh
ssh user@172.16.42.1        # password: the dummy one set at install time
```

Checks:

```sh
systemctl status greetd phosh
dmesg | grep -i -E 'ea8079|focaltech|dsi|dpu'
zcat /proc/config.gz | grep -E 'FOCALTECH|EA8079'   # both =y
libinput debug-events                                # touch
grim /tmp/shot.png                                   # compositor draws
```

The rootfs is fixed at 3 GiB inside a 112.7 GiB partition; grow it once
everything works:

```sh
sudo resize2fs /dev/sda34
```

## Recovery

* If the new **kernel** does not boot (no USB, black screen): Power+Vol-Down →
  fastboot, then re-flash the last known-good pair from `images/`
  (`haydn-boot-display.img` + `haydn-vendor_boot-display.img`).

* **Slot flip after a crash (seen 2026-11-29).** `panic=5` makes a crashing
  kernel reboot, which decrements the bootloader's slot retry counter; with
  A/B enabled the bootloader then marks slot `a` unbootable and silently boots
  slot `b` (stock Android), which shows a corrupted boot splash and drops to
  fastboot. Symptoms in `fastboot getvar all`:

  ```
  current-slot:b
  slot-unbootable:a:yes
  slot-successful:a:no
  slot-retry-count:a:0
  ```

* **The counter drains on ordinary reboots — fixed in the device package.**
  The state lives in the GPT attribute flags of `boot_a`/`boot_b` (not in the
  `misc` block: Qualcomm's ABL does not use AOSP's `bootloader_control`). pmOS
  never marked the slot "successful", so every boot consumed one retry; after
  ~7 reboots the bootloader flips to slot `b` and you land in fastboot even
  though nothing is wrong.

  `device-xiaomi-haydn` now depends on `soc-qcom-qbootctl`, which pulls
  `qbootctl` plus the `qbootctl-systemd` subpackage; the base systemd preset
  enables `qbootctl.service` (`qbootctl -m`), so each successful boot sets
  `Successful: 1` on the active slot:

  ```
  $ qbootctl
  Current slot: _a
  SLOT _a:
          Active      : 1
          Successful  : 1
          Bootable    : 1
  ```

  Before this, nothing in the image installed `qbootctl` at all, so the slot
  was never marked.

  If it has already flipped, one command fixes it without a reflash:

  ```
  fastboot set_active a
  ```

  It resets `slot-retry-count:a` to 7 and clears `slot-unbootable:a`.

  Fix (writes only slot metadata, no partition contents):

  ```powershell
  fastboot set_active a          # clears unbootable, restores retry-count:a=7
  fastboot flash boot_a        images\pmos\boot-new.img
  fastboot flash vendor_boot_a images\pmos\vendor_boot-new.img
  fastboot reboot
  ```

  To avoid the loop entirely, flash `images/pmos/vendor_boot-safe.img`, which
  is the same image with `panic=5` removed from the cmdline: a panic then
  hangs instead of rebooting, and a plain power cycle returns to slot `a`.

* If the kernel boots but phosh fails: SSH or the USB ACM console is still
  there; `journalctl -b`, `systemctl status greetd`.
* Never reflash `vbmeta_a`, `dtbo_a`, or any firmware/bootloader partition.
