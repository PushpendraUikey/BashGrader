#!/usr/bin/env bash
#
# Restore Grades from Previous Commit by Message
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

get_remote_repo() {
    if [ ! -f "$REMOTE_REPO_CONFIG" ]; then
        die "Repository not initialized. Run: grader git_init <repo_path>"
    fi
    
    cat "$REMOTE_REPO_CONFIG" || die "Failed to read repository config"
}

find_commit_by_message() {
    local git_log="$1"
    local search_message="$2"
    
    # Search for matching message (first match)
    grep "^[^,]*,${search_message}$" "$git_log" | head -n 1 | cut -d',' -f1
}

# ============================================================================
# MAIN FUNCTIONS
# ============================================================================

restore_from_commit() {
    local remote_repo="$1"
    local search_message="$2"
    local data_dir="$3"
    
    log_info "Searching for commit with message: '$search_message'"
    
    # Validate repository
    if [ ! -d "$remote_repo" ]; then
        die "Repository not found: $remote_repo"
    fi
    
    local git_log="${remote_repo}/.git_log"
    if [ ! -f "$git_log" ]; then
        die "Repository not properly initialized. Missing .git_log"
    fi
    
    # Find commit
    local commit_hash
    commit_hash=$(find_commit_by_message "$git_log" "$search_message")
    
    if [ -z "$commit_hash" ]; then
        die "No commit found with message: '$search_message'"
    fi
    
    log_success "Found commit: $commit_hash"
    
    # Verify commit directory exists
    local commit_dir="${remote_repo}/${commit_hash}"
    if [ ! -d "$commit_dir" ]; then
        die "Commit directory not found: $commit_dir"
    fi
    
    # Backup current data
    log_info "Backing up current data..."
    backup_file "$MAIN_CSV"
    
    # Clear current CSV files
    log_info "Clearing current grade files..."
    find "$data_dir" -maxdepth 1 -type f -name "*.csv" -delete || \
        log_warn "Failed to clear some files"
    
    # Restore from commit
    log_info "Restoring files from commit..."
    cp -r "$commit_dir"/* "$data_dir/" || \
        die "Failed to restore files from commit"
    
    # Verify restoration
    local restored_file_count=$(find "$data_dir" -maxdepth 1 -type f -name "*.csv" | wc -l)
    
    log_success "Restored $restored_file_count files"
    
    # Display commit info
    local commit_info=$(grep "^${commit_hash}," "$git_log")
    echo ""
    echo "========================================="
    echo "  Checkout Details"
    echo "========================================="
    echo "Commit:  $commit_hash"
    echo "Message: $(echo "$commit_info" | cut -d',' -f2)"
    echo "Files:   $restored_file_count"
    echo "========================================="
}

# ============================================================================
# MAIN EXECUTION
# ============================================================================

main() {
    if [ -z "${message:-}" ]; then
        die "Commit message not provided. Use: grader git_checkout -m <message>"
    fi
    
    # Get repository path
    local remote_repo
    remote_repo=$(get_remote_repo)
    
    # Restore from commit
    restore_from_commit "$remote_repo" "$message" "$DATA_DIR"
}

# Set error trap
trap 'trap_error $LINENO $BASH_LINENO' ERR

# Run main function
main "$@"