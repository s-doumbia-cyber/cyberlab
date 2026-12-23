# 7. Every test and its result

What has been checked, how, and what still needs proof.

## Passed

| Area | Test | Expected | Result |
|---|---|---|---|
| Network | A LAN client asks for an address | One between `.100` and `.200` | Received `10.10.10.100` |
| Network | A LAN client pings `8.8.8.8` | Reaches the internet through pfSense | Success |
| Network | FILE01 pings DC01 and pfSense | Both answer | Success, 0% loss |
| Network | Kali pings Metasploitable2 | Crosses the firewall | Success, 0% loss |
| Network | Kali pings OWASP BWA | Crosses the firewall | Success, 0% loss |
| Domain | `nltest /dsgetdc:cyberlab.local` | Finds DC01 | `DC01.cyberlab.local`, `10.10.10.10` |
| Access | Alice (HR) writes to HR and Public | Allowed | Allowed |
| Access | Alice (HR) writes to IT, Finance, Security | Denied | Denied |
| Access | Sarah (IT) writes to IT and Public | Allowed | Allowed |
| Access | Sarah (IT) writes to HR, Finance, Security | Denied | Denied |
| Access | Alice opens the shares in File Explorer | Same as PowerShell | Same |
| Monitoring | Clients reach Wazuh on port 1514 | Open | Success |
| Monitoring | Agent service on CLIENT01, CLIENT02, CLIENT04 | Running | Running |

## Still to prove

| Area | Test | Expected |
|---|---|---|
| Network | A DMZ target pings DC01 | Blocked by pfSense |
| Access | A Finance user and a Security user write to all five shares | Only their own share and Public |
| Monitoring | Agents on DC01, FILE01 and CLIENT03 | Running and visible in the dashboard |
| Detection | Repeated failed sign-ins from Kali on a client | An alert in Wazuh |

A test stays in the second table until I have a result to show for it.
