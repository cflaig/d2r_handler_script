# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Purpose

This repository contains a Windows utility to allow multiple instances of Diablo II Resurrected (D2R) to run simultaneously by periodically closing the mutex handle `"DiabloII Check For Other Instances"` that D2R uses to prevent multiple instances.

## Files

- **`CloseD2RHandles.ps1`** — Main PowerShell script. Runs as an infinite loop, every 10 seconds finding and closing the target handle via `Handle64.exe`.
- **`start.cmd`** — Double-click launcher. Starts the script with `-ExecutionPolicy Bypass`; admin elevation is handled inside the `.ps1` itself.
- **`handle/Handle64.exe`** — Sysinternals Handle64 tool (must be placed here manually; not committed to git).

## Key Configuration (in `CloseD2RHandles.ps1`)

| Variable | Purpose |
|---|---|
| `$handleName` | The handle name to search for and close |
| `$intervalSec` | Poll interval in seconds (default: 10) |
| `$handle64` | Path to Handle64.exe, relative to script dir |

## Handle64.exe Output Parsing

Handle64 output format per line:
```
ProcessName.exe    pid: 1234  type: Event  1a4: HandleName
```
The regex `'^\s*(\S.*?)\s+pid:\s*(\d+)\s+type:\s*\S+\s+([0-9a-fA-F]+):'` captures process name, PID, and handle hex. Closing is done via `handle64 -c <hex> -p <pid> -y`.

**Important:** Do not use `$pid` as a variable name in PowerShell — it is a read-only automatic variable. Use `$processId` instead.

## Running

On Windows: double-click `start.cmd`. The script will prompt for UAC elevation if not already running as Administrator.

Handle64.exe must be present in the `handle\` subdirectory. The script accepts the Sysinternals EULA automatically on first run (`/accepteula`).
