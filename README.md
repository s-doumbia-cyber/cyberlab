![CyberLab: a company network I built to attack and defend](images/banner.jpg)

# CyberLab

**I built a small company network, then gave myself two jobs: break in, and catch the intruder.**

CyberLab is 11 virtual machines on one PC: a firewall, a Windows domain, a file server, a SIEM, four workstations, an attack machine and two targets that are vulnerable on purpose. I documented how each part was built, how I tested it, and what went wrong on the way.

## Why I built it

Tutorials show one tool at a time. In a company, everything is connected: an attacker lands on one machine, moves through the network and looks for data, while someone else tries to notice. I wanted a place where I could practise both sides, legally, and see how each part affects the others.

| Area | What I practise here |
|---|---|
| **Networking** | Subnets, routing, DHCP, firewall rules, separating a DMZ from a LAN |
| **Windows administration** | Domain controller, DNS, organisational units, security groups, domain clients |
| **Access control** | SMB shares, NTFS permissions, inheritance, testing with real user accounts |
| **Detection** | Installing a SIEM, deploying agents, reading Windows security events |
| **Attack** | Reaching deliberately vulnerable servers and web applications from Kali |

## The network

![Network diagram: eight machines in the LAN, two vulnerable targets in the DMZ, pfSense between them](images/architecture.svg)

| Machine | Role | Zone | Address |
|---|---|---|---|
| pfSense 2.7.2 | Firewall and router | All | `10.10.10.1`, `10.10.20.1` |
| DC01 | Active Directory and DNS, Windows Server 2022 | LAN | `10.10.10.10` |
| FILE01 | File server, Windows Server 2022 | LAN | `10.10.10.20` |
| WAZUH 4.14.7 | SIEM, Ubuntu Server 24.04 | LAN | `10.10.10.30` |
| CLIENT01 to CLIENT04 | Domain workstations, Windows 11 | LAN | DHCP |
| Kali Linux | Attack machine | LAN | `10.10.10.110` |
| Metasploitable2 | Vulnerable Linux server | DMZ | `10.10.20.20` |
| OWASP Broken Web Apps | Vulnerable web applications | DMZ | `10.10.20.21` |

### How to read it

- **The LAN is the company.** Staff computers, the domain controller, the file server and the SIEM live here.
- **The DMZ is the danger zone.** It holds the two vulnerable machines, away from the company's servers.
- **pfSense is the only door between them.** Every packet from one zone to the other goes through it.
- **Nothing gets in from the internet.** The WAN side has no rule that lets traffic in.

### Choices I made

| Choice | Reason |
|---|---|
| Vulnerable machines in their own network | If one is compromised, the firewall stands between it and the domain |
| Fixed addresses for servers, DHCP for clients | Servers must always be found at the same place, workstations do not need to |
| Rights given to groups, not people | A new employee gets the right access by joining one group |
| Two empty networks ready | I can add a monitoring or attack zone without rebuilding the firewall |

## What it proves

| Claim | How I checked it |
|---|---|
| **HR cannot write to IT's folder, and IT cannot write to HR's.** | Signed in as one user from each department and tried to write to all five shares. Each user got in to exactly two: their own and Public. [See the tests](docs/03-file-server.md) |
| **Kali can reach its targets through the firewall.** | Pinged both DMZ machines from the LAN, with 0% packet loss. [See the network](docs/01-network.md) |
| **Windows machines report to the SIEM.** | Installed Wazuh agents, checked the service on each client and saw the agents appear in the dashboard. [See the monitoring](docs/04-monitoring.md) |

## The part I learned the most from

Things broke. Four examples, with the full diagnosis in [Troubleshooting](docs/06-troubleshooting.md):

- **Wazuh refused to install.** Ubuntu's automatic updates were holding the package lock.
- **An agent installed "successfully" but did not exist.** The installer file had vanished, and silent mode hid the failure.
- **Windows would not let me remove a permission.** It was inherited from the parent folder, so I had to break inheritance first.
- **A network card "did not exist".** I had typed `etho` instead of `eth0`.

## Known limits

A lab is only useful if you are honest about it.

- **Kali shares the LAN with the domain controller.** That makes internal attacks easy to practise, but a real company would isolate it.
- **The LAN can reach everything.** pfSense still uses its default "allow LAN to any" rule.
- **The share permissions are wide.** NTFS does all the real access control. Tightening the SMB layer too is on the list.
- **Wazuh does not watch the DMZ targets.** An attack on Metasploitable2 leaves no trace in the SIEM today.

## Next

- [ ] Run a full attack from Kali and follow it in Wazuh, from first alert to fix
- [ ] Send pfSense logs to Wazuh, so attacks on the DMZ become visible
- [ ] Move Kali to its own network and allow only the traffic it needs
- [ ] Add Security Onion for network monitoring

## Build it yourself

You need VMware Workstation, a PC with plenty of memory, and patience. You do not have to run all 11 machines at once: pfSense, DC01 and one client are enough to start. Follow the guides in order:

1. [Network and firewall](docs/01-network.md)
2. [Active Directory](docs/02-active-directory.md)
3. [File server and access tests](docs/03-file-server.md)
4. [Monitoring with Wazuh](docs/04-monitoring.md)
5. [Vulnerable targets](docs/05-targets.md)
6. [Troubleshooting](docs/06-troubleshooting.md)
7. [Every test and its result](docs/07-test-results.md)

The [`scripts`](scripts) folder has PowerShell versions of the file server setup, the access test and the agent installation.

> **Safety.** Metasploitable2 and OWASP BWA are full of known holes. Keep them on an isolated virtual network, never on your home network or the internet. Only attack machines you own or have written permission to test.

## Author

**Souleymane Doumbia**, penetration tester in training, BCA student at Chandigarh University.
[LinkedIn](https://www.linkedin.com/in/s-doumbia/) · [TryHackMe](https://tryhackme.com/p/s.doumbia.cyber) · [GitHub](https://github.com/s-doumbia-cyber)
