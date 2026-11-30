# What the stock (LineageOS) boot logs actually show about Wi-Fi

Source: the dump collected on 2026-11-15 while the phone was running the stock
5.4.302-qgki kernel (`dump/info/dmesg.txt`, `dump/info/logcat.txt`,
`dump/sysfs/regulators.txt`).  These files answer the question that could not
be answered from mainline.

## 1. The WCN6855 rails really are set higher than mainline leaves them

`logcat.txt` contains the cnss driver's own regulator votes:

```
cnss: Got regulator: vdd-wlan-io,       min_uv: 1800000, max_uv: 1800000
cnss: Got regulator: wlan-ant-switch,   min_uv: 2800000, max_uv: 2800000
cnss: Got regulator: vdd-wlan-aon,      min_uv: 1012000, max_uv: 1012000
cnss: Got regulator: vdd-wlan-dig,      min_uv: 1012000, max_uv: 1012000
cnss: Got regulator: vdd-wlan-rfa1,     min_uv: 1900000, max_uv: 1952000
cnss: Got regulator: vdd-wlan-rfa2,     min_uv: 1350000, max_uv: 1360000
```

so the working configuration is aon/dig **1.012 V**, rfa1 **1.9 V**,
rfa2 **1.35 V** - exactly the vendor DT configurations, and well above the
752 / 1800 / 1224 mV that mainline ends up with.

Important: the votes are applied **at runtime**, seconds after boot, with the
filesystem already mounted:

```
13.997444 cnss: Regulator vdd-wlan-io is being enabled
13.997560 cnss: Regulator wlan-ant-switch is being enabled
13.997915 cnss: Regulator vdd-wlan-aon is being enabled
13.998513 cnss: Regulator vdd-wlan-dig is being enabled
13.998620 cnss: Regulator vdd-wlan-rfa1 is being enabled
13.998710 cnss: Regulator vdd-wlan-rfa2 is being enabled
15.702237 cnss: Removing vote for Regulator vdd-wlan-rfa2
```

That is consistent with those same voltages *panicking* haydn when they are
programmed at boot through `regulator-min/max` (four attempts, see
`docs/DRIVERS-STATUS.md`).

## 2. The endpoint power-on sequence

```
13.936291 msm_pcie_disable: PCIe: Assert the reset of endpoint of RC0.
   ... rails off, 60 ms ...
13.997444 rails on (order: io, ant-switch, aon, dig, rfa1, rfa2)
13.998760 cnss: BT_EN_GPIO State: Off. Delay WLAN_GPIO enable
14.128068 cnss: Assert WLAN_EN GPIO successfully          <- 130 ms after rails
14.128081 cnss: Resuming PCI link
14.128124 msm_pcie_enable: PCIe: Assert the reset of endpoint of RC0.
14.131767 msm_pcie_enable: PCIe: RC0: PCIE20_PARF_INT_ALL_MASK: 0x7f80c202
14.134457 pcie_phy_init: PCIe RC0 PHY is ready!
14.144509 msm_pcie_enable: PCIe: Release the reset of endpoint of RC0.
14.161339 msm_pcie_link_train: PCIe RC0 link initialized
14.180899 cnss_pci 0000:01:00.0: Direct firmware load for amss.bin ...
```

So the vendor waits **130 ms between the rails and `WLAN_EN`**, releases
`PERST#` 16 ms after `WLAN_EN`, and the link is trained 17 ms after that.
Mainline's `pwrseq-qcom-wcn` uses `gpio_enable_delay_ms = 5` for WCN6855, i.e.
`WLAN_EN` rises ~5 ms after the last rail.

Other vendor details: `no default_gen_speed, use gen2` / `Set pci link speed: 2`
and later `Setting link speed:0x2, width:0x1` - Gen2 x1.

## 3. Why this is now testable safely

Patch `0008` adds a `force_wcn_rails` module parameter to
`pwrseq-qcom-wcn`.  When it is flipped **after boot**, the driver programmes
the vendor voltages (aon/dig 1012 mV, rfa1 1900 mV, rfa2 1350 mV) right before
enabling the supplies, and the existing PCIe `retrain` debugfs file re-runs the
endpoint power-on and link training:

```sh
echo 1 > /sys/module/pwrseq_qcom_wcn/parameters/force_wcn_rails
echo 1 > /sys/kernel/debug/1c00000.pcie/retrain
```

The parameter defaults to 0, so if the voltage change kills the SoC the next
boot is automatically back to the safe values - **no fastboot recovery, no
reflash**.  This is the one voltage experiment that is both faithful to the
vendor and non-destructive.

The board DT keeps its `regulator-min/max` ranges widened (s11 max 1012000,
pmr735a_s2 max 1020000) but the boot values are unchanged, because
`apply_uV` still picks the minimum.
