#!/bin/bash
# deploy.sh - Builds the Docker image, replaces the old container with a new one,
# then runs healthcheck.sh.
# Usage: ./deploy.sh [VERSION]      (default VERSION: 1.0)
# Exit codes: 0 ok, 1 bad input or missing file, 2 build failed,
#             3 could not remove old container, 4 could not start container,
#             5 health check failed

IMAGE="mysite"
CONTAINER="portfolio"
VERSION="${1:-1.0}"

# Project folder = parent of the scripts folder (works from any directory)
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

# Check input
if ! [[ "$VERSION" =~ ^[0-9A-Za-z._-]+$ ]]; then
  echo "ERROR: invalid version '$VERSION' (use letters, digits, . _ -)" >&2
  exit 1
fi
if ! command -v docker >/dev/null 2>&1; then
  echo "ERROR: docker is not installed" >&2
  exit 1
fi
if [ ! -f "$PROJECT_DIR/Dockerfile" ] || [ ! -d "$PROJECT_DIR/site" ]; then
  echo "ERROR: Dockerfile or site/ folder not found in $PROJECT_DIR" >&2
  exit 1
fi

echo "[1/4] Building image $IMAGE:$VERSION ..."
if ! docker build -t "$IMAGE:$VERSION" "$PROJECT_DIR"; then
  echo "ERROR: docker build failed" >&2
  exit 2
fi

echo "[2/4] Removing old container (if any) ..."
if docker ps -a --format '{{.Names}}' | grep -qx "$CONTAINER"; then
  if ! docker rm -f "$CONTAINER" >/dev/null; then
    echo "ERROR: could not remove old container $CONTAINER" >&2
    exit 3
  fi
fi

echo "[3/4] Starting new container ..."
if ! docker run -d --name "$CONTAINER" --restart unless-stopped -p 80:80 "$IMAGE:$VERSION" >/dev/null; then
  echo "ERROR: could not start container" >&2
  exit 4
fi

echo "[4/4] Running health check ..."
sleep 2
if ! "$SCRIPT_DIR/healthcheck.sh"; then
  echo "ERROR: deployment finished but the health check failed" >&2
  exit 5
fi

echo "Deploy finished successfully."
exit 0
