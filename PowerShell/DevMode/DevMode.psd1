@{
    # Module manifest for DevMode
    RootModule = 'DevMode.psm1'
    ModuleVersion = '1.0.0'
    GUID = 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'

    Author = 'connor-hanan'
    CompanyName = 'Your Organization'
    Copyright = '(c) 2025 Data Engineering Team. All rights reserved.'
    Description = 'Development Mode Power Management Module - Manages Windows power settings during development sessions to prevent sleep/hibernation interruptions for remote work.'

    # Minimum version of the PowerShell engine required
    PowerShellVersion = '5.1'

    # Supported platforms
    CompatiblePSEditions = @('Desktop', 'Core')

    # Functions to export from this module
    FunctionsToExport = @(
        'Start-DevMode',
        'Stop-DevMode',
        'Get-DevModeStatus'
    )

    # Cmdlets to export from this module
    CmdletsToExport = @()

    # Variables to export from this module
    VariablesToExport = @()

    # Aliases to export from this module
    AliasesToExport = @(
        'devon',
        'devoff',
        'devstatus'
    )

    # List of all files packaged with this module
    FileList = @(
        'DevMode.psm1',
        'DevMode.psd1'
    )

    # Private data to pass to the module specified in RootModule/ModuleToProcess
    PrivateData = @{
        PSData = @{
            # Tags applied to this module for online galleries
            Tags = @('Development', 'PowerManagement', 'Remote', 'DevOps', 'DataEngineering')

            # Project URI
            ProjectUri = 'https://www.github.com/connor-hanan/dev-tools'

            # Release notes
            ReleaseNotes = @'
Version 1.0.0
- Initial release
- Start-DevMode: Disable sleep/hibernation during development
- Stop-DevMode: Restore original power settings
- Get-DevModeStatus: Display current power settings and mode status
- Automatic configuration backup and restore
- Admin privilege checking
- Comprehensive error handling and logging
'@
        }
    }
}
