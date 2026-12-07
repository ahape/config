# Variables
$global:Repo = 'C:\src\projects'

# Aliases
Set-Alias -Name vi -Value vim -ErrorAction Ignore

# Custom prompt displayed
function prompt {
  Write-Host "$env:USERNAME@$env:COMPUTERNAME $PWD"
  return "PS> "
}

# Prevent Mojibake when piping and whatnot
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8

# Utilities for Terminal display
. "$PSScriptRoot\..\_Helpers.ps1"

if ($Host.Name -eq 'ConsoleHost' -and $Host.UI.RawUI.WindowTitle) {
  Enable-RecentCommandAutocompleteDropdown
}

if (Get-Module PSReadLine) {
  Set-PSReadLineKeyHandler -Key Enter -ScriptBlock {
    Set-TabTitleToDisplayReadLine

    Rotate-DefaultProfile

    [Microsoft.PowerShell.PSConsoleReadLine]::AcceptLine()
  }
}

Write-Host "Profile loaded: Windows Terminal ($(Get-Date -f 'ddd dd MMM yyyy HH:mm:ss.ffff'))"
