#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
args=(-C src CPREFIX= BIT64=1 WINDIVERTHEADERS=../work/WinDivert-2.2.2-A/include WINDIVERTLIBS=../work/WinDivert-2.2.2-A/x64)
if [[ $1 == clang ]]; then
    export PATH="$PWD/work/llvm-mingw-20261215-ucrt-x86_64/bin:$PATH"
    args+=(CC=clang)
elif [[ $1 != gcc ]]; then
    exit 2
fi
"$1" --version
make "${args[@]}" clean
make "${args[@]}" -j4
make "${args[@]}" test
objdump.exe -p src/goodbyedpi.exe > work/pe.txt
for flag in HIGH_ENTROPY_VA DYNAMIC_BASE NX_COMPAT; do grep -q "$flag" work/pe.txt; done
if [[ $1 == gcc ]]; then
    gcc -std=c99 -Os -fanalyzer -Wall -Iwork/WinDivert-2.2.2-A/include -c src/*.c src/utils/*.c 2>work/analysis.log || { cat work/analysis.log; exit 1; }
    cat work/analysis.log
fi
