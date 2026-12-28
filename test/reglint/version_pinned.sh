#!/bin/bash

# This test file will be executed against the 'version_pinned' scenario in
# test/reglint/scenarios.json.

set -e

source dev-container-features-test-lib

check "reglint installed from pinned release" test -x /usr/local/bin/reglint
check "reglint on PATH" bash -c "command -v reglint"
check "reglint reports pinned version" bash -c "reglint version | grep '1\.1\.1'"

# Report results
reportResults
