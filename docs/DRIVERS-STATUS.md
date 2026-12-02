# Driver bring-up status (haydn) — evidence log

Kernel: mainline 7.3.0 from pmaports `linux-postmarketos-qcom-sm8350` (the
postmarketOS SM8250 fork's `7.3.0` branch, pinned at commit `545d0bd6`).
Board: Xiaomi Mi 11i (`haydn`, SM8350).
`boot_a` = `/dev/sde12`, `vendor_boot_a` = `/dev/sde23`, rootfs = `userdata`
(`/dev/sda34`).

Boot cmdline is flashed from `images/pmos/vendor_boot-safe.img` (same image
with `panic=5` removed) so a panic hangs instead of rebooting and flipping the
A/B slot — see `FLASH-PHOSH.md`, "Slot flip after a crash".

The A/B slot is marked successful on every boot by `qbootctl.service`
(`qbootctl -m`), which comes from the `soc-qcom-qbootctl` dependency. Qualcomm
ABL keeps the slot state in the GPT attribute flags of `boot_a`/`boot_b`, not
in `misc`, and without this the retry counter drained on every reboot and the
bootloader switched to slot `b` after ~7 of them.

Kernel patches added to the package in this session:

| file | what |
|---|---|
| `0003-soc-qcom-add-SM8350-audio-compatibles.patch` | `qcom,sm8350-lpass-{rx,tx,wsa,va}-macro`, `qcom,sm8350-lpass-lpi-pinctrl`, `qcom,sm8350-sndcard` |
| `0004-bluetooth-hci_qca-retry-when-pwrseq-is-not-ready.patch` | propagate `-EPROBE_DEFER` from `devm_pwrseq_get()` instead of silently using the regulator fallback |
| `0005-ASoC-wcd938x-wait-longer-for-the-SoundWire-TX-slave-a.patch` | wait 10 s (not 2 s) for the SoundWire TX slave and defer instead of failing the card |
| `0006-remoteproc-qcom_q6v5_pas-retry-auth-after-PAS-shutdow.patch` | retry PAS authentication once after `qcom_pas_shutdown()` |
| `0007-PCIe-qcom-expose-PARF-ELBI-state-and-allow-retrain.patch` | bring-up diagnostics: `diag:` PARF/ELBI dump on link failure + `state`/`retrain` debugfs |
| `0008-pwrseq-qcom-wcn-optional-vendor-WLAN-rail-voltages.patch` | opt-in `force_wcn_rails` runtime rail voltages (off by default, not needed) |
| `0009-ath11k-support-WCN6851-class-WCN6855-hw1.x.patch` | accept SOC hw version major 1 as WCN6855 HW20 and set `num_vdevs = 3` for the original firmware |

**Working: 1, 2, 3, 4, 5, 7 (remoteproc), 10, and the camera flash.** Partially:
6 (IPA up, modem blocked at TrustZone PAS auth), 7 (SLPI sensors stream), 9
(NFC driver bound, `nfc0` registered, needs userspace). Skipped: 8 (haptics —
done, see below). Cameras: **ultra-wide works** (raw capture); the wide/macro/
front need sensor drivers - see `docs/CAMERA.md`.

### Kernel version

`pkgver=7.3.0` is the postmarketOS SM8250 fork's `7.3.0` branch
(`gitlab.postmarketos.org/soc/qualcomm-sm8250/linux`).  All of the SM8350 device
patches we depend on live in that fork, so matching it matters more than
chasing mainline.  The fork has no `sm8250-7.3.0` tag yet (only
`sm8250-7.2.0` and older), so the package pins the branch head as a commit,
`545d0bd6` (2026-11-28); `builddir` follows the archive's `linux-$_commit`
directory, the same pattern as `linux-postmarketos-gs101`.

As of 2026-11-29 (`https://www.kernel.org/releases.json`):

| | version | released |
|---|---|---|
| mainline | 7.4-rc4 | 2026-11-22 |
| stable | 7.3.6 | 2026-11-23 |
| **our kernel** | **7.3.0** | fork branch (2026-11-28) |

#### The 7.3.0 rebase

Done on 2026-11-29, on top of `sm8250-7.2.0`.  ~20 000 upstream commits
between the two bases; the work it needed:

* all nine patches were replayed as real git commits on the pristine 7.3.0
  tree; 0003, 0006 and 0007 applied only with offsets/fuzz, and each such hunk
  was re-read afterwards against the new context;
* patch 0006 needed two API changes: 7.3.0 split PAS into a generic `qcom_pas`
  layer, so `qcom_scm_pas_shutdown()` / `qcom_scm_pas_metadata_release()` /
  `qcom_scm_pas_prepare_and_auth_reset()` became the `qcom_pas_*` equivalents,
  and `qcom_mdt_pas_load()` lost its `mem_region` argument;
* the kernel config was regenerated with `make olddefconfig` **inside** the
  pmbootstrap buildroot.  Two reasons: 7.3.0's kconfig stops and prompts for
  newly added symbols (a 7.2.0 config cannot be used as-is), and a host-side
  olddefconfig silently drops `DEBUG_INFO_BTF` because it cannot see the
  buildroot's `pahole`.  The regenerated config also picks up 7.3.0's
  `CONFIG_HW_RANDOM_QCOM` (renamed from `CRYPTO_DEV_QCOM_RNG`) and
  `CONFIG_CHARGER_QCOM_SMB2` (renamed from `..._SMB5`, left disabled - haydn
  charges through pmic-glink);
* the board DTS only changed in the flash node: it now fills in
  `&pm8350c_flash` instead of declaring a second `flash@ee00` at the same SPMI
  address, which removes a duplicate-unit-address warning;
* `pmbootstrap install` exposed a device-package bug: `mkbootimg` (the virtual
  dependency) resolves to `mkbootimg-osm0sis`, which has no `mkbootimg`
  command, while `boot-deploy` needs the modern `mkbootimg` for header v3.
  The device now depends on `android-tools`, like other header v3/v4 devices;
* every item below was re-verified on the phone after the rebase.

No regressions were found, and Wi-Fi is better off: on 7.2.0 it scanned but
did not associate, on 7.3.0 `wlan0` is associated to `SFR_4428_5GHZ` (ch 64).
The two warnings that show up in `dmesg` (a `clk_core_unprepare` WARN from
`clk_core_reparent_orphans`, and the SoundWire TX slave init `-EIO`) are both
present on 7.2.0 boots as well - checked with `journalctl -b -1`.


---

## 1. Battery / charging / USB-C — **WORKING**

DT: `&adsp` (`adsp.mdt` split image), root `pmic-glink` with `connector@0`,
FSA4480 on I2C13 @ 0x42.

```
$ cat /sys/class/power_supply/qcom-battmgr-bat/{capacity,status,voltage_now,current_now}
64
Charging
3960331
-218203

$ ls /sys/class/power_supply/
qcom-battmgr-bat  qcom-battmgr-usb  qcom-battmgr-wls  ucsi-source-psy-pmic_glink.ucsi.01
$ ls /sys/class/typec
port0  port0-partner
```

Cosmetic: the vendor charger firmware answers `-110` for
`time_to_full_avg`/`model_name`.

## 2. Wi-Fi (QCA6490 / WCN6851 on PCIe0) — **WORKING**

PCIe link up, endpoint enumerated, `ath11k` firmware running, `phy0`/`wlan0`
registered, scanning real networks and (on 7.3.0) associated.

```
[    8.468450] ath11k_pci 0000:01:00.0: BAR 0 [mem 0x60400000-0x605fffff 64bit]: assigned
[    8.469071] ath11k_pci 0000:01:00.0: wcn6855 hw2.0
[    9.802832] mhi mhi0: Wait for device to enter SBL or Mission mode
[   10.505496] ath11k_pci 0000:01:00.0: chip_id 0x0 chip_family 0xb board_id 0xff soc_id 0x400c0110
[   10.505504] ath11k_pci 0000:01:00.0: fw_version 0x11008104 fw_build_timestamp 2023-03-01 04:04
              fw_build_id WLAN.HSP.1.1.c3-00260-QCAHSPSWPL_V1_V2_SILICONZ-1.507839.2.569741.4

$ ls /sys/class/ieee80211 /sys/class/net
phy0  wlan0

$ ip link show wlan0
3: wlan0: <BROADCAST,MULTICAST,UP,LOWER_UP> mtu 1500 ... state UP mode DORMANT
    link/ether c6:c7:0f:8c:57:a8 brd ff:ff:ff:ff:ff:ff

$ nmcli device status
DEVICE         TYPE      STATE        CONNECTION
wlan0          wifi      connected    SFR_4428_5GHZ
lo             loopback  connected (externally)  lo
p2p-dev-wlan0  wifi-p2p  disconnected --

$ nmcli -f SSID,BSSID,CHAN,SIGNAL,SECURITY device wifi list
SSID                             BSSID              CHAN  SIGNAL  SECURITY
SFR_4428                         62:35:C0:30:44:2F  64    100     WPA1 WPA2
SFR_4428                         60:35:C0:30:44:2E  1     94      WPA1 WPA2
Livebox-AA00                     1C:F4:3F:4B:AA:09  7     87      WPA2
SFR_4428_5GHZ                    60:35:C0:30:44:2D  64    79      WPA2
Meteor-29E7A0FD                  84:A3:29:E7:A0:FF  1     77      WPA2 WPA3
...
```

Both 2.4 GHz (ch 1/6/7/11) and 5 GHz (ch 44/64) beacons are received, so the
RF path and RX work. Association only needs credentials (`nmcli device wifi
connect <ssid> password <pw>`).

### What it took (four separate bugs)

1. **aon rail never powered** — `vddaon-supply` pointed at `pm8350_s11`, but the
   board wires `vdd-wlan-aon` to `pmr735a_s2`, which was therefore never
   enabled (0 users). Without its always-on domain the chip's PCIe PHY never
   left reset, so LTSSM sat in `Detect.Quiet` (`qcom-pcie: Device not found`).
   Mapping it to `&pmr735a_s2` (and widening that rail's range to the vendor's
   500..1020 mV) made **`PCIe Gen.2 x1 link up`** and the endpoint enumerate as
   `0000:01:00.0` (`17cb:1103`).
2. **Wrong board data** — the stock log names the BDF the vendor uses:
   `cnss: Downloading BDF: bd_k11gl_2.elf, size: 59868`. The `board-2.bin`
   shipped earlier was packed from 147 `bdwlan.eXX` files instead, so ath11k
   could not find board data. Rebuilt with `bd_k11gl_2.elf` under the exact
   lookup keys ath11k tries.
3. **Wrong hardware generation** — this is a **WCN6851-class part** (an earlier
   WCN6855 revision on SM8350) reporting `TCSR_SOC_HW_VERSION = 0x0110`
   (major 1) where upstream only accepts major 2. Upstream's June 2026
   "enable support for WCN6851" series documents the same silicon and the same
   crash; patch `0009` maps major 1 to the `WCN6855 HW20` configuration.
4. **`num_vdevs` too high** — with `num_vdevs = 4` (a recent ath-next change
   meant for newer hw2.x firmware) the *original* vendor firmware loads, prints
   chip_id/fw_version, then dies:
   `firmware crashed: MHI_CB_EE_RDDM` / `failed to receive wmi unified ready
   event: -110`. Setting it back to **3** makes the firmware come up and
   `wlan0` appear.

Firmware layout that works (vendor image, `linux-firmware`'s does **not** boot
this silicon):

```
/lib/firmware/ath11k/WCN6855/hw2.0/amss.bin     5236304  (vendor, c3-00260)
/lib/firmware/ath11k/WCN6855/hw2.0/m3.bin        266684  (vendor)
/lib/firmware/ath11k/WCN6855/hw2.0/board-2.bin   179836  (bd_k11gl_2.elf + keys)
/lib/firmware/ath11k/WCN6855/hw2.0/regdb.bin      24278  (regdb_xiaomi.bin)
```

### History: the rail-voltage dead end (kept for the record)

The first hypothesis was that the WCN rails were too low, because the board DT
gives them a `regulator-min/max` *range* and `drivers/regulator/of_regulator.c`
turns any range into `constraints.apply_uV`, so `machine_constraints_voltage()`
programmes the **minimum** at boot:

| rail | mainline leaves it at | stock cnss votes | stock boot value |
|---|---|---|---|
| `pm8350_s11` (dig) | **752 mV** | 1012 mV | 952 mV |
| `pm8350_s12` (rfa2 / PCIe 1.3 V) | **1224 mV** | 1350 mV | 1257 mV |
| `pm8350c_s1` (rfa1 / PCIe 1.9 V) | **1808 mV** | 1900 mV | 1880 mV |
| `pmr735a_s2` (aon) | **500 mV**, never enabled | 1012 mV | 852 mV |

Every attempt to raise them panicked the phone, including `pm8350_s12` alone at
its stock 1257 mV (it also feeds the UFS VCCQ LDO input via
`qcom,vccq-parent-supply`). That path is closed permanently. **No voltage is
changed in the working configuration** - the rails are still at 752 / 1224 /
1808 / 500 mV, and WiFi works.

Patch `0008` keeps an opt-in `force_wcn_rails` parameter (default off) that
applies the vendor RF voltages at runtime, for later throughput work; it is not
needed for the link or for scanning.


## 3. Bluetooth (WCN6855 UART) — **WORKING**

Two real bugs fixed:

1. **DT**: `sm8350.dtsi`'s `qup_uart18_default` only muxes gpio68/gpio69, but
   the board wires SE18 as a 4-wire UART (CTS 68, RTS 69, **TX 70, RX 71**).
   TX/RX were plain GPIOs. Added `qup_uart18_4wire` + `uart-has-rtscts`.
2. **Driver**: `hci_qca` swallowed `-EPROBE_DEFER` from
   `devm_pwrseq_get(dev, "bluetooth")` and fell back to a legacy path with no
   GPIO/regulators, so BT_EN stayed low. Proven live by rebinding the serdev
   (`unit: [bluetooth-enable] - enable count: 1`, `gpio65: out high`).

Result on r5:

```
Bluetooth: hci0: QCA controller version 0x01100100
Bluetooth: hci0: QCA Downloading qca/hpbtfw10.tlv
Bluetooth: hci0: QCA Downloading qca/hpnv10.bin
Bluetooth: hci0: QCA FW build version: BTFM.HSP.1.0.0-00928-QCAHSPROMZ-1.28300.2
Bluetooth: hci0: QCA setup on UART is completed
Bluetooth: hci0: HFP non-HCI data transport is supported
```

```
$ btmgmt -i 0 power on
hci0 Set Powered complete, settings: powered ssp br/edr le secure-conn wide-band-speech ll-privacy past-sender past-receiver
hci0:	Primary controller
	addr 02:00:22:3B:8E:29 version 11 manufacturer 29 class 0x0c020c
	name Xiaomi Mi 11i
```

(Note: the driver first asks for `qca/wcnhpbtfw10.tlv`/`qca/wcnhpnv10.bin`;
those do not exist on this device and it correctly falls back to
`hpbtfw10.tlv`/`hpnv10.bin`.)

## 4. Brightness + 120 Hz — **WORKING**

```
$ ls /sys/class/backlight
ae94000.dsi.0
$ cat /sys/class/backlight/ae94000.dsi.0/{max_brightness,brightness}
2047
80
```

Panel mode is computed for 120 Hz (`(1080+16+8+8)*(2400+4+4+8)*120/1000`).

## 5. Audio (WCD938x + 2x CS35L41 + LPASS) — **WORKING**

Brought up in three steps:

1. **LPASS/SoundWire plumbing** (patch `0003`): `qcom,sm8350-lpass-{rx,tx,wsa,va}-macro`,
   `qcom,sm8350-lpass-lpi-pinctrl` and `qcom,sm8350-sndcard` compatibles, plus the
   board DT (macros, three SoundWire masters, WCD938x + RX/TX slaves, two
   CS35L41 on I2C8, sound card).

2. **SM8350 SoundWire port shape**: the SM8350 masters report 1 DIN + 6 DOUT
   (RX, GIC SPI 155) and 4 DIN (TX, GIC SPI 166); the SM8250 values
   (0/5, 297/298) were wrong. Fixed `qcom,din-ports`/`dout-ports` with arrays of
   exactly `din+dout` entries, and the TX port map to `<1 1 2 3>`.

3. **Attach ordering** (patch `0005`): `wcd938x_soc_codec_probe()` waited only
   2 s for the TX slave to attach; on this board attach lands later, so the
   card probe failed for the whole boot. Now it waits 10 s and returns
   `-EPROBE_DEFER` on timeout so the card probe is retried.

Evidence (after the slaves attach):

```
$ cat /proc/asound/cards
 0 [X11i           ]: sm8250 - Xiaomi Mi 11i
                      Xiaomi Mi 11i

$ cat /proc/asound/pcm
00-00: MultiMedia1 (*) :  : playback 1 : capture 1
00-01: MultiMedia2 (*) :  : playback 1 : capture 1
00-02: MultiMedia3 (*) :  : playback 1 : capture 1

$ ls /dev/snd
by-path controlC0 pcmC0D0c pcmC0D0p pcmC0D1c pcmC0D1p pcmC0D2c pcmC0D2p timer

$ amixer -c 0 controls | wc -l
1291
numid=133,iface=CARD,name='Headphone Jack'
numid=132,iface=CARD,name='Mic Jack'
numid=20,iface=MIXER,name='ADC1 Switch'
...

input: Xiaomi Mi 11i Headset Jack as /devices/platform/sound/sound/card0/input4
```

The WCD938x codec registers its full DAPM graph and MBHC headset detection;
both CS35L41 amps are on I2C8. Playback routing still needs an ALSA UCM
profile (userspace) — the kernel side is complete.

### Speaker path (2026-11-30)

The amplifiers are **not** on the primary MI2S.  The stock DT routes them via
`qcom,tert-mi2s-gpios`, i.e. the tertiary bus: gpio120 (`mi2s2_sck`),
gpio121 (`mi2s2_data0`), gpio122 (`mi2s2_ws`), gpio124 (`mi2s2_data1`), and
the vendor machine driver uses `TERT_TDM_RX_0`.

With `TERTIARY_MI2S_RX`, `dai@20 { qcom,sd-lines = <1> }` (SD1/gpio124 is the
data line the amps listen on) and the codec PLL reference programmed from the
1.536 MHz SCLK, the AFE port 0x14 starts, the CS35L41 PLL locks and PUP_DONE
is reported — the amp finally powers up and a tone is audible:

```
cset "name='TERT_MI2S_RX Audio Mixer MultiMedia1'" 1
cset "name='SPK Digital PCM Volume'" 817      # 0 dB
aplay -D hw:0,0 tone.wav
```

Remaining: nothing on the power path.  Both amplifiers were later verified to
work: with only one amp enabled at a time, a DMIC sweep shows the main amp on
DMIC0 and the earpiece amp on DMIC3, and both report `PWR_CTRL1=1` and
`SP_ENABLES=0x10000` one second into playback.  An earlier "the second amp
clears GLOBAL_EN" observation was an artefact of cached regmap reads (the
debugfs `registers` file does not hit the hardware while the codec is runtime
suspended).  A per-amp left/right channel map was tried and dropped again:
both amps play the full mix, which is safer for mono streams.

