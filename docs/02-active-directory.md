# 2. Active Directory

DC01 runs the `cyberlab.local` domain. It decides who people are, which department they belong to, and what they can open.

| Setting | Value |
|---|---|
| Server | DC01, Windows Server 2022, `10.10.10.10` |
| Domain | `cyberlab.local`, new forest |
| Functional level | Windows Server 2016 |
| Roles | Domain controller, DNS, global catalog |

## Structure

```text
cyberlab.local
├── HR            Alice, HR_Users
├── IT            Sarah, Ahmed, IT_Admins
├── Finance       
├── Security      SOC01
├── Servers       
└── Workstations  CLIENT01, CLIENT02, CLIENT03
```

This shows the units created for the lab, with the accounts I checked. These are test accounts that exist only in the lab.

Rights go to **groups**, never to individual people. To give a new HR employee the right access, you add them to `HR_Users` and you are done.

| Group | Department share |
|---|---|
| `HR_Users` | HR |
| `IT_Admins` | IT |
| `Finance_Users` | Finance |
| `Security_Users` | Security |

Groups are easier to check too. To know who can open the HR folder, you read one member list.

## Build it

1. Give DC01 a fixed address: `10.10.10.10`, gateway `10.10.10.1`.
2. Add the **Active Directory Domain Services** role and promote the server to a new forest, `cyberlab.local`, with DNS.
3. In **Active Directory Users and Computers**, create the units, then the groups (Security, Global), then the users.
4. On each client, use DC01 as the DNS server, then join the domain.

### The same thing in PowerShell

On DC01, once the domain exists:

```powershell
# One unit and one group, repeated for IT, Finance and Security
New-ADOrganizationalUnit -Name "HR" -Path "DC=cyberlab,DC=local"
New-ADGroup -Name "HR_Users" -GroupScope Global -GroupCategory Security -Path "OU=HR,DC=cyberlab,DC=local"

# A test user. The password is typed, never written in the script
New-ADUser -Name "Alice" -SamAccountName "alice" -Path "OU=HR,DC=cyberlab,DC=local" `
  -AccountPassword (Read-Host "Password" -AsSecureString) -Enabled $true
Add-ADGroupMember -Identity "HR_Users" -Members "alice"
```

On a client, as administrator:

```powershell
Add-Computer -DomainName "cyberlab.local" -Credential (Get-Credential) -Restart
```

## Test

From a domain machine:

```powershell
nltest /dsgetdc:cyberlab.local
```

It answers with `DC01.cyberlab.local` at `10.10.10.10`. The four Windows 11 clients are joined to the domain.

Then, signed in as a user, check the identity and the groups that Windows really applies:

```powershell
whoami            # cyberlab\alice
whoami /groups    # includes CYBERLAB\HR_Users
```

If you add someone to a group while they are signed in, the change only applies after they sign out and back in.
