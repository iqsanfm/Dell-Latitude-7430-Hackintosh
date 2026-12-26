#!/bin/zsh
# Build DellThermalMode.kext (mode kipas/termal Dell lewat WMI) tanpa Xcode.
#   DEPS=/folder/deps zsh build.sh   -> ./build/DellThermalMode.kext      (DEPS berisi MacKernelSDK/)
set -e
D=${0:A:h}; SDK=${DEPS:?set DEPS=/folder/berisi/MacKernelSDK}/MacKernelSDK; N=DellThermalMode; O=$D/build/$N.kext; T=$(mktemp -d)
rm -rf $O; mkdir -p $O/Contents/MacOS; cp $D/Info.plist $O/Contents/
F=(-arch x86_64 -mkernel -nostdinc -fno-builtin -fno-common -fno-stack-protector -mmacosx-version-min=10.15 -DKERNEL -DKERNEL_PRIVATE -DDRIVER_PRIVATE -DAPPLE -DNeXT -isystem $SDK/Headers -O2 -Wall)
cat > $T/info.c <<C
#include <mach/mach_types.h>
extern kern_return_t _start(kmod_info_t *, void *); extern kern_return_t _stop(kmod_info_t *, void *);
__attribute__((visibility("default"))) KMOD_EXPLICIT_DECL(local.dell.$N, "0.1.0", _start, _stop)
__private_extern__ kmod_start_func_t *_realmain = 0; __private_extern__ kmod_stop_func_t *_antimain = 0;
__private_extern__ int _kext_apple_cc = __APPLE_CC__;
C
clang $F -c $T/info.c -o $T/info.o
clang++ $F -std=gnu++17 -nostdinc++ -fno-exceptions -fno-rtti -fapple-kext -Wno-deprecated-declarations -Wno-inconsistent-missing-override -c $D/$N.cpp -o $T/m.o
clang++ -arch x86_64 -mkernel -nostdlib -static -Xlinker -kext -Xlinker -export_dynamic -mmacosx-version-min=10.15 $T/*.o $SDK/Library/x86_64/libkmod.a -lcc_kext -o $O/Contents/MacOS/$N
codesign -f -s - $O 2>/dev/null
rm -rf $T; echo "built $O"
