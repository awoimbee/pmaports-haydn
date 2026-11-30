#!/bin/bash
# Build the deployable boot.img + vendor_boot from the kernel tree.
#   KERNEL_TREE=... bash scripts/wsl/build-images.sh
set -e
R=$(cd "$(dirname "$0")/../.." && pwd)
K=${KERNEL_TREE:-/home/arthur/code/linux-sm8250-7.2.0}
OUT=$R/build
mkdir -p "$OUT"

CMD='clk_ignore_unused pd_ignore_unused fw_devlink=permissive pmos.debug-shell panic=5 console=tty0 loglevel=6 console=ttyMSM0,115200n8 earlycon=qcom_geni,0x98c000'

# keep the in-tree copies of the DTS current
cp -f "$K/arch/arm64/boot/dts/qcom/sm8350-xiaomi-haydn-full.dts" "$R/dts/"
cp -f "$K/arch/arm64/boot/dts/qcom/sm8350-xiaomi-haydn-full.dts" "$R/display/"

echo "== kernel: $K/arch/arm64/boot/Image.gz"
ls -l "$K/arch/arm64/boot/Image.gz"

echo "== boot.img (v3, gzip kernel, no ramdisk)"
python3 "$R/scripts/wsl/mk-boot-v3.py" \
	"$R/images/boot/haydn-boot-v3.img" \
	"$K/arch/arm64/boot/Image.gz" \
	"$R/images/boot/haydn-boot-display.img"

echo "== dtb"
cpp -nostdinc \
	-I "$K/include" -I "$K/arch/arm64/boot/dts" -I "$K/arch/arm64/boot/dts/qcom" \
	-undef -D__DTS__ -x assembler-with-cpp \
	"$R/dts/sm8350-xiaomi-haydn-full.dts" -o "$OUT/haydn.dts.pp"
dtc -I dts -O dtb -o "$OUT/haydn.dtb" "$OUT/haydn.dts.pp" 2>"$OUT/dtc.log" || {
	cat "$OUT/dtc.log"; exit 1; }

echo "== vendor_boot"
python3 "$R/scripts/wsl/mk-vendor-full.py" \
	"$R/images/vendor_boot/haydn-vendor_boot-v3-final.img" \
	"$R/initramfs/initramfs-pmos-haydn.zst" \
	"$OUT/haydn.dtb" \
	"$R/images/vendor_boot/haydn-vendor_boot-display.img" "$CMD"

echo "== result"
ls -l "$R/images/boot/haydn-boot-display.img" \
      "$R/images/vendor_boot/haydn-vendor_boot-display.img"
sha256sum "$R/images/boot/haydn-boot-display.img" \
	  "$R/images/vendor_boot/haydn-vendor_boot-display.img"
