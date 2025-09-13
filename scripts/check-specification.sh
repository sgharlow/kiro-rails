#!/bin/bash
# Kiro Rails - Specification Compliance Checker
# Validates work against Kiro's specification files (requirements.md, design.md, tasks.md)

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}═══════════════════════════════════════${NC}"
echo -e "${BLUE}  Kiro Rails - Specification Validator ${NC}"
echo -e "${BLUE}═══════════════════════════════════════${NC}"
echo ""

VIOLATIONS=0
WARNINGS=0
SPEC_SCORE=0

echo "SPECIFICATION FILES CHECK"
echo "────────────────────────"

# Detect active Kiro project
ACTIVE_PROJECT=$(bash "$(dirname "$0")/detect-kiro-project.sh" 2>/dev/null) || ACTIVE_PROJECT="NONE"

if [ "$ACTIVE_PROJECT" = "NONE" ] || [ "$ACTIVE_PROJECT" = "MULTIPLE" ]; then
    # No valid project
    SPEC_PATH=""
    echo -e "${RED}✗ No active Kiro project detected${NC}"
    echo "  Create specs in .kiro/specs/PROJECT_NAME/"
    echo "  Run: bash kiro-rails/scripts/init.sh"
    VIOLATIONS=$((VIOLATIONS + 1))
else
    # Found active project
    SPEC_PATH=".kiro/specs/$ACTIVE_PROJECT"
    if [ ! -d "$SPEC_PATH" ]; then
        # Try parent directories
        for dir in .. ../.. ../../..; do
            if [ -d "$dir/.kiro/specs/$ACTIVE_PROJECT" ]; then
                SPEC_PATH="$dir/.kiro/specs/$ACTIVE_PROJECT"
                break
            fi
        done
    fi
    echo -e "${GREEN}✓ Active project: $ACTIVE_PROJECT${NC}"
    echo "  Path: $SPEC_PATH"
fi

# Check for requirements.md
if [ -n "$SPEC_PATH" ] && [ -f "$SPEC_PATH/requirements.md" ]; then
    echo -e "${GREEN}✓ requirements.md found${NC}"
    SPEC_SCORE=$((SPEC_SCORE + 25))

    # Check if current work aligns with requirements
    echo -n "  Checking scope alignment... "
    # Extract required features from requirements.md
    REQUIRED_FEATURES=$(grep -E "^[-*]|^[0-9]+\." "$SPEC_PATH/requirements.md" 2>/dev/null | wc -l || echo 0)
    if [ $REQUIRED_FEATURES -gt 0 ]; then
        echo -e "${GREEN}$REQUIRED_FEATURES requirements defined${NC}"
    else
        echo -e "${YELLOW}No clear requirements list found${NC}"
        WARNINGS=$((WARNINGS + 1))
    fi
elif [ -n "$SPEC_PATH" ]; then
    echo -e "${RED}✗ requirements.md missing - no scope definition!${NC}"
    echo "  Create in: $SPEC_PATH/requirements.md"
    VIOLATIONS=$((VIOLATIONS + 1))
fi

# Check for design.md
if [ -n "$SPEC_PATH" ] && [ -f "$SPEC_PATH/design.md" ]; then
    echo -e "${GREEN}✓ design.md found${NC}"
    SPEC_SCORE=$((SPEC_SCORE + 25))

    # Check for interface definitions
    echo -n "  Checking interface definitions... "
    INTERFACES=$(grep -E "interface|contract|API|endpoint|schema" "$SPEC_PATH/design.md" 2>/dev/null | wc -l || echo 0)
    if [ $INTERFACES -gt 0 ]; then
        echo -e "${GREEN}$INTERFACES interface references found${NC}"
    else
        echo -e "${YELLOW}No interface contracts documented${NC}"
        echo "    Add interface specifications to design.md"
        WARNINGS=$((WARNINGS + 1))
    fi
elif [ -n "$SPEC_PATH" ]; then
    echo -e "${RED}✗ design.md missing - no architecture definition!${NC}"
    echo "  Create in: $SPEC_PATH/design.md"
    VIOLATIONS=$((VIOLATIONS + 1))
fi

