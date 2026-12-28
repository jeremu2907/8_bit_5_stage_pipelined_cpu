#!/usr/bin/env bash

FAILED=()
TOTAL=0
PASSED=0

for i in build/*; do
    if [[ $i == "build/assembler" ]]; then
        continue
    fi

    [[ -f "$i" && -x "$i" ]] || continue

    TOTAL=$((TOTAL + 1))
    echo "Running $i"

    if vvp "$i"; then
        PASSED=$((PASSED + 1))
    else
        FAILED+=("$i")
    fi
done

echo
echo "=============================="
echo "         TEST SUMMARY"
echo "=============================="
echo "Total:  $TOTAL"
echo "Passed: $PASSED"
echo "Failed: ${#FAILED[@]}"

if (( TOTAL > 0 )); then
    echo "Pass rate: $((PASSED * 100 / TOTAL))%"
fi

if (( ${#FAILED[@]} > 0 )); then
    echo
    echo "Failed tests:"
    printf '  - %s\n' "${FAILED[@]}"
    exit 1
fi

echo
echo "All tests passed!"
exit 0