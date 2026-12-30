Reset AnyDesk (PowerShell)

A PowerShell script to perform a complete cleanup (reset) of AnyDesk on Windows. It stops active services and processes and removes all program data and configuration folders across all user profiles on the machine.

Useful for fixing corrupted configurations, resolving connection/licensing issues, or generating a new clean state (new ID/alias) in AnyDesk.

📥 Download

You can download the latest release directly from GitHub:

Download Reset AnyDesk v1.0.0

⚙️ What the script does

Stops services: Identifies and stops any running service matching AnyDesk*.

Terminates processes: Forcefully ends all remaining AnyDesk processes.

Removes files and configurations: Deletes the data folders located at:

%ProgramData%\AnyDesk

%APPDATA%\AnyDesk (current user)

C:\Users\<user>\AppData\Roaming\AnyDesk (all user profiles on the machine, skipping symbolic links / junction points).

Terminal feedback: Displays the progress of each step and alerts if any folder cannot be removed.

📋 Prerequisites

Operating System: Windows 10 / 11 or Windows Server

PowerShell: Version 5.1 or higher (included with Windows)

Privileges: Must be run as Administrator (#Requires -RunAsAdministrator)

🚀 How to use

Download the script from the Releases page or clone this repository:

git clone https://github.com/rocaster/Reset-Anydesk.git
cd Reset-Anydesk


Open Windows PowerShell as Administrator:

Press Win, type PowerShell, right-click it, and select Run as administrator.

Navigate to the folder containing reset-anydesk.ps1 and run:

.\reset-anydesk.ps1


Note on Execution Policy:

If Windows blocks script execution, temporarily allow it for the current session only using the command below, then run the script again:

Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\reset-anydesk.ps1


Wait for the Concluído. message (Done) and open AnyDesk normally. It will recreate the configuration folders from scratch.

⚠️ Important Notice

When running this script, all local AnyDesk data will be erased for all users on the computer, including:

Connection and session history

Locally saved contacts/favorites

Custom settings

Unattended access passwords (if configured)

🛠️ Troubleshooting

Warning "Não consegui apagar <folder>": A file might still be in use by the system or locked by antivirus software. Restart the computer and run the script again before opening AnyDesk.

Permission error: Make sure PowerShell was opened using Run as administrator.

📄 License

This project is free to use. Feel free to use, modify, and distribute it.
