#!/usr/bin/env bash
#
# Calculate Total Marks for Each Student
# Refactored with error handling and data validation
#

set -euo pipefail

# Source configuration and utilities
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/../lib/config.sh"
source "${SCRIPT_DIR}/../lib/utils.sh"

# ============================================================================
# MAIN FUNCTIONS
# ============================================================================

calculate_totals() {
    log_info "Calculating total marks for all students..."
    
    ensure_file_exists "$MAIN_CSV" "Grade file not found: $MAIN_CSV"
    
    # Backup original file
    backup_file "$MAIN_CSV"
    
    # Read header
    local header
    header=$(head -n 1 "$MAIN_CSV") || die "Failed to read CSV header"
    
    # Check if 'total' column already exists
    if echo "$header" | grep -q ",total"; then
        log_warn "Total column already exists. Updating..."
        # Remove total column from header
        header=$(echo "$header" | sed 's/,total//')
    fi
    
    # Add 'total' to header
    header="${header},total"
    
    # Create temporary file for processing
    local temp_file="${MAIN_CSV}.tmp"
    
    # Write updated header
    echo "$header" > "$temp_file"
    
    # Process each student record
    local record_count=0
    local error_count=0
    
    tail -n +2 "$MAIN_CSV" | while IFS=',' read -r -a fields; do
        ((record_count++))
        
        # Reconstruct line without total column if present
        local line=""
        local total_marks=0
        local mark_count=0
        
        # Skip first two fields (roll number and name)
        for ((i=2; i<${#fields[@]}; i++)); do
            local field="${fields[$i]}"
            field=$(trim "$field")
            
            # Skip existing total column
            if [ "$field" = "total" ] || [ -z "$field" ]; then
                continue
            fi
            
            # Add to line (excluding marks columns)
            if [ -z "$line" ]; then
                line="${fields[0]},${fields[1]}"
            fi
            line="${line},${field}"
            
            # Check if field is a valid mark
            if [[ "$field" =~ ^[0-9]+$ ]]; then
                total_marks=$((total_marks + field))
                ((mark_count++))
            elif [ "$field" != "a" ] && [ "$field" != "A" ]; then
                log_warn "Invalid mark format on line $record_count: '$field'"
                ((error_count++))
            fi
        done
        
        # If no line was constructed, rebuild it
        if [ -z "$line" ]; then
            line="${fields[0]},${fields[1]}"
            # Add marks columns
            for ((i=2; i<${#fields[@]}; i++)); do
                local field="${fields[$i]}"
                if [ "$field" != "total" ]; then
                    line="${line},${field}"
                fi
            done
        fi
        
        # Append total
        line="${line},${total_marks}"
        
        echo "$line" >> "$temp_file"
        
        if [ $((record_count % 10)) -eq 0 ]; then
            log_debug "Processed $record_count records"
        fi
    done
    
    # Replace original with processed version
    mv "$temp_file" "$MAIN_CSV" || die "Failed to update main.csv"
    
    log_success "Total marks calculated for $record_count students"
    
    if [ $error_count -gt 0 ]; then
        log_warn "Encountered $error_count invalid mark entries (marked as 'a')"
    fi
}

# ============================================================================
# MAIN EXECUTION
# ============================================================================

main() {
    log_info "Starting total marks calculation..."
    
    ensure_file_exists "$MAIN_CSV" "Grade file not found. Run '$(basename "$0") combine' first"
    
    # Validate CSV structure
    if ! validate_csv "$MAIN_CSV" 2>/dev/null; then
        die "Invalid CSV format: $MAIN_CSV"
    fi
    
    # Check for minimum columns
    local col_count=$(get_csv_column_count "$MAIN_CSV")
    if [ "$col_count" -lt 3 ]; then
        die "CSV must have at least 3 columns (Roll_Number, Name, Marks)"
    fi
    
    # Calculate totals
    calculate_totals
    
    log_success "Total marks calculation completed"
    log_info "Updated grade file: ${MAIN_CSV}"
}

# Set error trap
trap 'trap_error $LINENO $BASH_LINENO' ERR

# Run main function
main "$@"