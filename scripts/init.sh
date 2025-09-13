#!/bin/bash
# Kiro Rails - Project Initialization Script
# Sets up a new project with Kiro Rails guardrails

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}═══════════════════════════════════════${NC}"
echo -e "${BLUE}    Kiro Rails - Project Setup         ${NC}"
echo -e "${BLUE}═══════════════════════════════════════${NC}"
echo ""

# Create evidence directory for capturing proof
if [ ! -d "evidence" ]; then
    mkdir -p evidence
    echo -e "${GREEN}✓${NC} Created evidence/ directory"
else
    echo -e "${YELLOW}⚠${NC} evidence/ directory already exists"
fi

# Create .kiro-rails directory for session tracking
if [ ! -d ".kiro-rails" ]; then
    mkdir -p .kiro-rails
    echo -e "${GREEN}✓${NC} Created .kiro-rails/ directory"
else
    echo -e "${YELLOW}⚠${NC} .kiro-rails/ directory already exists"
fi

# Initialize session file
SESSION_FILE=".kiro-rails/session.json"
if [ ! -f "$SESSION_FILE" ]; then
    cat > "$SESSION_FILE" << 'EOF'
{
  "session_start": "$(date -Iseconds)",
  "mode": "DEVELOPMENT",
  "confidence": "HIGH",
  "gate": "30m",
  "mocks_allowed_until": "$(date -d '+30 minutes' -Iseconds 2>/dev/null || date -Iseconds)"
}
EOF
    echo -e "${GREEN}✓${NC} Initialized session tracking"
else
    echo -e "${YELLOW}⚠${NC} Session already in progress"
fi

# Copy KIRO.md to project root if not exists
if [ ! -f "KIRO.md" ]; then
    if [ -f "kiro-rails/KIRO.md" ]; then
        cp kiro-rails/KIRO.md .
        echo -e "${GREEN}✓${NC} Copied KIRO.md to project root"
    else
        echo -e "${YELLOW}⚠${NC} KIRO.md source not found, creating minimal version"
        cat > KIRO.md << 'EOF'
# Kiro Rails Active
This project uses Kiro Rails for development guardrails.
Run `bash kiro-rails/scripts/check-drs.sh` to check deployment readiness.
EOF
    fi
else
    echo -e "${YELLOW}⚠${NC} KIRO.md already exists"
fi

# Create initial evidence capture
TIMESTAMP=$(date +%s)
cat > "evidence/init-$TIMESTAMP.json" << EOF
{
  "type": "initialization",
  "timestamp": "$(date -Iseconds)",
  "project": "$(basename $(pwd))",
  "rails_version": "1.0.0",
  "confidence": "HIGH"
}
EOF
echo -e "${GREEN}✓${NC} Created initial evidence capture"

# Check for Kiro specification files
echo ""
echo "KIRO SPECIFICATION FILES"
echo "────────────────────────"

