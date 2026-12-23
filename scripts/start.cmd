@echo off
call "%~dp0service.cmd" start
exit /b %errorlevel%