# Check for tasks.md
if [ -n "$SPEC_PATH" ] && [ -f "$SPEC_PATH/tasks.md" ]; then
    echo -e "${GREEN}✓ tasks.md found${NC}"
    SPEC_SCORE=$((SPEC_SCORE + 25))

    # Count completed vs total tasks
    echo -n "  Checking task progress... "
    TOTAL_TASKS=$(grep -E "^[-*] \[.\]" "$SPEC_PATH/tasks.md" 2>/dev/null | wc -l || echo 0)
    COMPLETED_TASKS=$(grep -E "^[-*] \[x\]" "$SPEC_PATH/tasks.md" 2>/dev/null | wc -l || echo 0)

    if [ $TOTAL_TASKS -gt 0 ]; then
        PROGRESS=$((COMPLETED_TASKS * 100 / TOTAL_TASKS))
        echo -e "${GREEN}$COMPLETED_TASKS/$TOTAL_TASKS tasks ($PROGRESS% complete)${NC}"

        # Add progress bonus to score
        if [ $PROGRESS -ge 75 ]; then
            SPEC_SCORE=$((SPEC_SCORE + 25))
        elif [ $PROGRESS -ge 50 ]; then
            SPEC_SCORE=$((SPEC_SCORE + 15))
        elif [ $PROGRESS -ge 25 ]; then
            SPEC_SCORE=$((SPEC_SCORE + 10))
        fi
    else
        echo -e "${YELLOW}No trackable tasks found${NC}"
        echo "    Use format: - [ ] Task description"
        WARNINGS=$((WARNINGS + 1))
    fi
elif [ -n "$SPEC_PATH" ]; then
    echo -e "${YELLOW}⚠ tasks.md missing - no progress tracking${NC}"
    echo "  Create in: $SPEC_PATH/tasks.md"
    WARNINGS=$((WARNINGS + 1))
fi

echo ""
echo "SPECIFICATION COMPLIANCE"
echo "───────────────────────"

# Check if recent changes align with specification
if [ -d .git ] && [ -n "$SPEC_PATH" ] && [ -f "$SPEC_PATH/design.md" ]; then
    echo -n "Checking architectural compliance... "

    # Get modified files
    MODIFIED_FILES=$(git diff --name-only HEAD 2>/dev/null || git diff --name-only --cached 2>/dev/null || echo "")

    # Check if any modified files violate documented architecture
    ARCH_VIOLATIONS=0
    for file in $MODIFIED_FILES; do
        # Skip specification files themselves
        if [[ "$file" == "requirements.md" ]] || [[ "$file" == "design.md" ]] || [[ "$file" == "tasks.md" ]]; then
            continue
        fi

        # Check if file modifications are mentioned in design.md
        FILE_BASE=$(basename "$file" | cut -d. -f1)
        if ! grep -q "$FILE_BASE" "$SPEC_PATH/design.md" 2>/dev/null; then
            if [ $ARCH_VIOLATIONS -eq 0 ]; then
                echo -e "${YELLOW}⚠ Files modified not in design:${NC}"
            fi
            echo "    - $file"
            ARCH_VIOLATIONS=$((ARCH_VIOLATIONS + 1))
        fi
    done

    if [ $ARCH_VIOLATIONS -eq 0 ]; then
        echo -e "${GREEN}✓ All changes align with design${NC}"
    else
        echo -e "${YELLOW}  Consider updating design.md if these changes are intentional${NC}"
        WARNINGS=$((WARNINGS + 1))
    fi
else
    echo -e "${YELLOW}⚠ Cannot verify architectural compliance${NC}"
fi

# Check for scope creep
if [ -n "$SPEC_PATH" ] && [ -f "$SPEC_PATH/requirements.md" ] && [ -d .git ]; then
    echo -n "Checking for scope creep... "

    # Look for TODO comments that aren't in requirements
    NEW_TODOS=$(grep -r "TODO" --include="*.js" --include="*.ts" --include="*.py" . 2>/dev/null | grep -v node_modules | wc -l || echo 0)

    if [ $NEW_TODOS -gt 5 ]; then
        echo -e "${YELLOW}⚠ $NEW_TODOS TODOs found (possible scope creep)${NC}"
        WARNINGS=$((WARNINGS + 1))
    else
        echo -e "${GREEN}✓ Scope appears controlled${NC}"
    fi
fi

echo ""
echo "CONTRACT VALIDATION"
echo "──────────────────"