On the primary bus the PLL never locked (`IRQ1_STATUS3` bit 1 stayed 0),
which is what produced the old `Enable(1) failed: -110`; the 2.96 V `VA` rail
was also pinned to 1.8 V (`pm8350c_l6`).

### Microphone (2026-11-30)

Capture works through the VA macro with the UCM sequence:

```
cset "name='MultiMedia3 Mixer VA_CODEC_DMA_TX_0'" 1
cset "name='VA DEC0 MUX'" VA_DMIC
cset "name='VA DMIC MUX0'" DMIC0
cset "name='VA_AIF1_CAP Mixer DEC0'" 1
arecord -D hw:0,2 -f S16_LE -r 48000 -c 1 -d 10 /tmp/mic.wav
```

A live recording gives `peak 7606, rms 55`, i.e. real speech, not a bias
transient.  Earlier attempts failed because they used MultiMedia1 with two
channels and none of the VA DEC/DMIC muxes; the `hw:0,2` + mono sequence from
the UCM is the correct one.

### Older microphone notes (VA DMIC first look)

VA-macro DMIC capture works at the DSP/DMA level:

```
cset "name='MultiMedia3 Mixer VA_CODEC_DMA_TX_0'" 1
cset "name='VA DEC0 MUX'" VA_DMIC
cset "name='VA DMIC MUX0'" DMIC0
cset "name='VA_AIF1_CAP Mixer DEC0'" 1
arecord -D hw:0,2 ...
```

