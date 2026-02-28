#Requires -Version 5.1

<#
.SYNOPSIS
    Schliesst periodisch alle Handles mit dem Namen "DiabloCheck For Other Instances".
.DESCRIPTION
    Verwendet Handle64.exe um alle Handles mit dem Namen "DiabloCheck For Other Instances"
    zu finden und zu schliessen. Wiederholt dies alle 10 Sekunden.
    Benoetigt Administratorrechte.
#>

# --- Admin-Prüfung ---
$currentPrincipal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
$isAdmin = $currentPrincipal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)

if (-not $isAdmin) {
    Write-Host "Kein Administratorzugriff! Starte neu mit erhöhten Rechten..." -ForegroundColor Yellow
    $scriptPath = $MyInvocation.MyCommand.Path
    Start-Process -FilePath "powershell.exe" `
        -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$scriptPath`"" `
        -Verb RunAs
    exit
}

# --- Konfiguration ---
$scriptDir   = Split-Path -Parent $MyInvocation.MyCommand.Path
$handle64    = Join-Path $scriptDir "handle\Handle64.exe"
$handleName  = "DiabloII Check For Other Instances"
$intervalSec = 10

# --- Handle64.exe prüfen ---
if (-not (Test-Path $handle64)) {
    Write-Host "FEHLER: Handle64.exe nicht gefunden unter: $handle64" -ForegroundColor Red
    Write-Host "Bitte Handle64.exe im Ordner 'handle' ablegen." -ForegroundColor Red
    Read-Host "Druecke Enter zum Beenden"
    exit 1
}

# --- EULA akzeptieren (einmalig, unterdrückt Prompt bei erstem Start) ---
$null = & $handle64 /accepteula 2>&1

Write-Host "=================================================" -ForegroundColor Cyan
Write-Host "  D2R Handle Closer" -ForegroundColor Cyan
Write-Host "  Ziel-Handle: $handleName" -ForegroundColor Cyan
Write-Host "  Intervall  : ${intervalSec}s" -ForegroundColor Cyan
Write-Host "=================================================" -ForegroundColor Cyan
Write-Host "Mit Strg+C beenden.`n" -ForegroundColor Gray

# --- Hauptschleife ---
while ($true) {
    $timestamp = Get-Date -Format "HH:mm:ss"
    Write-Host "[$timestamp] Suche nach Handles..." -ForegroundColor DarkGray

    # Handle64.exe ausgabe lesen; -a gibt alle Handle-Typen zurück
    $output = & $handle64 -a $handleName 2>&1

    # Zeilen parsen die den gesuchten Handle-Namen enthalten
    # Typisches Format: "Diablo II.exe     pid: 1234  type: Event  1a4: DiabloCheck For Other Instances"
    $pattern = '^\s*(\S.*?)\s+pid:\s*(\d+)\s+type:\s*\S+\s+([0-9a-fA-F]+):'
    $found = 0

    foreach ($line in $output) {
        if ($line -match $pattern) {
            $processName = $Matches[1].Trim()
            $processId   = $Matches[2]
            $handleHex   = $Matches[3]

            Write-Host "  -> Handle gefunden: PID $processId ($processName), Handle 0x$handleHex" -ForegroundColor Yellow

            # Handle schliessen (-c = close, -p = pid, -y = ohne Rückfrage)
            $closeOutput = & $handle64 -c $handleHex -p $processId -y 2>&1
            $closeOutput | ForEach-Object { Write-Host "     $_" -ForegroundColor DarkYellow }

            $found++
        }
    }

    if ($found -eq 0) {
        Write-Host "  Kein Handle gefunden." -ForegroundColor DarkGreen
    } else {
        Write-Host "  $found Handle(s) geschlossen." -ForegroundColor Green
    }

    Start-Sleep -Seconds $intervalSec
}
