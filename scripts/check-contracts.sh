#!/bin/bash
# Kiro Rails - Contract Change Detection
# Identifies potential breaking changes to interfaces and APIs
# This helps prevent AI assistants from accidentally breaking working code

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}═══════════════════════════════════════${NC}"
echo -e "${BLUE}   Kiro Rails - Contract Validator     ${NC}"
echo -e "${BLUE}═══════════════════════════════════════${NC}"
echo ""

VIOLATIONS=0
WARNINGS=0

# Check if we're in a git repository
if [ ! -d .git ]; then
    echo -e "${YELLOW}⚠ Not a git repository - cannot check for contract changes${NC}"
    exit 0
fi

echo "INTERFACE CHANGE DETECTION"
echo "──────────────────────────"

# Get list of modified files
MODIFIED_FILES=$(git diff --name-only HEAD 2>/dev/null || git diff --name-only --cached 2>/dev/null || echo "")

if [ -z "$MODIFIED_FILES" ]; then
    echo -e "${GREEN}✓ No files modified${NC}"
else
    # Check for interface/contract files
    INTERFACE_PATTERNS=(
        "api/"
        "interfaces/"
        "contracts/"
        "schema"
        "types/"
        ".proto"
        "swagger"
        "openapi"
        ".graphql"
        "models/"
        "dto/"
    )

    for file in $MODIFIED_FILES; do
        for pattern in "${INTERFACE_PATTERNS[@]}"; do
            if [[ "$file" == *"$pattern"* ]]; then
                echo -e "${YELLOW}⚠ Interface file modified: $file${NC}"
                WARNINGS=$((WARNINGS + 1))

                # Show what changed
                echo "  Changes:"
                git diff HEAD "$file" 2>/dev/null | grep "^[+-]" | head -5 || \
                git diff --cached "$file" 2>/dev/null | grep "^[+-]" | head -5 || echo "    (unable to show diff)"
                echo ""
            fi
        done
    done
fi

echo "FUNCTION SIGNATURE CHANGES"
echo "─────────────────────────"

# Check for function signature changes in common languages
for file in $MODIFIED_FILES; do
    if [[ "$file" == *.js ]] || [[ "$file" == *.ts ]] || [[ "$file" == *.jsx ]] || [[ "$file" == *.tsx ]]; then
        # Check for changed function signatures
        FUNC_CHANGES=$(git diff HEAD "$file" 2>/dev/null | grep -E "^[+-]\s*(export\s+)?(async\s+)?function|^[+-]\s*const\s+\w+\s*=.*=>|^[+-]\s*export\s+(const|let|var)" | head -3 || echo "")
        if [ -n "$FUNC_CHANGES" ]; then
            echo -e "${YELLOW}⚠ Function signatures changed in: $file${NC}"
            echo "$FUNC_CHANGES" | head -3
            WARNINGS=$((WARNINGS + 1))
        fi
    elif [[ "$file" == *.py ]]; then
        # Check for Python function signature changes
        FUNC_CHANGES=$(git diff HEAD "$file" 2>/dev/null | grep -E "^[+-]\s*def\s+\w+|^[+-]\s*async\s+def" | head -3 || echo "")
        if [ -n "$FUNC_CHANGES" ]; then
            echo -e "${YELLOW}⚠ Function signatures changed in: $file${NC}"
            echo "$FUNC_CHANGES" | head -3
            WARNINGS=$((WARNINGS + 1))
        fi
    elif [[ "$file" == *.go ]]; then
        # Check for Go function signature changes
        FUNC_CHANGES=$(git diff HEAD "$file" 2>/dev/null | grep -E "^[+-]\s*func\s+" | head -3 || echo "")
        if [ -n "$FUNC_CHANGES" ]; then
            echo -e "${YELLOW}⚠ Function signatures changed in: $file${NC}"
            echo "$FUNC_CHANGES" | head -3
            WARNINGS=$((WARNINGS + 1))
        fi
    fi
done

if [ $WARNINGS -eq 0 ]; then
    echo -e "${GREEN}✓ No function signature changes detected${NC}"
fi

echo ""
echo "DATABASE SCHEMA CHANGES"
echo "──────────────────────"

