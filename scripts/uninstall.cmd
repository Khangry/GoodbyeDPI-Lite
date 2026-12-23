@echo off
call "%~dp0service.cmd" uninstall
exit /b %errorlevel%
