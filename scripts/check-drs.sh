#!/bin/bash
# Kiro Rails - Simplified DRS (Deployability Rating Score) Calculator
# Quick assessment of deployment readiness

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}═══════════════════════════════════════${NC}"
echo -e "${BLUE}    Kiro Rails - DRS Calculator        ${NC}"
echo -e "${BLUE}═══════════════════════════════════════${NC}"
echo ""

TOTAL_SCORE=0

# Function to check and score
check_component() {
    local name="$1"
    local check_command="$2"
    local max_points="$3"
    local description="$4"

    echo -n "Checking $name... "

    if eval "$check_command" > /dev/null 2>&1; then
        echo -e "${GREEN}✓${NC} +$max_points points"
        TOTAL_SCORE=$((TOTAL_SCORE + max_points))
        return 0
    else
        echo -e "${RED}✗${NC} 0 points - $description"
        return 1
    fi
}

echo "CRITICAL CHECKS (70 points)"
echo "────────────────────────────"

# 1. Real Services Connected (20 points)
check_component "Real Services" \
    "[ -f evidence/api-*.json ] || [ -f evidence/db-*.log ] || grep -r 'https://' *.js *.ts *.py 2>/dev/null | head -1" \
    20 \
    "No evidence of real API/DB connections"

# 2. Tests Actually Pass (15 points)
check_component "Tests Passing" \
    "([ -f package.json ] && npm test --silent 2>/dev/null && echo 'TESTS_PASS') || ([ -f requirements.txt ] && python -m pytest --quiet 2>/dev/null && echo 'TESTS_PASS') || ([ -f go.mod ] && go test ./... -quiet 2>/dev/null && echo 'TESTS_PASS') || ([ -f Makefile ] && make test 2>/dev/null && echo 'TESTS_PASS')" \
    15 \
    "Tests not found or failing"

# 3. Integration Tests (15 points)
check_component "Integration Tests" \
    "[ -f evidence/integration-*.log ] || ([ -f package.json ] && npm run test:integration --silent 2>/dev/null) || make test-integration 2>/dev/null || pytest tests/integration --quiet 2>/dev/null" \
    15 \
    "No integration test evidence"

# 4. Error Handling (10 points)
check_component "Error Handling" \
    "grep -r 'try\|catch\|except\|rescue\|recover' --include='*.js' --include='*.ts' --include='*.py' --include='*.go' . 2>/dev/null | head -1" \
    10 \
    "No error handling found"

# 5. No TODOs or Mocks (10 points)
check_component "No Mocks/TODOs" \
    "! grep -r 'TODO\|FIXME\|XXX\|mock\|Mock\|stub' --include='*.js' --include='*.ts' --include='*.py' . 2>/dev/null | grep -v node_modules | head -1" \
    10 \
    "Mocks or TODOs still present"

echo ""
echo "SPECIFICATION COMPLIANCE (15 points)"
echo "─────────────────────────────────"

# Check for Kiro specification files
echo -n "Checking specification files... "
SPEC_POINTS=0

# Detect active Kiro project
ACTIVE_PROJECT=$(bash "$(dirname "$0")/detect-kiro-project.sh" 2>/dev/null) || ACTIVE_PROJECT="NONE"

if [ "$ACTIVE_PROJECT" != "NONE" ] && [ "$ACTIVE_PROJECT" != "MULTIPLE" ]; then
    # Check in Kiro project structure
    SPEC_PATH=".kiro/specs/$ACTIVE_PROJECT"
    [ ! -d "$SPEC_PATH" ] && SPEC_PATH="../.kiro/specs/$ACTIVE_PROJECT"
    [ ! -d "$SPEC_PATH" ] && SPEC_PATH="../../.kiro/specs/$ACTIVE_PROJECT"

    [ -f "$SPEC_PATH/requirements.md" ] && SPEC_POINTS=$((SPEC_POINTS + 5))
    [ -f "$SPEC_PATH/design.md" ] && SPEC_POINTS=$((SPEC_POINTS + 5))
    [ -f "$SPEC_PATH/tasks.md" ] && SPEC_POINTS=$((SPEC_POINTS + 5))
