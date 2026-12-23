# 1. Network and firewall

pfSense sits between every zone. Nothing goes from one network to another without passing through it.

## Virtual networks

| VMware network | Type | Subnet | Used for |
|---|---|---|---|
| VMnet8 | NAT | assigned by VMware | Internet access, the WAN side of pfSense |
| VMnet2 | Host-only | `10.10.10.0/24` | LAN |
| VMnet3 | Host-only | `10.10.20.0/24` | DMZ |
| VMnet4 | Host-only | `10.10.30.0/24` | Reserved, no machine yet |
| VMnet5 | Host-only | `10.10.40.0/24` | Reserved, no machine yet |

VMware's own DHCP is turned off on VMnet2 to VMnet5, so that pfSense is the only one handing out addresses.

## pfSense interfaces

| Interface | Card | Network | Address |
|---|---|---|---|
| WAN | `em0` | VMnet8 | DHCP |
| LAN | `em1` | VMnet2 | `10.10.10.1/24` |
| OPT1 (DMZ) | `em2` | VMnet3 | `10.10.20.1/24` |
| OPT2 | `em3` | VMnet4 | `10.10.30.1/24` |
| OPT3 | `em4` | VMnet5 | `10.10.40.1/24` |

The virtual machine has 2 GB of memory and a 20 GB disk. DHCP on the LAN covers `10.10.10.100` to `10.10.10.200`. Servers use fixed addresses outside that range, so they never conflict.

## Who has which address

| Machine | Address | Gateway | DNS | How |
|---|---|---|---|---|
| DC01 | `10.10.10.10` | `10.10.10.1` | Itself | Fixed |
| FILE01 | `10.10.10.20` | `10.10.10.1` | `10.10.10.10` | Fixed |
| WAZUH | `10.10.10.30` | `10.10.10.1` | | Fixed |
| CLIENT01 to CLIENT04 | `.100` to `.200` | `10.10.10.1` | `10.10.10.10` | DHCP |
| Kali | `10.10.10.110` | `10.10.10.1` | | DHCP |
| Metasploitable2 | `10.10.20.20` | `10.10.20.1` | | Fixed |
| OWASP BWA | `10.10.20.21` | `10.10.20.1` | | Fixed |

Domain clients must use DC01 for DNS. It is how Windows finds the domain: with another DNS server, joining `cyberlab.local` fails.

## Build it

1. In VMware, open **Edit > Virtual Network Editor** and add VMnet2 to VMnet5 as host-only networks. Untick the local DHCP service on each.
2. Create the pfSense machine with the FreeBSD 64-bit guest type and its first network card on NAT.
3. Add four more network cards, one for each of VMnet2 to VMnet5.
4. Install pfSense. In its console, choose **Assign Interfaces** and match the table above.
5. Choose **Set interface(s) IP address** for the LAN and each OPT interface.
6. From a LAN machine, open `https://10.10.10.1/` and **change the default admin password before anything else**.

### Answers for the pfSense console

| Question | Answer |
|---|---|
| Set up VLANs? | No |
| WAN, LAN, OPT1, OPT2, OPT3 | `em0`, `em1`, `em2`, `em3`, `em4` |
| LAN address and mask | `10.10.10.1`, 24 |
| Gateway on the LAN interface | None. pfSense **is** the gateway |
| IPv6 | None |
| DHCP on the LAN | Yes, `10.10.10.100` to `10.10.10.200` |

Repeat the address step for the OPT interfaces, without DHCP.

## Firewall rules

| Interface | Rule | Effect |
|---|---|---|
| WAN | Block private and bogon networks, no pass rule | Nothing gets in from outside |
| LAN | Default "allow LAN to any" | The LAN can reach the DMZ and the internet |

pfSense filters traffic on the interface where it **enters**, and remembers open connections. When Kali contacts a DMZ target, the LAN rule decides, and the reply comes back without needing a rule on the DMZ side. A new OPT interface has no rules, so by default a DMZ machine cannot start a connection to the LAN.

### What happens when Kali contacts a target

1. Kali wants `10.10.20.20`. That is outside its own network, so it sends the packet to its gateway, pfSense.
2. The packet enters pfSense through the **LAN** interface. The LAN rule allows it.
3. pfSense records the connection and forwards the packet to the DMZ.
4. The target answers. pfSense recognises the connection and lets the reply through.

## Test

First, basic connectivity from a Windows machine on the LAN:

| Test | Result | What it shows |
|---|---|---|
| `ipconfig` | `10.10.10.100` received | DHCP works |
| `ping 10.10.10.1` | Success | The gateway answers |
| `ping 8.8.8.8` | Success | The LAN reaches the internet through NAT |

Then from Kali (`10.10.10.110`):

| Target | Result |
|---|---|
| `ping 10.10.20.20` (Metasploitable2) | Success, 0% loss |
| `ping 10.10.20.21` (OWASP BWA) | Success, 0% loss |

**Still to check:** the reverse path. A ping from a DMZ target to `10.10.10.10` should fail.
