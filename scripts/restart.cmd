@echo off
call "%~dp0service.cmd" restart
exit /b %errorlevel%
