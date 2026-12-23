# 5. Vulnerable targets

Two ready-made machines live in the DMZ. They are insecure on purpose, which makes them safe to attack legally, and dangerous to expose.

| | Metasploitable2 | OWASP Broken Web Apps 1.2 |
|---|---|---|
| What it is | A Linux server with old, vulnerable services | A collection of vulnerable websites, including DVWA, Mutillidae and WebGoat |
| Good for | Scanning, service exploitation | SQL injection, XSS, broken authentication |
| Address | `10.10.20.20` | `10.10.20.21` |
| Memory | 512 MB | 1 GB |

## Build it

1. Download each machine from its official project page and extract it.
2. In VMware, choose **File > Open** and select the `.vmx` file.
3. Set the network card to **VMnet3**, and remove any extra NAT card. Metasploitable2 came with one, which would have given it a way around the firewall.
4. Give the machine its fixed address.

On Metasploitable2:

```bash
sudo ip addr add 10.10.20.20/24 dev eth0
sudo ip link set eth0 up
sudo route add default gw 10.10.20.1
```

These commands last until the next restart. To keep the address, set it in `/etc/network/interfaces`.

## Test

Kali reaches both machines through pfSense, with 0% packet loss. The web applications are at `http://10.10.20.21/`.

On my lab the replies took about 3 to 8 ms from Metasploitable2 and 2 to 6 ms from OWASP BWA.

If a target does not answer, check in this order: its address (`ip addr show eth0`), its gateway (`ping 10.10.20.1`), then the VMware network of its card. Before I gave Metasploitable2 an address, every ping answered `Network is unreachable`.

## Keep it contained

- Never bridge these machines to your home network.
- Do not store anything personal on them.
- A host-only network also connects your own PC to the DMZ. In the Virtual Network Editor, untick **Connect a host virtual adapter to this network** on VMnet3 to cut that link.
