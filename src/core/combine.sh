#!/usr/bin/env bash
#
# Combine Multiple Exam CSVs into a Single Grade Sheet
# Refactored with strict error handling and improved robustness
#

set -euo pipefail

# Source configuration and utilities
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/../lib/config.sh"
source "${SCRIPT_DIR}/../lib/utils.sh"

# ============================================================================
# MAIN FUNCTIONS
# ============================================================================

extract_student_info() {
    log_info "Extracting student information from exam files..."
    
    local csv_count=0
    local exam_files=()
    
    # Find all CSV files except main.csv and temp.csv
    while IFS= read -r file; do
        if [ -n "$file" ] && [ -f "$file" ]; then
            exam_files+=("$file")
            ((csv_count++))
        fi
    done < <(find "$DATA_DIR" -maxdepth 1 -type f -name "*.csv" | \
             grep -v "main.csv" | grep -v "temp.csv" | sort)
    
    if [ $csv_count -eq 0 ]; then
        die "No exam CSV files found in ${DATA_DIR}"
    fi
    
    log_info "Found $csv_count exam files"
    
    # Extract roll number and name from each file
    {
        for file in "${exam_files[@]}"; do
            if validate_csv "$file" 2>/dev/null; then
                awk -F',' 'NR>1 {
                    roll = $1
                    name = $2
                    gsub(/^[[:space:]]+|[[:space:]]+$/, "", roll)
                    gsub(/^[[:space:]]+|[[:space:]]+$/, "", name)
                    if (roll != "" && name != "") {
                        print roll "," name
                    }
                }' "$file"
            fi
        done
    } > "$TEMP_CSV" || die "Failed to extract student information"
    
    log_debug "Extracted student info to temporary file: $TEMP_CSV"
}

remove_duplicate_lines() {
    log_info "Removing duplicate entries (case-insensitive)..."
    
    local input_file="$TEMP_CSV"
    local output_file="$MAIN_CSV"
    
    # Create main.csv with header
    echo "Roll_Number,Name" > "$output_file"
    
    # Remove duplicates using awk (case-insensitive comparison on roll number)
    awk -F',' '
        !seen[tolower($1)]++ {
            gsub(/^[[:space:]]+|[[:space:]]+$/, "", $1)
            gsub(/^[[:space:]]+|[[:space:]]+$/, "", $2)
            if ($1 != "" && $2 != "") {
                print $1 "," $2
            }
        }
    ' "$input_file" >> "$output_file" || die "Failed to remove duplicate lines"
    
    log_debug "Duplicates removed. Output: $output_file"
}

add_marks() {
    log_info "Adding exam marks to grade sheet..."
    
    local exam_files=()
    
    # Collect all exam files
    while IFS= read -r file; do
        if [ -n "$file" ] && [ -f "$file" ]; then
            exam_files+=("$file")
        fi
    done < <(find "$DATA_DIR" -maxdepth 1 -type f -name "*.csv" | \
             grep -v "main.csv" | grep -v "temp.csv" | sort)
    
    if [ ${#exam_files[@]} -eq 0 ]; then
        log_warn "No exam files to process"
        return
    fi
    
    # Update main.csv header with exam names
    local header="Roll_Number,Name"
    for file in "${exam_files[@]}"; do
        local filename=$(basename "$file" .csv)
        header="${header},${filename}"
    done
    
    # Backup original main.csv
    backup_file "$MAIN_CSV"
    
    # Create temporary file for processing
    local temp_main="${MAIN_CSV}.tmp"
    
    # Write header
    echo "$header" > "$temp_main"
    
    # Process each student
    tail -n +2 "$MAIN_CSV" | while IFS=',' read -r roll_num name; do
        roll_num=$(trim "$roll_num")
        name=$(trim "$name")
        
        local line="${roll_num},${name}"
        
        # Look for marks in each exam file
        for file in "${exam_files[@]}"; do
            local marks="a"  # Default: absent/no marks
            
            if validate_csv "$file" 2>/dev/null; then
                # Search for this roll number in the exam file (case-insensitive)
                marks=$(awk -F',' -v roll="$roll_num" '
                    tolower($1) == tolower(roll) {
                        gsub(/^[[:space:]]+|[[:space:]]+$/, "", $NF)
                        print $NF
                        exit
                    }
                ' "$file" || echo "a")
            fi
            
            # Validate marks
            if ! validate_marks "$marks" 2>/dev/null; then
                marks="a"
            fi
            
            line="${line},${marks}"
        done
        
        echo "$line" >> "$temp_main"
    done
    
    # Replace original with processed version
    mv "$temp_main" "$MAIN_CSV" || die "Failed to update main.csv"
    
    log_success "Marks added to all students"
}

# ============================================================================
# MAIN EXECUTION
# ============================================================================

main() {
    log_info "Starting grade combination process..."
    
    # Ensure data directory exists
    ensure_dir_exists "$DATA_DIR" "Failed to create data directory"
    
    # Check if there are any CSV files
    local csv_count=$(find "$DATA_DIR" -maxdepth 1 -type f -name "*.csv" | \
                      grep -v "main.csv" | grep -v "temp.csv" | wc -l)
    
    if [ "$csv_count" -eq 0 ]; then
        die "No exam CSV files found in ${DATA_DIR}. Please upload exam files first."
    fi
    
    # Execute combination process
    extract_student_info
    remove_duplicate_lines
    add_marks
    
    # Cleanup temporary file
    rm -f "$TEMP_CSV"
    
    log_success "Grade combination completed successfully"
    log_info "Output saved to: ${MAIN_CSV}"
}

# Set error trap
trap 'trap_error $LINENO $BASH_LINENO' ERR

# Run main function
main "$@"