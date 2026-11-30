# Phosh punch-hole (display cutout) on haydn

Xiaomi Mi 11i (`xiaomi,haydn`), 1080x2400 EA8079 panel.

Phosh avoids notches/cutouts when `libgmobile` knows the panel geometry.  That
data is compiled into `libgmobile.so` as a GResource, keyed by the device-tree
compatible (`data/devices/display-panels/<compatible>.json` in
`PhoshMobi/gmobile`).  There is no `xiaomi,haydn.json` yet, so phosh drew the
clock in the middle of the punch-hole (hiding part of "1:51").

## Geometry (from the vendor Android logcat in `dump/`)

`DisplayDeviceInfo` of the stock ROM:

```
1080 x 2400, density 440
DisplayCutout{ insets=Rect(0, 80 - 0, 0)
  boundingRect Rect(509, 0 - 571, 80)
  cutoutSpec "M -24.5 51.75 a 24.5 24.5 0 1 0 49 0 a 24.5 24.5 0 1 0 -49 0 Z" }
RoundedCorners radius 126 at (126,126) (954,126) (954,2274) (126,2274)
```

So the hole is a 49 px circle centred at **(540, 51.75)** and the screen
corners are 126 px.  This is the same cutout as the Redmi Note 10 Pro
(`xiaomi,sweet`, which uses 90 px corners).

The canonical file is `xiaomi,haydn.json` next to this note; it belongs in
upstream gmobile.

## Working workaround (until gmobile ships the file)

Point libgmobile at the sweet panel for the whole greetd session:

`/etc/systemd/system/greetd.service.d/90-haydn-cutout.conf`

```
[Service]
Environment=GMOBILE_DT_COMPATIBLES=xiaomi,sweet
```

then `systemctl daemon-reload && systemctl restart greetd`.  phoc and phosh
both read the variable at startup and use the sweet panel (same resolution and
same 49 px hole; only the cosmetic corner radius differs, 90 vs 126).

Verified: after unlocking, the top-bar clock is shifted out of the hole.
