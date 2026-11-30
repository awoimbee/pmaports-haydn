# MR: Xiaomi Mi 11i (haydn) → device/testing

Branch: `xiaomi-haydn-testing` (2 signed commits on top of `main` @ `a11a5c1`)

```
5d6275f90 linux-postmarketos-qcom-sm8350: unarchive and update to 7.3.0
615693600 device-xiaomi-haydn: new device (Xiaomi Mi 11i)
```

Target category: **testing** (`device/testing/device-xiaomi-haydn`).

## Why the kernel package is unarchived here

`device/archived/linux-postmarketos-qcom-sm8350` was not archived because of
anything specific to SM8350. On 2026-06-21 the treewide **"archive
unmaintained packages"** sweep (MR 8883) archived *every* package with an
empty `maintainer=` field — 3003 files in that one commit:

```
grep -L '^maintainer="[^"]\+"$' device/{main,community,testing,downstream}/*/APKBUILD \
  | ... sed -i "1s;^;# Archived: unmaintained\n;" ... && mv {} device/archived/
```

The package was added back in 2022 (MR 2459, together with
`soc-qcom-sm8350`) for an SM8350 port that never got a device package merged,
so it ended up with neither a maintainer nor a consumer.

Adopting it back is the intended undo of that sweep, and it is a hard
requirement here: `device-xiaomi-haydn` depends on it, so the device cannot
build without it. It also gets retargeted from the abandoned
`gitlab.com/sm8350-mainline` 6.7 fork to the maintained postMarketOS SM8250
fork, on its `7.3.0` branch. Shared `linux-postmarketos-qcom-<soc>` packages
are the normal shape for mainline Qualcomm devices (`qcom-sm8250` has 2
consumers, `qcom-sc7280` has 4), so this is not a device-specific kernel being
smuggled in.

The fork has no `sm8250-7.3.0` tag yet (only `sm8250-7.2.0`), so the source
pins the branch head as a commit and `builddir` follows the archive's
`linux-$_commit` directory — the same pattern `linux-postmarketos-gs101` uses.

## MR title

```
device-xiaomi-haydn: new device (Xiaomi Mi 11i)
```

## MR description

