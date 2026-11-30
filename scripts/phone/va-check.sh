#!/bin/sh
echo '=== VA controls'
amixer -c 0 controls 2>/dev/null | grep -iE "va_|VA " | head -30
echo
echo '=== VA DEC/DMIC values'
for c in 'va_dec0' 'va_dec1' 'va_dec2' 'va_dec3' 'va_dmic0' 'va_dmic1' 'va_dmic2' 'va_dmic3' 'VA_AIF1 CAP Mixer DEC0'; do
  printf '%s: ' "$c"
  amixer -c 0 sget "$c" 2>&1 | tail -2 | tr '\n' ' '
  echo
done
echo
echo '=== pcm capture devices'
arecord -l 2>&1 | head -10
echo
echo '=== dmesg va/tx macro'
dmesg | grep -iE 'va_macro|va-macro|tx_macro|tx-macro|dmic' | head -20
