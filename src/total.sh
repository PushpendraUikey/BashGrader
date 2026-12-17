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
