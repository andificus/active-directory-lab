<#
.SYNOPSIS
    Assigns test users to their appropriate security groups in the AD lab.

.DESCRIPTION
    Adds test users created by Create-TestUsers.ps1 to their department
    and role based security groups. Also populates file share access groups
    and the all users group.

.PARAMETER DomainDN
    The Distinguished Name of the domain. Example: "DC=lab,DC=local"

.EXAMPLE
    .\Add-UsersToGroups.ps1 -DomainDN "DC=lab,DC=local"

.NOTES
    Requires the Active Directory PowerShell module.
    Run as Administrator or with Domain Admin credentials.
    Run Create-TestUsers.ps1 and Create-SecurityGroups.ps1 first.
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

# --- Group Membership Definitions ---
$memberships = @(
    # IT Department
    @{ User = "aanderson"; Groups = @("GRP-IT", "GRP-Admins", "GRP-Share-IT", "GRP-Share-General", "GRP-AllUsers") },
    @{ User = "bbaker";    Groups = @("GRP-IT", "GRP-HelpDesk", "GRP-Share-IT", "GRP-Share-General", "GRP-AllUsers") },

    # HR Department
    @{ User = "cclark";    Groups = @("GRP-HR", "GRP-Share-HR", "GRP-Share-General", "GRP-AllUsers") },
    @{ User = "ddavis";    Groups = @("GRP-HR", "GRP-Share-HR", "GRP-Share-General", "GRP-AllUsers") },

    # Finance Department
    @{ User = "eevans";    Groups = @("GRP-Finance", "GRP-Share-Finance", "GRP-Share-General", "GRP-AllUsers") },
    @{ User = "ffisher";   Groups = @("GRP-Finance", "GRP-Share-Finance", "GRP-Share-General", "GRP-AllUsers") },

    # Operations Department
    @{ User = "ggreen";    Groups = @("GRP-Operations", "GRP-Share-General", "GRP-AllUsers") },
    @{ User = "hharris";   Groups = @("GRP-Operations", "GRP-Share-General", "GRP-AllUsers") }
)

$added   = 0
$skipped = 0
$failed  = 0

foreach ($membership in $memberships) {
    foreach ($group in $membership.Groups) {
        try {
            $existingMembers = Get-ADGroupMember -Identity $group -ErrorAction Stop |
                               Select-Object -ExpandProperty SamAccountName

            if ($existingMembers -contains $membership.User) {
                Write-Log "Already a member, skipping: $($membership.User) -> $group" "WARNING"
                $skipped++
                continue
            }

            Add-ADGroupMember -Identity $group -Members $membership.User -ErrorAction Stop
            Write-Log "Added $($membership.User) to $group" "SUCCESS"
            $added++
        }
        catch {
            Write-Log "Failed to add $($membership.User) to $group — $($_.Exception.Message)" "ERROR"
            $failed++
        }
    }
}

# --- Summary ---
Write-Host "`n----------------------------------------"
Write-Log "Group membership complete. Added: $added | Skipped: $skipped | Failed: $failed"