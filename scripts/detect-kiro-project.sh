#!/bin/bash
# Kiro Rails - Detect Active Kiro Project
# Finds and validates the active Kiro specification

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Function to find Kiro specs directory
find_kiro_specs() {
    # Check for .kiro/specs in current directory
    if [ -d ".kiro/specs" ]; then
        echo ".kiro/specs"
        return 0
    fi

    # Check parent directories (up to 3 levels)
    local dir="."
    for i in 1 2 3; do
        dir="../$dir"
        if [ -d "$dir/.kiro/specs" ]; then
            echo "$dir/.kiro/specs"
            return 0
        fi
    done

    return 1
}

# Function to list available projects
list_projects() {
    local specs_dir="$1"
    if [ -d "$specs_dir" ]; then
        find "$specs_dir" -mindepth 1 -maxdepth 1 -type d -exec basename {} \; 2>/dev/null
    fi
}

# Function to detect active project
detect_active_project() {
    local specs_dir="$1"

    # Check for .kiro-active file (project marker)
    if [ -f ".kiro-active" ]; then
        cat ".kiro-active"
        return 0
    fi

    # Check for single project
    local projects=($(list_projects "$specs_dir"))
    local count=${#projects[@]}

    if [ $count -eq 1 ]; then
        echo "${projects[0]}"
        return 0
    elif [ $count -gt 1 ]; then
        # Multiple projects - need user selection
        return 1
    fi

    return 2  # No projects found
}

# Main detection logic
main() {
    # Find Kiro specs directory
    SPECS_DIR=$(find_kiro_specs) || {
        echo -e "${RED}✗ No Kiro specifications found${NC}" >&2
        echo "  Expected structure: .kiro/specs/PROJECT_NAME/" >&2
        echo "  Run 'bash kiro-rails/scripts/init.sh' to create" >&2
        echo "NONE"
        exit 1
    }

    # Detect active project
    ACTIVE_PROJECT=$(detect_active_project "$SPECS_DIR") || {
        if [ $? -eq 1 ]; then
            # Multiple projects found
            echo -e "${YELLOW}Multiple projects found in $SPECS_DIR:${NC}" >&2
            list_projects "$SPECS_DIR" | sed 's/^/  - /' >&2
            echo "" >&2
            echo "To select a project, run:" >&2
            echo "  echo 'PROJECT_NAME' > .kiro-active" >&2
            echo "MULTIPLE"
            exit 1
        else
            echo -e "${RED}✗ No projects found in $SPECS_DIR${NC}" >&2
            echo "NONE"
            exit 1
        fi
    }

    # Validate project has required files
    PROJECT_PATH="$SPECS_DIR/$ACTIVE_PROJECT"
    if [ ! -f "$PROJECT_PATH/requirements.md" ] || \
       [ ! -f "$PROJECT_PATH/design.md" ] || \
       [ ! -f "$PROJECT_PATH/tasks.md" ]; then
        echo -e "${YELLOW}⚠ Incomplete specifications in $ACTIVE_PROJECT${NC}" >&2
        [ ! -f "$PROJECT_PATH/requirements.md" ] && echo "  Missing: requirements.md" >&2
        [ ! -f "$PROJECT_PATH/design.md" ] && echo "  Missing: design.md" >&2
        [ ! -f "$PROJECT_PATH/tasks.md" ] && echo "  Missing: tasks.md" >&2
    fi

    # Return active project
    echo "$ACTIVE_PROJECT"
    exit 0
}

# Run if executed directly
if [ "${BASH_SOURCE[0]}" = "${0}" ]; then
    main "$@"
fi