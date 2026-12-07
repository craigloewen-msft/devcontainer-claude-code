#!/bin/bash
# Run by `devcontainer features test` (https://github.com/devcontainers/cli).
set -e
source dev-container-features-test-lib

check "claude is installed" claude --version
check "node is 22 or later" bash -c '[ "$(node -p "process.versions.node.split(\".\")[0]")" -ge 22 ]'
check "npm uses the configured registry" bash -c 'npm config get registry | grep -q registry.npmjs.org'
check "the user owns the install" bash -c 'test -O "$(npm root -g)/@anthropic-ai/claude-code"'

reportResults
