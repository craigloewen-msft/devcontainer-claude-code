#!/bin/bash
set -e
source dev-container-features-test-lib

check "the pinned version is installed" bash -c 'claude --version | grep -q "^2\.1\.311 "'

reportResults