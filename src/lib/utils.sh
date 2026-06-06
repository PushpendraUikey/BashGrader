#!/usr/bin/env bash
#
# BashGrader Utilities
# Common functions for logging, error handling, and validation
#

# ============================================================================
# INITIALIZATION
# ============================================================================

init_logging() {
    if [ ! -d "$LOG_DIR" ]; then
        mkdir -p "$LOG_DIR" || die "Failed to create log directory: $LOG_DIR"
    fi
}

validate_environment() {
    # Ensure required directories exist
    mkdir -p "$DATA_DIR" "$OUTPUT_DIR" "$CONFIG_DIR" "$LOG_DIR"
    
    # Verify basic commands are available
    local required_commands=("awk" "sed" "grep" "cut")
    for cmd in "${required_commands[@]}"; do
        if ! command -v "$cmd" &> /dev/null; then
            die "Required command not found: $cmd"
        fi
    done
}

# ============================================================================
# LOGGING FUNCTIONS
# ============================================================================

_log_timestamp() {
    date '+%Y-%m-%d %H:%M:%S'
}

_should_log() {
    local level=$1
    [ "$level" -ge "$CURRENT_LOG_LEVEL" ]
}

log_debug() {
    _should_log "$LOG_LEVEL_DEBUG" && {
        echo "[DEBUG] $(date '+%Y-%m-%d %H:%M:%S') - $*" | tee -a "$LOG_FILE"
    }
}

log_info() {
    _should_log "$LOG_LEVEL_INFO" && {
        printf "${COLOR_BLUE}[INFO]${COLOR_NC} $*\n" | tee -a "$LOG_FILE"
    }
}

log_warn() {
    _should_log "$LOG_LEVEL_WARN" && {
        printf "${COLOR_YELLOW}[WARN]${COLOR_NC} $*\n" | tee -a "$LOG_FILE"
    }
}

log_error() {
    _should_log "$LOG_LEVEL_ERROR" && {
        printf "${COLOR_RED}[ERROR]${COLOR_NC} $*\n" >&2 | tee -a "$LOG_FILE"
    }
}

log_success() {
    _should_log "$LOG_LEVEL_INFO" && {
        printf "${COLOR_GREEN}[SUCCESS]${COLOR_NC} $*\n" | tee -a "$LOG_FILE"
    }
}

# ============================================================================
# ERROR HANDLING
# ============================================================================

die() {
    local message="$*"
    log_error "$message"
    exit "$EXIT_FAILURE"
}

die_with_code() {
    local exit_code=$1
    shift
    local message="$*"
    log_error "$message"
    exit "$exit_code"
}

# Trap errors and provide context
trap_error() {
    local line_number=$1
    local bash_lineno=$2
    local command="$BASH_COMMAND"
    
    log_error "Error in script at line $line_number: $command"
    exit "$EXIT_FAILURE"
}

# ============================================================================
# FILE OPERATIONS
# ============================================================================

ensure_file_exists() {
    local file="$1"
    local error_msg="${2:-File not found: $file}"
    
    if [ ! -f "$file" ]; then
        die "$error_msg"
    fi
}

ensure_dir_exists() {
    local dir="$1"
    local error_msg="${2:-Directory not found: $dir}"
    
    if [ ! -d "$dir" ]; then
        mkdir -p "$dir" || die "Failed to create directory: $dir"
    fi
}

# Backup a file before modification
backup_file() {
    local file="$1"
    local backup_dir="${OUTPUT_DIR}/backups"
    
    if [ -f "$file" ]; then
        mkdir -p "$backup_dir"
        local timestamp=$(date '+%Y%m%d_%H%M%S')
        local backup_file="${backup_dir}/$(basename "$file").${timestamp}.bak"
        cp "$file" "$backup_file"
        log_debug "Backed up: $file → $backup_file"
    fi
}

# ============================================================================
# CSV OPERATIONS
# ============================================================================

# Validate CSV structure
validate_csv() {
    local csv_file="$1"
    
    ensure_file_exists "$csv_file" "CSV file not found: $csv_file"
    
    # Check if file is empty
    if [ ! -s "$csv_file" ]; then
        die "CSV file is empty: $csv_file"
    fi
    
    # Check for at least header row
    if [ "$(wc -l < "$csv_file")" -lt 1 ]; then
        die "CSV file has no header: $csv_file"
    fi
}

