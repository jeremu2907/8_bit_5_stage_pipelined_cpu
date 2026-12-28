#!/usr/bin/env bash
set -eu

usage() {
    echo "Usage: $0 [-p prefix]"
}

prefix=""
while getopts ":p:h" opt; do
    case "$opt" in
        p) prefix=$OPTARG ;;
        h) usage; exit 0 ;;
        *) usage >&2; exit 2 ;;
    esac
done
shift "$((OPTIND - 1))"
if (( $# )); then usage >&2; exit 2; fi

cd "$(dirname "$0")"
mkdir -p build
shopt -s nullglob

count=0

for tb in tb/*.sv; do
    name=$(basename "$tb" .sv)

    case "$name" in
        tb_*) test_name="${name#tb_}" ;;
        *_tb) test_name="${name%_tb}" ;;
        *) continue ;;
    esac

    [[ "$test_name" == "$prefix"* ]] || continue

    sources=()

    if [[ -f tb/utils.sv ]] &&
       ! grep -Eq '^[[:space:]]*`include[[:space:]]+"([^"]*/)?utils\.sv"' "$tb"; then
        sources+=(tb/utils.sv)
    fi

    sources+=(rtl/*.sv "$tb")

    echo "Compiling $name"

    iverilog -g2012 \
        -I tb \
        -I rtl \
        -s "$name" \
        -o "build/$test_name" \
        "${sources[@]}"

    count=$((count + 1))
done

if (( count == 0 )); then
    echo "No testbenches matched prefix '$prefix'." >&2
    exit 1
fi

echo "Compiled $count testbench(es) in build/"