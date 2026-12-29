#!/usr/bin/env bash

shopt -s nullglob

passed=0
failed=0
crashed=0
hung=0

if command -v gtimeout >/dev/null; then
    TIMEOUT=gtimeout
elif command -v timeout >/dev/null; then
    TIMEOUT=timeout
else
    echo "Install coreutils: brew install coreutils"
    exit 1
fi

if [[ ! -x build/assembler ]]; then
    echo "Missing build/assembler"
    exit 1
fi

for file in programs/*.asm programs/invalid_asm/*.asm; do
    expected=0
    [[ "$file" == programs/invalid_asm/* ]] && expected=1

    "$TIMEOUT" -k 1 5 build/assembler "$file"
    status=$?

    if (( status == expected )); then
        echo "[PASS] $file"
        ((passed++))
    elif (( status == 124 )); then
        echo "[HANG] $file"
        ((hung++))
    elif (( status >= 128 )); then
        echo "[CRASH] $file (exit $status)"
        ((crashed++))
    else
        echo "[FAIL] $file (expected $expected, got $status)"
        ((failed++))
    fi
done

total=$((passed + failed + crashed + hung))

echo
echo "=============================="
echo "         TEST SUMMARY"
echo "=============================="
echo "Total:   $total"
echo "Passed:  $passed"
echo "Failed:  $failed"
echo "Crashed: $crashed"
echo "Hung:    $hung"

if (( total == 0 )); then
    echo "No tests found!"
    exit 1
fi

echo "Pass rate: $((passed * 100 / total))%"

rm -rf programs/*.hex
rm -rf programs/invalid_asm/*.hex

if (( failed + crashed + hung > 0 )); then
    exit 1
fi

echo "All tests passed!"
exit 0