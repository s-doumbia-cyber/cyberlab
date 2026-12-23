# 4. Monitoring with Wazuh

Wazuh is the lab's SIEM. An agent on each Windows machine sends security events to one server, where I can search them and triage alerts.

| Setting | Value |
|---|---|
| Server | Wazuh 4.14.7 on Ubuntu Server 24.04, `10.10.10.30` |
| Size | 4 CPUs, 8 GB of memory, 100 GB of disk |
| Dashboard | `https://10.10.10.30/`, reachable from the lab only |
| Agent traffic | TCP 1514 |

I raised the memory to 8 GB because the search engine behind Wazuh is hungry.

## How an event reaches the dashboard

1. Something happens on a Windows machine, for example a failed sign-in. Windows writes it to its event log.
2. The **agent** reads the log and sends the event to the server on port 1514.
3. The **Wazuh server** compares it with its detection rules and gives it a severity level.
4. The **indexer** stores the alert, and the **dashboard** lets me search it.

Knowing this path helps when something is missing: check each step in order.

## Install the server

Set the fixed address during the Ubuntu installation, download the installer from the [Wazuh documentation](https://documentation.wazuh.com/current/quickstart.html), then run:

```bash
sudo ./wazuh-install.sh -a
```

One command installs four things: the certificates, the indexer, the server and the dashboard. It prints an admin password at the end. Store it in a password manager, never in a file you publish.

If the installer stops on a package lock, read [Troubleshooting](06-troubleshooting.md) before trying again.

## Install a Windows agent

In PowerShell as administrator, run [`scripts/install-wazuh-agent.ps1`](../scripts/install-wazuh-agent.ps1). It checks the connection to the server, downloads the agent, installs it, and confirms that the service is really running.

The same steps by hand:

```powershell
# 1. Can this machine reach the server?
Test-NetConnection 10.10.10.30 -Port 1514

# 2. Download the agent
Invoke-WebRequest -Uri "https://packages.wazuh.com/4.x/windows/wazuh-agent-4.14.7-1.msi" -OutFile "$env:TEMP\wazuh-agent.msi"

# 3. Install it silently, with the server address and a clear name
msiexec.exe /i "$env:TEMP\wazuh-agent.msi" /q WAZUH_MANAGER="10.10.10.30" WAZUH_AGENT_NAME="CLIENT01"

# 4. Start it, then check that it really runs
Start-Service WazuhSvc
Get-Service WazuhSvc
```

Use the same version for the agent and the server. An agent must not be newer than its server.

## Status

| Machine | Agent |
|---|---|
| CLIENT01, CLIENT02, CLIENT04 | Installed, service running |
| DC01 | Reaches the server on port 1514, agent to confirm |
| CLIENT03, FILE01 | To confirm |
| Metasploitable2, OWASP BWA | None. They are targets, not monitored machines |

## Next step

Generate a real event, such as repeated failed sign-ins from Kali on a client, then follow it from the alert to the fix.
