#!/usr/bin/env bash
#
# Initialize Git-like Version Control for Grades
# Refactored with error handling
#

set -euo pipefail

# Source configuration and utilities
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/../lib/config.sh"
source "${SCRIPT_DIR}/../lib/utils.sh"

# ============================================================================
# MAIN FUNCTIONS
# ============================================================================

init_git_repository() {
    local repo_path="$1"
    
    log_info "Initializing git repository: $repo_path"
    
    # Create repository directory if it doesn't exist
    if [ ! -d "$repo_path" ]; then
        mkdir -p "$repo_path" || die "Failed to create repository directory: $repo_path"
        log_debug "Created directory: $repo_path"
    fi
    
    # Initialize git log file
    local git_log="${repo_path}/.git_log"
    
    if [ -f "$git_log" ]; then
        log_warn "Repository already initialized"
        return
    fi
    
    # Create git log file with header
    touch "$git_log" || die "Failed to create git log file"
    log_debug "Created git log: $git_log"
    
    # Save repository path to config
    ensure_dir_exists "$CONFIG_DIR"
    echo "$repo_path" > "$REMOTE_REPO_CONFIG" || die "Failed to save repository config"
    log_debug "Saved repository config: $REMOTE_REPO_CONFIG"
}

# ============================================================================
# MAIN EXECUTION
# ============================================================================

main() {
    if [ -z "${repository:-}" ]; then
        die "Repository path not provided. Use: grader git_init <repo_path>"
    fi
    
    # Validate repository path
    if [ -z "$repository" ]; then
        die "Invalid repository path"
    fi
    
    # Check if repository already exists
    if [ -d "$repository/.git" ] || [ -f "$repository/.git_log" ]; then
        log_warn "Repository already exists at: $repository"
        
        # Still update config
        ensure_dir_exists "$CONFIG_DIR"
        echo "$repository" > "$REMOTE_REPO_CONFIG"
        log_info "Updated repository config"
    else
        # Initialize new repository
        init_git_repository "$repository"
        log_success "Repository initialized successfully"
    fi
}

# Set error trap
trap 'trap_error $LINENO $BASH_LINENO' ERR

# Run main function
main "$@"