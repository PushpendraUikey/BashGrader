# BashGrader v2.0

A robust, modular bash-based automated grading system for managing student assessments, combining multiple exam scores, and generating comprehensive performance visualizations.

## Table of Contents

- [Features](#features)
- [Project Structure](#project-structure)
- [Prerequisites](#prerequisites)
- [Installation](#installation)
- [Configuration](#configuration)
- [Quick Start](#quick-start)
- [Usage Guide](#usage-guide)
  - [Basic Grading Workflow](#basic-grading-workflow)
  - [Version Control Integration](#version-control-integration)
  - [Advanced Operations](#advanced-operations)
- [Commands Reference](#commands-reference)
- [CSV Format Specifications](#csv-format-specifications)
- [Troubleshooting](#troubleshooting)
- [Architecture](#architecture)
- [Best Practices](#best-practices)

---

## Features

✨ **Core Functionality:**
- Combine multiple exam CSV files into a single consolidated grade sheet
- Automatically deduplicate student records (case-insensitive matching)
- Calculate total marks across all exams
- Interactive mark update interface for individual students
- Comprehensive error handling and validation

📊 **Visualization & Analytics:**
- Generate performance distribution histograms
- Create exam-wise comparison box plots
- Individual exam distribution analysis
- Automated statistics calculation (mean, median, std dev)
- Summary reports and insights

📝 **Version Control:**
- Git-like snapshot system for grade history
- Create commits with descriptive messages
- Restore previous grade snapshots by message or hash
- Track changes across multiple assessment cycles

🛡️ **Reliability:**
- Strict error handling with `set -euo pipefail`
- Data validation at every step
- Automatic backups before modifications
- Comprehensive logging and audit trails
- Type checking and format validation

---

## Project Structure

```
bashgrader/
├── grader                          # Main CLI entry point (executable)
├── README.md                       # This file
├── src/
│   ├── lib/
│   │   ├── config.sh              # Configuration and environment setup
│   │   └── utils.sh               # Shared utility functions
│   ├── core/
│   │   ├── combine.sh             # Combine exam CSV files
│   │   ├── total.sh               # Calculate total marks
│   │   ├── update.sh              # Interactive mark updates
│   │   ├── combine.py             # Legacy Python combiner
│   │   └── visualize_grades.py    # Visualization generator
│   └── git/
│       ├── git_init.sh            # Initialize version control
│       ├── git_commit.sh          # Create snapshots
│       ├── checkout_message.sh    # Restore by message
│       └── checkout_hashvalue.sh  # Restore by hash
├── data/                           # Student CSV files (auto-created)
│   ├── main.csv                   # Combined grade sheet
│   ├── midsem.csv                 # Example exam
│   ├── quiz1.csv                  # Example exam
│   └── ...
├── output/                         # Generated outputs (auto-created)
│   ├── visualizations/            # PNG charts
│   ├── performance_summary.txt     # Statistics
│   └── backups/                   # File backups
└── config/                         # Configuration (auto-created)
    └── remote_repo_name.sh        # Repository location config
```

---

## Prerequisites

### System Requirements
- **Bash 4.0+** (use `bash --version` to check)
- **Linux/macOS/WSL** (Windows users should use WSL2)
- Standard Unix utilities: `awk`, `sed`, `grep`, `cut`, `find`

### Optional Requirements (for visualizations)
- **Python 3.6+**
- **pandas** - Data processing library
- **matplotlib** - Visualization library
- **numpy** - Numerical computing

### Installation of Python Dependencies

```bash
# Install Python packages (if visualization is needed)
pip3 install pandas matplotlib numpy

# Verify installation
python3 -c "import pandas, matplotlib; print('All packages installed')"
```

---

## Installation

### Step 1: Clone or Download

```bash
# Option A: Clone from repository
git clone https://github.com/PushpendraUikey/bashgrader.git
cd bashgrader

# Option B: Download and extract
wget https://github.com/PushpendraUikey/bashgrader/archive/v2.0.zip
unzip bashgrader-v2.0.zip
cd bashgrader-2.0
```

### Step 2: Make Scripts Executable

```bash
chmod +x grader
chmod +x src/core/*.sh
chmod +x src/git/*.sh
chmod +x src/core/visualize_grades.py
```

### Step 3: Verify Installation

```bash
./grader --version
./grader --help
```

You should see version information and usage help.

---

## Configuration

### Environment Variables

Set these in your shell or `.bashrc` to customize behavior:

```bash
# Custom data directory
export DATA_DIR="/path/to/grades/data"

# Custom output directory
export OUTPUT_DIR="/path/to/grades/output"

# Logging level: 0=DEBUG, 1=INFO (default), 2=WARN, 3=ERROR
export CURRENT_LOG_LEVEL=1

# Log file location
export LOG_FILE="/path/to/grader.log"
```

### Example Configuration in `.bashrc`

```bash
# BashGrader Configuration
export BASHGRADER_HOME="/home/user/bashgrader"
export DATA_DIR="${BASHGRADER_HOME}/data"
export OUTPUT_DIR="${BASHGRADER_HOME}/output"
export PATH="${BASHGRADER_HOME}:$PATH"
```

---

## Quick Start

### Minimal Example (5 minutes)

1. **Prepare exam CSV files** with format:
   ```
   Roll_Number,Name,Marks
   22B001,John Doe,85
   22B002,Jane Smith,92
   ```

2. **Upload files to data directory:**
   ```bash
   ./grader upload /path/to/midsem.csv
   ./grader upload /path/to/quiz1.csv
   ./grader upload /path/to/quiz2.csv
   ```

3. **Combine all exams:**
   ```bash
   ./grader combine
   ```

4. **Calculate totals:**
   ```bash
   ./grader grade
   ```

5. **View results:**
   ```bash
   cat data/main.csv
   ```

---

## Usage Guide

### Basic Grading Workflow

#### 1. Initialize Version Control (Optional)

```bash
# Set up a repository to track grade history
./grader git_init /tmp/grade_backups

# Or use default location
./grader git_init ~/grades_repo
```

#### 2. Upload Exam Files

Upload individual exam CSV files. Each should have format:
```
Roll_Number,Name,Marks
```

```bash
# Upload single file
./grader upload midsem.csv

# Upload multiple files
./grader upload quiz1.csv
./grader upload quiz2.csv
./grader upload quiz3.csv
./grader upload quiz4.csv
```

Files are copied to `data/` directory automatically.

#### 3. Combine All Exams

Merge all exam files into a single consolidated grade sheet:

```bash
./grader combine
```

This creates `data/main.csv` with all students and their marks from each exam.

#### 4. Calculate Total Marks

Add a "total" column summing all marks:

```bash
./grader grade
```

The `main.csv` file now includes a `total` column.

#### 5. Update Individual Marks

Interactively update marks for specific students:

```bash
./grader update
```

Follow the prompts to:
- Enter student roll number
- Select exam to update
- Enter new marks

#### 6. Generate Visualizations

Create performance analysis charts:

```bash
./grader visualize
```

Generates:
- `overall_distribution.png` - Histogram of all grades
- `exam_comparison.png` - Box plots comparing exams
- `exam_distributions.png` - Individual exam distributions
- `performance_summary.txt` - Statistics

Charts are saved to `output/` directory.

---

### Version Control Integration

Track grade changes across time using the built-in git-like system.

#### Initialize Repository

```bash
# Create a dedicated repository for backups
./grader git_init /home/user/grade_backups

# Commits will be stored here with snapshots of all CSV files
```

#### Create a Commit (Snapshot)

After making changes, save a snapshot:

```bash
./grader git_commit -m "Mid-semester assessment - 2024 Batch A"
./grader git_commit -m "Quiz 1 marks updated"
./grader git_commit -m "Final grades calculated"
```

Each commit:
- Creates a unique hash ID
- Copies all current CSV files
- Stores commit message and timestamp
- Records in `.git_log` file

#### View Commit History

```bash
# List all commits
cat config/remote_repo_name.sh        # Shows repo location
ls -la /path/to/repo/                 # Shows commit hashes
cat /path/to/repo/.git_log            # Shows commit messages
```

#### Restore Previous Grades

**By commit message:**
```bash
./grader git_checkout -m "Mid-semester assessment - 2024 Batch A"
```

**By commit hash:**
```bash
./grader git_checkout 1234567890123456
```

Data is restored from the repository, previous grades backed up.

---

### Advanced Operations

#### Batch Upload

Create a script to upload multiple files:

```bash
#!/bin/bash
cd /path/to/exam/files
for file in *.csv; do
    /path/to/bashgrader/grader upload "$file"
done
```

#### Automated Workflow

```bash
#!/bin/bash
set -e

GRADER="/path/to/bashgrader/grader"

echo "1. Uploading exam files..."
$GRADER upload exams/midsem.csv
$GRADER upload exams/quiz1.csv
$GRADER upload exams/quiz2.csv

echo "2. Combining grades..."
$GRADER combine

echo "3. Calculating totals..."
$GRADER grade

echo "4. Creating backup..."
$GRADER git_commit -m "Semester ${SEMESTER} Final Grades"

echo "5. Generating visualizations..."
$GRADER visualize

echo "All done!"
```

#### Integration with Scheduling

Run automated grading on schedule with cron:

```bash
# In crontab (run every Monday at 9 AM)
0 9 * * 1 /home/user/bashgrader/grader grade && /home/user/bashgrader/grader visualize
```

---

## Commands Reference

### Main Commands

| Command | Description | Example |
|---------|-------------|---------|
| `combine` | Combine exam CSVs | `./grader combine` |
| `upload` | Upload exam file | `./grader upload midsem.csv` |
| `grade` | Calculate totals | `./grader grade` |
| `update` | Update marks interactively | `./grader update` |
| `visualize` | Generate charts | `./grader visualize` |
| `git_init` | Initialize version control | `./grader git_init /path/repo` |
| `git_commit` | Create snapshot | `./grader git_commit -m "message"` |
| `git_checkout` | Restore snapshot | `./grader git_checkout -m "message"` |

### Help & Information

```bash
# Show help
./grader --help
./grader -h

# Show version
./grader --version
./grader -v
```

---

## CSV Format Specifications

### Input Exam Files

Each exam CSV file should follow this format:

```
Roll_Number,Name,Marks
22B001,John Doe,85
22B002,Jane Smith,92
23B101,Bob Johnson,78
```

**Requirements:**
- Header row: `Roll_Number,Name,Marks` (exact case-sensitive)
- No extra whitespace in roll numbers
- Numeric marks only (0-100 typical)
- One student per row
- UTF-8 encoding recommended

### Output Main CSV

After combining, `main.csv` looks like:

```
Roll_Number,Name,midsem,quiz1,quiz2,quiz3,total
22B001,John Doe,85,92,88,90,355
22B002,Jane Smith,92,85,91,89,357
23B101,Bob Johnson,78,80,82,81,321
```

**Features:**
- Roll number and name from first exam
- Mark columns for each exam
- `total` column (optional, from `grade` command)
- Missing marks shown as `a` (absent)
- Automatically deduplicated by roll number

---

## Troubleshooting

### Common Issues

#### "Permission Denied" Error

```bash
# Make scripts executable
chmod +x grader
chmod +x src/core/*.sh
chmod +x src/git/*.sh
```

#### "Python not found" on Visualization

```bash
# Install Python 3
# Ubuntu/Debian
sudo apt-get install python3 python3-pip

# macOS
brew install python3

# Verify installation
python3 --version
```

#### "No module named pandas" Error

```bash
# Install missing packages
pip3 install pandas matplotlib numpy

# Or use system package manager
sudo apt-get install python3-pandas python3-matplotlib
```

#### CSV File Not Found

```bash
# Check data directory
ls -la data/

# Ensure files are uploaded
./grader upload /path/to/file.csv

# Verify file format
head data/midsem.csv
```

#### Merge Issues with Case-Sensitive Roll Numbers

The system performs case-insensitive matching. Ensure consistency:

```bash
# Check for duplicates with different cases
grep -i "22b001" data/main.csv

# Manually fix before re-combining if needed
```

#### Git Repository Not Found

```bash
# Check repository path
cat config/remote_repo_name.sh

# Re-initialize if needed
./grader git_init /path/to/repo
```

---

## Architecture

### Design Principles

1. **Modularity**: Each function in dedicated scripts, sourcing shared utilities
2. **Error Handling**: `set -euo pipefail` prevents silent failures
3. **Logging**: Comprehensive logging with multiple levels
4. **Validation**: Input validation at every boundary
5. **Reversibility**: Automatic backups before modifications
6. **Clarity**: Clear separation of concerns (core, git, lib)

### Data Flow

```
   Exam CSVs
      ↓
   [Upload] → data/
      ↓
   [Combine] → data/main.csv
      ↓
    [Grade] → Add totals
      ↓
   [Update] → Interactive changes
      ↓
   [Visualize] → Charts + Stats
```

### Error Handling Strategy

```bash
set -euo pipefail              # Strict mode
trap 'trap_error ...' ERR      # Error detection
validate_csv "$file"            # Input validation
ensure_file_exists "$file"      # Pre-flight checks
backup_file "$file"             # Before modification
log_info "Starting..."          # Audit trail
```

---

## Best Practices

### 1. Version Control Integration

Always commit before major changes:

```bash
# Before combining new exams
./grader git_commit -m "Before Q3 combine"

# After updating marks
./grader git_commit -m "Q3 marks confirmed"
```

### 2. Regular Backups

Store commits in separate location:

```bash
# Use external directory
./grader git_init /backup/grades_2024

# Backup the backup
cp -r /backup/grades_2024 /external/drive/
```

### 3. File Organization

Keep exam files organized:

```
exams/
├── 2024/
│   ├── semester1/
│   │   ├── midsem.csv
│   │   ├── quiz1.csv
│   │   └── ...
│   └── semester2/
│       └── ...
└── 2023/
    └── ...
```

### 4. Data Validation

Before uploading, validate CSV format:

```bash
# Check file format
head exam.csv
wc -l exam.csv          # Check line count
file exam.csv           # Check encoding

# Validate with script
awk -F, 'NR==1 {print "Columns: " NF}; NF!=3 {print "Error at line " NR}' exam.csv
```

### 5. Logging and Auditing

Monitor operations through logs:

```bash
# View log file
tail -f logs/grader.log

# Search for errors
grep ERROR logs/grader.log

# Monitor specific operation
./grader combine 2>&1 | tee logs/combine_$(date +%s).log
```

### 6. Visualization Output

Keep visualization outputs organized:

```bash
# Create dated output directories
DATESTR=$(date +%Y%m%d)
OUTPUT_DIR="output/${DATESTR}" ./grader visualize

# Archive old visualizations
tar -czf output/backups/output_$(date +%Y%m%d).tar.gz output/
```

---

## Examples

### Complete Semester Workflow

```bash
#!/bin/bash
set -e

GRADER=./grader
SEMESTER="Spring 2024"
REPO="/backups/grades_${SEMESTER}"

echo "=== BashGrader: ${SEMESTER} ==="

# Initialize repository
$GRADER git_init "$REPO"
echo "✓ Repository initialized"

# Upload all exams
for exam in exams/*.csv; do
    echo "Uploading: $(basename $exam)"
    $GRADER upload "$exam"
done
echo "✓ Exams uploaded"

# Combine grades
$GRADER combine
echo "✓ Grades combined"

# Calculate totals
$GRADER grade
echo "✓ Totals calculated"

# Create commit
$GRADER git_commit -m "${SEMESTER} - Final Grades"
echo "✓ Grades committed"

# Generate visualizations
$GRADER visualize
echo "✓ Visualizations generated"

# Display summary
echo ""
echo "=== Summary ==="
echo "Total students: $(tail -n +2 data/main.csv | wc -l)"
echo "Exams: $(head -n 1 data/main.csv | awk -F, '{print NF-3}')"
echo "Output: output/"
echo "Backup: $REPO"
```

### Recovery from Previous Version

```bash
# List all commits
cat config/remote_repo_name.sh    # Get repo path
cat /path/to/repo/.git_log        # View all commits

# Find specific commit
grep "First Assessment" /path/to/repo/.git_log

# Restore it
./grader git_checkout -m "First Assessment"

# Verify restoration
head data/main.csv
```

---

## Support & Contributing

### Reporting Issues

When reporting bugs, include:
1. Error message (full output)
2. Command executed
3. CSV file samples (sanitized)
4. System info: `bash --version`, `python3 --version`
5. Steps to reproduce

### Contributing

1. Test changes thoroughly
2. Follow existing code style
3. Add comments for complex logic
4. Update README with new features
5. Maintain backward compatibility

---

## License

BashGrader is provided as-is for educational purposes. Modify and distribute as needed.

---

## Version History

### v2.0 (Current)
- Complete refactoring with modular architecture
- Strict error handling throughout
- Python visualization integration
- Improved logging and debugging
- Enhanced documentation

### v1.0
- Basic grading functionality
- Simple CSV combining
- Interactive updates

---

**Last Updated**: May 2026
**Maintained by**: Pushpendra Uikey
