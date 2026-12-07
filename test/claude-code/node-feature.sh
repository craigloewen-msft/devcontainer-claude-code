#!/bin/bash
set -e
source dev-container-features-test-lib

check "claude is installed" claude --version
check "node comes from the Node feature" bash -c 'command -v node | grep -q /usr/local/share/nvm/'
check "the user owns the install" bash -c 'test -O "$(npm root -g)/@anthropic-ai/claude-code"'

reportResults