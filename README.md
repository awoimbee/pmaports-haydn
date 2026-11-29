# Xiaomi Mi 11i (haydn) — postmarketOS device, MR series

Prepared pmaports MR to get the device into `device/testing`:

1. `linux-postmarketos-qcom-sm8350` — unarchived and updated to 7.2.0
   (SM8350 kernel on the postmarketOS SM8250 fork, with the device patches)
2. `device-xiaomi-haydn` — the device package

The commits sit on top of pmaports `main` @ `a11a5c1` (2026-11-26) and are
signed. Apply with:

```sh
git checkout -b xiaomi-haydn-testing a11a5c1
git am 0001-*.patch 0002-*.patch
```

## Why patches instead of a branch

The full branch (with real pmaports history) lives on the GitLab fork:

```
https://gitlab.nura.eco/awoimbee/pmaports   branch: xiaomi-haydn-testing
```

Pushing the ~113 MB pmaports history to GitHub from this connection is not
usable (upstream collapses to ~5 KiB/s, `HTTP 408` even for a 1 MiB test
push, while downloads run at 3.8 MB/s). To get the *full* branch here, use
GitHub's server-side importer instead of a push:

```
https://github.com/new/import  ->  https://gitlab.nura.eco/awoimbee/pmaports
```

## Status of the port

Working: display (120 Hz) + touch, Wi-Fi (WCN6851 on PCIe0), Bluetooth,
audio (WCD938x + 2x CS35L41), USB-C, battery/charging, thermal, sensors
(SLPI), GPU, camera flash.

Blocked: modem (TrustZone PAS auth), cameras (needs upstream camcc-sm8350 +
CAMSS SM8350 + sensor drivers), NFC RF (needs userspace).
