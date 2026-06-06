#!/usr/bin/env bash
#
# Create a Snapshot Commit of Current Grades
# Refactored with error handling
#

set -euo pipefail

# Source configuration and utilities
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/../lib/config.sh"
source "${SCRIPT_DIR}/../lib/utils.sh"

# ============================================================================
# HELPER FUNCTIONS
# ============================================================================

generate_hash() {
    # Generate a unique hash for this commit
    local random_number=""
    for ((i=0; i<16; i++)); do
        random_number="${random_number}$((RANDOM % 10))"
    done
    echo "$random_number"
}

get_remote_repo() {
    if [ ! -f "$REMOTE_REPO_CONFIG" ]; then
        die "Repository not initialized. Run: grader git_init <repo_path>"
    fi
    
    cat "$REMOTE_REPO_CONFIG" || die "Failed to read repository config"
}

# ============================================================================
# MAIN FUNCTIONS
# ============================================================================

create_commit() {
    local remote_repo="$1"
    local commit_message="$2"
    local data_dir="$3"
    
    log_info "Creating commit: '$commit_message'"
    
    # Validate repository
    if [ ! -d "$remote_repo" ]; then
        die "Repository not found: $remote_repo"
    fi
    
    local git_log="${remote_repo}/.git_log"
    if [ ! -f "$git_log" ]; then
        die "Repository not properly initialized. Missing .git_log"
    fi
    
    # Generate commit hash
    local commit_hash=$(generate_hash)
    log_debug "Generated commit hash: $commit_hash"
    
    # Create commit directory
    local commit_dir="${remote_repo}/${commit_hash}"
    mkdir -p "$commit_dir" || die "Failed to create commit directory: $commit_dir"
    log_debug "Created commit directory: $commit_dir"
    
    # Copy all CSV files to commit
    local file_count=0
    if [ -d "$data_dir" ]; then
        while IFS= read -r file; do
            if [ -f "$file" ]; then
                cp "$file" "$commit_dir/"
                ((file_count++))
            fi
        done < <(find "$data_dir" -maxdepth 1 -type f -name "*.csv")
    fi
    
    if [ "$file_count" -eq 0 ]; then
        log_warn "No CSV files found to commit"
    else
        log_debug "Committed $file_count files"
    fi
    
    # Identify changed files (optional, for informational purposes)
    local last_commit=""
    if [ -s "$git_log" ]; then
        last_commit=$(tail -n 1 "$git_log" | cut -d',' -f1)
        
        if [ -n "$last_commit" ] && [ -d "${remote_repo}/${last_commit}" ]; then
            log_debug "Comparing with previous commit: $last_commit"
            
            local changed_files=$(diff -qr "$data_dir" "${remote_repo}/${last_commit}" 2>/dev/null | \
                                 grep -E '^Files .* differ$' | awk '{print $2}' | wc -l)
            
            if [ "$changed_files" -gt 0 ]; then
                log_info "Changed files: $changed_files"
            fi
        fi
    fi
    
    # Record commit in git log
    echo "${commit_hash},${commit_message}" >> "$git_log" || \
        die "Failed to write to git log"
    
    log_success "Commit created: $commit_hash"
    
    # Display commit info
    echo ""
    echo "========================================="
    echo "  Commit Details"
    echo "========================================="
    echo "Hash:    $commit_hash"
    echo "Message: $commit_message"
    echo "Date:    $(date '+%Y-%m-%d %H:%M:%S')"
    echo "Files:   $file_count"
    echo "========================================="
}

# ============================================================================
# MAIN EXECUTION
# ============================================================================

main() {
    if [ -z "${message:-}" ]; then
        die "Commit message not provided. Use: grader git_commit -m <message>"
    fi
    
    # Get repository path
    local remote_repo
    remote_repo=$(get_remote_repo)
    
    # Create commit
    create_commit "$remote_repo" "$message" "$DATA_DIR"
}

# Set error trap
trap 'trap_error $LINENO $BASH_LINENO' ERR

# Run main function
main "$@"