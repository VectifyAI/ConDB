#!/bin/bash
set -e

echo "=================================="
echo "ContextDB Tests"
echo "=================================="

if [ ! -d "contextdb" ]; then
    echo "Run from project root"
    exit 1
fi

TEST_TYPE=${1:-"all"}

run_test() {
    echo "[Running] $2..."
    if python -m pytest "$1"; then
        echo "[OK] $2"
    else
        test_status=$?
        echo "[FAIL] $2"
        return "$test_status"
    fi
}

case $TEST_TYPE in
    all)
        run_test "tests" "Tests" || test_status=$?
        ;;
    quick)
        run_test "tests/test_treedb.py" "TreeDB" || test_status=$?
        ;;
    ret)
        run_test "tests/test_retriever.py" "Retriever" || test_status=$?
        ;;
    *)
        echo "Usage: $0 [all|quick|ret]"
        exit 1
        ;;
esac

echo "=================================="
echo "Done"
echo "=================================="

exit "${test_status:-0}"
