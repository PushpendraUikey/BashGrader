# Print the total of all marks in one table row. Absent (a) adds nothing.
row_total() {
    local row="$1"

    echo "$row" | awk -F, '{
        sum = 0
        for (i = 3; i <= NF; i++) {
            sum += $i
        }
        print sum
    }'
}

# Print the combined table with a Total column at the end.
total_exams() {
    local row
    local total
    local theader
    theader="$(table_header)"
    echo "$theader,Total"

    combine_exams | tail -n +2 | while IFS= read -r row; do
        total="$(row_total "$row")"
        echo "$row,$total"
    done
}
