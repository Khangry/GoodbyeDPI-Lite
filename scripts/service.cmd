@echo off
setlocal EnableExtensions DisableDelayedExpansion
set "PATH=%SystemRoot%\System32"
set "SVC=GoodbyeDPILite"
set "APP=%ProgramFiles%\GoodbyeDPI-Lite"
cd /d "%SystemRoot%\System32" || exit /b 1
fltmc.exe >nul 2>&1 || (echo Administrator privileges required. & exit /b 1)
if /i "%~1"=="status" goto status
if /i not "%~dp0"=="%APP%\" (echo Run from the protected Program Files\GoodbyeDPI-Lite directory. & exit /b 1)
if /i "%~1"=="install" goto install
call :owned || exit /b 1
if /i "%~1"=="start" goto start
if /i "%~1"=="stop" goto stop
if /i "%~1"=="restart" goto restart
if /i "%~1"=="uninstall" goto uninstall
exit /b 2

:owned
reg.exe query "HKLM\SYSTEM\CurrentControlSet\Services\%SVC%" /v ImagePath | findstr.exe /i /l /c:"\"%APP%\goodbyedpi.exe\" " >nul
if errorlevel 1 (echo Missing service or unexpected executable path. & exit /b 1)
exit /b 0

:install
for %%F in (goodbyedpi.exe WinDivert.dll WinDivert64.sys options.cmd) do if not exist "%APP%\%%F" (echo Missing %%F & exit /b 1)
call "%APP%\options.cmd" || exit /b 1
sc.exe query %SVC% >nul 2>&1
if errorlevel 1 goto create
call :owned || exit /b 1
call :stop || exit /b 1
sc.exe config %SVC% start= auto binPath= "\"%APP%\goodbyedpi.exe\" %LITE_ARGS%" || exit /b 1
goto recovery
:create
sc.exe create %SVC% type= own start= auto binPath= "\"%APP%\goodbyedpi.exe\" %LITE_ARGS%" DisplayName= "GoodbyeDPI Lite" || exit /b 1
:recovery
sc.exe failure %SVC% reset= 86400 actions= restart/5000/restart/30000/none/0 || exit /b 1
sc.exe failureflag %SVC% 1 || exit /b 1
goto start

:status
sc.exe query %SVC%
exit /b %errorlevel%
:restart
call :stop || exit /b 1
goto start
:uninstall
call :stop || exit /b 1
sc.exe delete %SVC%
exit /b %errorlevel%
:start
call :state 4 && exit /b 0
sc.exe start %SVC% || exit /b 1
call :wait 4
exit /b %errorlevel%
:stop
call :state 1 && exit /b 0
sc.exe stop %SVC% || exit /b 1
call :wait 1
exit /b %errorlevel%
:state
sc.exe query %SVC% | findstr.exe /r /c:": *%1  *" >nul
exit /b %errorlevel%
:wait
for /l %%I in (1,1,30) do (
    call :state %1 && exit /b 0
    timeout.exe /t 1 /nobreak >nul
)
sc.exe query %SVC%
exit /b 1
