#!/bin/bash

# This test file will be executed against the 'default' scenario in
# test/reglint/scenarios.json.

set -e

# Optional: Import test library bundled with the devcontainer CLI
source dev-container-features-test-lib

# Feature-specific tests
check "reglint installed" test -x /usr/local/bin/reglint
check "reglint on PATH" bash -c "command -v reglint"
check "reglint reports version" bash -c "reglint version"

# Report results
reportResults
