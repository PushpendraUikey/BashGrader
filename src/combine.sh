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

# Print one table with every student and their marks in every exam.
combine_exams() {
    local roll_number
    local name
    local marks
    local exam
    local student_marks

    table_header

    list_students | while IFS=, read -r roll_number name; do
        student_marks="$roll_number,$name"

        for exam in data/*.csv; do
            if [ -f "$exam" ]; then
                marks="$(find_marks "$exam" "$roll_number")"
                student_marks="$student_marks,$marks"
            fi
        done

        echo "$student_marks"
    done
}
