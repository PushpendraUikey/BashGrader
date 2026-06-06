#!/usr/bin/env bash
#
# BashGrader Configuration
# Sets up paths, directories, and global variables
#

# Project directories
export SCRIPT_DIR="${SCRIPT_DIR:-.}"
export DATA_DIR="${DATA_DIR:-${SCRIPT_DIR}/data}"
export OUTPUT_DIR="${OUTPUT_DIR:-${SCRIPT_DIR}/output}"
export CONFIG_DIR="${CONFIG_DIR:-${SCRIPT_DIR}/config}"
export LOG_DIR="${LOG_DIR:-${SCRIPT_DIR}/logs}"

# File paths
export REMOTE_REPO_CONFIG="${CONFIG_DIR}/remote_repo_name.sh"
export LOG_FILE="${LOG_DIR}/grader.log"

# CSV files
export MAIN_CSV="${DATA_DIR}/main.csv"
export TEMP_CSV="${DATA_DIR}/temp.csv"

# Color codes for output
readonly COLOR_RED='\033[0;31m'
readonly COLOR_GREEN='\033[0;32m'
readonly COLOR_YELLOW='\033[1;33m'
readonly COLOR_BLUE='\033[0;34m'
readonly COLOR_NC='\033[0m' # No Color

# Exit codes
readonly EXIT_SUCCESS=0
readonly EXIT_FAILURE=1
readonly EXIT_INVALID_ARGS=2
readonly EXIT_FILE_NOT_FOUND=3
readonly EXIT_PERMISSION_DENIED=4

# Logging levels
readonly LOG_LEVEL_DEBUG=0
readonly LOG_LEVEL_INFO=1
readonly LOG_LEVEL_WARN=2
readonly LOG_LEVEL_ERROR=3

# Set current log level (can be overridden)
export CURRENT_LOG_LEVEL=${CURRENT_LOG_LEVEL:-$LOG_LEVEL_INFO}