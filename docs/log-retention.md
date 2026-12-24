# Log retention and disk management

## Incident: Wazuh dashboard "server is not ready yet"

**Symptom:** the dashboard showed "Wazuh dashboard server is not ready yet" although `wazuh-dashboard` was running.

**Root cause:** the root disk of the Ubuntu SOC host (47 GB, shared with Wazuh, TheHive and MISP) was 99.5% full, so the `wazuh-indexer` service could not start. The dashboard was healthy but had no indexer to talk to.

**Investigation:** `du` showed 25 GB in `/var/ossec/queue`, of which 15 GB was `vd_updater/tmp`, the scratch folder of Wazuh's vulnerability detector, plus 11 GB of container image storage under `/var/lib/containerd`.

**Fix:** stopped the manager, emptied only the updater temp folder (disk 99.5% -> 72%), then started the indexer, the manager and the dashboard in that order.

## Prevention

| Control | Setting |
|---|---|
| Alert index retention | ISM policy `wazuh-alerts-retention`: delete `wazuh-alerts-*` after 30 days (template applies to new indices) |
| Raw alert/archive files | Deleted after 14 days by `configs/scripts/disk-guard.sh` |
| Vuln-detector temp folder | Cleaned when larger than 3 GB or when the disk passes 80% (files older than 24 h only) |
| Archives (`logall_json`) | Off |
| Journal | Capped at 100 MB |

![Index retention policy](screenshots/index-retention-policy.png)

## Why these numbers

Alerts are kept 30 days to cover a full practise cycle (attack, detect, write up) on a small disk. Production SOCs usually keep about 90 days searchable and a year or more archived, driven by compliance (for example PCI DSS requires one year).

## Lessons

- `systemctl status` of the dashboard says nothing about the indexer behind it; check the indexer and `df -h /` first.
- Never delete under `/var/lib/wazuh-indexer`, `/var/ossec/queue/vd/feed` or Docker volumes.
- Check disk usage before starting the lab.