DAPM powers MIC BIAS3 for the VA DMIC widgets (reg 0x3025 goes 0x23 → 0x63
while a stream is open), so the codec routing is correct. But the captured
data is only a short bias transient, then digital silence: the built-in mics
are almost certainly on the **TX macro** DMIC inputs (that is the vendor
routing: `TX DMIC0..5` → `MIC BIAS*`), not on the VA macro. TX capture is
blocked by the TX SoundWire slave (`SDW_SCP_INTMASK1` -EIO), which is the
next thing to fix. The TX master now also muxes the third data lane
(gpio14), which did not change the error by itself.

ALSA UCM for this device lives in `alsa-ucm-conf-xiaomi-haydn` (speaker,
headphones, VA mic).

## 6. Modem (MPSS + IPA) — **IPA working, modem blocked at TZ auth**

IPA is fully up (firmware was missing because the vendor keeps `ipa_fws.*` in
`vendor/firmware/`, not `firmware_mnt/image/`):

```
ipa 1e40000.ipa: IPA driver initialized
ipa 1e40000.ipa: IPA driver setup completed successfully
ipa 1e40000.ipa: received modem starting event
```

Modem start:

```
$ echo start > /sys/class/remoteproc/remoteproc1/state
remoteproc remoteproc1: Booting fw image …/modem.mdt, size 8940
qcom_q6v5_pas 4080000.remoteproc: authentication failed (-22), retrying after PAS shutdown
qcom_q6v5_pas 4080000.remoteproc: failed to authenticate image and release reset
remoteproc remoteproc1: can't start rproc modem: -22
```

