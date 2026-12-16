# lists every student in data/*.csv
list_students() {
    local file

    for file in data/*.csv; do
        if [ -f "$file" ]; then
            awk -F, '{print $1 "," $2}' "$file" | tail -n +2
        fi
    done
}
