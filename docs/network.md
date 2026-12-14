# Network and IP plan

Network: VMnet1 (host-only) `192.168.1.0/24`. VMware's DHCP service is disabled; pfSense provides DHCP/DNS and is the default gateway.

| Host | IP | Notes |
|---|---|---|
| pfSense LAN | 192.168.1.30 | Gateway, DNS, syslog source |
| pfSense WAN | 192.168.219.156 | DHCP from host network |
| Wazuh / TheHive / MISP (MWH) | 192.168.1.20 | TheHive :9000, MISP https :8443 |
| Juice Shop web server | 192.168.1.19 | nginx :80 -> Juice Shop :3000 |
| DC01 | static in 192.168.1.0/24 | AD, DNS for lab.local |

## Log flow

1. Endpoints (DC01, Win11, Kali, web server): Wazuh agent -> manager on 192.168.1.20
2. pfSense: syslog UDP 514 -> Wazuh `<remote>` listener
3. Juice Shop: nginx `/var/log/nginx/access.log` read by the web server's agent
4. Wazuh alerts -> (planned) TheHive cases; MISP IOCs -> (planned) Wazuh CDB lists
