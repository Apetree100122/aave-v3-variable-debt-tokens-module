#!/usr/bin/env bash
set -Eeuo pipefail

# TypeScript correctness and dependency/security checks.
# Run from any directory: bash scripts/check.sh

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RESET='\033[0m'

step() {
  printf '\n%b==>%b %s\n' "$YELLOW" "$RESET" "$1"
}

fail() {
  printf '%bERROR:%b %s\n' "$RED" "$RESET" "$1" >&2
  exit 1
}

pass() {
  printf '%bPASS:%b %s\n' "$GREEN" "$RESET" "$1"
}

command -v node >/dev/null 2>&1 || fail "Node.js 20 or newer is required"
command -v corepack >/dev/null 2>&1 || fail "Corepack is required to use the repository's Yarn lockfile"

step "Checking runtime versions"
node -e 'const major = Number(process.versions.node.split(".")[0]); if (major < 20) { console.error(`Node.js 20 or newer is required (found ${process.version})`); process.exit(1); }'
node --version
corepack yarn --version

step "Installing locked dependencies"
# yarn.lock is Yarn Classic (v1) format. Fail rather than updating it implicitly.
corepack yarn install --frozen-lockfile --non-interactive
pass "Dependencies installed from yarn.lock"

step "Checking TypeScript"
corepack yarn run check
pass "TypeScript check passed"

step "Building package"
corepack yarn run clean
corepack yarn run build
pass "Build passed"

step "Auditing dependencies"
# Fail on reported vulnerabilities or if the advisory service cannot be reached.
corepack yarn audit
pass "Dependency audit passed"

step "Checking shell syntax"
bash -n scripts/check.sh
pass "Shell syntax passed"

step "Checking for common accidentally committed secrets"
SECRET_PATTERNS='(GRAPH_API_KEY=.+|Authorization:[[:space:]]*Bearer[[:space:]]+[A-Za-z0-9._-]+|BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY)'
if grep -RInE \
  --exclude-dir=.git \
  --exclude-dir=node_modules \
  --exclude-dir=dist \
  --exclude=check.sh \
  --exclude=yarn.lock \
  --exclude=.env.example \
  "$SECRET_PATTERNS" .; then
  fail "Potential secret material found; remove it and rotate any exposed credential"
fi
pass "No common secret patterns found"

step "Validating published package contents"
npm pack --dry-run --json
pass "Package dry run passed"

step "Validation complete"
pass "Repository checks completed"
