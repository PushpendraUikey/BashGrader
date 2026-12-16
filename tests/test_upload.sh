#!/usr/bin/env bash
# Run with: bash tests/test_upload.sh

project="$(cd "$(dirname "$0")/.." && pwd)"
source "$project/src/upload.sh"

# Work in a temporary folder, so the test never touches real data.
workdir="$(mktemp -d)"
trap 'rm -rf "$workdir"' EXIT
cd "$workdir" || exit 1

printf 'Roll_Number,Name,Marks\n22B001,Asha,18\n' > quiz1.csv

upload_exam quiz1.csv

if cmp quiz1.csv data/quiz1.csv; then
    echo "PASS: upload_exam copies the exam into data/"
else
    echo "FAIL: upload_exam copies the exam into data/"
    exit 1
fi
