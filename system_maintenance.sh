#!/usr/bin/env bash

LOGFILE="/var/log/system_maintenance.log"

if [[ $EUID -ne 0 ]]; then
  echo "Error: Run this script with sudo or as root." >&2
  exit 1
fi

# Create or truncate the log at the start of each run.
: > "$LOGFILE" || { echo "Cannot write $LOGFILE" >&2; exit 1; }
exec > >(tee -a "$LOGFILE") 2>&1

log() { echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*"; }
log "Starting system maintenance"

if command -v apt-get >/dev/null 2>&1; then
  export DEBIAN_FRONTEND=noninteractive
  log "Updating package repository"
  apt-get update
  update_status=$?
  log "Installing nginx, htop, curl"
  apt-get install -y nginx htop curl
  install_status=$?
elif command -v dnf >/dev/null 2>&1; then
  log "Updating package repository"
  dnf makecache --refresh
  update_status=$?
  log "Installing nginx, htop, curl"
  dnf install -y nginx htop curl
  install_status=$?
else
  log "ERROR: Unsupported package manager (requires apt-get or dnf)"
  update_status=1
  install_status=1
fi

log "Enabling and starting nginx"
systemctl enable --now nginx
nginx_status=$?

log "Waiting 30 seconds"
sleep 30
log "End of Run"

if (( update_status != 0 || install_status != 0 || nginx_status != 0 )); then
  exit 1
fi
