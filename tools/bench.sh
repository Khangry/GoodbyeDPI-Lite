#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/.."
mkdir -p work/original
git archive f593a276f9ec753889f80208c6a7c5cf455df94a src | tar -xf - -C work/original
for variant in original lite; do
    dir=src
    if [[ $variant == original ]]; then dir=work/original/src; fi
    gcc -std=c99 -O2 -fstack-protector -D_FORTIFY_SOURCE=2 -I"$dir" tests/bench.c "$dir/ttltrack.c" -lws2_32 -l:libssp.a -o "work/$variant.exe"
done
for i in {1..7}; do
    if ((i % 2)); then order="original lite"; else order="lite original"; fi
    for variant in $order; do
        result=$(./work/"$variant".exe)
        echo "$result" | sed "s/^/$variant /"
    done
done