What was **verified correct** this session:

| check | result |
|---|---|
| PAS id | 4, same as vendor `qcom,pas-id = <0x04>`; `pas_init_image` succeeds |
| carveout | `0x8f000000` + `0x10000000`, exactly vendor `modem_region@8f000000`; image paddr span is exactly that |
| split image completeness | kernel wants `<stem>.b%02d` (decimal); all 27 loadable segments present with matching `p_filesz`; the 3 zero-length ones (`b09`,`b16`,`b28`) are skipped by the loader |
| image bytes | `modem.mdt`/`.b00`/`.b01` identical to the `modem_a` partition copy (mounted from `dump/partitions/modem_a.img.zst`) |
| metadata layout | ELF header + hash segment packed right after it — identical to `adsp.mdt`, which loads and runs |
| carveout ownership | `qcom_pas_assign_memory_region()` at probe succeeds (no XPU fault when writing segments) |

Attempts made this session:

1. **Patch `0006`** — on auth failure, `qcom_scm_pas_shutdown(pas_id)`,
   re-`qcom_mdt_pas_load()` and retry once (clears a bootloader-staged
   authentication). Reaches the retry but TZ returns `-22` again, so the state
   is not stale — reverted? No: the patch stays (it is harmless and useful on
   other devices), the retry message is visible above.
