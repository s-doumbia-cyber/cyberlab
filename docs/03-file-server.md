# 3. File server and access tests

FILE01 holds one folder per department, plus a public one. The goal is simple to say: **each department opens its own files and nobody else's.**

## Two layers of permission

Windows checks a network folder twice, and the stricter answer wins.

| Layer | Setting | Role |
|---|---|---|
| SMB share | Authenticated Users: Full | Lets any signed-in user reach the share |
| NTFS folder | One department group: Modify | Decides who really gets in |

A quick look at the share alone would suggest that everyone can open everything. NTFS is what stops them.

| Folder | Who can change it |
|---|---|
| `C:\Shares\HR` | `HR_Users` |
| `C:\Shares\IT` | `IT_Admins` |
| `C:\Shares\Finance` | `Finance_Users` |
| `C:\Shares\Security` | `Security_Users` |
| `C:\Shares\Public` | Any signed-in user |

SYSTEM and Administrators keep full control. Inheritance is turned off on the four department folders and left on for Public.

### The full NTFS list on a department folder

| Identity | Right | Why |
|---|---|---|
| The department group | Modify | Read, create, change and delete files |
| SYSTEM | Full control | Windows itself needs it |
| Administrators | Full control | To manage the folder |
| CREATOR OWNER | Full control, on contents only | The author of a file keeps control of it |

**Why Modify and not Full control?** With Full control on the folder, a user could change the permissions themselves and let anyone in.

## Build it

[`scripts/new-department-shares.ps1`](../scripts/new-department-shares.ps1) creates the folders, shares and permissions. The groups must already exist.

By hand, for the HR folder:

1. Create `C:\Shares\HR`.
2. Share it, and give **Authenticated Users** full control on the share.
3. Open **Properties > Security > Advanced** and choose **Disable inheritance**.
4. Remove **Authenticated Users**, then add `CYBERLAB\HR_Users` with **Modify**.
5. Repeat for the other departments. Leave inheritance on for Public.

Check the result:

```powershell
Get-SmbShare                          # the five shares
Get-SmbShareAccess -Name HR           # Authenticated Users, Full
(Get-Acl C:\Shares\HR).Access         # HR_Users, Modify
```

## Test

I signed in as Alice (HR) and as Sarah (IT), then tried to write a file to every share:

```powershell
"Alice IT test" | Out-File "\\FILE01\IT\alice-test.txt"
# Access to the path is denied
```

A refused write is only half of the proof. I also read back a file the user was allowed to create, to be sure it had really been written:

```powershell
Get-Content "\\FILE01\HR\alice-test.txt"
# Alice HR test
```

| User | HR | IT | Finance | Security | Public |
|---|---|---|---|---|---|
| Alice, `HR_Users` | **Allowed** | Denied | Denied | Denied | **Allowed** |
| Sarah, `IT_Admins` | Denied | **Allowed** | Denied | Denied | **Allowed** |

I repeated it in File Explorer as Alice, with the same result: "You do not have permission to access \\\\FILE01\\IT".

Finance and Security use the same setup, but I have not tested them with a real user yet.

### A trap worth knowing

`Test-Path` returned `True` on all five shares, even the forbidden ones. It only says that the path exists, not that you may use it. **To test a permission, try to write.** [`scripts/test-share-access.ps1`](../scripts/test-share-access.ps1) does that for every share.
