#!/usr/bin/env bash
# Fails the build (non-zero exit) if required environment / xcconfig keys are missing.
# Usage (CI or Xcode Run Script Phase before archive):
#   Scripts/verify_release_env.sh
set -euo pipefail
REQ=(SPOTIFY_CLIENT_ID)
MISSING=()
for k in "${REQ[@]}"; do
  v=$(printenv "$k" || true)
  if [[ -z "${v// /}" ]]; then
    MISSING+=("$k")
  fi
done
if [[ ${#MISSING[@]} -gt 0 ]]; then
  echo "[verify_release_env] Missing required keys: ${MISSING[*]}" >&2
  exit 1
fi
echo "[verify_release_env] All required keys present."