# Xiaomi Mi 11i (haydn) — postmarketOS device, MR series

Prepared pmaports MR to get the device into `device/testing`:

1. `linux-postmarketos-qcom-sm8350` — unarchived and updated to 7.3.0
   (SM8350 kernel on the postmarketOS SM8250 fork, with the device patches,
   including the new PM8350B haptics driver)
2. `device-xiaomi-haydn` — the device package
3. `alsa-ucm-conf-xiaomi-haydn` — ALSA UCM (speaker/headphones/mic)

The commits sit on top of pmaports `main` @ `a11a5c1` (2026-11-26) and are
signed. Apply with:

```sh
git checkout -b xiaomi-haydn-testing a11a5c1
git am 0001-*.patch 0002-*.patch
```

The full branch (with real pmaports history) is on GitHub:

```
https://github.com/awoimbee/pmaports-haydn   branch: xiaomi-haydn-testing
```

## Status of the port

Working: display (120 Hz) + touch, Wi-Fi (WCN6851 on PCIe0, associates),
Bluetooth, audio (WCD938x + 2x CS35L41), USB-C, battery/charging, thermal,
sensors (SLPI), GPU, camera flash, the A/B slot is marked successful on
every boot (`qbootctl`), and the PM8350B LRA is driven by the new haptics
driver.

In progress: NFC (`neard` sees `nfc0`; the SN100 does not answer NCI yet),
microphone (WCD938x TX SoundWire link does not initialise), speaker
(CS35L41 power-up times out).

Blocked: modem (TrustZone PAS auth), cameras (needs upstream camcc-sm8350 +
CAMSS SM8350 + sensor drivers).
