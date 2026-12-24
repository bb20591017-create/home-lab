#!/bin/bash
# Cleans Wazuh scratch/log files when the disk or the vuln-detector temp folder gets big.
# Install: /usr/local/bin/disk-guard.sh, chmod +x, root cron: */30 * * * * /usr/local/bin/disk-guard.sh
USE=$(df --output=pcent / | tail -1 | tr -dc '0-9')
TMP_MB=$(du -sm /var/ossec/queue/vd_updater/tmp 2>/dev/null | cut -f1)
if [ "$USE" -ge 80 ] || [ "${TMP_MB:-0}" -ge 3000 ]; then
  # temp files older than 24h only (never touch /var/ossec/queue/vd/feed, the CVE database)
  find /var/ossec/queue/vd_updater/tmp -mindepth 1 -mtime +0 -delete
  find /var/ossec/logs/alerts /var/ossec/logs/archives -type f -mtime +14 -delete
  journalctl --vacuum-size=100M
  logger "disk-guard: cleaned (disk ${USE}%, vd tmp ${TMP_MB}MB)"
fi
