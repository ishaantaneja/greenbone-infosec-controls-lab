#!/usr/bin/env bash
# UFW baseline for the lab Ubuntu 24.04 VM.
#
# WARNING: keep the VirtualBox (hypervisor) console window open while you run
# this. If the SSH rule is wrong you can lose your SSH session, and the console
# is how you get back in to fix it.
#
# Behaviour:
#   - Without --yes the script only prints the rules it would apply (dry run).
#   - Requires SSH_ALLOW_FROM (an IP address or CIDR) so SSH stays reachable.
#   - Default deny incoming, allow outgoing.
#   - Allows 80/tcp only when --web is passed.
#   - Sets logging to low and prints the resulting status.
#   - This script never turns the firewall off and never wipes existing rules.
set -euo pipefail

APPLY=0
ALLOW_WEB=0

usage() {
  cat <<USAGE
Usage: SSH_ALLOW_FROM=<ip-or-cidr> $(basename "$0") [--yes] [--web]

  --yes    actually apply the rules (default is a dry run that only prints them)
  --web    also allow inbound 80/tcp (for the nginx header check)
  -h       show this help
USAGE
}

for arg in "$@"; do
  case "$arg" in
    --yes) APPLY=1 ;;
    --web) ALLOW_WEB=1 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $arg" >&2; usage >&2; exit 2 ;;
  esac
done

if [ -z "${SSH_ALLOW_FROM:-}" ]; then
  echo "SSH_ALLOW_FROM is required (for example SSH_ALLOW_FROM=192.168.56.1)." >&2
  echo "Refusing to continue so that SSH access is not cut off." >&2
  exit 1
fi

PLANNED=(
  "ufw default deny incoming"
  "ufw default allow outgoing"
  "ufw allow from ${SSH_ALLOW_FROM} to any port 22 proto tcp comment lab-ssh"
)
if [ "$ALLOW_WEB" -eq 1 ]; then
  PLANNED+=("ufw allow 80/tcp comment lab-nginx")
fi
PLANNED+=(
  "ufw logging low"
  "ufw --force enable"
)

echo "Planned UFW rules:"
for rule in "${PLANNED[@]}"; do
  echo "  sudo $rule"
done
echo
echo "Reminder: keep the hypervisor console open in case SSH access is lost."

if [ "$APPLY" -ne 1 ]; then
  echo
  echo "Dry run only. Nothing was changed. Re-run with --yes to apply."
  exit 0
fi

if ! command -v ufw >/dev/null 2>&1; then
  echo "ufw is not installed (sudo apt install ufw)." >&2
  exit 1
fi

# Rules are added before enabling so SSH is allowed the moment UFW turns on.
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow from "$SSH_ALLOW_FROM" to any port 22 proto tcp comment lab-ssh
if [ "$ALLOW_WEB" -eq 1 ]; then
  sudo ufw allow 80/tcp comment lab-nginx
fi
sudo ufw logging low
sudo ufw --force enable

echo
sudo ufw status verbose
