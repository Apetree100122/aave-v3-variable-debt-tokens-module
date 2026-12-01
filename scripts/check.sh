#!/usr/bin/env bash
set -Eeuo pipefail

# Repository validation and security runner.
# Run from the repository root: ./scripts/check.sh

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RESET='\033[0;31m'

step() {
  printf '\n%s==>%s %s\n' "$YELLOW" "$RESET" "$1"
}

fail() {
  printf '%sERROR:%s %s\n' "$RED" "$RESET" "$1" >&2
  exit 1
}

pass() {
  printf '%sPASS:%s %s\n' "$GREEN" "$RESET" "$1"
}

command -v node >/dev/null 2>&1 || fail "Node.js is required"
command -v corepack >/dev/null 2>&1 || fail "Corepack is required"

step "Checking runtime versions"
node --version
corepack --version

step "Installing dependencies from the lockfile"
corepack enable
corepack yarn install --immutable || corepack yarn install --frozen-lockfile
pass "Dependencies installed"

step "Checking lockfile and dependency manifests"
corepack yarn check --integrity || fail "The Yarn lockfile or install state is inconsistent"
corepack yarn check --verify-tree || fail "The dependency tree is inconsistent"
pass "Dependency graph is consistent"

step "Checking dependency vulnerabilities"
set +e
corepack yarn npm audit --all --recursive
AUDIT_STATUS=$?
set -e
if [ "$AUDIT_STATUS" -ne 0 ]; then
  printf '%sWARNING:%s yarn/npm audit reported vulnerabilities or unavailable advisory data.\n' "$YELLOW" "$RESET"
else
  pass "No dependency vulnerabilities reported"
fi

step "Running TypeScript validation"
corepack yarn check
pass "TypeScript check passed"

step "Building package"
corepack yarn clean
corepack yarn build
pass "Build passed"

step "Validating package contents"
PACK_OUTPUT="$(npm pack --dry-run --json)"
printf '%s\n' "$PACK_OUTPUT"
pass "npm package dry run passed"

step "Checking repository for accidental secrets"
SECRET_PATTERNS='(GRAPH_API_KEY=[^[:space:]$]|Authorization:[[:space:]]*Bearer[[:space:]]+[A-Za-z0-9._-]+|BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY)'
if grep -RInE --exclude-dir=.git --exclude-dir=node_modules --exclude-dir=dist --exclude=yarn.lock "$SECRET_PATTERNS" .; then
  fail "Potential secret material was found; remove it and rotate any exposed credential"
fi
pass "No obvious secret material found"

step "Validation complete"
pass "Repository checks completed"
