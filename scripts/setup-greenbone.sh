#!/usr/bin/env bash
# Wrapper around Greenbone's official Community Edition container setup.
#
# This script does not contain or modify the compose file. It downloads the
# upstream compose.yaml published by Greenbone at run time, then pulls and
# starts the Greenbone Community Containers with it. It does not set any
# passwords; change the default admin password yourself (see RUN.md).
#
# Upstream docs: https://greenbone.github.io/docs/latest/22.4/container/
set -euo pipefail

COMPOSE_URL="https://greenbone.github.io/docs/latest/_static/compose.yaml"
DOWNLOAD_DIR="${DOWNLOAD_DIR:-$HOME/greenbone-community-edition}"
COMPOSE_FILE="$DOWNLOAD_DIR/compose.yaml"

usage() {
  cat <<USAGE
Usage: $(basename "$0") [--download-only]

Downloads Greenbone's official compose.yaml into \$DOWNLOAD_DIR
(default: \$HOME/greenbone-community-edition), then runs
'docker compose pull' and 'docker compose up -d'.

  --download-only   fetch compose.yaml and stop
  -h, --help        show this help
USAGE
}

DOWNLOAD_ONLY=0
for arg in "$@"; do
  case "$arg" in
    --download-only) DOWNLOAD_ONLY=1 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $arg" >&2; usage >&2; exit 2 ;;
  esac
done

for cmd in curl docker; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "Missing required command: $cmd" >&2
    exit 1
  fi
done

if ! docker compose version >/dev/null 2>&1; then
  echo "The Docker Compose plugin ('docker compose') is required." >&2
  exit 1
fi

mkdir -p "$DOWNLOAD_DIR"
echo "Downloading the upstream compose file from $COMPOSE_URL"
curl -f -L -o "$COMPOSE_FILE" "$COMPOSE_URL"

# Light sanity check that the download is the Greenbone community file.
if ! grep -q "registry.community.greenbone.net" "$COMPOSE_FILE"; then
  echo "Downloaded file does not reference the Greenbone community registry. Stopping." >&2
  exit 1
fi

if [ "$DOWNLOAD_ONLY" -eq 1 ]; then
  echo "Saved $COMPOSE_FILE (download only)."
  exit 0
fi

echo "Pulling Greenbone Community Container images (this can take a while)"
docker compose -f "$COMPOSE_FILE" pull

echo "Starting containers"
docker compose -f "$COMPOSE_FILE" up -d

cat <<DONE

Containers are starting. The first start loads the Greenbone Community Feed
and can take a long time before scans give complete results.

Follow the logs:   docker compose -f "$COMPOSE_FILE" logs -f
Web UI (local):    https://127.0.0.1  (the upstream file binds to 127.0.0.1)

Next: change the default admin password as described in RUN.md before logging in.
DONE
