#!/usr/bin/env bash
# Galaxy Note20 5G (c1q) kernel build - the exact way the published DAEWOO ROM kernel was built.
# Needs: Ubuntu clang/lld 18 (apt install clang-18 lld-18 llvm-18), gcc-aarch64-linux-gnu, gcc-arm-linux-gnueabi
# Usage: git submodule update --init --recursive && ./build_c1q.sh
set -e

LLVM_BIN=${LLVM_BIN:-/usr/lib/llvm-18/bin}
export PATH="$LLVM_BIN:$PATH"
export ARCH=arm64 LLVM=1 LLVM_IAS=1
OUT=${OUT:-out/c1q}

DEFCONFIG="vendor/kona-perf_defconfig \
           vendor/samsung/kona-sec-common.config \
           vendor/samsung/c1q.config \
           vendor/not/ksu.config vendor/not/droidspaces.config \
           vendor/not/localversion.config"

MAKE_ARGS="O=$OUT ARCH=arm64 CC=clang LD=ld.lld AS=llvm-as AR=llvm-ar NM=llvm-nm \
           OBJCOPY=llvm-objcopy OBJDUMP=llvm-objdump STRIP=llvm-strip \
           CROSS_COMPILE=aarch64-linux-gnu- CROSS_COMPILE_ARM32=arm-linux-gnueabi-"

make $MAKE_ARGS $DEFCONFIG
make $MAKE_ARGS olddefconfig
[ "$1" = "--config-only" ] && exit 0
make -j"$(nproc)" $MAKE_ARGS Image

echo "Kernel: $OUT/arch/arm64/boot/Image"
echo "Put it into your boot.img (kernel only, keep the ramdisk), e.g. with magiskboot or mkbootimg."
