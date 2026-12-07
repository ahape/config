<#
schtasks.exe /Create `
    /TN "RotateDefaultTerminalPowershellProfile" `
    /SC MINUTE /MO 30 `
    /IT `
    /TR 'pwsh.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File C:\Users\AlanHape\source\repos\config\windows\terminal\RotateDefaultTerminalPowershellProfile.ps1'

# Run it immediately
schtasks.exe /Run /TN "RotateDefaultTerminalPowershellProfile"

# Show details, including next run time and last result
schtasks.exe /Query /TN "RotateDefaultTerminalPowershellProfile" /V /FO LIST

# Remove the scheduled task
schtasks.exe /Delete /TN "RotateDefaultTerminalPowershellProfile"

#>
. $PSScriptRoot/../_Helpers.ps1

Rotate-DefaultProfile
