#!/bin/bash
set -e
source dev-container-features-test-lib

check "claude is installed" claude --version
check "node comes from the Node feature" bash -c 'command -v node | grep -q /usr/local/share/nvm/'
# The remote user's UID at build time; the test runner may remap the user to the host's UID.
check "the remote user owns the install" bash -c '[ "$(stat -c %u "$(npm root -g)/@anthropic-ai/claude-code")" != 0 ]'

reportResults