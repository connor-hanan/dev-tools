# DevMode.psm1
# Development Mode Power Management Module
# Author: Connor Hanan

# Module-level variables
$script:ConfigPath = "$env:USERPROFILE\.dev-mode-config.json"

#region Helper Functions

function Write-DevModeLog {
    <#
    .SYNOPSIS
    Writes formatted log messages with timestamps and color coding.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$true)]
        [string]$Message,

        [Parameter(Mandatory=$false)]
        [ValidateSet("INFO", "WARN", "ERROR", "SUCCESS")]
        [string]$Level = "INFO"
    )

    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $color = switch ($Level) {
        "INFO"    { "Cyan" }
        "WARN"    { "Yellow" }
        "ERROR"   { "Red" }
        "SUCCESS" { "Green" }
        default   { "White" }
    }

    Write-Host "[$timestamp] [$Level] $Message" -ForegroundColor $color
}

function Test-AdminPrivileges {
    <#
    .SYNOPSIS
    Tests if the current PowerShell session is running with Administrator privileges.
    #>
    [CmdletBinding()]
    [OutputType([bool])]
    param()

    $currentUser = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = New-Object Security.Principal.WindowsPrincipal($currentUser)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Get-CurrentPowerSettings {
    <#
    .SYNOPSIS
    Retrieves current Windows power settings for sleep timeouts.
    #>
    [CmdletBinding()]
    [OutputType([hashtable])]
    param()

    try {
        $acTimeout = (powercfg /q SCHEME_CURRENT SUB_SLEEP STANDBYIDLE | Select-String "AC Power Setting Index" | ForEach-Object { ($_ -split ":")[1].Trim() })
        $dcTimeout = (powercfg /q SCHEME_CURRENT SUB_SLEEP STANDBYIDLE | Select-String "DC Power Setting Index" | ForEach-Object { ($_ -split ":")[1].Trim() })

        return @{
            AcTimeout = [int]("0x" + $acTimeout)
            DcTimeout = [int]("0x" + $dcTimeout)
        }
    }
    catch {
        Write-DevModeLog "Failed to get current power settings: $($_.Exception.Message)" "ERROR"
        return $null
    }
}

function Save-PowerConfig {
    <#
    .SYNOPSIS
    Saves current power configuration to a JSON file.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$true)]
        [hashtable]$Config
    )

    try {
        $Config | ConvertTo-Json | Set-Content -Path $script:ConfigPath
        Write-DevModeLog "Power configuration saved to $script:ConfigPath" "SUCCESS"
    }
    catch {
        Write-DevModeLog "Failed to save configuration: $($_.Exception.Message)" "ERROR"
        throw
    }
}

function Restore-PowerConfig {
    <#
    .SYNOPSIS
    Restores power configuration from saved JSON file or returns defaults.
    #>
    [CmdletBinding()]
    [OutputType([hashtable])]
    param(
        [Parameter(Mandatory=$false)]
        [int]$DefaultAcTimeout = 30,

        [Parameter(Mandatory=$false)]
        [int]$DefaultDcTimeout = 15
    )

    if (-not (Test-Path $script:ConfigPath)) {
        Write-DevModeLog "No saved configuration found. Using default values." "WARN"
        return @{
            AcTimeout = $DefaultAcTimeout * 60  # Convert to seconds
            DcTimeout = $DefaultDcTimeout * 60
        }
    }

    try {
        $config = Get-Content $script:ConfigPath | ConvertFrom-Json
        return @{
            AcTimeout = $config.AcTimeout
            DcTimeout = $config.DcTimeout
        }
    }
    catch {
        Write-DevModeLog "Failed to load saved configuration: $($_.Exception.Message)" "ERROR"
        return $null
    }
}

#region Public Functions

function Start-DevMode {
    <#
    .SYNOPSIS
    Enables development mode by disabling Windows sleep and hibernation.

    .DESCRIPTION
    Saves current power settings and disables sleep/hibernation to prevent
    interruptions during remote development sessions. Original settings are
    automatically saved for later restoration.

    .PARAMETER Force
    Forces activation even if development mode appears to already be active.

    .EXAMPLE
    Start-DevMode
    Enables development mode with default settings.

    .EXAMPLE
    Start-DevMode -Force
    Forces development mode activation even if already active.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$false)]
        [switch]$Force
    )

    # Check admin privileges
    if (-not (Test-AdminPrivileges)) {
        Write-DevModeLog "This command requires Administrator privileges!" "ERROR"
        Write-DevModeLog "Please run PowerShell as Administrator and try again." "ERROR"
        return
    }

    Write-DevModeLog "Starting Development Mode..." "INFO"

    # Check if already active
    $currentSettings = Get-CurrentPowerSettings
    if ($currentSettings -and $currentSettings.AcTimeout -eq 0 -and -not $Force) {
        Write-DevModeLog "Development mode appears to already be active. Use -Force to override." "WARN"
        Get-DevModeStatus
        return
    }

    # Save current settings
    if ($currentSettings) {
        Save-PowerConfig -Config $currentSettings
    }

    # Disable sleep/hibernation
    try {
        powercfg /change standby-timeout-ac 0
        powercfg /change standby-timeout-dc 0
        powercfg /change hibernate-timeout-ac 0
        powercfg /change hibernate-timeout-dc 0

        Write-DevModeLog "Development mode activated successfully!" "SUCCESS"
        Write-DevModeLog "Sleep and hibernation disabled on AC and DC power" "INFO"
        Write-DevModeLog "Run 'Stop-DevMode' to restore original settings" "INFO"
    }
    catch {
        Write-DevModeLog "Failed to set development mode: $($_.Exception.Message)" "ERROR"
        throw
    }
}

