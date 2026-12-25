# Run in PowerShell as Administrator. Installs OpenSSH Server, key-only for Luna.
$ErrorActionPreference = 'Stop'
$pub = 'ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEwsjeDctOgOaeyxD/kJkJSDHGZWuvSbWQ/3fWC3ltCg phillip@infinity'

$cap = Get-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0
if ($cap.State -ne 'Installed') { Add-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0 }
Start-Service sshd
Set-Service -Name sshd -StartupType Automatic

# Admin users: key goes in administrators_authorized_keys with strict ACLs
$keyFile = "$env:ProgramData\ssh\administrators_authorized_keys"
if (-not (Test-Path $keyFile) -or -not (Select-String -Path $keyFile -SimpleMatch $pub -Quiet)) {
  Add-Content -Path $keyFile -Value $pub
}
icacls $keyFile /inheritance:r /grant 'Administrators:F' /grant 'SYSTEM:F'

# Also per-user key file in case account is not admin
$sshDir = "$env:USERPROFILE\.ssh"
New-Item -ItemType Directory -Force -Path $sshDir | Out-Null
$userKeys = "$sshDir\authorized_keys"
if (-not (Test-Path $userKeys) -or -not (Select-String -Path $userKeys -SimpleMatch $pub -Quiet)) {
  Add-Content -Path $userKeys -Value $pub
}

# Firewall: allow SSH only from LAN + Tailscale, not internet
Get-NetFirewallRule -Name 'OpenSSH-Server-In-TCP' -ErrorAction SilentlyContinue | Disable-NetFirewallRule
if (-not (Get-NetFirewallRule -Name 'Luna-SSH-LAN' -ErrorAction SilentlyContinue)) {
  New-NetFirewallRule -Name 'Luna-SSH-LAN' -DisplayName 'Luna SSH LAN+Tailscale' -Direction Inbound -Protocol TCP -LocalPort 22 -Action Allow -RemoteAddress @('192.168.1.0/24','100.64.0.0/10')
}

Restart-Service sshd
Write-Host "Done. User: $env:USERNAME"
Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.IPAddress -like '192.168.*' -or $_.IPAddress -like '100.*' } | Select-Object IPAddress, InterfaceAlias | Format-Table