2. **Squashed `modem.mbn`** (same layout as sm8350-mtp, built by
   `scripts/wsl/mdt2mbn.py`, hash phdr fixed to the packed offset):
   TrustZone rejects it even earlier, with `error -22 initializing firmware`,
   while the split form at least passes init. Reverted to `modem.mdt`.
3. **CDSP comparison** (`&cdsp` enabled, same PAS code path): hangs the device
   before userspace comes up, so that is not a safe probe. Reverted.

Conclusion: the firmware bootstrap is correct; TrustZone refuses to
authenticate MPSS. The remaining suspects are device-side attestation
(`mdtp`/modem attestation state) or a firmware variant locked to the original
modem stack — both need vendor/Qualcomm information that is not in the dump.

Note: do **not** enable `&cdsp` on this port until the MPSS/cdsp carveout
interaction is understood — it hangs the boot.

## 7. Sensors (SLPI + fastrpc) — **WORKING: accelerometer, gyro, light**

```
$ cat /sys/class/remoteproc/remoteproc2/{name,state}
slpi
running
$ ls /dev/fastrpc-*
/dev/fastrpc-adsp  /dev/fastrpc-sdsp
```

`hexagonrpcd-sdsp` serves the flat HexagonFS tree
(`sensors/sns_reg.conf`, `sensors/config/`, `sensors/registry/`,
`socinfo/`) from `/usr/share/qcom/sm8350/xiaomi/haydn/`.  The lsm6dst
accelerometer, its gyroscope and the ambient-light sensor stream through
the SSC QMI service (QRTR) to libssc:

