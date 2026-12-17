#!/usr/bin/env bash
# Run with: bash tests/test_total.sh

project="$(cd "$(dirname "$0")/.." && pwd)"
source "$project/src/total.sh"

row="22B001,Asha,18,a,13"

output="$(row_total "$row")"
if [ "$output" = 31 ]; then
    echo "PASS: row_total adds nothing for an absent exam"
else
    echo "FAIL: row_total adds nothing for an absent exam" >&2
    exit 1
fi

row="22B002,Bob Kumar,08,10"
output="$(row_total "$row")"
if [ "$output" = 18 ]; then
    echo "PASS: row_total handles marks with a leading zero"
else
    echo "FAIL: row_total handles marks with a leading zero" >&2
    exit 1
fi

row="22B003,Mia,7.5,10"
output="$(row_total "$row")"
if [ "$output" = 17.5 ]; then
    echo "PASS: row_total adds half marks"
else
    echo "FAIL: row_total adds half marks" >&2
    exit 1
fi
