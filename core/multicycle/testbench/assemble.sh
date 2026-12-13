#!/bin/sh
set -eu
cd "$(dirname "$0")"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
prefix=${CROSS_COMPILE:-riscv64-unknown-elf-}
"${prefix}as" -march=rv32i -mabi=ilp32 -o "$tmp/code.o" assembly.S
"${prefix}ld" -m elf32lriscv -Ttext=0 -o "$tmp/code" "$tmp/code.o"
"${prefix}objcopy" -j .text -O binary "$tmp/code" "$tmp/code.bin"
od -An -v -w4 -tx4 --endian=little "$tmp/code.bin" > assembly.hex
