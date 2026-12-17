# Change one student's marks in one exam file.
set_marks() {
    local file="$1"
    local roll_number="$2"
    local marks="$3"

    [ -f "$file" ] || {
        echo "Error: File $file does not exist" >&2
        return 1
    }

    cut -d, -f1 "$file" | grep -qxF "$roll_number" || {
        echo "Error: Roll number $roll_number is not in $file" >&2
        return 1
    }
    # Alternative with sed:
    # sed -i "/^${roll_number},/s/[^,]*$/${marks}/" "$file"

    awk -F, -v OFS=, -v roll="$roll_number" -v marks="$marks" '
        $1 == roll { $3 = marks }
        { print }
    ' "$file" > "$file.tmp" && mv "$file.tmp" "$file"
}
