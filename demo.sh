#!/usr/bin/env bash
#
# BashGrader v2.0 - Demo Script
# This script demonstrates the complete workflow with sample data
#
# Usage: bash demo.sh
#

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Get script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
GRADER="${SCRIPT_DIR}/grader"

echo -e "${BLUE}=========================================${NC}"
echo -e "${BLUE}  BashGrader v2.0 - Demo Workflow${NC}"
echo -e "${BLUE}=========================================${NC}"
echo ""

# Check if grader exists
if [ ! -f "$GRADER" ]; then
    echo -e "${RED}✗ Error: grader script not found at $GRADER${NC}"
    echo "  Please ensure you're in the bashgrader directory"
    exit 1
fi

# Check if grader is executable
if [ ! -x "$GRADER" ]; then
    echo -e "${YELLOW}⚠ Making grader executable...${NC}"
    chmod +x "$GRADER"
fi

echo -e "${BLUE}Step 0: Checking prerequisites${NC}"
echo "------"

# Check version
"$GRADER" --version
echo ""

echo -e "${BLUE}Step 1: Setting up demo environment${NC}"
echo "------"

# Create demo directories
echo "Creating demo directories..."
mkdir -p demo_test/data demo_test/output demo_test/config demo_test/logs
cd demo_test

# Copy sample files
echo "Copying sample exam files..."
if [ -d "../samples" ]; then
    cp ../samples/*.csv data/ 2>/dev/null || true
else
    echo -e "${YELLOW}Note: Sample files directory not found. Using synthetic data...${NC}"
    
    # Create sample files
    cat > data/midsem.csv << 'EOF'
Roll_Number,Name,Marks
22B001,Alice Smith,85
22B002,Bob Johnson,92
22B003,Carol White,78
22B004,David Brown,88
EOF
    
    cat > data/quiz1.csv << 'EOF'
Roll_Number,Name,Marks
22B001,Alice Smith,90
22B002,Bob Johnson,87
22B003,Carol White,92
22B005,Eve Davis,85
EOF
    
    cat > data/quiz2.csv << 'EOF'
Roll_Number,Name,Marks
22B001,Alice Smith,88
22B002,Bob Johnson,91
22B004,David Brown,79
22B005,Eve Davis,88
EOF
fi

echo "Sample files ready:"
ls -lh data/
echo ""

echo -e "${BLUE}Step 2: Combine all exam CSVs${NC}"
echo "------"
echo "Running: grader combine"
"$GRADER" combine 2>&1 | head -20
echo ""

echo -e "${GREEN}✓ Combined grades created${NC}"
echo "First few rows of main.csv:"
head -5 data/main.csv
echo ""

echo -e "${BLUE}Step 3: Calculate total marks${NC}"
echo "------"
echo "Running: grader grade"
"$GRADER" grade 2>&1 | grep -i "total\|success" || true
echo ""

echo -e "${GREEN}✓ Total marks calculated${NC}"
echo "Results with totals:"
head -5 data/main.csv
echo ""

echo -e "${BLUE}Step 4: Initialize version control${NC}"
echo "------"
REPO_PATH="${SCRIPT_DIR}/demo_test/demo_repo"
mkdir -p "$REPO_PATH"
echo "Running: grader git_init $REPO_PATH"
"$GRADER" git_init "$REPO_PATH" 2>&1 | grep -i "init\|success" || true
echo ""

echo -e "${GREEN}✓ Git repository initialized${NC}"
echo "Repository location: $REPO_PATH"
echo ""

echo -e "${BLUE}Step 5: Create first snapshot${NC}"
echo "------"
echo "Running: grader git_commit -m \"Initial grades combined\""
"$GRADER" git_commit -m "Initial grades combined" 2>&1 | grep -E "Hash|Message|Date|Files|Success" || true
echo ""

echo -e "${GREEN}✓ Snapshot created${NC}"
echo ""

echo -e "${BLUE}Step 6: Attempt visualization${NC}"
echo "------"

if command -v python3 &> /dev/null; then
    if python3 -c "import pandas, matplotlib" 2>/dev/null; then
        echo "Python dependencies found. Generating visualizations..."
        echo "Running: grader visualize"
        "$GRADER" visualize 2>&1 | grep -i "success\|generated\|error" || true
        echo ""
        
        if [ -f output/overall_distribution.png ]; then
            echo -e "${GREEN}✓ Visualizations generated${NC}"
            ls -lh output/*.png
        else
            echo -e "${YELLOW}⚠ Visualization files not found${NC}"
        fi
    else
        echo -e "${YELLOW}⚠ Python packages not installed${NC}"
        echo "   To use visualization, run:"
        echo "   pip3 install pandas matplotlib numpy"
    fi
else
    echo -e "${YELLOW}⚠ Python 3 not found${NC}"
    echo "   Visualization is optional. Continue without it."
fi
echo ""

echo -e "${BLUE}Step 7: View final results${NC}"
echo "------"
echo "Final grade sheet (data/main.csv):"
cat data/main.csv
echo ""

echo -e "${BLUE}Step 8: View commit history${NC}"
echo "------"
echo "Commits in repository:"
cat "$REPO_PATH/.git_log"
echo ""

echo ""
echo -e "${GREEN}=========================================${NC}"
echo -e "${GREEN}  Demo Workflow Complete! ✓${NC}"
echo -e "${GREEN}=========================================${NC}"
echo ""
echo "Summary of what was demonstrated:"
echo ""
echo "  1. ✓ Combined multiple exam CSV files"
echo "  2. ✓ Calculated total marks for all students"
echo "  3. ✓ Initialized version control (git-like)"
echo "  4. ✓ Created snapshot of grades"
if [ -f output/overall_distribution.png ] 2>/dev/null; then
    echo "  5. ✓ Generated performance visualizations"
else
    echo "  5. ⚠ Visualization (skipped - optional)"
fi
echo ""

echo "Next steps:"
echo "----------"
echo "1. Review the generated files:"
echo "   • data/main.csv - Combined grades"
if [ -f output/performance_summary.txt ]; then
    echo "   • output/performance_summary.txt - Statistics"
fi
echo ""
echo "2. Try interactive mode:"
echo "   cd demo_test && ../../grader update"
echo ""
echo "3. Read the full documentation:"
echo "   cat ../../README.md"
echo ""
echo "4. Clean up:"
echo "   cd .. && rm -rf demo_test"
echo ""
echo "For detailed documentation, see:"
echo "  • README.md - Comprehensive guide (70+ pages)"
echo "  • QUICKSTART.md - Quick reference"
echo "  • REFACTORING_SUMMARY.md - Technical details"
echo ""
