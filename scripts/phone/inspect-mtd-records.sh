#!/bin/sh
echo '=== search for our kernel in sda15'
dd if=/dev/sda15 bs=4096 2>/dev/null | strings -n 4 | grep -aE 'postmarketos|7\.3\.0|pmos_root_uuid|watchdog_thresh|softlockup|mtdoops' | tail -40
echo '=== count occurrences of timestamps 2026'
dd if=/dev/sda15 bs=4096 2>/dev/null | strings -n 4 | grep -ac '2026'
echo '=== first 200 bytes of each 2MiB record header'
for off in 0 2097152 4194304 6291456; do
  printf 'offset %s: ' "$off"; dd if=/dev/sda15 bs=1 skip=$off count=64 2>/dev/null | strings -n 3 | head -3 | tr '\n' ' '; echo
done