# Get number of columns in CSV
get_csv_column_count() {
    local csv_file="$1"
    head -n 1 "$csv_file" | awk -F',' '{print NF}'
}

# Get column index by name
get_column_index() {
    local csv_file="$1"
    local column_name="$2"
    
    head -n 1 "$csv_file" | tr ',' '\n' | grep -n "^${column_name}$" | cut -d':' -f1
}

# Extract column from CSV
extract_column() {
    local csv_file="$1"
    local column_index="$2"
    
    awk -F',' -v col="$column_index" "NR>1 {print \$col}" "$csv_file"
}

# ============================================================================
# STRING OPERATIONS
# ============================================================================

# Trim whitespace from string
trim() {
    local string="$1"
    echo "$string" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//'
}

# Convert to lowercase
to_lowercase() {
    echo "$1" | tr '[:upper:]' '[:lower:]'
}

# Check if string matches pattern
matches_pattern() {
    local string="$1"
    local pattern="$2"
    
    [[ "$string" =~ $pattern ]]
}

# ============================================================================
# VALIDATION FUNCTIONS
# ============================================================================

# Validate roll number format
validate_roll_number() {
    local roll_num="$1"
    
    # Simple pattern: alphanumeric with optional dashes/underscores
    if [[ ! "$roll_num" =~ ^[a-zA-Z0-9_-]+$ ]]; then
        return "$EXIT_FAILURE"
    fi
    return "$EXIT_SUCCESS"
}

# Validate numeric marks
validate_marks() {
    local marks="$1"
    
    if [ "$marks" = "a" ] || [ "$marks" = "A" ]; then
        return "$EXIT_SUCCESS"  # 'a' means absent/no marks
    fi
    
    if ! [[ "$marks" =~ ^[0-9]+$ ]]; then
        return "$EXIT_FAILURE"
    fi
    return "$EXIT_SUCCESS"
}

# Check if CSV has required columns
check_csv_columns() {
    local csv_file="$1"
    shift
    local required_columns=("$@")
    
    local header=$(head -n 1 "$csv_file")
    
    for col in "${required_columns[@]}"; do
        if ! echo "$header" | grep -q "$col"; then
            log_error "Missing required column: $col"
            return "$EXIT_FAILURE"
        fi
    done
    
    return "$EXIT_SUCCESS"
}

# ============================================================================
# INTERACTIVE FUNCTIONS
# ============================================================================

# Prompt user with yes/no question
prompt_yes_no() {
    local question="$1"
    local default="${2:-n}"  # Default to 'no'
    local response
    
    while true; do
        printf "${COLOR_BLUE}%s${COLOR_NC} (y/n) [${default}]: " "$question"
        read -r response
        response="${response:-$default}"
        
        case "$(to_lowercase "$response")" in
            y|yes)
                return "$EXIT_SUCCESS"
                ;;
            n|no)
                return "$EXIT_FAILURE"
                ;;
            *)
                printf "Please answer 'y' or 'n'\n"
                ;;
        esac
    done
}

# Prompt for input with optional validation
prompt_input() {
    local prompt="$1"
    local validator="${2:-}"  # Optional validation function
    local input
    
    while true; do
        printf "${COLOR_BLUE}%s${COLOR_NC}: " "$prompt"
        read -r input
        
        if [ -z "$input" ]; then
            log_warn "Input cannot be empty"
            continue
        fi
        
        if [ -n "$validator" ] && ! "$validator" "$input"; then
            log_warn "Invalid input: $input"
            continue
        fi
        
        echo "$input"
        return "$EXIT_SUCCESS"
    done
}

# ============================================================================
# PERFORMANCE UTILITIES
# ============================================================================

# Time a command execution
time_command() {
    local start_time=$(date +%s)
    
    "$@"
    local exit_code=$?
    
    local end_time=$(date +%s)
    local duration=$((end_time - start_time))
    
    log_info "Command completed in ${duration} seconds"
    return "$exit_code"
}

# ============================================================================
# PERMISSION CHECK
# ============================================================================

# Check if file is readable
is_readable() {
    local file="$1"
    [ -r "$file" ]
}

# Check if file is writable
is_writable() {
    local file="$1"
    [ -w "$file" ]
}

# Check if running with sudo
is_root() {
    [ "$EUID" -eq 0 ]
}