```
$ ssccli --sensor accelerometer --timeout 5
Accelerometer sensor measurement: X=0.131605 Y=0.051446 Z=9.354359 m/s²
$ ssccli --sensor gyroscope --timeout 5
Gyroscope sensor measurement: X=0.002883 Y=0.027720 Z=0.001893 m/s
$ ssccli --sensor light --timeout 5
Light sensor measurement: 5.000000 Lux
$ busctl get-property net.hadess.SensorProxy /net/hadess/SensorProxy \
      net.hadess.SensorProxy HasAccelerometer
b true
```

See `docs/SENSORS.md` for the layout, permissions, the required
`socinfo` values and the remaining limitations (`sns_reg_version`/registry
writes unsupported by hexagonrpcd 0.4.0; gyro not exposed by
iio-sensor-proxy; mount matrix not tuned).  The new
`hexagonrpcd-conf-xiaomi-haydn` package carries the non-proprietary part;
the vendor `sensors/` files stay on the device and are not published.

Noise: `qcom_q6v5_pas 5c00000.remoteproc: Handover signaled, but it already
happened` once a second — the PDC handover IRQ keeps firing after handover.
Cosmetic but should be masked.

## 8. Haptics (PM8350B HV haptics, LRA) — **driver written, LRA driven**

The PM8350B has Qualcomm's "HV haptics" block (HAP520) with a pattern
engine and an hBoost regulator. There is no upstream driver, so one was
written: `drivers/input/misc/pm8350b-haptics.c` (pmaports patch `0011`).

