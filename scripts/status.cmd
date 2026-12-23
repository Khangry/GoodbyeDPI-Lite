@echo off
call "%~dp0service.cmd" status
exit /b %errorlevel%
