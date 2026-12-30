# Reset-AnyDesk

A PowerShell script to perform a complete cleanup and reset of AnyDesk on Windows. It stops running services and processes and removes all configuration and data folders across all user profiles on the machine—useful for clearing corrupted settings, resolving connection issues, or fixing duplicate AnyDesk IDs on cloned machines.

> **Do not run this script from inside an AnyDesk session.** It closes the connection and removes the unattended access password, so you can lose access to the remote machine. Run it locally or through another remote access tool.

## Download

You can download the latest release directly from GitHub:

**[Download the latest release](https://github.com/rocaster/Reset-Anydesk/releases/latest)**

The source is in this repository: [`reset-anydesk.ps1`](reset-anydesk.ps1). Read it before running it as Administrator.

## What It Does

- Lists the folders it found and asks for confirmation.
- Stops any running AnyDesk service.
- Forcefully terminates all remaining AnyDesk processes.
- Removes the program's data and configuration folders in `C:\ProgramData\AnyDesk` and `AppData\Roaming\AnyDesk` for all users on the computer.
- Optionally backs up those folders first (`-Backup`).
- Ends with exit code `1` if AnyDesk could not be stopped or a folder could not be backed up or removed.

## Requirements

- Windows OS
- Windows PowerShell 5.1 or later, running with **Administrator** privileges (`#Requires -RunAsAdministrator`)

## How to Use

1. **Download or save the script:** Download `reset-anydesk.ps1` from the [latest release](https://github.com/rocaster/Reset-Anydesk/releases/latest), or copy the code into Notepad and save it as `reset-anydesk.ps1` (change the file type to "All Files" so it doesn't save as `.txt`).
2. **Open PowerShell as Administrator:** Click the Start menu, type `PowerShell`, right-click **Windows PowerShell**, and select **Run as administrator**.
3. **Navigate to the file's folder** (if necessary), for example:
   ```powershell
   cd C:\Path\To\Folder
   ```
4. **Run the script:**
   ```powershell
   .\reset-anydesk.ps1
   ```
   *(If Windows blocks execution due to the script policy, run this first and then execute the script again:)*
   ```powershell
   Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
   ```
5. **Confirm and wait:** Check the list of folders and confirm. When **`Done.`** appears, everything was removed. If a warning appears instead, see [Warnings](#warnings).
6. **Open AnyDesk again:** When launched, the program will recreate the configuration folders from scratch (and generate a new ID/clean state).

## Options

| Command | What it does |
|---|---|
| `.\reset-anydesk.ps1 -WhatIf` | Shows what would be stopped and deleted, without changing anything. |
| `.\reset-anydesk.ps1 -Backup` | Copies each folder to `C:\ProgramData\AnyDesk-Backup-<timestamp>` before deleting it. Only Administrators and SYSTEM can read the backup. |
| `.\reset-anydesk.ps1 -Force` | Skips the confirmation prompt, for automation. |

The backup contains the AnyDesk ID and access settings. Delete it when you no longer need it.

## Warnings

- This script requires **Administrator** privileges to run.
- Deleting configuration folders will permanently remove **locally saved contacts, session history, custom settings, and unattended access passwords** for all user profiles on the machine.
- If PowerShell displays a warning like `Could not back up or delete...`, a file is likely still in use. Restart the computer and run the script again before opening AnyDesk.

## Disclaimer

This is an independent project. It is not affiliated with or endorsed by AnyDesk Software GmbH.

## License

This project is open source.
