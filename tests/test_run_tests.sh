#!/bin/bash
set -e

repo_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
test_tmp_dir=$(mktemp -d)
trap 'rm -rf -- "$test_tmp_dir"' EXIT

printf '%s\n' '#!/bin/bash' 'printf "%s\n" "$*" >> "$TEST_CALL_LOG"' 'exit 1' > "$test_tmp_dir/python"
chmod +x "$test_tmp_dir/python"

export TEST_CALL_LOG="$test_tmp_dir/calls"
set +e
PATH="$test_tmp_dir:$PATH" "$repo_root/run_tests.sh" all > "$test_tmp_dir/output" 2>&1
runner_status=$?
set -e

if [ "$runner_status" -eq 0 ]; then
    echo "Expected run_tests.sh to fail when pytest fails"
    cat "$test_tmp_dir/output"
    exit 1
fi

grep -Fx -- "-m pytest tests" "$TEST_CALL_LOG" > /dev/null
grep -F -- "Done" "$test_tmp_dir/output" > /dev/null

echo "run_tests.sh propagated pytest failure and selected tests"
