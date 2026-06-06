#!/usr/bin/env bash
#
# Update Student Marks Interactively
# Refactored with validation and error handling
#

set -euo pipefail

# Source configuration and utilities
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/../lib/config.sh"
source "${SCRIPT_DIR}/../lib/utils.sh"

# ============================================================================
# MAIN FUNCTIONS
# ============================================================================

find_student() {
    local roll_num="$1"
    
    # Search for student (case-insensitive)
    grep -i "^${roll_num}," "$MAIN_CSV" || echo ""
}

get_exam_column_number() {
    local exam_name="$1"
    
    local header=$(head -n 1 "$MAIN_CSV")
    echo "$header" | tr ',' '\n' | grep -n "^${exam_name}$" | cut -d':' -f1
}

list_available_exams() {
    local header=$(head -n 1 "$MAIN_CSV")
    
    echo "Available exams:"
    echo "$header" | tr ',' '\n' | tail -n +3 | grep -v "total" | nl
}

update_student_marks() {
    local roll_num="$1"
    local exam_name="$2"
    local new_marks="$3"
    
    # Validate marks
    if ! validate_marks "$new_marks" 2>/dev/null; then
        return "$EXIT_FAILURE"
    fi
    
    # Get column number for the exam
    local col_num=$(get_exam_column_number "$exam_name")
    if [ -z "$col_num" ]; then
        log_error "Exam not found: $exam_name"
        return "$EXIT_FAILURE"
    fi
    
    # Backup file
    backup_file "$MAIN_CSV"
    
    # Update the specific cell in main.csv
    local temp_file="${MAIN_CSV}.tmp"
    
    awk -F',' -v roll="$roll_num" -v col="$col_num" -v marks="$new_marks" -v OFS=',' '
        NR == 1 {
            print $0
            next
        }
        tolower($1) == tolower(roll) {
            $col = marks
            print $0
            next
        }
        {
            print $0
        }
    ' "$MAIN_CSV" > "$temp_file" || die "Failed to update marks"
    
    mv "$temp_file" "$MAIN_CSV" || die "Failed to replace main.csv"
    
    return "$EXIT_SUCCESS"
}

interactive_update() {
    log_info "Starting interactive marks update..."
    
    ensure_file_exists "$MAIN_CSV" "Grade file not found. Run 'combine' first"
    
    while true; do
        echo ""
        echo "========================================="
        echo "  Update Student Marks"
        echo "========================================="
        echo ""
        
        # Get roll number
        local roll_num
        roll_num=$(prompt_input "Enter student roll number" validate_roll_number) || continue
        
        # Find student
        local student_record=$(find_student "$roll_num")
        if [ -z "$student_record" ]; then
            log_error "Student not found: $roll_num"
            echo ""
            continue
        fi
        
        # Display student info
        local student_name=$(echo "$student_record" | cut -d',' -f2)
        log_success "Found student: $student_name"
        echo ""
        
        # List available exams
        list_available_exams
        echo ""
        
        # Get exam name
        local exam_name
        exam_name=$(prompt_input "Enter exam name") || continue
        
        # Verify exam exists
        if ! grep -q "^${exam_name}$" <<< "$(head -n 1 "$MAIN_CSV" | tr ',' '\n')"; then
            log_error "Exam not found: $exam_name"
            echo ""
            continue
        fi
        
        # Get new marks
        local new_marks
        new_marks=$(prompt_input "Enter new marks (or 'a' for absent)") || continue
        
        # Update marks
        if update_student_marks "$roll_num" "$exam_name" "$new_marks"; then
            log_success "Updated $student_name: $exam_name = $new_marks"
        else
            log_error "Failed to update marks"
            echo ""
            continue
        fi
        
        # Update total if it exists
        if grep -q "total" <<< "$(head -n 1 "$MAIN_CSV")"; then
            bash "${SCRIPT_DIR}/total.sh" 2>/dev/null || true
            log_info "Total marks recalculated"
        fi
        
        # Ask to continue
        echo ""
        if ! prompt_yes_no "Continue updating marks?" "n"; then
            log_info "Update session completed"
            break
        fi
    done
}

# ============================================================================
# MAIN EXECUTION
# ============================================================================

main() {
    ensure_file_exists "$MAIN_CSV" "Grade file not found. Run 'combine' first"
    
    # Validate CSV structure
    if ! validate_csv "$MAIN_CSV" 2>/dev/null; then
        die "Invalid CSV format: $MAIN_CSV"
    fi
    
    # Check for minimum columns
    if ! check_csv_columns "$MAIN_CSV" "Roll_Number" "Name"; then
        die "CSV missing required columns: Roll_Number, Name"
    fi
    
    # Start interactive update session
    interactive_update
}

# Set error trap
trap 'trap_error $LINENO $BASH_LINENO' ERR

# Run main function
main "$@"