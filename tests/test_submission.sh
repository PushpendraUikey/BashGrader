#!/usr/bin/env bash
# Run with: bash tests/test_submission.sh

project="$(cd "$(dirname "$0")/.." && pwd)"
workdir="$(mktemp -d)"
trap 'rm -rf "$workdir"' EXIT

# Copy the project as a fresh clone has it: scripts are not executable.
cp "$project"/*.sh "$project"/*.csv "$workdir"
cd "$workdir" || exit 1
chmod -x ./*.sh
rm main.csv

bash submission.sh combine
status=$?

if [ "$status" -eq 0 ] && grep -q '^23B1056,Siva Ram,a,a,18,87,a$' main.csv; then
    echo "PASS: combine runs from a fresh clone"
else
    echo "FAIL: combine runs from a fresh clone (exit status $status)"
    exit 1
fi
