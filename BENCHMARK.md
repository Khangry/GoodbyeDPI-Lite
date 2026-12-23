# Measurement report

Local Windows x64, WinDivert 2.2.2-A. Stripped PE file sizes measured in bytes. Baseline is unmodified f593a276f9ec753889f80208c6a7c5cf455df94a.

| Build | Bytes |
| --- | ---: |
| Upstream GCC 16.1.0 -O2 | 109568 |
| Lite GCC 16.1.0 -Os with linker GC | 102912 |
| Lite LLVM-MinGW Clang 23.1.8 -Os with linker GC | 69120 |

GCC sizes fell 6.1%. The smaller Clang package also changes toolchain and CRT. All builds used the same WinDivert SDK. Both Lite executables passed checks for dynamic base, high entropy VA and NX. No separate runtime is distributed.

## Compiler experiment

At 70aa82c with linker GC, GCC -O2 measured 105984 bytes, -Os 102400, -O2 with LTO 104960, -Os with LTO 102400, and -Os with LTO and separate function/data sections 103936. Keep -Os without LTO. PGO awaits representative traces.

## Synthetic TCP tracking

Seven alternating runs of tools/bench.sh. Both versions compiled separately with GCC -O2. Each timed loop adds and consumes 200000 records, alternating IPv4 and IPv6. Timing uses QueryPerformanceCounter. The second case repeats each insertion eight times before consuming the record.

| Duplicate attempts per connection | Upstream median ms | Lite median ms |
| ---: | ---: | ---: |
| 0 | 30.690 | 30.541 |
| 8 | 121.947 | 82.361 |

The duplicate-heavy workload took 32.5% less time. The smaller difference without duplicates is within run-to-run variability. These are isolated tracker timings. No throughput inference is justified.

Raw results in milliseconds, ordered by execution within each pair.

    Build Duplicates Time
    original 0 30.857
    original 8 120.059
    lite 0 30.084
    lite 8 82.684
    lite 0 30.424
    lite 8 82.932
    original 0 30.636
    original 8 131.355
    original 0 30.208
    original 8 121.947
    lite 0 31.140
    lite 8 82.361
    lite 0 30.541
    lite 8 83.404
    original 0 31.374
    original 8 130.299
    original 0 30.405
    original 8 126.206
    lite 0 30.234
    lite 8 81.824
    lite 0 32.706
    lite 8 81.607
    original 0 35.518
    original 8 118.977
    original 0 30.690
    original 8 119.347
    lite 0 34.924
    lite 8 81.606

## Pending live validation

On an authorized Windows 11 test host, record CPU model, OS, driver version, NIC, power plan, HVCI and Secure Boot status. Alternate upstream and Lite with identical options and endpoints for at least five runs. Warm up for 60 seconds. Sample process CPU, working set private, private bytes and process count every second for ten idle and ten loaded minutes. Record driver pool deltas separately with kernel tracing and an unloaded control.

Exercise DNS, HTTP and HTTPS over both address families. Compare throughput, latency percentiles and packet loss with a controlled peer, including a driver-free control. Test start, stop, restart, recovery, failed startup, reboot before sign-in, upgrade, removal and a 24-hour soak. Report raw samples and failures. Idle CPU near zero, private working set at most 5 MB and one process are targets awaiting verification.

The receive buffer is already reused. Keep blocking single-packet I/O until RecvEx/SendEx batching can be measured for latency, ordering and partial sends. Preserve filters, fragmentation copies and conditional checksum handling until packet replay establishes parity.