# Detect if we're in a Kiro project
if [ -d ".kiro/specs" ]; then
    echo -e "${GREEN}✓${NC} Kiro project structure detected"

    # List existing projects
    PROJECTS=($(find .kiro/specs -mindepth 1 -maxdepth 1 -type d -exec basename {} \; 2>/dev/null))
    if [ ${#PROJECTS[@]} -gt 0 ]; then
        echo "  Existing projects:"
        for proj in "${PROJECTS[@]}"; do
            echo "    - $proj"
            # Check completeness
            if [ -f ".kiro/specs/$proj/requirements.md" ] && \
               [ -f ".kiro/specs/$proj/design.md" ] && \
               [ -f ".kiro/specs/$proj/tasks.md" ]; then
                echo -e "      ${GREEN}✓ Complete${NC}"
            else
                echo -e "      ${YELLOW}⚠ Incomplete${NC}"
            fi
        done

        # Set active project if only one exists
        if [ ${#PROJECTS[@]} -eq 1 ] && [ ! -f ".kiro-active" ]; then
            echo "${PROJECTS[0]}" > .kiro-active
            echo -e "${GREEN}✓${NC} Set active project: ${PROJECTS[0]}"
        elif [ ${#PROJECTS[@]} -gt 1 ] && [ ! -f ".kiro-active" ]; then
            echo ""
            echo -e "${YELLOW}Multiple projects found. Select active project:${NC}"
            echo "  echo 'PROJECT_NAME' > .kiro-active"
        fi
    else
        echo "  No projects found in .kiro/specs/"
        echo ""
        echo "Create a new Kiro project? (y/n)"
        read -r CREATE_PROJECT

        if [ "$CREATE_PROJECT" = "y" ] || [ "$CREATE_PROJECT" = "Y" ]; then
            echo "Enter project name:"
            read -r PROJECT_NAME
            PROJECT_NAME=${PROJECT_NAME:-"default"}

            mkdir -p ".kiro/specs/$PROJECT_NAME"

            # Create specification files
            cat > ".kiro/specs/$PROJECT_NAME/requirements.md" << 'EOF'
# Requirements

## Overview
[Brief description of what this project/feature should accomplish]

## Functional Requirements

### Must Have (P0)
- [ ] Core feature 1
- [ ] Core feature 2

### Should Have (P1)
- [ ] Important feature 1

## Out of Scope
- Feature X (will be added in v2)

## Success Criteria
1. All P0 requirements implemented
2. Tests passing with >80% coverage
EOF
            echo -e "${GREEN}✓${NC} Created .kiro/specs/$PROJECT_NAME/requirements.md"

            cat > ".kiro/specs/$PROJECT_NAME/design.md" << 'EOF'
# Design

## Architecture Overview
[High-level description of the system architecture]

## Interface Contracts

### API Endpoints
[Define your API contracts here]

## Database Schema
[Define your data structures here]

## Security Considerations
- Authentication method
- Data validation rules
EOF
            echo -e "${GREEN}✓${NC} Created .kiro/specs/$PROJECT_NAME/design.md"

            cat > ".kiro/specs/$PROJECT_NAME/tasks.md" << 'EOF'
# Tasks

## Implementation Plan

### Phase 1: Setup
- [ ] Initialize project
- [ ] Set up development environment

### Phase 2: Core Development
- [ ] Implement main feature
- [ ] Add error handling

### Phase 3: Testing
- [ ] Write unit tests
- [ ] Integration testing

## Progress: 0/6 tasks (0%)
EOF
            echo -e "${GREEN}✓${NC} Created .kiro/specs/$PROJECT_NAME/tasks.md"

            # Set as active project
            echo "$PROJECT_NAME" > .kiro-active
            echo -e "${GREEN}✓${NC} Set active project: $PROJECT_NAME"
        fi
    fi

else
    # No specifications found
    echo -e "${YELLOW}⚠${NC} No Kiro specifications found"
    echo ""
    echo "Create Kiro project structure? (y/n)"
    read -r SETUP_CHOICE

    if [ "$SETUP_CHOICE" = "y" ] || [ "$SETUP_CHOICE" = "Y" ]; then
        echo "Enter project name:"
        read -r PROJECT_NAME
        PROJECT_NAME=${PROJECT_NAME:-"default"}

        mkdir -p ".kiro/specs/$PROJECT_NAME"

        # Create basic spec files
        echo "# Requirements" > ".kiro/specs/$PROJECT_NAME/requirements.md"
        echo "# Design" > ".kiro/specs/$PROJECT_NAME/design.md"
        echo "# Tasks" > ".kiro/specs/$PROJECT_NAME/tasks.md"

        echo "$PROJECT_NAME" > .kiro-active
        echo -e "${GREEN}✓${NC} Created Kiro project: $PROJECT_NAME"
    else
        echo -e "${YELLOW}⚠${NC} Skipping specification setup"
        echo "  Run this script again when ready to create specifications"
    fi
fi

# Check git status
if [ -d .git ]; then
    echo -e "${GREEN}✓${NC} Git repository detected"
    FILES_CHANGED=$(git status --porcelain 2>/dev/null | wc -l || echo 0)
    echo "  Current changes: $FILES_CHANGED files"
else
    echo -e "${YELLOW}⚠${NC} Not a git repository - scope tracking limited"
fi

echo ""
echo -e "${BLUE}═══════════════════════════════════════${NC}"
echo -e "${BLUE}         SETUP COMPLETE                ${NC}"
echo -e "${BLUE}═══════════════════════════════════════${NC}"
echo ""

echo "Kiro Rails is now active! Remember:"
echo ""
echo "📋 Core Rules:"
echo "  • Real services required after 30 minutes"
echo "  • Maximum 5 files, 200 lines per session"
echo "  • DRS ≥ 85 required for deployment"
echo ""
echo "⏰ Time Gates:"
echo "  • 30min: Real connection required"
echo "  • 60min: One feature working"
echo "  • 90min: Error handling complete"
echo "  • 120min: Ready to ship (DRS ≥ 85)"
echo ""
echo "🔧 Quick Commands:"
echo "  • Check DRS: bash kiro-rails/scripts/check-drs.sh"
echo "  • Check specifications: bash kiro-rails/scripts/check-specification.sh"
echo "  • Verify compliance: bash kiro-rails/scripts/verify.sh"
echo "  • Check contracts: bash kiro-rails/scripts/check-contracts.sh"
echo "  • Capture evidence: bash kiro-rails/scripts/capture-evidence.sh [type] [desc]"
echo ""
echo -e "${GREEN}Ready to start development with guardrails!${NC}"

exit 0