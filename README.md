# Phillip's MIT Laptop Setup

PowerShell script to set up a Windows laptop for studying at MIT
(Manukau Institute of Technology), Level 4 Health and Wellbeing.

Run after signing in to Windows and doing your MIT login:

    powershell -ExecutionPolicy Bypass -File .\Setup-MIT-Laptop.ps1

Installs Microsoft 365, Teams, OneDrive, Chrome, Firefox, Acrobat Reader,
Zoom, VLC, 7-Zip and Notepad++ via winget, creates MIT course folders,
adds Canvas / Learner Portal / student email desktop shortcuts, enlarges
the mouse pointer, and opens Office 365 + Canvas for sign-in.

Safe to re-run - already-installed apps are skipped.

## Windows Home -> Pro after a clean install

Laptops with a Home key in firmware reinstall Home even if you bought Pro.
Settings > System > Activation > Change product key:
1. Enter the generic Pro upgrade key `VK7JG-NPHTM-C97JM-9MPGT-3V66T`
   (switches edition only, does not activate), restart.
2. Enter your own Pro key to activate.
