#!/bin/bash
set -euo pipefail

EDGEMICRO_VERSION="${1:-${EDGEMICRO_VERSION:-}}"
if [[ -n "${EDGEMICRO_VERSION}" && ! "${EDGEMICRO_VERSION}" =~ ^[0-9A-Za-z._+-]+$ ]]; then
  echo "ERROR: Invalid EDGEMICRO_VERSION '${EDGEMICRO_VERSION}'" >&2
  exit 1
fi

# Allow installing dependencies directly from Git repositories (npm v12+)
npm config set allow-git all --global || true

# 1. Install globally (this line is targeted by betabuild.sh's sed replacement)
npm install --omit=dev --omit=optional -g edgemicro"${EDGEMICRO_VERSION:+@${EDGEMICRO_VERSION}}"

# 2. Navigate to the globally installed package and run install to apply committed overrides
cd "$(npm root -g)/edgemicro"
npm install --omit=dev --omit=optional

# 3. Remove npm/npx from the runtime image; edgemicro does not use them (removes npm-bundled CVEs)
rm -rf "$(npm root -g)/npm" /usr/local/bin/npm /usr/local/bin/npx
