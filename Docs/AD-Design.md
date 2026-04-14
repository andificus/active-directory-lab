# Active Directory Design

## Overview
This document covers the design decisions behind the AD lab environment.
Built to simulate a real small business Active Directory deployment and
serve as a reference for administration and troubleshooting.

---

## Domain Design

| Setting | Value |
|---|---|
| Domain Name | lab.local |
| Forest Functional Level | Windows Server 2016 |
| Domain Functional Level | Windows Server 2016 |
| Domain Controllers | DC01 (primary) |
| DNS | Integrated with AD on DC01 |
| DHCP | Handled by pfSense |

---

## OU Structure

    lab.local
        |
        OU=Lab
            |
            OU=Users
            |   |--- OU=IT
            |   |--- OU=HR
            |   |--- OU=Finance
            |   |--- OU=Operations
            |
            OU=Groups
            |
            OU=Computers
            |   |--- OU=Workstations
            |   |--- OU=Servers
            |
            OU=Service Accounts
            |
            OU=Admin Accounts

---

## Design Decisions

### Why a single Lab OU at the top level?
Keeps all lab objects contained under one parent OU. Makes it easy to
apply GPOs, delegate permissions, and clean up the environment without
touching default AD containers.

### Why separate OUs for each department?
Allows GPOs to be applied at the department level. Drive mappings,
desktop restrictions, and software policies can be targeted per department
without affecting other users.

### Why separate OU for Service Accounts?
Service accounts have different password policies — typically password never
expires. Separating them into their own OU allows a fine-grained password
policy to be applied without affecting standard user accounts.

### Why separate OU for Admin Accounts?
Admin accounts should be treated differently from standard user accounts.
Separating them allows tighter GPO control, easier auditing, and clearer
least privilege enforcement.

---

## Group Strategy

### Naming Convention
All groups use the GRP- prefix for easy identification in AD and on file shares.

| Prefix | Purpose |
|---|---|
| GRP-[Department] | Department membership groups |
| GRP-Share-[Name] | File share access groups |
| GRP-[Role] | Role based access groups |

### Group Nesting Strategy
- Users are added to department groups (GRP-IT, GRP-HR etc)
- Department groups are added to share access groups where appropriate
- This follows the AGDLP model (Account > Global > Domain Local > Permission)

---

## Security Design

| Control | Implementation |
|---|---|
| Least Privilege | Standard users have no local admin rights |
| Admin Accounts | Separate admin accounts for elevated tasks |
| Password Policy | 12 character minimum, complexity required |
| Account Lockout | 5 failed attempts, 30 minute lockout |
| Service Accounts | Dedicated accounts, password never expires, fine-grained policy |
| GPO Filtering | Security groups used to target GPOs precisely |

---

## DNS Design

| Record Type | Name | Value |
|---|---|---|
| A | dc01.lab.local | 10.0.20.10 |
| A | fs01.lab.local | 10.0.20.11 |
| A | mon01.lab.local | 10.0.20.12 |
| A | backup01.lab.local | 10.0.20.13 |

All DNS is AD integrated and hosted on DC01. pfSense forwards internal
DNS queries to DC01 for domain resolution.

---

## Future Improvements

- Add a second domain controller for redundancy
- Implement fine-grained password policies for service accounts
- Configure WSUS for centralized Windows Update management
- Add Read Only Domain Controller (RODC) for branch office simulation