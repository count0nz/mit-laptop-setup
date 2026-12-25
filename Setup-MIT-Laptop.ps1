<#
  Phillip's MIT laptop setup
  Run AFTER you have signed in to Windows and done your MIT login.
  Right-click > Run with PowerShell, or from PowerShell:
    powershell -ExecutionPolicy Bypass -File .\Setup-MIT-Laptop.ps1
  Safe to re-run: winget skips anything already installed.
#>
$ErrorActionPreference = 'Continue'
Write-Host "=== Phillip's MIT laptop setup ===" -ForegroundColor Cyan

# --- 1. Apps via winget ---
$apps = @(
  @{ Id = 'Microsoft.Office';          Name = 'Microsoft 365 (Word/Excel/PowerPoint/Outlook/OneNote)' },
  @{ Id = 'Microsoft.Teams';           Name = 'Microsoft Teams' },
  @{ Id = 'Microsoft.OneDrive';        Name = 'OneDrive' },
  @{ Id = 'Google.Chrome';             Name = 'Google Chrome' },
  @{ Id = 'Mozilla.Firefox';           Name = 'Firefox' },
  @{ Id = 'Adobe.Acrobat.Reader.64-bit'; Name = 'Adobe Acrobat Reader (PDFs/forms)' },
  @{ Id = 'VideoLAN.VLC';              Name = 'VLC (lecture videos)' },
  @{ Id = '7zip.7zip';                 Name = '7-Zip' },
  @{ Id = 'Notepad++.Notepad++';       Name = 'Notepad++' },
  @{ Id = 'DigitalScholar.Zotero';     Name = 'Zotero (assignment referencing)' },
  @{ Id = 'ShareX.ShareX';             Name = 'ShareX (screenshots)' },
  @{ Id = 'voidtools.Everything';      Name = 'Everything (fast file search)' }
)
foreach ($app in $apps) {
  Write-Host "`nInstalling $($app.Name)..." -ForegroundColor Yellow
  winget install --id $app.Id --exact --silent --accept-package-agreements --accept-source-agreements
}

# --- 2. MIT folders (inside OneDrive so they sync/back up; falls back to Documents) ---
$oneDrive = $env:OneDrive
if (-not $oneDrive -or -not (Test-Path $oneDrive)) {
  $candidate = Join-Path $env:USERPROFILE 'OneDrive'
  if (Test-Path $candidate) { $oneDrive = $candidate }
}
if ($oneDrive -and (Test-Path $oneDrive)) {
  $base = Join-Path $oneDrive 'MIT Level 4'
} else {
  $base = Join-Path $env:USERPROFILE 'Documents\MIT Level 4'
  Write-Host "OneDrive folder not found yet - using Documents. Sign in to OneDrive, then re-run." -ForegroundColor Yellow
}
$folders = @(
  'Semester 1\Effective Communication',
  'Semester 1\Cultural Diversity',
  'Semester 1\NZ Healthcare System',
  'Semester 1\Professional Practice',
  'Semester 2',
  'Assignments',
  'Placement',
  'Forms and ID'
)
foreach ($f in $folders) { New-Item -ItemType Directory -Force -Path (Join-Path $base $f) | Out-Null }
Write-Host "`nMIT folders created in $base" -ForegroundColor Green

# --- 2b. New documents go to the MIT folder, not OneDrive root ---
# Word/Excel/PowerPoint default save location -> OneDrive\MIT Level 4\Assignments
if ($oneDrive -and (Test-Path $oneDrive)) {
  $saveTo = Join-Path $base 'Assignments'
  foreach ($ver in '16.0') {
    foreach ($appName in 'Word','Excel','PowerPoint') {
      $key = "HKCU:\Software\Microsoft\Office\$ver\$appName\Options"
      if (-not (Test-Path $key)) { New-Item -Path $key -Force | Out-Null }
      Set-ItemProperty -Path $key -Name 'DOC-PATH' -Value $saveTo -ErrorAction SilentlyContinue
    }
  }
  Write-Host "Office default save folder set to $saveTo (no more OneDrive root clutter)." -ForegroundColor Green
}

# --- 3. Desktop shortcuts to MIT tools ---
$desktop = [Environment]::GetFolderPath('Desktop')
$links = @{
  'MIT Canvas'        = 'https://canvas.manukau.ac.nz'
  'MIT Learner Portal'= 'https://learnerportal.manukau.ac.nz'
  'MIT Student Email' = 'https://www.outlook.com/manukaumail.com'
  'MIT Onboarding'    = 'https://www.manukau.ac.nz/onboarding'
  'Office 365'        = 'https://www.office.com'
}
foreach ($name in $links.Keys) {
  $shortcut = Join-Path $desktop "$name.url"
  "[InternetShortcut]`nURL=$($links[$name])" | Set-Content -Path $shortcut -Encoding ASCII
}
Write-Host "Desktop shortcuts added: Canvas, Learner Portal, Student Email, Onboarding, Office 365" -ForegroundColor Green

# --- 4. Low-vision friendly: bigger text cursor + mouse pointer ---
# (Display scaling: Settings > System > Display > Scale - set ~125% to taste)
Set-ItemProperty -Path 'HKCU:\Control Panel\Cursors' -Name 'CursorBaseSize' -Value 48 -ErrorAction SilentlyContinue
Write-Host "Mouse pointer enlarged (takes effect after sign-out/in)." -ForegroundColor Green

# --- 5. Keep this laptop YOURS: block the "join organisation / let MIT manage
#        my device" prompt when signing in with your MIT account ---
# Needs admin; if it fails, re-run PowerShell as Administrator.
try {
  $wj = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WorkplaceJoin'
  if (-not (Test-Path $wj)) { New-Item -Path $wj -Force | Out-Null }
  Set-ItemProperty -Path $wj -Name 'BlockAADWorkplaceJoin' -Value 1 -Type DWord
  Write-Host "Organisation device-join prompt blocked - sign in to apps only, laptop stays yours." -ForegroundColor Green
} catch {
  Write-Host "Could not set join block (run as Administrator). Manual fallback: untick 'Allow my organisation to manage my device' / choose 'No, sign in to this app only'." -ForegroundColor Yellow
}

# --- 6. Open the sign-in pages so you can log in ---
Write-Host "`nOpening Office 365 and Canvas - sign in with your MIT student email." -ForegroundColor Cyan
Start-Process 'https://www.office.com'
Start-Process 'https://canvas.manukau.ac.nz'

# --- 7. Update everything winget knows about ---
Write-Host "`nUpdating all apps with winget..." -ForegroundColor Yellow
winget upgrade --all --include-unknown --silent --accept-package-agreements --accept-source-agreements

Write-Host "`n=== Done ===" -ForegroundColor Cyan
Write-Host "Next steps:"
Write-Host " 1. Sign in to Word/Outlook/Teams/OneDrive with your MIT student email (hard326@manukaumail.com) - that activates your free Office 365."
Write-Host " 2. Check Canvas shows your Semester 1 courses."
Write-Host " 3. Learner Portal uses a DIFFERENT password - details were emailed to your MIT email."
Write-Host " 4. On campus, join MIT-Wireless with your MIT username/password."
Read-Host "Press Enter to close"
