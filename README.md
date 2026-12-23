# GoodbyeDPI Lite

Windows 11 x64 console utility and native Windows service in C, forked from [ValdikSS/GoodbyeDPI](https://github.com/ValdikSS/GoodbyeDPI/tree/f593a276f9ec753889f80208c6a7c5cf455df94a). It processes selected traffic using WinDivert. Use only on networks where you have permission.

**Experimental v1.0.0-alpha.1**. Driver, network and boot tests are pending. Use an isolated Windows test machine. The application EXE is unsigned. Keep Defender, HVCI and Secure Boot enabled. Stop testing if a security product or anti-cheat blocks the driver. Compatibility with Vanguard is unknown.

Lite retains the original mode and option definitions, including default -9. It checks truncated SNI and payload bounds, avoids allocations for duplicate TCP/DNS records and waits for filter initialization before reporting service readiness. It uses a blocking receive loop and a single native service process.

The Clang x64 EXE measures 69,120 bytes. GCC produced 102,912 bytes for Lite and 109,568 bytes for upstream. See [measurements and limitations](BENCHMARK.md), [CLI reference](CLI.md) and [build instructions](BUILD.md).

## Test installation

1. Download the x64 ZIP and its SHA-256 file from [Releases](https://github.com/Khangry/GoodbyeDPI-Lite/releases). Compare Get-FileHash output with the checksum. Verify the digital signature of WinDivert64.sys.
2. As administrator, extract directly into C:\Program Files\GoodbyeDPI-Lite on a standard Windows installation. Use the native Program Files folder on other drives. Only administrators and SYSTEM should have write access. Never grant ordinary users write access to the EXE, DLL, scripts or configuration.
3. For a foreground trial run goodbyedpi.exe -9 in an elevated terminal. Stop with Ctrl+C before installing the service.
4. Review options.cmd. Start with a preset such as -9. Keep the assignment syntax, use absolute paths without spaces for lists and avoid shell metacharacters. Run install.cmd elevated to register and start GoodbyeDPILite. It runs as LocalSystem automatically before sign-in. SCM requests recovery after an unexpected process exit, first after 5 seconds and then at 5-minute intervals. A reported startup error leaves the service stopped.
5. Check status.cmd and the Windows System event log. Use start.cmd, stop.cmd or restart.cmd as needed. Re-run install.cmd to apply changed arguments. Restart alone uses the registered command line.

## Upgrade or remove

Back up the old package and configuration. Stop the service and check that it is stopped. Replace files only after verifying the new package. Preserve your options.cmd and run install.cmd. If startup fails, inspect status and Event Viewer. Restore the previous files and configuration while stopped, then run install.cmd again.

Run uninstall.cmd elevated to stop and delete only GoodbyeDPILite. Remove the extracted directory after saving personal files. Shared WinDivert services are left alone. Never delete a shared driver to resolve a conflict.

## License

Apache-2.0. Original copyright and history retained. [Third-party notices](THIRD_PARTY_NOTICES.md) cover WinDivert and bundled source. See [changes](CHANGELOG.md) and [security reporting](SECURITY.md).