# Check for database migration or schema files
SCHEMA_FILES=$(echo "$MODIFIED_FILES" | grep -E "migration|schema\.sql|\.sql$|models\.py|schema\.rb|schema\.prisma" || echo "")
if [ -n "$SCHEMA_FILES" ]; then
    echo -e "${RED}✗ DATABASE SCHEMA MODIFIED - High risk of breaking changes!${NC}"
    echo "Files:"
    echo "$SCHEMA_FILES"
    VIOLATIONS=$((VIOLATIONS + 1))
else
    echo -e "${GREEN}✓ No database schema changes${NC}"
fi

echo ""
echo "CONTRACT CHANGE LOG"
echo "──────────────────"

# Check if contract changes are documented
CONTRACT_LOG="evidence/contract-changes.log"
if [ -f "$CONTRACT_LOG" ]; then
    RECENT_LOGS=$(find "$CONTRACT_LOG" -mmin -30 2>/dev/null | wc -l)
    if [ $RECENT_LOGS -gt 0 ] && [ $WARNINGS -gt 0 ]; then
        echo -e "${GREEN}✓ Contract changes documented (updated in last 30 min)${NC}"
        echo "  Last entry:"
        tail -1 "$CONTRACT_LOG" | head -50
    elif [ $WARNINGS -gt 0 ]; then
        echo -e "${YELLOW}⚠ Interface changes detected but not documented recently${NC}"
        echo "  Run: echo '[date] Description of change' >> $CONTRACT_LOG"
        WARNINGS=$((WARNINGS + 1))
    else
        echo -e "${GREEN}✓ No contract changes to document${NC}"
    fi
else
    if [ $WARNINGS -gt 0 ]; then
        echo -e "${RED}✗ Contract change log missing!${NC}"
        echo "  Create with: mkdir -p evidence && touch $CONTRACT_LOG"
        VIOLATIONS=$((VIOLATIONS + 1))
    else
        echo -e "${GREEN}✓ No contract changes to document${NC}"
    fi
fi

echo ""
echo "INTEGRATION TEST CHECK"
echo "─────────────────────"

# Check for integration test evidence or execution
if [ -f "evidence/integration-"*.log ] 2>/dev/null || \
   npm run test:integration --silent 2>/dev/null || \
   make test-integration 2>/dev/null || \
   pytest tests/integration 2>/dev/null || \
   go test ./integration/... 2>/dev/null; then
    echo -e "${GREEN}✓ Integration tests available/passing${NC}"
else
    if [ $WARNINGS -gt 0 ] || [ $VIOLATIONS -gt 0 ]; then
        echo -e "${YELLOW}⚠ No integration tests found (recommended when changing interfaces)${NC}"
        WARNINGS=$((WARNINGS + 1))
    else
        echo -e "${GREEN}✓ No integration tests needed (no interface changes)${NC}"
    fi
fi

echo ""
echo -e "${BLUE}═══════════════════════════════════════${NC}"
echo -e "${BLUE}            SUMMARY                    ${NC}"
echo -e "${BLUE}═══════════════════════════════════════${NC}"
echo ""

if [ $VIOLATIONS -eq 0 ] && [ $WARNINGS -eq 0 ]; then
    echo -e "${GREEN}✓ NO CONTRACT RISKS DETECTED${NC}"
    echo "Safe to proceed with changes"
elif [ $VIOLATIONS -eq 0 ]; then
    echo -e "${YELLOW}⚠ $WARNINGS contract warnings${NC}"
    echo ""
    echo "Recommendations:"
    echo "1. Document changes in evidence/contract-changes.log"
    echo "2. Run integration tests before committing"
    echo "3. Verify downstream consumers still work"
else
    echo -e "${RED}✗ $VIOLATIONS CONTRACT VIOLATIONS${NC}"
    echo -e "${YELLOW}⚠ $WARNINGS warnings${NC}"
    echo ""
    echo "REQUIRED ACTIONS:"
    echo "1. Document ALL interface changes"
    echo "2. Ensure backward compatibility"
    echo "3. Run full integration test suite"
    echo "4. Get approval for breaking changes"
fi

echo ""
echo "To document a contract change:"
echo "  echo \"\$(date): Changed X because Y\" >> evidence/contract-changes.log"

# Exit with error if violations found
if [ $VIOLATIONS -gt 0 ]; then
    exit 1
fi

exit 0