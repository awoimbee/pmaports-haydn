# Sensors (SLPI / fastrpc) — bring-up plan

The sensors are LSM6DST (accelerometer + gyro), TCS3408 (ALS), SX932X (SAR),
VL53L1 (ToF) and BU27030 (ALS), all behind the **SLPI** (`remoteproc2`,
`/dev/fastrpc-sdsp`).  The Android sensor service runs inside the SLPI; the
AP talks to it through `libssc` over FastRPC.

## Stack

Packages (Alpine community, on systemd use the `-systemd` subpackages):

```
hexagonrpcd hexagonrpcd-systemd hexagonrpcd-udev iio-sensor-proxy
```

* `hexagonrpcd-sdsp.service` runs
  `hexagonrpcd -f /dev/fastrpc-sdsp -d sdsp -s` as the `fastrpc` user.
* It needs `/usr/share/hexagonrpcd/hexagonrpcd-sdsp.conf` pointing at the
  HexagonFS directory (`hexagonrpcd_fw_dir=...`).
* `hexagonrpcd-udev` owns `/dev/fastrpc-*` for that user.

## HexagonFS files (proprietary, from the dump — not in pmaports)

Extract from `dump/firmware/vendor-etc.tar.gz`:

```
vendor/etc/sensors/config/*.json      -> <fw_dir>/sensors/config/
vendor/etc/sensors/sns_reg_config     -> <fw_dir>/sensors/sns_reg_config
```

and (if present on the device) the SDSP RPC shell/libs:

```
vendor/dsp/sdsp/                      -> <fw_dir>/dsp/sdsp/
```

`images/pmos/haydn-hexagonfs.tar.gz` already contains the two sensor
directories.  Install with:

```sh
mkdir -p /usr/share/qcom/sm8350/xiaomi/haydn
tar xzf /tmp/haydn-hexagonfs.tar.gz -C /usr/share/qcom/sm8350/xiaomi/haydn
apk add hexagonrpcd hexagonrpcd-systemd hexagonrpcd-udev iio-sensor-proxy
install -Dm644 hexagonrpcd.conf \
    /usr/share/hexagonrpcd/hexagonrpcd-sdsp.conf
systemctl enable --now hexagonrpcd-sdsp.service
```

## Verification

```sh
systemctl status hexagonrpcd-sdsp
iio-sensor-proxy should expose the sensors; run
monitor-sensor
```

Then rotate the phone and check the reported orientation.  If the axes are
wrong, add an `ACCEL_MOUNT_MATRIX` udev rule (see
`device-xiaomi-elish/81-libssc-xiaomi-elish.rules` for the format) and
install it as `/usr/lib/udev/rules.d/81-libssc-xiaomi-haydn.rules`.