function Stop-DevMode {
    <#
    .SYNOPSIS
    Disables development mode and restores original Windows power settings.

    .DESCRIPTION
    Restores the original power settings that were saved when development mode
    was started. If no saved settings exist, uses reasonable defaults.

    .PARAMETER RestoreAcTimeout
    Default AC power timeout in minutes if no saved settings exist (default: 30).

    .PARAMETER RestoreDcTimeout
    Default DC power timeout in minutes if no saved settings exist (default: 15).

    .EXAMPLE
    Stop-DevMode
    Restores original power settings.

    .EXAMPLE
    Stop-DevMode -RestoreAcTimeout 60 -RestoreDcTimeout 30
    Restores with custom default timeouts if no saved settings exist.
    #>
    [CmdletBinding()]
    param(
        [Parameter(Mandatory=$false)]
        [int]$RestoreAcTimeout = 30,

        [Parameter(Mandatory=$false)]
        [int]$RestoreDcTimeout = 15
    )

    # Check admin privileges
    if (-not (Test-AdminPrivileges)) {
        Write-DevModeLog "This command requires Administrator privileges!" "ERROR"
        Write-DevModeLog "Please run PowerShell as Administrator and try again." "ERROR"
        return
    }

    Write-DevModeLog "Stopping Development Mode..." "INFO"

    $savedConfig = Restore-PowerConfig -DefaultAcTimeout $RestoreAcTimeout -DefaultDcTimeout $RestoreDcTimeout
    if (-not $savedConfig) {
        Write-DevModeLog "Failed to restore configuration" "ERROR"
        return
    }

    try {
        # Convert seconds back to minutes for powercfg
        $acMinutes = [math]::Round($savedConfig.AcTimeout / 60)
        $dcMinutes = [math]::Round($savedConfig.DcTimeout / 60)

        powercfg /change standby-timeout-ac $acMinutes
        powercfg /change standby-timeout-dc $dcMinutes
        powercfg /change hibernate-timeout-ac $acMinutes
        powercfg /change hibernate-timeout-dc $dcMinutes

        Write-DevModeLog "Power settings restored successfully!" "SUCCESS"
        Write-DevModeLog "AC timeout: $acMinutes minutes, DC timeout: $dcMinutes minutes" "INFO"

        # Clean up config file
        if (Test-Path $script:ConfigPath) {
            Remove-Item $script:ConfigPath -Force
            Write-DevModeLog "Configuration file cleaned up" "SUCCESS"
        }
    }
    catch {
        Write-DevModeLog "Failed to restore power settings: $($_.Exception.Message)" "ERROR"
        throw
    }
}

function Get-DevModeStatus {
    <#
    .SYNOPSIS
    Displays current development mode status and power settings.

    .DESCRIPTION
    Shows the current Windows power settings and indicates whether
    development mode is currently active.

    .EXAMPLE
    Get-DevModeStatus
    Displays current power settings and development mode status.
    #>
    [CmdletBinding()]
    param()

    Write-DevModeLog "Current Power Settings Status:" "INFO"

    $currentSettings = Get-CurrentPowerSettings
    if ($currentSettings) {
        $acMinutes = [math]::Round($currentSettings.AcTimeout / 60)
        $dcMinutes = [math]::Round($currentSettings.DcTimeout / 60)

        Write-Host "AC Power Timeout: $acMinutes minutes" -ForegroundColor Cyan
        Write-Host "DC Power Timeout: $dcMinutes minutes" -ForegroundColor Cyan

        $isDevMode = ($currentSettings.AcTimeout -eq 0 -and $currentSettings.DcTimeout -eq 0)
        $status = if ($isDevMode) { "ACTIVE" } else { "INACTIVE" }
        $color = if ($isDevMode) { "Green" } else { "Yellow" }

        Write-Host "Development Mode: $status" -ForegroundColor $color

        if (Test-Path $script:ConfigPath) {
            Write-Host "Saved configuration found: $script:ConfigPath" -ForegroundColor Cyan
        }
    }
}

#region Aliases

# Create user-friendly aliases
New-Alias -Name "devon" -Value "Start-DevMode" -Force
New-Alias -Name "devoff" -Value "Stop-DevMode" -Force
New-Alias -Name "devstatus" -Value "Get-DevModeStatus" -Force

# Module initialization message
Write-Host "DevMode module loaded successfully!" -ForegroundColor Green
Write-Host "Available commands: Start-DevMode (devon), Stop-DevMode (devoff), Get-DevModeStatus (devstatus)" -ForegroundColor Cyan