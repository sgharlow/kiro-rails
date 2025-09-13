#!/bin/bash
# Kiro Rails - Quick Compliance Verification
# Checks all core rules and provides actionable feedback

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}═══════════════════════════════════════${NC}"
echo -e "${BLUE}   Kiro Rails - Compliance Check       ${NC}"
echo -e "${BLUE}═══════════════════════════════════════${NC}"
echo ""

VIOLATIONS=0
WARNINGS=0

# Check session time for mock timeout
echo "TIME-BASED CHECKS"
echo "─────────────────"

SESSION_FILE=".kiro-rails/session.json"
if [ -f "$SESSION_FILE" ]; then
    SESSION_START=$(grep session_start "$SESSION_FILE" 2>/dev/null | cut -d'"' -f4 || echo "")
    if [ -n "$SESSION_START" ]; then
        # Calculate minutes since session start
        START_EPOCH=$(date -d "$SESSION_START" +%s 2>/dev/null || date +%s)
        NOW_EPOCH=$(date +%s)
        MINUTES_ELAPSED=$(( (NOW_EPOCH - START_EPOCH) / 60 ))

        echo "Session time: $MINUTES_ELAPSED minutes"

        # Check mock timeout (30 minutes)
        if [ $MINUTES_ELAPSED -gt 30 ]; then
            if grep -r "mock\|Mock\|stub\|fake" --include="*.js" --include="*.ts" --include="*.py" . 2>/dev/null | grep -v node_modules | head -1 > /dev/null; then
                echo -e "${RED}✗ VIOLATION: Mocks detected after 30-minute limit!${NC}"
                VIOLATIONS=$((VIOLATIONS + 1))
            else
                echo -e "${GREEN}✓ No mocks present (required after 30min)${NC}"
            fi
        else
            echo -e "${YELLOW}⚠ Mocks allowed for $(( 30 - MINUTES_ELAPSED )) more minutes${NC}"
        fi

        # Check time gates
        if [ $MINUTES_ELAPSED -ge 60 ] && [ $MINUTES_ELAPSED -lt 90 ]; then
            echo -e "${YELLOW}⚠ Gate: Should have one feature working${NC}"
            WARNINGS=$((WARNINGS + 1))
        elif [ $MINUTES_ELAPSED -ge 90 ] && [ $MINUTES_ELAPSED -lt 120 ]; then
            echo -e "${YELLOW}⚠ Gate: Should have error handling complete${NC}"
            WARNINGS=$((WARNINGS + 1))
        elif [ $MINUTES_ELAPSED -ge 120 ]; then
            echo -e "${YELLOW}⚠ Gate: Should be ready to ship (DRS ≥ 85)${NC}"
            WARNINGS=$((WARNINGS + 1))
        fi
    fi
else
    echo -e "${YELLOW}⚠ No session file found - run init.sh first${NC}"
    WARNINGS=$((WARNINGS + 1))
fi

echo ""
echo "SCOPE CONTROL"
echo "─────────────"

# Check file count
if [ -d .git ]; then
    FILES_CHANGED=$(git status --porcelain 2>/dev/null | wc -l || echo 0)
    if [ $FILES_CHANGED -le 5 ]; then
        echo -e "${GREEN}✓ Files changed: $FILES_CHANGED (limit: 5)${NC}"
    else
        echo -e "${RED}✗ VIOLATION: Too many files changed: $FILES_CHANGED > 5${NC}"
        echo "  Files:"
        git status --porcelain | head -10
        VIOLATIONS=$((VIOLATIONS + 1))
    fi

    # Check lines changed
    LINES_ADDED=$(git diff --cached --numstat 2>/dev/null | awk '{sum+=$1} END {print sum}' || echo 0)
    LINES_ADDED=${LINES_ADDED:-0}
    if [ $LINES_ADDED -le 200 ]; then
        echo -e "${GREEN}✓ Lines added: $LINES_ADDED (limit: 200)${NC}"
    else
        echo -e "${RED}✗ VIOLATION: Too many lines added: $LINES_ADDED > 200${NC}"
        VIOLATIONS=$((VIOLATIONS + 1))
    fi
else
    echo -e "${YELLOW}⚠ Not a git repository - cannot check scope${NC}"
    WARNINGS=$((WARNINGS + 1))
fi

echo ""
echo "EVIDENCE FRESHNESS"
echo "─────────────────"

