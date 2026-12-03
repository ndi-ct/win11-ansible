$pubkey = 'PUBKEY_HIER'

$pw = Read-Host -AsSecureString 'Passwort fuer Konto ansible'
New-LocalUser -Name ansible -Password $pw -PasswordNeverExpires
Add-LocalGroupMember -SID 'S-1-5-32-544' -Member ansible

Add-WindowsCapability -Online -Name OpenSSH.Server~~~~0.0.1.0
Set-Service sshd -StartupType Automatic
Start-Service sshd
Set-NetFirewallRule -Name OpenSSH-Server-In-TCP -RemoteAddress LocalSubnet
# Netz als privat einstufen, sonst verwirft die Firewall SSH im Profil "Oeffentlich"
Get-NetConnectionProfile | Set-NetConnectionProfile -NetworkCategory Private

New-ItemProperty -Path HKLM:\SOFTWARE\OpenSSH -Name DefaultShell -PropertyType String -Force `
  -Value "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe"

$keyfile = "$env:ProgramData\ssh\administrators_authorized_keys"
Set-Content -Path $keyfile -Value $pubkey -Encoding ascii
icacls $keyfile /inheritance:r /grant '*S-1-5-32-544:F' /grant '*S-1-5-18:F'
