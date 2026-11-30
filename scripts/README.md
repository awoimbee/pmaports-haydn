# scripts (as used during the bring-up)

These are kept verbatim for reference. Two caveats:

* Scripts other than `build-vendor-boot.sh` contain **absolute paths from the
  session** (`/home/arthur/...`, `/mnt/c/Users/Arthur/...`) because that is how
  they were run. Adjust paths if you re-run them.
* `build-vendor-boot.sh` is the supported, path-independent entry point and was
  verified to reproduce `images/vendor_boot/haydn-vendor_boot-v3-final.img`
  byte-for-byte from `dts/` + `initramfs/`.

## What each one did

Image assembly (WSL):

| Script | Purpose |
|---|---|
| `build-vendor-boot.sh` | supported build: DTS → DTB → vendor_boot v3 |
| `mk-vendor-full.py` | assembles header + vendor_ramdisk + DTB, patches cmdline |
| `patch-vendor-cmdline.py` | in-place cmdline patch of a v3 vendor_boot |
| `mk-vendor-dtb.py` | earlier variant: replace DTB only (same-size DTB) |
| `mk-acm.sh`, `mk-qup.sh`, `mk-final.sh`, `mk-nopinread.sh`, `mk-maxdbg.sh`, `mk-dyndbg*.sh` | per-iteration image builds (progression of fixes) |
| `build-dtb.sh`, `dts-final.sh`, `chk-dtb.sh` | DTS edits + DTB compile/verify helpers |
| `repack-initramfs.sh` | unpack/edit/repack the pmOS initramfs (adds USB gadget ids) |

Diagnostics of the phone firmware (WSL):

| Script | Purpose |
|---|---|
| `dump-stock-dtbs.sh`, `list-overlays.sh`, `check-ovl.sh` | extract/decompile stock DTBs from `vendor_boot_a` / `dtbo_a`; found "Haydn … SM8350" overlay |
| `show-tlmm.sh` | dump the stock `pinctrl@f100000` node |
| `abl-strings.sh`, `dtbo-info.sh`, `hash-stock.sh` | ABL/DTBO inspection helpers |
| `find-uart-pages.sh`, `render-sch.sh`, `find-j6101.sh` | schematic search helpers |
| `crop-pcb.sh`, `crop-pcb2.sh`, `make-marks.sh`, `mark-r7303.sh`, `contact-empty.sh` | PCB layout crops / test-point marking |

Recovery:

| Script | Purpose |
|---|---|
| `restore-test.sh` | restore stock `dtbo_a` + `vendor_boot_a` |
| `restore-stock.sh` | full stock restore from the dump |

Windows (`../windows/`):

| Script | Purpose |
|---|---|
| `flash-and-boot.ps1` | flash `vendor_boot_a` + `fastboot boot` (path independent) |
| `telnet-cmd.ps1` | **primary shell channel**: run a command / command file over `telnet 172.16.42.1` |
| `serve-file.ps1` | serve a directory over HTTP on usb0 (plain TcpListener; `HttpListener` needs admin) |
| `serve-file-exact.ps1` | serve exactly one file on any URL (no filename parsing) |
| `deploy.ps1` | **one command**: serve → wget → sha256 → `dd` to `boot_a`/`vendor_boot_a` → readback verify → reboot → wait for shell |
| `watch-log.ps1` | stream `cat /dev/kmsg` to a log file over USB, flushed per read |
| `serial-capture-retry.ps1` | UART capture that reopens the port if the CH343 resets |
| `serial-read.ps1`, `serial-info.ps1`, `serial-loopback.ps1`, `list-serial-procs.ps1` | UART helpers |
| `uart-cmd.ps1` | one-shot command over the phone's ACM COM port |
| `uart-sh.ps1` | send a command file over the ACM COM port |
| `bind-ncm.ps1` | attempt to force-bind `usbncm.inf` (kept for reference) |
