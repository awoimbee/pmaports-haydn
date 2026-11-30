# Haptics (PM8350B HV haptics) — implemented

The vibration motor is an LRA driven by the PM8350B "HV haptics" block
(vendor node `qcom,hv-haptics@f000`, plus an optional SoundWire haptics
endpoint `swr_haptics@f0170220`). Linux 7.3.0 has no driver for it, so the
device kernel package now carries one:

```
drivers/input/misc/pm8350b-haptics.c      (pmaports patch 0011)
```

## What the driver does

It is a deliberately small input force-feedback driver:

* registers `FF_RUMBLE`, `FF_PERIODIC`/`FF_SINE`, `FF_CONSTANT` and `FF_GAIN`;
* maps any of them to the block's **direct play** mode — a sine at the LRA
  resonance — with an amplitude derived from the effect magnitude;
* uses the stock DT parameters (`qcom,vmax-mv = <1670>`,
  `qcom,lra-period-us = <5880>`, braking disabled);
* switches the hBoost regulator through the PMK8350 SDAM PBS trigger
  (SDAM offsets 0x42 and 0xe5), hence `CONFIG_NVMEM_SPMI_SDAM=m`.

The register map and the hBoost/PBS sequence come from Qualcomm's
downstream `drivers/input/misc/qcom-hv-haptics.c` (HAP520 variant for
PM8350B).

## DT node

```dts
&pm8350b {
	haptics@f000 {
		compatible = "qcom,hv-haptics";
		reg = <0xf000 0xf100 0xf200>;

		nvmem = <&pmk8350_sdam_46>;
		nvmem-names = "hap_cfg_sdam";

		qcom,vmax-mv = <1670>;
		qcom,lra-period-us = <5880>;
		qcom,drv-sig-shape = <1>;
		qcom,brake-disable;
	};
};
```

## Verification

The device appears as an input device with force feedback:

```
$ grep -A5 pm8350b-haptics /proc/bus/input/devices
N: Name="pm8350b-haptics"
H: Handlers=event4
B: EV=200001
B: FF=104070000 0
```

While an effect plays, the PM8350B registers show the driver has taken the
block out of reset and started direct play:

```
$ grep -E '^f04[6-9a-c]:|^f063:' /sys/kernel/debug/regmap/0-03/registers
f046: 80      # HAPTICS_EN
f048: 21      # VMAX = 33 * 50 mV = 1650 mV
f049: 11      # sine waveform + 2's complement samples
f04c: 81      # PLAY_EN | DIRECT_PLAY
f063: 8a      # auto-resonance enabled
```

After the effect's `replay.length` the driver clears `PLAY_EN`, disables the
module and drops the hBoost vote two seconds later.

A useful detail for writing FF test programs: with the current input uapi,
`FF_RUMBLE` is **0x50**, not 0x52 (`0x52` is `FF_CONSTANT`).
