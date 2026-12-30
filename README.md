# Reset-AnyDesk

A PowerShell script to perform a complete cleanup and reset of AnyDesk on Windows. It stops running services and processes and removes all configuration and data folders across all user profiles on the machine—useful for resetting the AnyDesk ID/alias, clearing corrupted settings, or resolving connection and license issues.

## Download

You can download the latest release directly from GitHub:

**[Download v1.0.0](https://github.com/rocaster/Reset-Anydesk/releases/tag/v1.0.0)**

## What It Does

- Stops any running AnyDesk service.
- Forcefully terminates all remaining AnyDesk processes.
- Removes the program's data and configuration folders in `C:\ProgramData\AnyDesk` and `AppData\Roaming\AnyDesk` for all users on the computer.

## Requirements

- Windows OS
- PowerShell running with **Administrator** privileges (`#Requires -RunAsAdministrator`)

## How to Use

1. **Download or save the script:** Download `reset-anydesk.ps1` from the [v1.0.0 release page](https://github.com/rocaster/Reset-Anydesk/releases/tag/v1.0.0), or copy the code into Notepad and save it as `reset-anydesk.ps1` (change the file type to "All Files" so it doesn't save as `.txt`).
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
5. **Wait for completion:** The terminal will display the stopped services, terminated processes, and deleted folders. When **`Concluído.`** (Done) appears, the process is finished.
6. **Open AnyDesk again:** When launched, the program will recreate the configuration folders from scratch (and generate a new ID/clean state).

## Warnings

- This script requires **Administrator** privileges to run.
- Deleting configuration folders will permanently remove **locally saved contacts, session history, custom settings, and unattended access passwords** for all user profiles on the machine.
- If PowerShell displays a warning like `"Não consegui apagar..."` (Could not delete...), a file is likely still in use. Restart the computer and run the script again before opening AnyDesk.

## License

This project is open source.
