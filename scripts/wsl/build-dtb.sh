#!/bin/bash
set -e
K=/home/arthur/code/linux-sm8250-7.2.0
OUT=/mnt/c/Users/Arthur
WORK=/home/arthur/dtb-build
mkdir -p "$WORK"
cd "$WORK"

DTS=$K/arch/arm64/boot/dts/qcom/sm8350-xiaomi-haydn-full.dts

# 1. reserve all TLMM lines (temporary: avoids XPU-protected pin reads)
sed -i 's/gpio-reserved-ranges = <44 4>;/gpio-reserved-ranges = <0 204>;/' "$DTS"
grep -n 'gpio-reserved-ranges' "$DTS"

# 2. preprocess + compile
cpp -nostdinc -I "$K/include" -I "$K/arch/arm64/boot/dts" \
	-I "$K/arch/arm64/boot/dts/qcom" -undef -D__DTS__ \
	-x assembler-with-cpp "$DTS" -o haydn-full.pp.dts
dtc -I dts -O dtb -o haydn-full-noread.dtb haydn-full.pp.dts 2>&1 | tail -5
ls -l haydn-full-noread.dtb

echo OK
