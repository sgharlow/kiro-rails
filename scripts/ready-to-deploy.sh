#!/bin/bash
# Kiro Rails - Deployment Readiness Check
# Comprehensive check before deploying to production

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}═══════════════════════════════════════${NC}"
echo -e "${BLUE}  Kiro Rails - Deployment Readiness    ${NC}"
echo -e "${BLUE}═══════════════════════════════════════${NC}"
echo ""

READY=true
CRITICAL_FAILURES=0

# Run DRS check first
echo "Running DRS check..."
DRS_OUTPUT=$(bash scripts/check-drs.sh 2>&1 || bash kiro-rails/scripts/check-drs.sh 2>&1)
DRS_SCORE=$(echo "$DRS_OUTPUT" | grep "Score:" | sed 's/.*Score:.*\([0-9]\+\)\/100.*/\1/')

echo ""
echo "DRS Score: $DRS_SCORE/100"
if [ "$DRS_SCORE" -ge 85 ]; then
    echo -e "${GREEN}✓ DRS score meets deployment threshold (≥85)${NC}"
else
    echo -e "${RED}✗ DRS score too low for deployment (<85)${NC}"
    READY=false
    CRITICAL_FAILURES=$((CRITICAL_FAILURES + 1))
fi

echo ""
echo "CRITICAL CHECKS"
echo "───────────────"

# No mocks in production path
echo -n "No mocks in code... "
if grep -r "mock\|Mock\|stub\|fake" --include="*.js" --include="*.ts" --include="*.py" . 2>/dev/null | grep -v "node_modules\|test\|spec" | head -1 > /dev/null; then
    echo -e "${RED}✗ Mocks found in production code${NC}"
    READY=false
    CRITICAL_FAILURES=$((CRITICAL_FAILURES + 1))
else
    echo -e "${GREEN}✓${NC}"
fi

# Tests passing
echo -n "All tests passing... "
if [ -f package.json ]; then
    if npm test > /dev/null 2>&1; then
        echo -e "${GREEN}✓${NC}"
    else
        echo -e "${RED}✗ Tests failing${NC}"
        READY=false
        CRITICAL_FAILURES=$((CRITICAL_FAILURES + 1))
    fi
elif [ -f requirements.txt ]; then
    if python -m pytest > /dev/null 2>&1; then
        echo -e "${GREEN}✓${NC}"
    else
        echo -e "${RED}✗ Tests failing${NC}"
        READY=false
        CRITICAL_FAILURES=$((CRITICAL_FAILURES + 1))
    fi
else
    echo -e "${YELLOW}⚠ No test suite found${NC}"
fi

# Real services connected
echo -n "Real services connected... "
if [ -f evidence/api-*.json ] 2>/dev/null || grep -r "https://" --include="*.js" --include="*.ts" --include="*.py" . 2>/dev/null | grep -v "mock\|test" | head -1 > /dev/null; then
    echo -e "${GREEN}✓${NC}"
else
    echo -e "${RED}✗ No evidence of real service connections${NC}"
    READY=false
    CRITICAL_FAILURES=$((CRITICAL_FAILURES + 1))
fi

# Error handling present
echo -n "Error handling implemented... "
if grep -r "try\|catch\|except\|rescue" --include="*.js" --include="*.ts" --include="*.py" . 2>/dev/null | head -1 > /dev/null; then
    echo -e "${GREEN}✓${NC}"
else
    echo -e "${RED}✗ No error handling found${NC}"
    READY=false
    CRITICAL_FAILURES=$((CRITICAL_FAILURES + 1))
fi

# Integration tests for interface changes
echo -n "Integration tests (if interfaces changed)... "
if bash scripts/check-contracts.sh > /dev/null 2>&1 || bash kiro-rails/scripts/check-contracts.sh > /dev/null 2>&1; then
    echo -e "${GREEN}✓ No risky contract changes${NC}"
else
    if [ -f evidence/integration-*.log ] 2>/dev/null || npm run test:integration --silent 2>/dev/null || make test-integration 2>/dev/null; then
        echo -e "${GREEN}✓ Integration tests present${NC}"
    else
        echo -e "${RED}✗ Contract changes without integration tests${NC}"
        READY=false
        CRITICAL_FAILURES=$((CRITICAL_FAILURES + 1))
    fi
fi

echo ""
echo "DEPLOYMENT REQUIREMENTS"
echo "──────────────────────"

# Documentation
echo -n "README.md exists... "
if [ -f README.md ] && [ -s README.md ]; then
    echo -e "${GREEN}✓${NC}"
else
    echo -e "${YELLOW}⚠ Missing or empty${NC}"
fi

# Environment config
echo -n "Environment configuration... "
if [ -f .env.example ] || [ -f config/production.* ] || [ -f settings.py ]; then
    echo -e "${GREEN}✓${NC}"
else
    echo -e "${YELLOW}⚠ No environment config found${NC}"
fi

# Build/Deploy scripts
echo -n "Build/deploy scripts... "
if [ -f package.json ] || [ -f Dockerfile ] || [ -f Makefile ] || [ -f .github/workflows/*.yml ]; then
    echo -e "${GREEN}✓${NC}"
else
    echo -e "${YELLOW}⚠ No build configuration found${NC}"
fi

echo ""
echo "EVIDENCE VERIFICATION"
echo "────────────────────"

# Check evidence freshness
RECENT_EVIDENCE=$(find evidence -type f -mmin -120 2>/dev/null | wc -l || echo 0)
if [ $RECENT_EVIDENCE -gt 0 ]; then
    echo -e "${GREEN}✓ Fresh evidence available ($RECENT_EVIDENCE files < 2 hours)${NC}"
else
    echo -e "${YELLOW}⚠ No fresh evidence (should be < 2 hours old)${NC}"
fi

# List recent evidence
if [ $RECENT_EVIDENCE -gt 0 ]; then
    echo "  Recent evidence:"
    find evidence -type f -mmin -120 -exec basename {} \; 2>/dev/null | head -3 | sed 's/^/    • /'
fi

echo ""
echo -e "${BLUE}═══════════════════════════════════════${NC}"
echo -e "${BLUE}         DEPLOYMENT DECISION           ${NC}"
echo -e "${BLUE}═══════════════════════════════════════${NC}"
echo ""

if [ "$READY" = true ] && [ $DRS_SCORE -ge 85 ]; then
    echo -e "${GREEN}✅ READY TO DEPLOY${NC}"
    echo ""
    echo "Pre-deployment checklist:"
    echo "  □ Review all changes one more time"
    echo "  □ Verify environment variables are set"
    echo "  □ Confirm rollback plan is ready"
    echo "  □ Alert team about deployment"
    echo ""
    echo "Deploy with confidence! 🚀"
    exit 0
else
    echo -e "${RED}❌ NOT READY TO DEPLOY${NC}"
    echo ""
    echo "Critical issues to fix: $CRITICAL_FAILURES"
    echo "DRS Score needed: 85 (current: $DRS_SCORE)"
    echo ""
    echo "Next steps:"
    if [ $DRS_SCORE -lt 85 ]; then
        echo "  1. Improve DRS score (run check-drs.sh for details)"
    fi
    if [ $CRITICAL_FAILURES -gt 0 ]; then
        echo "  2. Fix critical failures listed above"
    fi
    echo "  3. Run this check again"
    exit 1
fi