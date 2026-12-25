#!/bin/bash
# Runs the regression suites on the dev host with the examples project mounted and fails when any
# suite fails. Run from the engine folder:  KATSA_PROJECT=<examples> tools/ci/runSuites.sh [--test-x ...]
# Without arguments it runs the whole list.
suites=(--test-v106.8 --test-v109 --test-v108.9 --test-v108.8 --test-v108.7 --test-v108.6 --test-v108.5 --test-v108.4 --test-v108.1)
[ $# -gt 0 ] && suites=("$@")
failed=0
for suite in "${suites[@]}"; do
    echo "== $suite"
    result="$(tools/dev/runTests.sh "$suite" 1500 | tee /dev/stderr | head -n 1)"
    # A suite passes only when it ran checks and none failed: one that loaded no test is red too.
    case "$result" in
        "passed: 0 "*) ;;
        *"failed: 0  exit: 0"*) continue ;;
    esac
    echo "::error title=$suite failed::$result"
    log="${result##*log: }"
    [ -f "$log" ] && grep -a "^FAIL" "$log" | head -20
    failed=1
done
exit "$failed"
