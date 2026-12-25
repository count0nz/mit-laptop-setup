# Phillip's MIT Laptop Setup

PowerShell script to set up a Windows laptop for studying at MIT
(Manukau Institute of Technology), Level 4 Health and Wellbeing.

Run after signing in to Windows and doing your MIT login. Easiest way,
straight from GitHub in PowerShell (run as Administrator for the
device-join block):

    irm https://raw.githubusercontent.com/count0nz/mit-laptop-setup/main/Setup-MIT-Laptop.ps1 | iex

Or download the script and run the file:

    powershell -ExecutionPolicy Bypass -File .\Setup-MIT-Laptop.ps1

Installs Microsoft 365, Teams, OneDrive, Chrome, Firefox, Acrobat Reader,
VLC, 7-Zip, Notepad++, Zotero, ShareX and Everything via winget, creates
MIT course folders inside OneDrive, adds Canvas / Learner Portal / student
email desktop shortcuts, enlarges the mouse pointer, blocks the MIT
organisation device-join prompt, sets Office to save to the MIT Assignments
folder, upgrades all winget apps, and opens Office 365 + Canvas for sign-in.

Safe to re-run - already-installed apps are skipped.

## Windows Home -> Pro after a clean install

Laptops with a Home key in firmware reinstall Home even if you bought Pro.
Settings > System > Activation > Change product key:
1. Enter the generic Pro upgrade key `VK7JG-NPHTM-C97JM-9MPGT-3V66T`
   (switches edition only, does not activate), restart.
2. Enter your own Pro key to activate.
