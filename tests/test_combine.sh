#!/usr/bin/env bash
# Run with: bash tests/test_combine.sh

project="$(cd "$(dirname "$0")/.." && pwd)"
source "$project/src/combine.sh"

workdir="$(mktemp -d)"
trap 'rm -rf "$workdir"' EXIT
cd "$workdir" || exit 1

mkdir -p data
printf 'Roll_Number,Name,Marks\n22B001,Asha,18\n' > data/quiz1.csv
printf 'Roll_Number,Name,Marks\n22B002,Bob Kumar,20\n' > data/quiz2.csv

expected=$'22B001,Asha\n22B002,Bob Kumar'
output="$(list_students)"

if [ "$output" = "$expected" ]; then
    echo "PASS: list_students lists all students in data/*.csv"
else
    echo "FAIL: list_students lists all students in data/*.csv" >&2
    exit 1
fi

printf 'Roll_Number,Name,Marks\n22B001,asha,13\n' > data/quiz3.csv

output="$(list_students)"
if [ "$output" = "$expected" ]; then
    echo "PASS: list_students lists unique students in data/*.csv"
else
    echo "FAIL: list_students lists unique students in data/*.csv" >&2
    exit 1
fi

output="$(find_marks data/quiz1.csv 22B001)"
if [ "$output" = "18" ]; then
    echo "PASS: find_marks finds marks for a student"
else
    echo "FAIL: find_marks finds marks for a student" >&2
    exit 1
fi

output="$(find_marks data/quiz1.csv 22B003)"
if [ "$output" = "a" ]; then
    echo "PASS: find_marks returns 'a' for absent student"
else
    echo "FAIL: find_marks returns 'a' for absent student" >&2
    exit 1
fi

output_header="$(table_header)"
expected_header="Roll_Number,Name,quiz1,quiz2,quiz3"
if [ "$output_header" = "$expected_header" ]; then
    echo "PASS: table_header prints the correct header"
else
    echo "FAIL: table_header prints the correct header" >&2
    exit 1
fi

combine_output="$(combine_exams)"
expected_output=$'Roll_Number,Name,quiz1,quiz2,quiz3\n22B001,Asha,18,a,13\n22B002,Bob Kumar,a,20,a'
if [ "$combine_output" = "$expected_output" ]; then
    echo "PASS: combine_exams combines all exams correctly"
else
    echo "FAIL: combine_exams combines all exams correctly" >&2
    exit 1
fi
