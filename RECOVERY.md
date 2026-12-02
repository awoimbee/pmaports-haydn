# Phone recovery (Xiaomi Mi 11i / haydn)

If the phone stops answering on USB (`172.16.42.1`) and Wi-Fi after a bad
kernel/DTB, it is most likely hung during boot. The A/B bootloader does not
roll back a hang, so it has to be forced into fastboot by hand.

## Force fastboot

1. Unplug USB.
2. Hold **Volume Down** and **Power** for ~10-15 s until the screen shows
   `FASTBOOT` (or the bootloader menu). On this device, keep holding
   Power+Vol Down through the "unlocked" warning.
3. Plug USB back in.

## Check it is visible

From Windows:

```powershell
C:\Users\Arthur\Documents\haydn-pma\tools\platform-tools\fastboot.exe devices
```

It should print a serial number.

## Flash the known-good boot images

The images in `images/pmos/` were rebuilt from the last known-bootable tree
(8 iommus, CSIPHY lane fix included):

```powershell
$fb = 'C:\Users\Arthur\Documents\haydn-pma\tools\platform-tools\fastboot.exe'
$img = 'C:\Users\Arthur\Documents\haydn-pma\images\pmos'
& $fb flash boot_a        "$img\boot-new.img"
& $fb flash vendor_boot_a "$img\vendor_boot-safe.img"
& $fb reboot
```

(Only `boot_a`/`vendor_boot_a`/`userdata` are ever written; never touch
bootloader/firmware partitions.)

After it boots, the USB network comes back even if the kernel modules do not
match (USB gadget and display are built-in).  Install the matching modules
from the host with the usual `scripts/phone/install-730.sh` (it reads
`/tmp/modules.tar.gz` on the phone), or just re-run the deploy pipeline.

## What hangs the phone

- `iommus = <&apps_smmu 0x800 0x20>` on the CAMSS node made the phone hang on
  the following boot. The CAMSS node must keep the SM8250-style eight SID
  entries until the correct SM8350 SMMU mapping is known.
- Streaming with the SM8350 CSIPHY sequence and `data-lanes = <0 1>` on the
  CSIPHY endpoint makes the SoC hang during `VIDIOC_STREAMON`. The cause is
  not yet known; `CONFIG_MTD_BLOCK2MTD` + `CONFIG_MTD_OOPS` (kernel r6+) will
  log the next panic to the `oops` partition (`/dev/block/sda15`).

## Reading the oops log after the next crash

After r6:

```sh
# on the phone
cat /dev/mtd0 | strings | tail -100
# or dump the partition and read it from the host
dd if=/dev/block/sda15 of=/tmp/oops.bin
```