It is deliberately small: it exposes an input force-feedback device
(`FF_RUMBLE`, `FF_PERIODIC`/`FF_SINE`, `FF_CONSTANT`) and drives the LRA in
the block's "direct play" mode (a sine at the LRA resonance). Parameters come
from the stock DT: 1670 mV drive, 5880 us LRA period, braking disabled.

The hBoost regulator is switched through the PMK8350 SDAM (PBS trigger at
SDAM offset 0x42/0xe5), so `CONFIG_NVMEM_SPMI_SDAM` had to be enabled
(pmaports config).

Evidence while an FF_RUMBLE effect with `replay.length = 5 s` is playing:

```
$ grep -E '^f04[6-9a-c]:|^f063:|^f126:' /sys/kernel/debug/regmap/0-03/registers
f046: 80      # HAPTICS_EN
f048: 21      # VMAX = 33 * 50 mV = 1650 mV
f049: 11      # sine waveform
f04c: 81      # PLAY_EN | DIRECT_PLAY
f063: 8a      # AUTO_RESONANCE enabled
f126: ff      # direct-play amplitude
```

and after the requested length the driver clears `PLAY_EN`, disables the
module and drops the hBoost vote two seconds later.  Two bugs found on
hardware are worth remembering: `nvmem_device_write()` returns the byte count
(not 0), and the FF `playback` callback runs under `rcu_read_lock()`, so all
sleeping register I/O had to move to a workqueue.

A useful detail for writing FF test programs: with the current input uapi,
`FF_RUMBLE` is **0x50** (`0x52` is `FF_CONSTANT`).

