<#
.SYNOPSIS
    Builds the OU hierarchy for the Active Directory lab environment.

.DESCRIPTION
    Creates a full Organizational Unit structure to simulate a small business
    Active Directory environment. Includes OUs for departments, admin accounts,
    service accounts, and workstations.

.PARAMETER DomainDN
    The Distinguished Name of the domain. Example: "DC=lab,DC=local"

.EXAMPLE
    .\Build-OUStructure.ps1 -DomainDN "DC=lab,DC=local"

.NOTES
    Requires the Active Directory PowerShell module.
    Run as Administrator or with Domain Admin credentials.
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

# --- OU Structure Definition ---
$ouStructure = @(
    # Top level OUs
    @{ Name = "Lab";             Path = $DomainDN },

    # Second level
    @{ Name = "Users";           Path = "OU=Lab,$DomainDN" },
    @{ Name = "Groups";          Path = "OU=Lab,$DomainDN" },
    @{ Name = "Computers";       Path = "OU=Lab,$DomainDN" },
    @{ Name = "Service Accounts";Path = "OU=Lab,$DomainDN" },
    @{ Name = "Admin Accounts";  Path = "OU=Lab,$DomainDN" },

    # Department OUs under Users
    @{ Name = "IT";              Path = "OU=Users,OU=Lab,$DomainDN" },
    @{ Name = "HR";              Path = "OU=Users,OU=Lab,$DomainDN" },
    @{ Name = "Finance";         Path = "OU=Users,OU=Lab,$DomainDN" },
    @{ Name = "Operations";      Path = "OU=Users,OU=Lab,$DomainDN" },

    # Computer OUs
    @{ Name = "Workstations";    Path = "OU=Computers,OU=Lab,$DomainDN" },
    @{ Name = "Servers";         Path = "OU=Computers,OU=Lab,$DomainDN" }
)

$created = 0
$skipped = 0
$failed  = 0

foreach ($ou in $ouStructure) {
    $ouDN = "OU=$($ou.Name),$($ou.Path)"

    try {
        if (Get-ADOrganizationalUnit -Filter { DistinguishedName -eq $ouDN } -ErrorAction SilentlyContinue) {
            Write-Log "OU already exists, skipping: $ouDN" "WARNING"
            $skipped++
            continue
        }

        New-ADOrganizationalUnit `
            -Name                            $ou.Name `
            -Path                            $ou.Path `
            -ProtectedFromAccidentalDeletion $true `
            -ErrorAction Stop

        Write-Log "Created OU: $ouDN" "SUCCESS"
        $created++
    }
    catch {
        Write-Log "Failed to create OU: $ouDN — $($_.Exception.Message)" "ERROR"
        $failed++
    }
}

# --- Summary ---
Write-Host "`n----------------------------------------"
Write-Log "OU build complete. Created: $created | Skipped: $skipped | Failed: $failed"