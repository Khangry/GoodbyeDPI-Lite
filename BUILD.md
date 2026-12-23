# Windows x64 build

Install Git for Windows and MSYS2 with make and mingw-w64-x86_64-gcc. Use a clean clone. In PowerShell at the repository root run the following to fetch WinDivert 2.2.2-A and the optional portable LLVM-MinGW toolchain. The script checks both SHA-256 values before extracting them under work.

    ./tools/deps.ps1 -Clang

In the MSYS2 MINGW64 shell, from the same root, run each build sequentially. Each cleans the shared output first.

    bash tools/build.sh gcc
    bash tools/build.sh clang

Both build src/goodbyedpi.exe and run tests without loading the driver. GCC runs -fanalyzer. Both inspect PE flags. The CLI test compiles real filter expressions and stubs driver operations and DNS cache flushing. The standalone application requires elevation.

After the Clang build, package from PowerShell.

    ./tools/package.ps1 -Version v1.0.0-alpha.1

Find the ZIP and SHA-256 under dist. For local benchmarks run bash tools/bench.sh with full git history. To reproduce upstream extract the pinned commit into work/original using that script, then build the unmodified Makefile in MINGW64.

    make -C work/original/src CPREFIX= BIT64=1 WINDIVERTHEADERS=../../WinDivert-2.2.2-A/include WINDIVERTLIBS=../../WinDivert-2.2.2-A/x64

Use the same compiler, SDK and hardware for comparisons. Inspect work/analysis.log and work/pe.txt. A successful build does not validate a live service.