# Cross-reference with design.md for contract definitions
if [ -n "$SPEC_PATH" ] && [ -f "$SPEC_PATH/design.md" ]; then
    echo -n "Validating documented contracts... "

    # Look for contract violations in recent changes
    CONTRACT_PATTERNS=(
        "function.*signature"
        "interface"
        "endpoint"
        "schema"
        "input.*output"
        "request.*response"
    )

    CONTRACT_DEFINED=false
    for pattern in "${CONTRACT_PATTERNS[@]}"; do
        if grep -qi "$pattern" "$SPEC_PATH/design.md"; then
            CONTRACT_DEFINED=true
            break
        fi
    done

    if [ "$CONTRACT_DEFINED" = true ]; then
        echo -e "${GREEN}✓ Contracts documented in design${NC}"

        # Run contract check if available
        if [ -f "kiro-rails/scripts/check-contracts.sh" ] || [ -f "scripts/check-contracts.sh" ]; then
            echo "  Running contract integrity check..."
            if bash kiro-rails/scripts/check-contracts.sh > /dev/null 2>&1 || bash scripts/check-contracts.sh > /dev/null 2>&1; then
                echo -e "  ${GREEN}✓ No contract violations detected${NC}"
            else
                echo -e "  ${RED}✗ Contract changes detected - verify against design.md${NC}"
                VIOLATIONS=$((VIOLATIONS + 1))
            fi
        fi
    else
        echo -e "${YELLOW}⚠ No contracts defined in design.md${NC}"
        echo "  Document interfaces, APIs, and schemas in design.md"
        WARNINGS=$((WARNINGS + 1))
    fi
else
    echo -e "${RED}✗ Cannot validate contracts without design.md${NC}"
fi

echo ""
echo -e "${BLUE}═══════════════════════════════════════${NC}"
echo -e "${BLUE}        SPECIFICATION SCORE            ${NC}"
echo -e "${BLUE}═══════════════════════════════════════${NC}"
echo ""

# Display score with color coding
if [ $SPEC_SCORE -ge 85 ]; then
    echo -e "Score: ${GREEN}$SPEC_SCORE/100${NC} - Excellent specification compliance!"
elif [ $SPEC_SCORE -ge 70 ]; then
    echo -e "Score: ${YELLOW}$SPEC_SCORE/100${NC} - Good, but room for improvement"
else
    echo -e "Score: ${RED}$SPEC_SCORE/100${NC} - Specification needs attention"
fi

echo ""
if [ $VIOLATIONS -gt 0 ]; then
    echo -e "${RED}✗ $VIOLATIONS CRITICAL ISSUES${NC} - Must fix immediately"
fi
if [ $WARNINGS -gt 0 ]; then
    echo -e "${YELLOW}⚠ $WARNINGS warnings${NC} - Should address soon"
fi

if [ $VIOLATIONS -eq 0 ] && [ $WARNINGS -eq 0 ]; then
    echo -e "${GREEN}✓ Full specification compliance!${NC}"
fi

echo ""
echo "Recommendations:"
if [ -z "$SPEC_PATH" ] || [ ! -f "$SPEC_PATH/requirements.md" ]; then
    echo "1. Create requirements.md with clear feature list"
    [ -n "$SPEC_PATH" ] && echo "   Location: $SPEC_PATH/requirements.md"
fi
if [ -z "$SPEC_PATH" ] || [ ! -f "$SPEC_PATH/design.md" ]; then
    echo "2. Create design.md with architecture and contracts"
    [ -n "$SPEC_PATH" ] && echo "   Location: $SPEC_PATH/design.md"
fi
if [ -z "$SPEC_PATH" ] || [ ! -f "$SPEC_PATH/tasks.md" ]; then
    echo "3. Create tasks.md with trackable implementation steps"
    [ -n "$SPEC_PATH" ] && echo "   Location: $SPEC_PATH/tasks.md"
fi
if [ $VIOLATIONS -gt 0 ] || [ $WARNINGS -gt 0 ]; then
    echo "4. Align implementation with specification documents"
fi

echo ""
echo "Integration with DRS:"
echo "  Run: bash kiro-rails/scripts/check-drs.sh"
echo "  Combined score helps ensure deployable AND correct code"

# Exit with error if critical violations
if [ $VIOLATIONS -gt 0 ]; then
    exit 1
fi

exit 0