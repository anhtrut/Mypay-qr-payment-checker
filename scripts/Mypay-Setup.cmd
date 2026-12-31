@echo off
title Mypay
rem Other downloads lie beside this file: do not run one that is called powershell.exe.
set NoDefaultCurrentDirectoryInExePath=1
echo This installs or updates Mypay on this computer.
echo.
powershell -NoProfile -ExecutionPolicy Bypass -Command "[Net.ServicePointManager]::SecurityProtocol = 'Tls12'; irm https://github.com/anhtrut/Mypay-qr-payment-checker/releases/latest/download/install.ps1 | iex"
echo.
pause