# Check for recent evidence
if [ -d evidence ]; then
    RECENT_EVIDENCE=$(find evidence -type f -mmin -120 2>/dev/null | wc -l || echo 0)
    if [ $RECENT_EVIDENCE -gt 0 ]; then
        echo -e "${GREEN}✓ Fresh evidence found: $RECENT_EVIDENCE files < 2 hours old${NC}"
    else
        echo -e "${YELLOW}⚠ No fresh evidence (should be < 2 hours old)${NC}"
        echo "  Run: bash kiro-rails/scripts/capture-evidence.sh [type] [description]"
        WARNINGS=$((WARNINGS + 1))
    fi
else
    echo -e "${YELLOW}⚠ No evidence directory found${NC}"
    WARNINGS=$((WARNINGS + 1))
fi

echo ""
echo "CONFIDENCE DECLARATIONS"
echo "──────────────────────"

# Check for confidence declarations in recent commits
if [ -d .git ]; then
    RECENT_COMMITS=$(git log --oneline -5 2>/dev/null || echo "")
    if [ -n "$RECENT_COMMITS" ]; then
        if echo "$RECENT_COMMITS" | grep -E "CONFIDENCE:|HIGH|MEDIUM|LOW" > /dev/null; then
            echo -e "${GREEN}✓ Confidence declarations found in recent commits${NC}"
            echo "$RECENT_COMMITS" | grep -E "CONFIDENCE:|HIGH|MEDIUM|LOW" | head -3
        else
            echo -e "${YELLOW}⚠ No confidence declarations in recent work${NC}"
            echo "  Add to commit messages: CONFIDENCE: HIGH/MEDIUM/LOW"
            WARNINGS=$((WARNINGS + 1))
        fi
    fi
else
    echo -e "${YELLOW}⚠ Not a git repository - cannot check confidence${NC}"
fi

echo ""
echo "CONTRACT INTEGRITY"
echo "─────────────────"

# Run contract check
if bash scripts/check-contracts.sh > /dev/null 2>&1 || bash kiro-rails/scripts/check-contracts.sh > /dev/null 2>&1; then
    echo -e "${GREEN}✓ No risky contract changes detected${NC}"
else
    CONTRACT_OUTPUT=$(bash scripts/check-contracts.sh 2>&1 | tail -5 || bash kiro-rails/scripts/check-contracts.sh 2>&1 | tail -5)
    echo -e "${RED}✗ Contract risks detected!${NC}"
    echo "$CONTRACT_OUTPUT"
    VIOLATIONS=$((VIOLATIONS + 1))
fi

echo ""
echo "REAL SERVICE CONNECTIONS"
echo "────────────────────────"

# Check for real API calls
if grep -r "https://" --include="*.js" --include="*.ts" --include="*.py" . 2>/dev/null | grep -v "mock\|test\|spec" | head -1 > /dev/null; then
    echo -e "${GREEN}✓ Real API endpoints found in code${NC}"
elif [ -f evidence/api-*.json ] 2>/dev/null; then
    echo -e "${GREEN}✓ API evidence captured${NC}"
else
    if [ $MINUTES_ELAPSED -gt 30 ]; then
        echo -e "${RED}✗ VIOLATION: No real services connected after 30min${NC}"
        VIOLATIONS=$((VIOLATIONS + 1))
    else
        echo -e "${YELLOW}⚠ No real services connected yet${NC}"
        WARNINGS=$((WARNINGS + 1))
    fi
fi

echo ""
echo -e "${BLUE}═══════════════════════════════════════${NC}"
echo -e "${BLUE}            SUMMARY                    ${NC}"
echo -e "${BLUE}═══════════════════════════════════════${NC}"
echo ""

if [ $VIOLATIONS -eq 0 ] && [ $WARNINGS -eq 0 ]; then
    echo -e "${GREEN}✓ ALL CHECKS PASSED - Full compliance!${NC}"
elif [ $VIOLATIONS -eq 0 ]; then
    echo -e "${YELLOW}⚠ $WARNINGS warnings - Review recommended${NC}"
else
    echo -e "${RED}✗ $VIOLATIONS VIOLATIONS - Must fix immediately!${NC}"
    echo -e "${YELLOW}⚠ $WARNINGS warnings${NC}"
fi

echo ""
echo "Next steps:"
if [ $VIOLATIONS -gt 0 ]; then
    echo "1. Fix violations listed above"
    echo "2. Run this check again"
else
    echo "1. Run DRS check: bash kiro-rails/scripts/check-drs.sh"
    echo "2. Continue development following time gates"
fi

# Exit with error if violations found
if [ $VIOLATIONS -gt 0 ]; then
    exit 1
fi

exit 0