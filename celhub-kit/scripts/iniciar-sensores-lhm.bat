@echo off
powershell.exe -NoProfile -Command "Start-Process -FilePath '%~dp0sensors\LibreHardwareMonitor\LibreHardwareMonitor.exe' -WorkingDirectory '%~dp0sensors\LibreHardwareMonitor' -Verb RunAs"