```markdown
### Device

Xiaomi Mi 11i (`haydn`), SM8350, 1080x2400 120 Hz, mainline kernel.

### What works

- display (EA8079, 120 Hz, DSC) and focaltech touchscreen
- **Wi-Fi**: WCN6851 on PCIe0 through ath11k; scans 2.4 and 5 GHz and
  associates (5 GHz, ch 64, verified)
- Bluetooth (WCN6851 over UART18), LE + BR/EDR + WBS
- audio: WCD938x + 2x CS35L41 over SoundWire/LPASS, headset jack
- haptics: new PM8350B HV-haptics driver (`drivers/input/misc/pm8350b-haptics.c`,
  input force-feedback, direct-play LRA drive), enabled by the HAP520 block's
  SDAM/PBS hBoost control
- USB-C (role switch, FSA4480), battery and charging via ADSP battmgr
- camera flash LED (PM8350C controller: torch, strobe, no fault reported)
- thermal (34 zones), sensors remoteproc (SLPI), GPU (freedreno/a660)
- boots to phosh with USB networking

### ALSA UCM

`alsa-ucm-conf-xiaomi-haydn` describes the three card devices: Speaker
(primary MI2S → the two CS35L41), Headphones (WCD938x HPHL/HPHR) and Mic
(VA macro / LPASS DMIC). It also installs the `conf.d/sm8250` hook for the
"Xiaomi Mi 11i" card name.

### Known issues

- **cameras**: mainline has no `camcc-sm8350`, no CAMSS tables for SM8350 and
  no drivers for the sensors; this is upstream work, not a device-tree job.
- **modem**: `qcom_scm_pas_auth_and_reset()` returns -EINVAL for the MPSS.
  Carveout, PAS id, split image and metadata were verified against the
  vendor partition; this looks like a TrustZone attestation problem and
  needs vendor information.
- **NFC** (NXP SN100): `neard` enumerates `nfc0`, the device package ships the
  missing systemd unit and the IRQ is fixed, but the chip does not ACK I2C /
  NCI yet (reference clock or firmware).
- **microphone**: the WCD938x TX SoundWire slave does not initialise, which
  blocks the TX-macro DMICs and the analog mic; VA-macro DMIC capture works
  at the DSP level but the mics are not wired there.

### Boot image

This device takes the kernel from `boot` and the DTB + cmdline + initramfs
from `vendor_boot`, so `deviceinfo_header_version="3"` is set. `boot-deploy`
(`create_bootimg()`) already handles that layout: with header version 3 it
calls `mkbootimg --vendor_boot … --dtb … --vendor_ramdisk … --vendor_cmdline
…` and emits both `boot.img` and `vendor_boot.img`, and `pmbootstrap` flashes
the latter to `deviceinfo_flash_fastboot_partition_vendor_boot` (default
`vendor_boot`). The `deviceinfo_bootimg_custom_args` offsets are accepted by
`mkbootimg` for header v3 (only `--second` is rejected for v3+).

Because of that the device depends on `android-tools` rather than on the
`mkbootimg` virtual: for header v3/v4 `boot-deploy` invokes the modern
`mkbootimg` binary, and the `mkbootimg` virtual can resolve to
`mkbootimg-osm0sis`, which installs `mkbootimg-osm0sis` (no `mkbootimg`
command) and cannot build header v3 images. `device-google-oriole` (header v4)
takes the same dependency.

### A/B slots

The device depends on `soc-qcom-qbootctl` so that `qbootctl` and its
`qbootctl-systemd` unit are installed; the base systemd preset enables
`qbootctl.service`, which runs `qbootctl -m` on every boot. Qualcomm ABL keeps
the slot state in the GPT attribute flags of `boot_a`/`boot_b` rather than in
`misc`, and without marking the slot successful every boot burns one of the
bootloader's retries until it falls back to slot `b` and drops to fastboot.

### Firmware

Not included: the vendor blobs cannot be redistributed. They have to be
extracted from the stock MIUI fastboot image (`vendor_boot`/`vendor` images)
into `/lib/firmware`:

```
qcom/sm8350/xiaomi/haydn/          adsp, slpi, ipa_fws, modem, *.jsn
ath11k/WCN6855/hw2.0/              amss.bin, m3.bin, board-2.bin, regdb.bin
qca/                               hpbtfw10.tlv, hpnv10.bin
```

`board-2.bin` is generated from the vendor BDF (`bd_k11gl_2.elf`) with the
board-name keys ath11k looks up for this device.

### Kernel notes

The package tracks the postmarketOS SM8250 fork's `7.3.0` branch, pinned by
commit. The fifteen patches are device bring-up fixes; several are candidates
for upstream:

- `hci_qca`: propagate `-EPROBE_DEFER` from `devm_pwrseq_get()`
- `ath11k`: accept the WCN6851-class parts (`TCSR_SOC_HW_VERSION` 0x0110)
  and keep `num_vdevs = 3` for their original firmware
- `pwrseq-qcom-wcn`: optional runtime WLAN rail voltages
- `pinctrl-sm8250-lpass-lpi`: an SM8350 variant with the third SoundWire TX
  lane on LPI gpio14
- new `pm8350b-haptics` input driver
- `nxp-nci`: do not latch a hard fault from a cold-mode interrupt
- `sm8250` machine driver: drive the CS35L41 amplifiers on the tertiary MI2S
  (they are not on the primary bus) and program their PLL from SCLK
- `q6afe`: keep the LPASS core hardware-vote client handle so unvotes work
- `qcom_battmgr`: accept the SM8350 TTF/TTE payload and always complete the
  request (fixes the 5 s `time_to_full_avg` timeouts and the shutdown delay)

The patches were rebased from `sm8250-7.2.0` to 7.3.0, which needed two changes
in the remoteproc patch (7.3.0 moved PAS behind the generic `qcom_pas` layer and
dropped the `mem_region` argument of `qcom_mdt_pas_load()`), and the kernel
config was regenerated with `make olddefconfig` for 7.3.0.
```

## Checklist before pushing

- [x] packages materialised as real directories (no symlinks into a dev tree)
- [x] `maintainer` set, `pkgrel=0` for both new packages
- [x] `pmbootstrap checksum` run for both packages
- [x] deviceinfo validates against `deviceinfo_schema.toml` (27 vars, 0 unknown)
- [x] `pmbootstrap build --force linux-postmarketos-qcom-sm8350` → 7.3.0-r0
- [x] `pmbootstrap build --force device-xiaomi-haydn` → 1-r0
- [x] kernel flashed and verified on the device (display, touch, audio, Wi-Fi,
      battery, BT, adsp/slpi, IPA, NFC, flash LED)
- [x] commits signed (`git log --format='%G?'` → `G`)
- [x] pushed: `awoimbee/pmaports-haydn` (GitHub), branch `xiaomi-haydn-testing`
- [x] `pmbootstrap install --single-partition` end-to-end (rootfs + boot.img +
      vendor_boot.img, 2026-11-29, kernel 7.3.0-r0)
- [ ] CI passes (apkbuild-lint / dint / build)

## Notes for the reviewer

The two commits mirror the pmaports commit convention (one per package) and
the kernel move is detected as a rename of the config file, so the diff for
`device/archived/...` is a clean move to `device/testing/...`.
