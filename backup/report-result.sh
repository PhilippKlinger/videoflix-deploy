#!/bin/sh
# Reports the result of a backup run to an Uptime Kuma push monitor.
# Started by videoflix-backup.service after every run; systemd sets SERVICE_RESULT.
set -eu

if [ -z "${KUMA_PUSH_URL:-}" ]; then
  echo "KUMA_PUSH_URL is not set, the result was not reported." >&2
  exit 0
fi

result="${SERVICE_RESULT:-unknown}"
status=down
[ "$result" = "success" ] && status=up

# Kuma shows the URL with "?status=up&..." at the end; a second status would always count as down
curl --fail --silent --show-error --output /dev/null --max-time 10 --retry 3 --retry-all-errors \
  --get --data-urlencode "status=$status" --data-urlencode "msg=Backup: $result" "${KUMA_PUSH_URL%%\?*}"
echo "Reported to Uptime Kuma: $status ($result)"
