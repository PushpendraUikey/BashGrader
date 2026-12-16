# List each student in data/*.csv once, by roll number.
list_students() {
    local file

    for file in data/*.csv; do
        if [ -f "$file" ]; then
            awk -F, '{print $1 "," $2}' "$file" | tail -n +2
        fi
    done | awk -F, '{ if (!seen[$1]++) print $0 }'
}

# Print a student's marks in one exam, or "a" (absent) if they are not in it.
find_marks() {
    local file="$1"
    local roll_number="$2"
    local marks

    marks="$(awk -F, -v roll="$roll_number" '$1 == roll { print $3 }' "$file")"

    if [ -z "$marks" ]; then
        echo "a"
    else
        echo "$marks"
    fi
}

# Print the first line of the combined table, with one column per exam.
table_header() {
    local exam
    local exam_name
    local header="Roll_Number,Name"

    for exam in data/*.csv; do
        if [ -f "$exam" ]; then
            exam_name="$(basename "$exam" .csv)"
            header="$header,$exam_name"
        fi
    done

    echo "$header"
}
