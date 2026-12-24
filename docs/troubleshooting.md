# Troubleshooting notes

- **VMs had no gateway ("Network is unreachable")**: VMware DHCP gave no default route. Fix: disable VMware DHCP, use static netplan / adapter settings with gateway 192.168.1.30.
- **Wazuh manager failed after adding syslog**: the `<remote>` block was nested inside another element. It must sit directly under `<ossec_config>`. Validate with `wazuh-analysisd -t`.
- **pfSense logs not showing as alerts**: events arrived in archives but matched no rule. Added a parent rule for the pfSense source plus rules for filterlog and blocks.
- **Juice Shop requests hit an Apache page**: the IP used belonged to another VM. Confirm each VM's IP before testing.
- **TheHive UI down**: Cassandra crash loop from damaged commit-log segments. Moved the damaged files aside (not deleted), restarted, then Cassandra started cleanly.
- **Wazuh dashboard "server is not ready yet"**: root disk full (99.5%), so the indexer could not start. Cause: 15 GB of vulnerability-detector temp files. See [log-retention.md](log-retention.md).
