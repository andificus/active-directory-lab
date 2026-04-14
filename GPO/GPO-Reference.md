# GPO Reference

## Overview
Documents the Group Policy Objects applied in the AD lab environment.
Covers password policy, desktop lockdown, drive mapping, and security settings.

---

## GPOs in Use

| GPO Name | Linked To | Purpose |
|---|---|---|
| Default Domain Policy | Domain root | Password and account lockout policy |
| Desktop-Lockdown | OU=Users | Restrict desktop settings for standard users |
| Drive-Mappings | OU=Users | Map network drives by department |
| Security-Baseline | OU=Computers | Apply security baseline to all machines |
| Admin-Restrictions | OU=Users | Prevent standard users from installing software |

---

## Default Domain Policy

### Password Policy
| Setting | Value |
|---|---|
| Minimum password length | 12 characters |
| Password complexity | Enabled |
| Maximum password age | 90 days |
| Minimum password age | 1 day |
| Password history | 10 passwords remembered |

### Account Lockout Policy
| Setting | Value |
|---|---|
| Account lockout threshold | 5 failed attempts |
| Account lockout duration | 30 minutes |
| Reset lockout counter after | 30 minutes |

---

## Desktop-Lockdown GPO

### User Configuration Settings
| Setting | Value |
|---|---|
| Prevent access to Control Panel | Enabled |
| Remove Run from Start Menu | Enabled |
| Disable Command Prompt | Enabled |
| Disable Registry Editing Tools | Enabled |
| Remove Task Manager | Disabled — allow for troubleshooting |

---

## Drive-Mappings GPO

### Mapped Drives by Department
| Drive Letter | Share Path | Filter |
|---|---|---|
| H: | \\FS01\IT | GRP-Share-IT |
| H: | \\FS01\HR | GRP-Share-HR |
| H: | \\FS01\Finance | GRP-Share-Finance |
| G: | \\FS01\General | GRP-Share-General |

Drive mappings use item-level targeting to filter by security group membership.

---

## Security-Baseline GPO

### Computer Configuration Settings
| Setting | Value |
|---|---|
| Windows Firewall | Enabled on all profiles |
| SMB Signing | Required |
| NTP Server | Sync to DC01 |
| Screen lock timeout | 15 minutes |
| Audit logon events | Success and Failure |
| Audit account management | Success and Failure |

---

## Admin-Restrictions GPO

### Software Restriction Settings
| Setting | Value |
|---|---|
| Prevent software installation | Enabled |
| Block access to PowerShell | Disabled — allow for IT staff |
| Prevent cmd.exe for standard users | Enabled |
| Windows Update control | Managed via WSUS |

---

## GPO Processing Order

    Local Policy
        |
    Site Policy
        |
    Domain Policy (Default Domain Policy)
        |
    OU Policy (Security-Baseline, Desktop-Lockdown, Drive-Mappings)

Later policies override earlier ones. OU level GPOs take precedence over domain level.