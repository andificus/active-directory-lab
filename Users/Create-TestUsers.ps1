<#
.SYNOPSIS
    Creates test user accounts across departments in the AD lab environment.

.DESCRIPTION
    Creates a set of test users spread across IT, HR, Finance, and Operations
    departments. Users are placed in the correct department OUs and configured
    with realistic attributes. Useful for testing GPOs, group policies,
    and access controls.

.PARAMETER DomainDN
    The Distinguished Name of the domain. Example: "DC=lab,DC=local"

.PARAMETER DomainName
    The DNS domain name. Example: "lab.local"

.PARAMETER DefaultPassword
    The default password to set for all test users as a SecureString.
    Defaults to "Welcome1!" if not provided.

.EXAMPLE
    .\Create-TestUsers.ps1 -DomainDN "DC=lab,DC=local" -DomainName "lab.local"

.NOTES
    Requires the Active Directory PowerShell module.
    Run as Administrator or with Domain Admin credentials.
    Run Build-OUStructure.ps1 first to create the OU hierarchy.
#>

param (
    [Parameter(Mandatory = $true)]
    [string]$DomainDN,

    [Parameter(Mandatory = $true)]
    [string]$DomainName,

    [SecureString]$DefaultPassword = (ConvertTo-SecureString "Welcome1!" -AsPlainText -Force)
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

# --- Test User Definitions ---
$testUsers = @(
    # IT Department
    @{ First = "Alice";   Last = "Anderson"; Username = "aanderson"; Department = "IT";         Title = "Systems Engineer";     OU = "OU=IT,OU=Users,OU=Lab,$DomainDN" },
    @{ First = "Brian";   Last = "Baker";    Username = "bbaker";    Department = "IT";         Title = "Help Desk Technician"; OU = "OU=IT,OU=Users,OU=Lab,$DomainDN" },

    # HR Department
    @{ First = "Carol";   Last = "Clark";    Username = "cclark";    Department = "HR";         Title = "HR Manager";           OU = "OU=HR,OU=Users,OU=Lab,$DomainDN" },
    @{ First = "David";   Last = "Davis";    Username = "ddavis";    Department = "HR";         Title = "HR Coordinator";       OU = "OU=HR,OU=Users,OU=Lab,$DomainDN" },

    # Finance Department
    @{ First = "Emily";   Last = "Evans";    Username = "eevans";    Department = "Finance";    Title = "Financial Analyst";    OU = "OU=Finance,OU=Users,OU=Lab,$DomainDN" },
    @{ First = "Frank";   Last = "Fisher";   Username = "ffisher";   Department = "Finance";    Title = "Accountant";           OU = "OU=Finance,OU=Users,OU=Lab,$DomainDN" },

    # Operations Department
    @{ First = "Grace";   Last = "Green";    Username = "ggreen";    Department = "Operations"; Title = "Operations Manager";   OU = "OU=Operations,OU=Users,OU=Lab,$DomainDN" },
    @{ First = "Henry";   Last = "Harris";   Username = "hharris";   Department = "Operations"; Title = "Operations Analyst";   OU = "OU=Operations,OU=Users,OU=Lab,$DomainDN" }
)

$securePassword = $DefaultPassword
$created = 0
$skipped = 0
$failed  = 0

foreach ($user in $testUsers) {
    $fullName = "$($user.First) $($user.Last)"

    try {
        if (Get-ADUser -Filter { SamAccountName -eq $user.Username } -ErrorAction SilentlyContinue) {
            Write-Log "User already exists, skipping: $($user.Username)" "WARNING"
            $skipped++
            continue
        }

        New-ADUser `
            -GivenName             $user.First `
            -Surname               $user.Last `
            -Name                  $fullName `
            -SamAccountName        $user.Username `
            -UserPrincipalName     "$($user.Username)@$DomainName" `
            -Path                  $user.OU `
            -Department            $user.Department `
            -Title                 $user.Title `
            -AccountPassword       $securePassword `
            -Enabled               $true `
            -ChangePasswordAtLogon $true `
            -ErrorAction Stop

        Write-Log "Created user: $($user.Username) ($fullName) — $($user.Department)" "SUCCESS"
        $created++
    }
    catch {
        Write-Log "Failed to create user: $($user.Username) — $($_.Exception.Message)" "ERROR"
        $failed++
    }
}

# --- Summary ---
Write-Host "`n----------------------------------------"
Write-Log "User creation complete. Created: $created | Skipped: $skipped | Failed: $failed"