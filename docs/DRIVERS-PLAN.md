# Driver bring-up roadmap (haydn)

> **Live status with evidence: `docs/DRIVERS-STATUS.md`.**
> Current state (kernel 7.3.0-r0): battery/charging/USB-C, **Wi-Fi** (associated,
> not just scanning), brightness +120 Hz, Bluetooth, audio (card0 + WCD938x +
> CS35L41), IPA, SLPI/fastrpc and thermal are working.  The modem fails
> TrustZone PAS authentication; NFC is bound with `nfc0` registered and needs
> userspace; haptics is skipped.

State after 2026-11-29: UFS, USB peripheral/gadget, display (EA8079 + DSC),
touch (FT5652), Adreno 660 (freedreno + vendor zap), buttons, reboot.
Order is chosen by dependency and by "what makes the phone usable next".

## 0. Housekeeping before the next flash

* `firmware-qcom-adreno-a660` (GMU + SQE) as a dependency; zap shader
  (`a660_zap.mdt/.b00-.b02`) in the private `firmware-xiaomi-haydn` package or
  loaded from the vendor partition with `msm-firmware-loader`.
* Rebuild the rootfs image so it contains the GPU firmware, the GPU DTS and
  the `SM_GPUCC_8350`/`DEVFREQ_THERMAL` kernel.
* Verify the GL greeter after a clean boot (the current greeter was restarted
  under a live phosh session and could not take DRM master).

## 1. Battery, charging, USB-C role — ADSP + pmic-glink

The gateway to everything ADSP-based.

* Drivers: `qcom_q6v5_pas` (adsp), `pmic_glink`, `qcom_battmgr`,
  `ucsi_glink`, `pmic_glink_altmode`, `typec`, `fsa4480`.
* DTS: `&adsp { firmware-name = "qcom/sm8350/xiaomi/haydn/adsp.mbn"; }`;
  `pmic-glink` node with `qcom,battery-charger`, `qcom,ucsi` and
  `qcom,altmode` subnodes plus the USB-C connector graph (see
  `sm8350-hdk.dts`); `&i2c13` FSA4480 for audio/orientation.
* Firmware: `adsp.mbn` (squash `adsp.mdt + .bNN`), `adspr.jsn`,
  `adspua.jsn`, `battmgr.jsn`.
* Payoff: battery percentage, charging state, USB-C role/OTG, thermal
  mitigation. Charging itself is already autonomous.
* Effort: medium. Unlocks audio and sensors later.

## 2. Wi-Fi — QCA6490 over PCIe0

* Drivers: `pcie-qcom` + `ath11k_pci` (WCN6855 hw2.0/2.1).
* DTS: `&pcie0`, `&pcie0_phy`, `pcie0_default_state`, supplies; a
  `qcom,qca6490-pmu` node (model it on `qcom,qca6390-pmu` in
  `sm8250-lenovo-q706f.dts`) with WLAN_EN GPIO64, BT_EN GPIO65,
  SW_CTRL GPIO153 and the PMU rails (PM8350C/PMR735A).
* Firmware: `board-2.bin` built from `bdwlan.*` with `ath11k-bdencoder`,
  `amss.bin`, `m3.bin`, `regdb.bin`.
* Payoff: real internet, package installs, everything else gets easier.
* Effort: medium-high (board-file selection is the fiddly part).

## 3. Bluetooth — QCA6490 UART

* Drivers: `hci_qca` (QCA6490), `&uart18` (qup_uart@890000) + flow-control
  pins, shared `qca6490-pmu` node, BT_EN GPIO65.
* Firmware: `qca/hpbtfw*.tlv`, `qca/hpnv*.bin` from `bt_firmware/image/`.
* Bluetooth audio over Slimbus (`btfmslim`) can come later.
* Effort: low-medium once the PMU node exists.

## 4. Brightness + 120 Hz — panel polish

* Panel driver: DCS 0x51 brightness (range 2..2047, inverted DBV), expose a
  `backlight` device; add the 1080x2400@120 Hz mode from the vendor timing.
* Userspace: phosh brightness slider, and add the panel compatible to phoc's
  cutouts (currently "No panel found for compatibles").
* Effort: low. Big usability win.

## 5. Audio — WCD938x + 2x CS35L41 + ADSP

* Drivers: SoundWire, `wcd938x`/`wcd938x-sdw`, `cs35l41` (i2c8, 0x40/0x41),
  `fsa4480` (i2c13), LPASS macro/VA macro, `q6apm`/`q6afe`/`q6prm`, and a
  machine driver — `sound/soc/qcom/sm8250.c` has no SM8350 compatible yet.
* DTS: SWR nodes, codec/amp nodes, sound card, supplies and resets.
* Firmware/userspace: ADSP audio images, ACDB data, ALSA UCM config.
* Effort: high. Needed for media and calls.

## 6. Modem — MPSS + IPA + QRTR

* Drivers: `qcom_q6v5_pas` (mpss), `ipa`, `qrtr`, `rmtfs`, `pd-mapper`,
  `tqftpserv`; ModemManager (`msm-modem`).
* DTS: `&mpss` with `modem.mbn`, `&ipa` with `ipa_fws.mbn`, the jsn files.
* Payoff: SMS and mobile data first; calls once audio works.
* Effort: medium-high.

## 7. Sensors — SLPI + fastrpc

* Drivers: `qcom_q6v5_pas` (slpi), `fastrpc`, `hexagonrpcd`,
  `iio-sensor-proxy`; `/vendor/dsp` contents.
* DTS: `&slpi` with `slpi.mbn` and `slpir.jsn`.
* Payoff: accelerometer, proximity, ambient light, rotation.
* Effort: medium.

## 8. Haptics — PM8350B HV haptics

* No upstream driver in 7.3.0 (`qcom,hv-haptics` is vendor-only). Port the
  downstream driver or check whether `pm8xxx-vib` fits; wire to feedbackd.
* Effort: medium (driver work).

## 9. NFC — NXP SN100

* `nxp-nci` on i2c15 at 0x28, firmware and clock request.
* Effort: low-medium.

## 10. Thermal / cpufreq / power

* `qcom-tsens` (currently `=m`; make it built-in or load early), thermal
  zones and trip points, CPU freq/idle, GPU devfreq cooling.
* Effort: low-medium; payoff: battery life and sustained performance.

## 11. Low priority / out of scope

* IR blaster (`ir-spi-led` on SPI) — trivial if the variant has it.
* FM (`rtc6226`) — no mainline driver.
* Camera — CAMSS on SM8350 is far from complete; large project.
* Fingerprint (FPC1020) — TZ-managed, per the hardware notes, out of scope.
