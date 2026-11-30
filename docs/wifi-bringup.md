# Wi-Fi (QCA6490 / WCN6851 on PCIe0) — bring-up notes

**Status: WORKING (2026-11-29).** PCIe link up at Gen2 x1, endpoint enumerated,
`ath11k` firmware running, `phy0`/`wlan0` registered and scanning real 2.4 GHz
and 5 GHz networks.

See `docs/DRIVERS-STATUS.md` section 2 for the evidence and
`docs/stock-wifi-log-analysis.md` for what the stock (LineageOS) logs revealed.

## What was actually wrong

The WCN6855's `vdd-wlan-aon` supply was mapped to `pm8350_s11` in the board
device tree. The stock device tree puts `vdd-wlan-aon` on `pmr735a_s2`, so that
rail was **never enabled at all** - it sat at 500 mV with zero users. The chip's
always-on domain had no power, its PCIe PHY never left reset, and the RC's
LTSSM sat in `Detect.Quiet` forever (`qcom-pcie: Device not found`).

Everything else had already been verified correct: pwrseq ran, `WLAN_EN` high,
`SW_CTRL` high, `CLKREQ#` asserted by the chip, `PERST#` released, PHY bound and
reporting ready, pipe clock running.

Fix: map `vddaon` to `&pmr735a_s2` (and widen that rail's DT range to the
vendor's 500..1020 mV so it can hold the operating voltage later). No voltage is
changed at boot.

## What the stock logs added

`dump/info/logcat.txt` contains cnss's own regulator votes, which proved the
operating points and - crucially - that they are applied **at runtime**, not at
boot:

```
vdd-wlan-aon   1012000   vdd-wlan-dig  1012000
vdd-wlan-rfa1  1900000   vdd-wlan-rfa2 1350000
```

and `dump/info/dmesg.txt` gave the vendor's endpoint power-on sequence,
including a **130 ms** gap between the rails and `WLAN_EN` (mainline uses 5 ms).

## Dead end (do not repeat)

Raising the rails at boot panics haydn. Four attempts, including
`pm8350_s12` alone at its own stock value of 1257 mV. That rail is shared with
the UFS VCCQ LDO input (`qcom,vccq-parent-supply = <0xd8>`).
Patch `0008` keeps an opt-in, runtime-only, self-healing way to try those
voltages (`force_wcn_rails`, default off) but it is not needed for the link.

## Expected next steps

1. `ath11k` accepts SOC hw version 1.16 (patch `0009`) and loads
   `amss.bin` / `m3.bin` from `ath11k/WCN6855/hw2.0/`.
2. If the board data lookup fails, the generated `board-2.bin`
   (147 `bdwlan.eXX` ids + `bus=pci`) needs the chip's actual board id.
3. Then `wlan0` should appear; association needs `wpa_supplicant` and a
   regulatory domain.
4. Raising the RF rails (via `force_wcn_rails`) only matters for throughput,
   not for association.

## The chip is a WCN6851, not a WCN6855 (2026-11-29)

`ath11k` reads `TCSR_SOC_HW_VERSION = 0x0110`, i.e. major 1, minor 16, and the
chip reports `chip_family 0xb`, `soc_id 0x400c0110`, `board_id 0xff` - exactly
what the stock cnss log says. Upstream only accepts major 2 for WCN6855.

Dmitry Baryshkov's June 2026 series *"wifi: ath11k: enable support for
WCN6851"* explains it:

> The WCN6851, found e.g. on SM8350 platforms, is an earlier version of WCN6855
> platform. It identifies itself as hw1.1. Copy WCN6855 hw 2.0 configuration to
> support hw1.1 version.

and in the follow-up he reports the **identical** failure on this silicon:

```
ath11k_pci 0000:01:00.0: wcn6855 hw1.1
mhi mhi0: Wait for device to enter SBL or Mission mode
ath11k_pci 0000:01:00.0: chip_id 0x0 chip_family 0xb board_id 0x6 soc_id 0x400c0110
ath11k_pci 0000:01:00.0: fw_version ... WLAN.HSP.1.1.c3-00200-QCAHSPSWPL_V1_V2_SILICONZ-1
ath11k_pci 0000:01:00.0: firmware crashed: MHI_CB_EE_RDDM
ath11k_pci 0000:01:00.0: failed to receive wmi unified ready event: -110
```

He traced it to `.num_vdevs = 4` (a recent ath-next change for the newer hw2.x
firmware) and reverted to 3 for boards running the original firmware.

Our tree has `num_vdevs = 4` for both WCN6855 entries, which is why the vendor
`amss.bin` loads and then the firmware enters RDDM during WMI init. So the
current patch (`0009`) does both:

* map SOC hw version major 1 -> `ATH11K_HW_WCN6855_HW20` (fw dir
  `WCN6855/hw2.0`, which is where the vendor firmware works), and
* `num_vdevs = 3` for that entry.

Also confirmed: the upstream (linux-firmware) `amss.bin` for WCN6855 **does not
boot this silicon at all** - `mhi: Wait for device to enter SBL or Mission mode`
times out, so the vendor firmware is the only usable image.

