# =============================================
# Automatic Printer Sharing Fix Script - Windows 10/11
# Fixes common issues like 0x0000011b and RPC Authentication
# Run as Administrator
# =============================================

Write-Host "Starting automatic printer sharing repair..." -ForegroundColor Yellow

# 1. Apply Registry fix for RPC Authentication
Write-Host "Applying RPC Authentication fix..." -ForegroundColor Cyan

$regPath = "HKLM:\SYSTEM\CurrentControlSet\Control\Print"

# Create the key if it doesn't exist
if (-not (Test-Path $regPath)) {
    New-Item -Path $regPath -Force | Out-Null
}

# Set the main fix value
New-ItemProperty -Path $regPath -Name "RpcAuthnLevelPrivacyEnabled" -PropertyType DWord -Value 0 -Force | Out-Null

# Additional RPC settings for better compatibility
$rpcPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows NT\Printers\RPC"
if (-not (Test-Path $rpcPath)) {
    New-Item -Path $rpcPath -Force | Out-Null
}
New-ItemProperty -Path $rpcPath -Name "RpcUseNamedPipeProtocol" -PropertyType DWord -Value 1 -Force | Out-Null
New-ItemProperty -Path $rpcPath -Name "RpcProtocols" -PropertyType DWord -Value 7 -Force | Out-Null
New-ItemProperty -Path $rpcPath -Name "ForceKerberosForRpc" -PropertyType DWord -Value 1 -Force | Out-Null

Write-Host "Registry fixes applied successfully!" -ForegroundColor Green

# 2. Clean and restart Print Spooler service
Write-Host "Cleaning and restarting Print Spooler..." -ForegroundColor Cyan
Stop-Service -Name Spooler -Force -ErrorAction SilentlyContinue
Remove-Item -Path "C:\Windows\System32\spool\PRINTERS\*" -Force -Recurse -ErrorAction SilentlyContinue
Start-Service -Name Spooler
Restart-Service -Name Spooler -Force

# 3. Enable File and Printer Sharing + Network Discovery
Write-Host "Enabling File and Printer Sharing..." -ForegroundColor Cyan
netsh advfirewall firewall set rule group="File and Printer Sharing" new enable=Yes
netsh advfirewall firewall set rule group="Network Discovery" new enable=Yes

# 4. Restart supporting services
Restart-Service -Name fdPHost -Force -ErrorAction SilentlyContinue
Restart-Service -Name fdrespub -Force -ErrorAction SilentlyContinue

Write-Host "`nAutomatic repair completed successfully!" -ForegroundColor Green
Write-Host "Now try connecting to the printer from the other device." -ForegroundColor Yellow
Write-Host "The computer will restart in 10 seconds to apply all changes..." -ForegroundColor Cyan

Start-Sleep -Seconds 10
Restart-Computer -Force