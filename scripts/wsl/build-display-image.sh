#!/bin/bash
# Build the display-test boot.img + vendor_boot from a built kernel tree.
#   KERNEL_TREE=... bash scripts/wsl/build-display-image.sh
set -e
R=$(cd "$(dirname "$0")/../.." && pwd)
K=${KERNEL_TREE:-/home/arthur/code/linux-sm8250-7.2.0}
OUT=$R/build
mkdir -p "$OUT"

CMD='clk_ignore_unused pd_ignore_unused fw_devlink=permissive pmos.debug-shell panic=5 console=tty0 loglevel=8 ignore_loglevel console=ttyMSM0,115200n8 earlycon=qcom_geni,0x98c000'

echo "== kernel: $K/arch/arm64/boot/Image.gz"
ls -l "$K/arch/arm64/boot/Image.gz"

echo "== boot.img (v3, gzip kernel, no ramdisk)"
python3 "$R/scripts/wsl/mk-boot-v3.py" \
	"$R/images/boot/haydn-boot-v3.img" \
	"$K/arch/arm64/boot/Image.gz" \
	"$OUT/haydn-boot-display.img"

echo "== dtb"
DTS=${DTS:-$R/dts/sm8350-xiaomi-haydn-full.dts}
cpp -nostdinc \
	-I "$K/include" -I "$K/arch/arm64/boot/dts" -I "$K/arch/arm64/boot/dts/qcom" \
	-undef -D__DTS__ -x assembler-with-cpp "$DTS" -o "$OUT/haydn-display.dts.pp"
dtc -I dts -O dtb -o "$OUT/haydn-display.dtb" "$OUT/haydn-display.dts.pp" 2>"$OUT/dtc.log" || {
	cat "$OUT/dtc.log"; exit 1; }

echo "== vendor_boot"
python3 "$R/scripts/wsl/mk-vendor-full.py" \
	"$R/images/vendor_boot/haydn-vendor_boot-v3-final.img" \
	"$R/initramfs/initramfs-pmos-haydn.zst" \
	"$OUT/haydn-display.dtb" \
	"$OUT/haydn-vendor_boot-display.img" "$CMD"

ls -l "$OUT/haydn-boot-display.img" "$OUT/haydn-vendor_boot-display.img"
