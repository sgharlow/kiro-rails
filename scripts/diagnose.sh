#!/bin/bash
# Kiro Rails - Diagnostic Tool
# Quickly identifies what's blocking progress

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}═══════════════════════════════════════${NC}"
echo -e "${BLUE}    Kiro Rails - Diagnostics           ${NC}"
echo -e "${BLUE}═══════════════════════════════════════${NC}"
echo ""

echo "QUICK DIAGNOSIS"
echo "──────────────"

ISSUES_FOUND=0

# Check for mocks
echo -n "Checking for mocks... "
MOCK_COUNT=$(grep -r "mock\|Mock\|stub\|fake" --include="*.js" --include="*.ts" --include="*.py" . 2>/dev/null | grep -v node_modules | wc -l || echo 0)
if [ $MOCK_COUNT -gt 0 ]; then
    echo -e "${RED}Found $MOCK_COUNT instances${NC}"
    echo "  Fix: Replace with real service calls"
    ISSUES_FOUND=$((ISSUES_FOUND + 1))
else
    echo -e "${GREEN}Clean${NC}"
fi

# Check for TODOs
echo -n "Checking for TODOs... "
TODO_COUNT=$(grep -r "TODO\|FIXME\|XXX" --include="*.js" --include="*.ts" --include="*.py" . 2>/dev/null | wc -l || echo 0)
if [ $TODO_COUNT -gt 0 ]; then
    echo -e "${YELLOW}Found $TODO_COUNT instances${NC}"
    echo "  Fix: Complete or remove TODOs"
    ISSUES_FOUND=$((ISSUES_FOUND + 1))
else
    echo -e "${GREEN}Clean${NC}"
fi

# Check scope
echo -n "Checking scope... "
if [ -d .git ]; then
    FILES_CHANGED=$(git status --porcelain 2>/dev/null | wc -l || echo 0)
    if [ $FILES_CHANGED -gt 5 ]; then
        echo -e "${RED}$FILES_CHANGED files changed (limit: 5)${NC}"
        echo "  Fix: git checkout unnecessary files"
        ISSUES_FOUND=$((ISSUES_FOUND + 1))
    else
        echo -e "${GREEN}$FILES_CHANGED files (OK)${NC}"
    fi
else
    echo -e "${YELLOW}No git repo${NC}"
fi

# Check tests
echo -n "Checking tests... "
if [ -f package.json ]; then
    if npm test > /dev/null 2>&1; then
        echo -e "${GREEN}Passing${NC}"
    else
        echo -e "${RED}Failing${NC}"
        echo "  Fix: Debug and fix failing tests"
        ISSUES_FOUND=$((ISSUES_FOUND + 1))
    fi
elif [ -f requirements.txt ]; then
    if python -m pytest > /dev/null 2>&1; then
        echo -e "${GREEN}Passing${NC}"
    else
        echo -e "${RED}Failing${NC}"
        echo "  Fix: Debug and fix failing tests"
        ISSUES_FOUND=$((ISSUES_FOUND + 1))
    fi
else
    echo -e "${YELLOW}No tests found${NC}"
    echo "  Fix: Add at least one test"
    ISSUES_FOUND=$((ISSUES_FOUND + 1))
fi

# Check evidence
echo -n "Checking evidence... "
if [ -d evidence ]; then
    RECENT=$(find evidence -type f -mmin -120 2>/dev/null | wc -l || echo 0)
    if [ $RECENT -eq 0 ]; then
        echo -e "${YELLOW}Stale (>2 hours)${NC}"
        echo "  Fix: bash kiro-rails/scripts/capture-evidence.sh [type] [desc]"
        ISSUES_FOUND=$((ISSUES_FOUND + 1))
    else
        echo -e "${GREEN}Fresh ($RECENT files)${NC}"
    fi
else
    echo -e "${RED}No evidence directory${NC}"
    echo "  Fix: mkdir evidence && capture some evidence"
    ISSUES_FOUND=$((ISSUES_FOUND + 1))
fi

# Check for contract violations
echo -n "Checking interface contracts... "
if bash scripts/check-contracts.sh > /dev/null 2>&1 || bash kiro-rails/scripts/check-contracts.sh > /dev/null 2>&1; then
    echo -e "${GREEN}No risky changes${NC}"
else
    echo -e "${YELLOW}Interface changes detected${NC}"
    echo "  Fix: Document changes and run integration tests"
    ISSUES_FOUND=$((ISSUES_FOUND + 1))
fi

# Check for integration tests
echo -n "Checking integration tests... "
if [ -f evidence/integration-*.log ] 2>/dev/null || npm run test:integration --silent 2>/dev/null || make test-integration 2>/dev/null; then
    echo -e "${GREEN}Available${NC}"
else
    echo -e "${YELLOW}Not found${NC}"
    echo "  Fix: Add integration tests if modifying interfaces"
fi

echo ""
echo "TOP PRIORITY FIXES"
echo "─────────────────"

if [ $ISSUES_FOUND -eq 0 ]; then
    echo -e "${GREEN}No critical issues found!${NC}"
    echo ""
    echo "Next: Run check-drs.sh to see your score"
else
    echo "Found $ISSUES_FOUND issues to fix"
    echo ""
    echo "Quick wins (do these first):"

    if [ $MOCK_COUNT -gt 0 ]; then
        echo "  1. Remove mocks - biggest DRS impact (+25 points)"
    fi

    if [ $FILES_CHANGED -gt 5 ]; then
        echo "  2. Reduce scope - revert unnecessary files"
    fi

    if [ $RECENT -eq 0 ]; then
        echo "  3. Capture fresh evidence - proves functionality"
    fi

    echo "  4. Check contract integrity - bash kiro-rails/scripts/check-contracts.sh"
fi

echo ""
echo "Run 'bash kiro-rails/scripts/check-drs.sh' after fixes"

exit 0