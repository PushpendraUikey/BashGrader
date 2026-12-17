# Change one student's marks in one exam file.
set_marks() {
    local file="$1"
    local roll_number="$2"
    local marks="$3"
    # Alternative with sed:
    # sed -i "/^${roll_number},/s/[^,]*$/${marks}/" "$file"

    awk -F, -v OFS=, -v roll="$roll_number" -v marks="$marks" '
        $1 == roll { $3 = marks }
        { print }
    ' "$file" > "$file.tmp" && mv "$file.tmp" "$file"
}