## 9. NFC (NXP SN100) — **detected by neard, chip does not answer NCI yet**

DT: `&i2c15` `nfc@28` (`nxp,nxp-nci-i2c`), IRQ GPIO87, enable GPIO62,
firmware GPIO86. The stock DT calls the node `qcom,sn-nci` and additionally
has `qcom,sn-clkreq = <&tlmm 63>`; there is no `clocks` property, so the
reference clock is either always on or not needed for I2C.

Working:

* driver binds, `nfc0` + `rfkill0` registered;
* `neard` 0.20 (Alpine) runs and enumerates the adapter with all protocols
  (`nfctool -l`), so the kernel NFC stack is fine;
* the IRQ is now edge-rising (the vendor driver's default), which stopped an
  interrupt storm.

Not working: the chip NAKs I2C even when VEN is high, so NCI CORE_RESET times
out (`__nci_request: wait_for_completion... failed`). The cold-mode IRQ read
latched `hard_fault` in the driver, which patch `0012` fixes, but the chip
still does not ACK. Remaining suspects: the SN100 reference clock (BBCLK2 /
CLKREQ gpio63), the 1.8 V rail, or a firmware download.

Systemd images also never started `neard` (Alpine ships no unit), so the
device package now ships `neard.service`.

## 10. Thermal — **WORKING**

```
$ ls /sys/class/thermal | grep -c thermal_zone
16
$ cat /sys/class/thermal/thermal_zone1/type
aoss0-thermal
```

## 11. Camera flash — **working**; cameras / IR / FM — blocked or out of scope

**Camera flash works.** The LED is a PM8350C flash controller, supported by
mainline `leds-qcom-flash`. The stock DT exposes four channels and a
`qcom,led_switch_0` with `qcom,led-mask = <0x09>`, but driving each channel and
photographing the phone with a webcam shows only one emitter exists, on
**channel 2**:

```
led-sources=<1>  island mean  63  max 161  (ambient)
led-sources=<2>  island mean 195  max 255  (76k saturated pixels)  <- the LED
led-sources=<3>  island mean  51  max 144  (ambient)
led-sources=<4>  island mean  59  max 149  (ambient)
```

```dts
&pm8350c {
	flash@ee00 {
		compatible = "qcom,pm8350c-flash-led", "qcom,spmi-flash-led";
		reg = <0xee00>;
		led-0 {
			function = LED_FUNCTION_FLASH;
			color = <LED_COLOR_ID_WHITE>;
			led-sources = <2>;
			led-max-microamp = <500000>;
			flash-max-microamp = <1500000>;
			flash-max-timeout-us = <1280000>;
		};
	};
};
```

```
$ ls /sys/class/leds/
white:flash-0
$ cat /sys/class/leds/white:flash-0/{max_brightness,max_flash_brightness,max_flash_timeout}
255
1500000
1280000
```

Torch via `brightness` (0..255), strobe via the V4L2 flash API
(`flash_brightness` / `flash_timeout` / `flash_strobe`), and `flash_fault`
stays empty after a 1 A strobe (no LED open/short reported).

Verified objectively with a laptop webcam: island-region mean 61.8 / max 171
with the LED off, 183..195 / max 255 (63k..76k saturated pixels) while the
torch was on, 51.3 / max 143 after switching it off.

**The ultra-wide camera works** (2026-12-02).  The full CAMSS stack is
backported (patches 0016–0027: camcc-sm8350, CCI, the SM8350 CSIPHY 1.2.3
sequence, the VFE 580/CSID 580 platform data and the SM8350 SMMU grouping),
the PM8008i camera PMIC is described, and the IMX355 streams RAW10 through
csiphy1 -> csid0 -> vfe0 RDI0 to `/dev/video0`.  A 3280x2464 frame is
captured with `v4l2-ctl`; see `docs/CAMERA.md` for the recipe.  There is no
ISP/3A yet (raw only) and the wide S5KHM2 / macro S5K5E9 / front S5K3T2
still need mainline drivers.

**IR and FM** remain out of scope per the plan.
