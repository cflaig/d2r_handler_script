@echo off
:: D2R Handle Closer - Starter
:: Startet das PowerShell-Script (Admin-Elevation erfolgt im Script selbst)

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0CloseD2RHandles.ps1"

:: Fenster offen halten falls das Script unerwartet endet
if %ERRORLEVEL% NEQ 0 (
    echo.
    echo Script mit Fehlercode %ERRORLEVEL% beendet.
    pause
)
