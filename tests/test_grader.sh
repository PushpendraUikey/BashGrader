#!/usr/bin/env bash
# Run with: bash tests/test_grader.sh

project="$(cd "$(dirname "$0")/.." && pwd)"

# Work in a temporary folder, so the test never touches real data.
workdir="$(mktemp -d)"
trap 'rm -rf "$workdir"' EXIT
cd "$workdir" || exit 1

printf 'Roll_Number,Name,Marks\n22B001,Asha,18\n' > quiz1.csv
printf 'Roll_Number,Name,Marks\n22B002,Bob,20\n' > quiz2.csv

"$project/grader" upload quiz1.csv

if cmp quiz1.csv data/quiz1.csv; then
    echo "PASS: grader uploads the exam into data/"
else
    echo "FAIL: grader uploads the exam into data/"
    exit 1
fi

"$project/grader" uplod quiz1.csv
status=$?
if [ "$status" -ne 0 ]; then
    echo "PASS: grader exits with error code when command is invalid"
else
    echo "FAIL: grader exits with error code when command is invalid"
    exit 1
fi

output="$("$project/grader" upload 2>&1)"
if [[ "$output" == *"Usage: ./grader upload <exam.csv>"* ]]; then
    echo "PASS: grader prints usage when upload has no file"
else
    echo "FAIL: grader prints usage when upload has no file"
    exit 1
fi

output="$("$project/grader" upload quiz1.csv quiz2.csv 2>&1)"
if [[ "$output" == *"Usage: ./grader upload <exam.csv>"* ]]; then
    echo "PASS: grader prints usage when upload has two files"
else
    echo "FAIL: grader prints usage when upload has two files"
    exit 1
fi

"$project/grader" upload quiz2.csv
output="$("$project/grader" combine 2>&1)"
expected=$'Roll_Number,Name,quiz1,quiz2\n22B001,Asha,18,a\n22B002,Bob,a,20'
if [ "$output" = "$expected" ]; then
    echo "PASS: grader combines all exams correctly"
else
    echo "FAIL: grader combines all exams correctly"
    exit 1
fi

output="$("$project/grader" total 2>&1)"
expected=$'Roll_Number,Name,quiz1,quiz2,Total\n22B001,Asha,18,a,18\n22B002,Bob,a,20,20'
if [ "$output" = "$expected" ]; then
    echo "PASS: grader totals all exams correctly"
else
    echo "FAIL: grader totals all exams correctly"
    exit 1
fi

"$project/grader" update quiz1.csv 22B001 20
output="$("$project/grader" total 2>&1)"
expected=$'Roll_Number,Name,quiz1,quiz2,Total\n22B001,Asha,20,a,20\n22B002,Bob,a,20,20'
if [ "$output" = "$expected" ]; then
    echo "PASS: grader updates a student's marks correctly"
else
    echo "FAIL: grader updates a student's marks correctly"
    exit 1
fi