fi

if [ $SPEC_POINTS -eq 15 ]; then
    echo -e "${GREEN}✓${NC} +15 points (all specifications present)"
    TOTAL_SCORE=$((TOTAL_SCORE + 15))
elif [ $SPEC_POINTS -gt 0 ]; then
    echo -e "${YELLOW}⚠${NC} +$SPEC_POINTS points (partial specifications)"
    TOTAL_SCORE=$((TOTAL_SCORE + SPEC_POINTS))
else
    echo -e "${YELLOW}⚠${NC} 0 points - No Kiro specification files"
    echo "  Create: requirements.md, design.md, tasks.md"
fi

echo ""
echo "GOOD PRACTICES (15 points)"
echo "────────────────────────────"

# 6. Documentation (3 points)
check_component "Documentation" \
    "[ -f README.md ] && [ -s README.md ]" \
    3 \
    "No README.md found"

# 7. Evidence Fresh (7 points)
check_component "Fresh Evidence" \
    "find evidence -type f -mmin -120 2>/dev/null | head -1" \
    7 \
    "Evidence older than 2 hours"

# 8. Scope Control (5 points)
FILES_CHANGED=$(git status --porcelain 2>/dev/null | wc -l || echo 0)
if [ "$FILES_CHANGED" -le 5 ]; then
    echo -e "Checking Scope Control... ${GREEN}✓${NC} +5 points ($FILES_CHANGED files changed)"
    TOTAL_SCORE=$((TOTAL_SCORE + 5))
else
    echo -e "Checking Scope Control... ${RED}✗${NC} 0 points - Too many files changed ($FILES_CHANGED > 5)"
fi

echo ""
echo -e "${BLUE}═══════════════════════════════════════${NC}"
echo -e "${BLUE}           FINAL DRS SCORE             ${NC}"
echo -e "${BLUE}═══════════════════════════════════════${NC}"
echo ""

# Display score with color coding
if [ $TOTAL_SCORE -ge 85 ]; then
    echo -e "Score: ${GREEN}$TOTAL_SCORE/100${NC} - READY TO DEPLOY! 🚀"
    echo -e "Status: ${GREEN}Production Ready${NC}"
elif [ $TOTAL_SCORE -ge 70 ]; then
    echo -e "Score: ${YELLOW}$TOTAL_SCORE/100${NC} - Almost there"
    echo -e "Status: ${YELLOW}Address remaining issues${NC}"
else
    echo -e "Score: ${RED}$TOTAL_SCORE/100${NC} - Needs work"
    echo -e "Status: ${RED}Not ready for deployment${NC}"
fi

echo ""
echo "Quick Fixes to Improve Score:"
if [ $TOTAL_SCORE -lt 25 ]; then
    echo "• Connect to real API/database (not mocks)"
fi
if [ $TOTAL_SCORE -lt 40 ]; then
    echo "• Add and run tests"
fi
if [ $TOTAL_SCORE -lt 55 ]; then
    echo "• Add integration tests"
fi
if [ $TOTAL_SCORE -lt 65 ]; then
    echo "• Add try/catch error handling"
fi
if [ $TOTAL_SCORE -lt 75 ]; then
    echo "• Remove TODOs and mock data"
fi
if [ ! -f README.md ]; then
    echo "• Create a README.md file"
fi

echo ""
if [ $SPEC_POINTS -lt 15 ]; then
    echo "💡 TIP: Create complete Kiro specifications for +15 bonus points:"
    if [ "$ACTIVE_PROJECT" = "NONE" ]; then
        echo "   mkdir -p .kiro/specs/PROJECT_NAME"
        echo "   Create requirements.md, design.md, tasks.md in that directory"
    else
        echo "   - requirements.md (what to build)"
        echo "   - design.md (how to build it)"
        echo "   - tasks.md (implementation steps)"
    fi
    echo ""
fi
echo "Run 'bash kiro-rails/scripts/verify.sh' for detailed compliance check"
echo "Run 'bash kiro-rails/scripts/check-specification.sh' for specification validation"

exit 0