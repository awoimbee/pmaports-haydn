#!/bin/sh
echo '=== kernel messages unique to 7.3.0 (boot 0) vs 7.2.0 (boot -1)'
echo '--- new WARNING/BUG/Oops/trace lines in 7.3.0'
journalctl -b 0 -k -o cat 2>/dev/null | grep -i -E 'WARNING:|BUG:|Oops|Call trace|general protection|kernel panic' | head -10
echo
echo '--- fw_devlink / probe defer count, both boots'
for b in 0 -1; do
  printf 'boot %s: deferred=%s fw_devlink=%s\n' "$b" \
    "$(journalctl -b $b -k -o cat 2>/dev/null | grep -c 'probe defer')" \
    "$(journalctl -b $b -k -o cat 2>/dev/null | grep -c 'fw_devlink')"
done
echo
echo '--- key drivers present in both boots'
for pat in 'ath11k_pci.*hw2.0' 'FocalTech chip id' 'FocalTech touchscreen' 'pmic_glink' 'cs35l41' 'sm8350-gpucc' 'ipa.*setup completed' 'qcom_q6v5_pas' 'leds-qcom-flash' 'flash'; do
  printf '%-28s 7.3.0=%-3s 7.2.0=%-3s\n' "$pat" \
    "$(journalctl -b 0 -k -o cat 2>/dev/null | grep -ci "$pat")" \
    "$(journalctl -b -1 -k -o cat 2>/dev/null | grep -ci "$pat")"
done
echo
echo '=== evtest / input tools'
for t in evtest libinput; do printf '%-10s %s\n' "$t" "$(command -v $t || echo -)"; done
echo
echo '=== latest 7.3.0-only error lines (excluding known noise)'
journalctl -b 0 -k -o cat 2>/dev/null | grep -i -E 'error|fail' | \
  grep -v -i -E 'btf|time_to_full|model_name|a660_sqe|payload length|Slave 1 init|read underflow|intmask1' | \
  sort | uniq -c | sort -rn | head -15
