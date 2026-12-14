# Home SOC Lab (VMware Workstation)

A virtual security operations lab built to practise SIEM engineering, detection, and incident response: Wazuh as the SIEM, TheHive for cases, MISP for threat intelligence, an Active Directory domain, a pfSense firewall, and an intentionally vulnerable web app (OWASP Juice Shop) as an attack target.

## Architecture

```mermaid
flowchart LR
  Internet((Internet)) --- pf[pfSense<br/>WAN 192.168.219.156 / LAN 192.168.1.30]
  pf --- net{{VMnet1 host-only<br/>192.168.1.0/24}}
  net --- dc[DC01<br/>Windows Server 2022<br/>AD lab.local]
  net --- w11[Windows 11<br/>domain-joined]
  net --- kali[Kali Linux<br/>attacker]
  net --- web[Ubuntu web server<br/>nginx + Juice Shop :3000<br/>192.168.1.19]
  net --- mwh[Ubuntu MWH 192.168.1.20<br/>Wazuh / TheHive / MISP]
  dc -- agent --> mwh
  w11 -- agent --> mwh
  kali -- agent --> mwh
  web -- agent --> mwh
  pf -- syslog UDP 514 --> mwh
```

## Components

| Component | Role |
|---|---|
| pfSense 2.9.0 | Gateway, DHCP, DNS resolver, firewall logs |
| DC01 (Windows Server 2022) | Active Directory domain `lab.local` |
| Windows 11 | Domain-joined workstation |
| Kali Linux | Attacker machine |
| Ubuntu web server | nginx reverse proxy in front of OWASP Juice Shop (Docker) |
| Ubuntu "MWH" | Wazuh (manager, indexer, dashboard) + Docker stack: TheHive 5.5, Cassandra, MinIO, Elasticsearch, MISP |

## What is working

- Static addressing and pfSense as gateway for all VMs (VMware DHCP disabled)
- AD domain with test users, domain join, audit-policy GPO, Sysmon
- Wazuh agents on DC01, Windows 11, Kali, web server
- pfSense firewall logs via syslog into Wazuh with custom rules
- nginx access logs from Juice Shop in Wazuh (SQLi probe triggers rule 31122)
- TheHive 5.5 and MISP running in Docker

## In progress

- Wazuh -> TheHive alert forwarding (TheHive 5 needs an adapted integration script)
- MISP IOC feeds into Wazuh
- Custom SQL injection rule for Juice Shop
- Attack simulations (password spraying, Kerberoasting, Atomic Red Team) mapped to MITRE ATT&CK

## Docs

- [Network and IP plan](docs/network.md)
- [Troubleshooting notes](docs/troubleshooting.md)
- [Wazuh configs](configs/wazuh/)

> All passwords, API keys and credentials are intentionally left out of this repository.
