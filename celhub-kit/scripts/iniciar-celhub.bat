@echo off
set "PATH=%~dp0platform-tools;%PATH%"
start "" /D "%~dp0app" "%~dp0app\PhoneBoxAgent.exe"
