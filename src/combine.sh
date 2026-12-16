# List each student in data/*.csv once, by roll number.
list_students() {
    local file

    for file in data/*.csv; do
        if [ -f "$file" ]; then
            awk -F, '{print $1 "," $2}' "$file" | tail -n +2
        fi
    done | awk -F, '{ if (!seen[$1]++) print $0 }'
}
