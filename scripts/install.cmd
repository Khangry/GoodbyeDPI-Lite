@echo off
call "%~dp0service.cmd" install
exit /b %errorlevel%
