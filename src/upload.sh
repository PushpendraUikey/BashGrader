# Copy one exam file into the data folder.
upload_exam() {
    local exam_file="$1"

    mkdir -p data
    cp "$exam_file" data/
}
