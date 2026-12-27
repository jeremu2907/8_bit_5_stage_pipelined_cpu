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
for rtl in rtl/"$prefix"*.sv; do
    name=$(basename "$rtl" .sv)
    tb="tb/tb_$name.sv"
    if [[ ! -f "$tb" ]]; then
        tb="tb/${name}_tb.sv"
    fi
    if [[ ! -f "$tb" ]]; then
        echo "Skipping $name (no matching testbench)" >&2
        continue
    fi

    # Compile shared utilities first unless the testbench includes them.
    sources=()
    if [[ -f tb/utils.sv ]] && ! grep -Eq '^[[:space:]]*`include[[:space:]]+"([^"]*/)?utils\.sv"' "$tb"; then
        sources+=(tb/utils.sv)
    fi
    sources+=("$rtl" "$tb")

    echo "Compiling $name"
    iverilog -g2012 -I tb -I rtl -o "build/$name" "${sources[@]}"
    count=$((count + 1))
done

if (( count == 0 )); then
    echo "No RTL/testbench pairs matched prefix '$prefix'." >&2
    exit 1
fi
echo "Compiled $count testbench(es) in build/"
