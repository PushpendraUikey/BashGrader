#!/usr/bin/env bash
# Run with: bash tests/test_total.sh

project="$(cd "$(dirname "$0")/.." && pwd)"
source "$project/src/combine.sh"
source "$project/src/total.sh"

workdir="$(mktemp -d)"
trap 'rm -rf "$workdir"' EXIT
cd "$workdir" || exit 1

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

mkdir -p data
printf 'Roll_Number,Name,Marks\n22B001,Asha,18\n' > data/quiz1.csv
printf 'Roll_Number,Name,Marks\n22B002,Bob Kumar,20\n' > data/quiz2.csv
printf 'Roll_Number,Name,Marks\n22B001,Asha,13\n' > data/quiz3.csv
printf 'Roll_Number,Name,Marks\n22B003,Mia,7.5\n' > data/quiz4.csv

output="$(total_exams)"
expected=$'Roll_Number,Name,quiz1,quiz2,quiz3,quiz4,Total\n22B001,Asha,18,a,13,a,31\n22B002,Bob Kumar,a,20,a,a,20\n22B003,Mia,a,a,a,7.5,7.5'
if [ "$output" = "$expected" ]; then
    echo "PASS: total_exams prints the correct table with totals"
else
    echo "FAIL: total_exams prints the correct table with totals" >&2
    exit 1
fi
