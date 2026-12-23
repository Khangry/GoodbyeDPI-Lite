@echo off
call "%~dp0service.cmd" stop
exit /b %errorlevel%
