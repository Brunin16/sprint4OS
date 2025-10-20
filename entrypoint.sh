#!/usr/bin/env bash
set -euo pipefail

mkdir -p /var/lib/sprint4os

service cron start >/dev/null 2>&1 || cron || true

node /srv/api/index.js &

exec nginx -g 'daemon off;'
