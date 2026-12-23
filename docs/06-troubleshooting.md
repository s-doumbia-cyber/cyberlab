# 6. Troubleshooting

Real problems from building the lab: what I saw, why it happened and what fixed it.

## Wazuh would not install

**What I saw**

```text
Another process is using APT. Waiting for it to release the lock. Next retry in 30 seconds (10/10)
ERROR: Wazuh installation failed.
```

**Why.** Ubuntu's automatic updates (`unattended-upgrades`) were holding the package lock for longer than the installer was ready to wait.

**How I found it**

```bash
ps aux | grep -E 'apt|dpkg|unattended' | grep -v grep
sudo lsof /var/lib/dpkg/lock-frontend /var/lib/dpkg/lock
```

**Fix.** Wait for the updates to finish, repair the package state, then start again:

```bash
sudo dpkg --configure -a
sudo apt-get update
sudo ./wazuh-install.sh -a
```

**Lesson.** Restarting the installer in a loop would have failed every time. Find who holds the lock first.

## The agent was "installed", but the service did not exist

**What I saw.** On CLIENT02: `Cannot find any service with service name 'WazuhSvc'`.

**Why.** The installer file had disappeared from the temporary folder. `msiexec /q` runs silently, so it did not show that anything was wrong.

**How I found it**

```powershell
Test-Path "$env:TEMP\wazuh-agent.msi"                # False
Test-Path "C:\Program Files (x86)\ossec-agent"       # False
```

**Fix.** Download and install again, then check that the service runs.

**Lesson.** Silent does not mean successful. Check the result, not the absence of an error.

## Windows would not remove a permission

**What I saw.** `You can't remove Authenticated Users because this object is inheriting permissions from its parent.`

**Why.** An inherited permission belongs to the parent folder. It cannot be removed from the child alone.

**Fix.** **Security > Advanced > Disable inheritance**, convert the permissions to explicit ones, then remove the entry. I did this on HR, IT, Finance and Security, and left Public as it was on purpose.

## The agent download failed once

**What I saw.** `Unable to connect to the remote server` on CLIENT01.

**Why.** A short network problem. `Test-NetConnection packages.wazuh.com -Port 443` succeeded a few minutes later.

**Fix.** Try again. Testing the connection first avoided changing settings that were fine.

## A network card that "did not exist"

**What I saw.** `SIOCSIFADDR: No such device` on Metasploitable2.

**Why.** I had typed `etho`, with the letter o, instead of `eth0`, with a zero.

**Fix.** Run `ifconfig` without arguments to read the real name, then use it.
