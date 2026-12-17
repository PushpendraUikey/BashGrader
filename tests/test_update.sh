#!/usr/bin/env bash
# Run with: bash tests/test_update.sh

project="$(cd "$(dirname "$0")/.." && pwd)"
source "$project/src/update.sh"

workdir="$(mktemp -d)"
trap 'rm -rf "$workdir"' EXIT
cd "$workdir" || exit 1

mkdir -p data
printf 'Roll_Number,Name,Marks\n22B001,Asha,18\n22B002,Bob Kumar,20\n' > data/quiz1.csv

set_marks data/quiz1.csv 22B001 19
output="$(cat data/quiz1.csv)"
expected=$'Roll_Number,Name,Marks\n22B001,Asha,19\n22B002,Bob Kumar,20'
if [ "$output" = "$expected" ]; then
    echo "PASS: set_marks changes only the given student's marks"
else
    echo "FAIL: set_marks changes only the given student's marks" >&2
    exit 1
fi

set_marks data/quiz1.csv 22B003 15
if [ "$?" -ne 0 ]; then
    echo "PASS: set_marks returns error code when student is not found"
else
    echo "FAIL: set_marks returns error code when student is not found" >&2
    exit 1
fi

output="$(set_marks data/quiz9.csv 22B001 19 2>&1)"
expected="Error: File data/quiz9.csv does not exist"
if [ "$output" = "$expected" ]; then
    echo "PASS: set_marks returns error message when file does not exist"
else
    echo "FAIL: set_marks returns error message when file does not exist" >&2
    exit 1
fi
