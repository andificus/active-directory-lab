<#
.SYNOPSIS
    Creates department and role based security groups in the AD lab environment.

.DESCRIPTION
    Creates a set of security groups organized by department and role.
    Groups are placed in the correct OU and configured for use with
    file share permissions, GPO filtering, and access control.

.PARAMETER DomainDN
    The Distinguished Name of the domain. Example: "DC=lab,DC=local"

.EXAMPLE
    .\Create-SecurityGroups.ps1 -DomainDN "DC=lab,DC=local"

.NOTES
    Requires the Active Directory PowerShell module.
    Run as Administrator or with Domain Admin credentials.
    Run Build-OUStructure.ps1 first to create the OU hierarchy.
#>

param (
    [Parameter(Mandatory = $true)]
    [string]$DomainDN
)

# --- Logging Function ---
function Write-Log {
    param([string]$Message, [string]$Level = "INFO")
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $entry = "[$timestamp] [$Level] $Message"
    switch ($Level) {
        "INFO"    { Write-Host $entry -ForegroundColor Cyan }
        "SUCCESS" { Write-Host $entry -ForegroundColor Green }
        "WARNING" { Write-Host $entry -ForegroundColor Yellow }
        "ERROR"   { Write-Host $entry -ForegroundColor Red }
    }
}

# --- Check for AD Module ---
if (-not (Get-Module -ListAvailable -Name ActiveDirectory)) {
    Write-Log "Active Directory module not found. Please install RSAT." "ERROR"
    exit 1
}
Import-Module ActiveDirectory

# --- Group Definitions ---
$groups = @(
    # Department Groups
    @{ Name = "GRP-IT";         Description = "IT Department users";         OU = "OU=Groups,OU=Lab,$DomainDN" },
    @{ Name = "GRP-HR";         Description = "HR Department users";         OU = "OU=Groups,OU=Lab,$DomainDN" },
    @{ Name = "GRP-Finance";    Description = "Finance Department users";    OU = "OU=Groups,OU=Lab,$DomainDN" },
    @{ Name = "GRP-Operations"; Description = "Operations Department users"; OU = "OU=Groups,OU=Lab,$DomainDN" },

    # Role Based Groups
    @{ Name = "GRP-Admins";     Description = "IT Administrators";           OU = "OU=Groups,OU=Lab,$DomainDN" },
    @{ Name = "GRP-HelpDesk";   Description = "Help Desk Technicians";       OU = "OU=Groups,OU=Lab,$DomainDN" },
    @{ Name = "GRP-AllUsers";   Description = "All standard domain users";   OU = "OU=Groups,OU=Lab,$DomainDN" },

    # File Share Access Groups
    @{ Name = "GRP-Share-IT";       Description = "Access to IT file share";       OU = "OU=Groups,OU=Lab,$DomainDN" },
    @{ Name = "GRP-Share-HR";       Description = "Access to HR file share";       OU = "OU=Groups,OU=Lab,$DomainDN" },
    @{ Name = "GRP-Share-Finance";  Description = "Access to Finance file share";  OU = "OU=Groups,OU=Lab,$DomainDN" },
    @{ Name = "GRP-Share-General";  Description = "Access to General file share";  OU = "OU=Groups,OU=Lab,$DomainDN" }
)

$created = 0
$skipped = 0
$failed  = 0

foreach ($group in $groups) {
    try {
        if (Get-ADGroup -Filter { Name -eq $group.Name } -ErrorAction SilentlyContinue) {
            Write-Log "Group already exists, skipping: $($group.Name)" "WARNING"
            $skipped++
            continue
        }

        New-ADGroup `
            -Name          $group.Name `
            -Path          $group.OU `
            -GroupScope    Global `
            -GroupCategory Security `
            -Description   $group.Description `
            -ErrorAction Stop

        Write-Log "Created group: $($group.Name)" "SUCCESS"
        $created++
    }
    catch {
        Write-Log "Failed to create group: $($group.Name) — $($_.Exception.Message)" "ERROR"
        $failed++
    }
}

# --- Summary ---
Write-Host "`n----------------------------------------"
Write-Log "Group creation complete. Created: $created | Skipped: $skipped | Failed: $failed"