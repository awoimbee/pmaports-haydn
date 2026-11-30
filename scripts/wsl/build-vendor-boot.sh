#!/bin/bash
# Build a v3 vendor_boot (header + vendor_ramdisk + DTB) for Xiaomi haydn.
#
#   KERNEL_TREE=/path/to/linux bash scripts/wsl/build-vendor-boot.sh
#
# Inputs:
#   dts/sm8350-xiaomi-haydn-full.dts
#   initramfs/initramfs-pmos-haydn.zst
#   images/vendor_boot/haydn-vendor_boot-v3-final.img   (header template only)
# Output:
#   build/haydn-full.dtb
#   build/haydn-vendor_boot-custom.img
set -e

R=$(cd "$(dirname "$0")/../.." && pwd)
K=${KERNEL_TREE:-/home/arthur/code/linux-sm8250-7.2.0}
BASE=${BASE_IMAGE:-$R/images/vendor_boot/haydn-vendor_boot-v3-final.img}
RAMDISK=${RAMDISK:-$R/initramfs/initramfs-pmos-haydn.zst}
DTS=${DTS:-$R/dts/sm8350-xiaomi-haydn-full.dts}
OUT=$R/build
mkdir -p "$OUT"

CMD='clk_ignore_unused pd_ignore_unused fw_devlink=permissive pmos.debug-shell panic=5 console=tty0 loglevel=8 ignore_loglevel console=ttyMSM0,115200n8 earlycon=qcom_geni,0x98c000'

echo "== kernel tree: $K"
echo "== dts: $DTS"
cpp -nostdinc \
	-I "$K/include" \
	-I "$K/arch/arm64/boot/dts" \
	-I "$K/arch/arm64/boot/dts/qcom" \
	-undef -D__DTS__ -x assembler-with-cpp \
	"$DTS" -o "$OUT/haydn-full.dts.pp"
dtc -I dts -O dtb -o "$OUT/haydn-full.dtb" "$OUT/haydn-full.dts.pp" 2>"$OUT/dtc.log" || {
	echo "dtc failed:"; cat "$OUT/dtc.log"; exit 1;
}
echo "== dtb: $(stat -c%s "$OUT/haydn-full.dtb") bytes"

python3 "$R/scripts/wsl/mk-vendor-full.py" \
	"$BASE" "$RAMDISK" "$OUT/haydn-full.dtb" \
	"$OUT/haydn-vendor_boot-custom.img" "$CMD"

echo "== done: $OUT/haydn-vendor_boot-custom.img"
