# Driver work — task list

Order requested by the owner (2026-11-30).  One item at a time; publish to
GitHub after each item that works.

Legend: [ ] todo, [~] in progress, [x] done, [!] blocked

1. [x] Haptics (PM8350B HV haptics)
   - [x] direct-play FF driver (pmaports patch 0011)
   - [x] hBoost via PMK8350 SDAM/PBS, `CONFIG_NVMEM_SPMI_SDAM=m`
   - [x] fixed two real bugs found on hardware:
         `nvmem_device_write()` returns the byte count (was treated as an
         error, so the effect never reached the stop path) and the FF
         playback callback slept under `rcu_read_lock()` (moved the I/O to a
         workqueue)
   - [x] verified on hardware: plays for `replay.length`, amplitude 0xFf in
         PTN direct-play, `PLAY_EN`, VMAX 1650 mV, auto-resonance; stops
         cleanly and drops hBoost 2 s later
   - [x] pushed to GitHub

2. [~] NFC (NXP SN100)
   - [x] driver binds, `nfc0` + rfkill, neard enumerates, IRQ edge-rising
   - [x] cold-mode hard fault fix (patch 0012)
   - [x] I2C internal pull-ups enabled (vendor DT match) - no change
   - [!] chip does not ACK I2C at 0x28 even with VEN high.  The vendor HAL
         (which uses the char driver) runs `nfcc_hw_check()`: VEN 1->0->1,
         reads the chip type, and if unknown retries in firmware-download
         mode (DWL_REQ high).  This strongly suggests the chip is in (or
         needs) firmware download mode.  Next: port that sequence / the NXP
         FW download to the mainline `nxp-nci` driver.
   - [x] `neard.service` in the device package

3. [x] Microphone and sound
   - [x] card, 3 PCMs, both CS35L41, WCD938x, UCM package
   - [x] found the real speaker bus: the CS35L41s are on the **tertiary**
         MI2S (gpio120 sck / gpio121 data0 / gpio122 ws / gpio124 data1,
         vendor `qcom,tert-mi2s-gpios`), not the primary MI2S the board file
         was driving
   - [x] `TERTIARY_MI2S_RX` link + `dai@20 { qcom,sd-lines = <1> }`: AFE
         port 0x14 starts, CS35L41 PLL locks and PUP_DONE is reported
   - [x] program the codec PLL reference from SCLK (1.536 MHz) in the
         machine driver; the 32.768 kHz reset value never locked
   - [x] tone is audible from the earpiece (RCV amp, I2C 0x40)
   - [x] **microphone capture works**: MultiMedia3 + VA DMIC through the UCM
         sequence (peak 7606, rms 55 on a live recording)
   - [x] both amplifiers verified: a DMIC sweep shows each one driving its
         own speaker (DMIC0 hears the main amp, DMIC3 the earpiece) and both
         report `PWR_CTRL1=1`, `SP_ENABLES=0x10000` while streaming.  The old
         "second amp powers down" conclusion came from cached regmap reads.
   - [x] q6afe now stores the LPASS hardware-vote client handle, so the
         macro/dcodec unvote no longer fails with ADSP_EFAILED
   - [x] pushed: pmaports `615693600` (kernel `5d6275f90`), docs `e9e4d7127`

4. [x] Battery `time_to_full_avg` -110 / shutdown delay
   - [x] qcom_battmgr returns without completing the request on an
         unexpected payload, so every read waits for the 5 s timeout; the
         SM8350 firmware also answers TTF/TTE with a 132-byte payload
   - [x] patch 0014 accepts the bigger payload and always completes

5. [ ] Accelerometer (SLPI / fastrpc) — stack prepared (`docs/SENSORS.md`)
   - [!] hexagonrpcd + the vendor HexagonFS made the SLPI sensors PD crash
         (`SNS_REG_TASK`, `sns_registry_sensor.c:154`) in a loop; the
         hexagonrpcd units are disabled on the phone until this is fixed
6. [ ] Gyroscope (LSM6DST, same stack)
7. [ ] Cameras
   - vendor tree has `drivers/clk/qcom/camcc-lahaina.c` (SM8350 camera clock
     controller); mainline still lacks camcc-sm8350, CAMSS tables and sensor
     drivers.

8. [x] Display cutout (punch-hole) — see `docs/CUTOUT.md`
   - [x] geometry from the stock logcat: 1080x2400, 49 px hole centred at
         (540, 51.75), 126 px corners
   - [x] gmobile has no `xiaomi,haydn.json`, so phosh drew the clock in the
         hole; the JSON is staged in `docs/upstream/gmobile/`
   - [x] working now via `GMOBILE_DT_COMPATIBLES=xiaomi,sweet` in a greetd
         systemd drop-in (identical panel geometry)
   - [ ] drop the workaround once libgmobile ships the haydn JSON
