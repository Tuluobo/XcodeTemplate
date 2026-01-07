#!/bin/bash

# =============================================================================
# Xcode Template Setup Script
# Modifies template project information (name, author, date, bundle ID)
# =============================================================================

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Default values
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
OLD_NAME="XcodeTemplate"
TODAY=$(date +"%Y/%m/%d")

# Variables to be set
PROJECT_NAME=""
AUTHOR=""
BUNDLE_ID=""

# =============================================================================
# Helper Functions
# =============================================================================

print_header() {
    echo -e "${BLUE}"
    echo "╔════════════════════════════════════════════════════════════╗"
    echo "║           Xcode Template Setup Script                      ║"
    echo "╚════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

print_info() {
    echo -e "${BLUE}ℹ $1${NC}"
}

show_help() {
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Modify Xcode template project information."
    echo ""
    echo "Options:"
    echo "  -n, --name <name>        Project name (required, replaces 'XcodeTemplate')"
    echo "  -a, --author <author>    Author name (optional, defaults to current username)"
    echo "  -b, --bundle-id <id>     Bundle ID (optional, defaults to 'example.<name>')"
    echo "  -h, --help               Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0 -n MyApp"
    echo "  $0 -n MyApp -a \"John Doe\" -b \"com.example.myapp\""
    echo "  $0  # Interactive mode"
    echo ""
}

get_default_author() {
    # Try git config first, fall back to whoami
    local git_author
    git_author=$(git config user.name 2>/dev/null || true)
    if [[ -n "$git_author" ]]; then
        echo "$git_author"
    else
        whoami
    fi
}

# =============================================================================
# Argument Parsing
# =============================================================================

parse_args() {
    while [[ $# -gt 0 ]]; do
        case $1 in
            -n|--name)
                PROJECT_NAME="$2"
                shift 2
                ;;
            -a|--author)
                AUTHOR="$2"
                shift 2
                ;;
            -b|--bundle-id)
                BUNDLE_ID="$2"
                shift 2
                ;;
            -h|--help)
                show_help
                exit 0
                ;;
            *)
                print_error "Unknown option: $1"
                show_help
                exit 1
                ;;
        esac
    done
}

# =============================================================================
# Interactive Mode
# =============================================================================

interactive_mode() {
    print_header
    echo "No arguments provided. Entering interactive mode..."
    echo ""

    # Project name (required)
    while [[ -z "$PROJECT_NAME" ]]; do
        read -rp "$(echo -e "${BLUE}?${NC}") Project name (required): " PROJECT_NAME
        if [[ -z "$PROJECT_NAME" ]]; then
            print_error "Project name is required."
        fi
    done

    # Author (optional)
    local default_author
    default_author=$(get_default_author)
    read -rp "$(echo -e "${BLUE}?${NC}") Author name [${default_author}]: " input_author
    AUTHOR="${input_author:-$default_author}"

    # Bundle ID (optional)
    local default_bundle_id="example.${PROJECT_NAME}"
    read -rp "$(echo -e "${BLUE}?${NC}") Bundle ID [${default_bundle_id}]: " input_bundle_id
    BUNDLE_ID="${input_bundle_id:-$default_bundle_id}"

    echo ""
}

# =============================================================================
# Validation
# =============================================================================

validate_inputs() {
    if [[ -z "$PROJECT_NAME" ]]; then
        print_error "Project name is required. Use -n or --name to specify."
        show_help
        exit 1
    fi

    # Set defaults if not provided
    if [[ -z "$AUTHOR" ]]; then
        AUTHOR=$(get_default_author)
    fi

    if [[ -z "$BUNDLE_ID" ]]; then
        BUNDLE_ID="example.${PROJECT_NAME}"
    fi
}

confirm_settings() {
    echo -e "${BLUE}┌─────────────────────────────────────────────────────────────┐${NC}"
    echo -e "${BLUE}│${NC} Configuration Summary                                       ${BLUE}│${NC}"
    echo -e "${BLUE}├─────────────────────────────────────────────────────────────┤${NC}"
    echo -e "${BLUE}│${NC}  Project Name:  ${GREEN}${PROJECT_NAME}${NC}"
    echo -e "${BLUE}│${NC}  Author:        ${GREEN}${AUTHOR}${NC}"
    echo -e "${BLUE}│${NC}  Date:          ${GREEN}${TODAY}${NC}"
    echo -e "${BLUE}│${NC}  Bundle ID:     ${GREEN}${BUNDLE_ID}${NC}"
    echo -e "${BLUE}└─────────────────────────────────────────────────────────────┘${NC}"
    echo ""

    read -rp "$(echo -e "${YELLOW}?${NC}") Proceed with these settings? [Y/n]: " confirm
    if [[ "$confirm" =~ ^[Nn] ]]; then
        print_warning "Operation cancelled."
        exit 0
    fi
}

# =============================================================================
# File Operations
# =============================================================================

replace_in_files() {
    print_info "Replacing content in files..."

    # Replace in project.pbxproj
    if [[ -f "${SCRIPT_DIR}/${OLD_NAME}.xcodeproj/project.pbxproj" ]]; then
        sed -i '' "s/${OLD_NAME}/${PROJECT_NAME}/g" "${SCRIPT_DIR}/${OLD_NAME}.xcodeproj/project.pbxproj"
        sed -i '' "s/example\.${PROJECT_NAME}/${BUNDLE_ID}/g" "${SCRIPT_DIR}/${OLD_NAME}.xcodeproj/project.pbxproj"
        print_success "Updated project.pbxproj"
    fi

    # Replace in Swift files (author and date in header comments)
    local swift_files
    swift_files=$(find "${SCRIPT_DIR}/${OLD_NAME}" -name "*.swift" 2>/dev/null || true)
    
    for file in $swift_files; do
        if [[ -f "$file" ]]; then
            # Replace <Author> placeholder
            sed -i '' "s|<Author>|${AUTHOR}|g" "$file"
            # Replace <Date> placeholder (using | delimiter to avoid conflict with / in date)
            sed -i '' "s|<Date>|${TODAY}|g" "$file"
            # Replace project name in comments
            sed -i '' "s|//  ${OLD_NAME}|//  ${PROJECT_NAME}|g" "$file"
            print_success "Updated $(basename "$file")"
        fi
    done

    # Replace in Modules Swift files (author and date in header comments)
    if [[ -d "${SCRIPT_DIR}/Modules" ]]; then
        local module_swift_files
        module_swift_files=$(find "${SCRIPT_DIR}/Modules" -name "*.swift" 2>/dev/null || true)
        
        for file in $module_swift_files; do
            if [[ -f "$file" ]]; then
                # Replace <Author> placeholder
                sed -i '' "s|<Author>|${AUTHOR}|g" "$file"
                # Replace <Date> placeholder
                sed -i '' "s|<Date>|${TODAY}|g" "$file"
                print_success "Updated Modules/$(basename "$file")"
            fi
        done
    fi
}

rename_files_and_dirs() {
    print_info "Renaming files and directories..."

    # Rename entitlements file
    local old_entitlements="${SCRIPT_DIR}/${OLD_NAME}/Supporting Files/${OLD_NAME}.entitlements"
    local new_entitlements="${SCRIPT_DIR}/${OLD_NAME}/Supporting Files/${PROJECT_NAME}.entitlements"
    if [[ -f "$old_entitlements" ]]; then
        mv "$old_entitlements" "$new_entitlements"
        print_success "Renamed ${OLD_NAME}.entitlements → ${PROJECT_NAME}.entitlements"
    fi

    # Rename main source directory
    local old_source_dir="${SCRIPT_DIR}/${OLD_NAME}"
    local new_source_dir="${SCRIPT_DIR}/${PROJECT_NAME}"
    if [[ -d "$old_source_dir" ]]; then
        mv "$old_source_dir" "$new_source_dir"
        print_success "Renamed ${OLD_NAME}/ → ${PROJECT_NAME}/"
    fi

    # Rename xcodeproj directory
    local old_xcodeproj="${SCRIPT_DIR}/${OLD_NAME}.xcodeproj"
    local new_xcodeproj="${SCRIPT_DIR}/${PROJECT_NAME}.xcodeproj"
    if [[ -d "$old_xcodeproj" ]]; then
        mv "$old_xcodeproj" "$new_xcodeproj"
        print_success "Renamed ${OLD_NAME}.xcodeproj → ${PROJECT_NAME}.xcodeproj"
    fi
}

update_readme() {
    # Update README.md if it exists
    # Strategy: Do global replace first, then restore things that should not change
    if [[ -f "${SCRIPT_DIR}/README.md" ]]; then
        # Step 1: Global replace all occurrences of OLD_NAME
        sed -i '' "s/${OLD_NAME}/${PROJECT_NAME}/g" "${SCRIPT_DIR}/README.md"
        
        # Step 2: Restore git clone URL (should keep original template repo URL)
        # Matches pattern like: Tuluobo/ProjectName.git -> Tuluobo/XcodeTemplate.git
        sed -i '' "s|Tuluobo/${PROJECT_NAME}\\.git|Tuluobo/${OLD_NAME}.git|g" "${SCRIPT_DIR}/README.md"
        
        print_success "Updated README.md"
    fi
}

update_agents() {
    # Update AGENTS.md if it exists
    if [[ -f "${SCRIPT_DIR}/AGENTS.md" ]]; then
        # Global replace all occurrences of OLD_NAME
        sed -i '' "s/${OLD_NAME}/${PROJECT_NAME}/g" "${SCRIPT_DIR}/AGENTS.md"
        
        print_success "Updated AGENTS.md"
    fi
}

cleanup() {
    # Remove this setup script after completion (optional)
    print_info "Setup complete!"
    echo ""
    read -rp "$(echo -e "${YELLOW}?${NC}") Remove this setup script? [y/N]: " remove_script
    if [[ "$remove_script" =~ ^[Yy] ]]; then
        rm -f "$0"
        print_success "Setup script removed."
    fi
}

# =============================================================================
# Main
# =============================================================================

main() {
    # Check if running from the correct directory
    if [[ ! -d "${SCRIPT_DIR}/${OLD_NAME}" ]] || [[ ! -d "${SCRIPT_DIR}/${OLD_NAME}.xcodeproj" ]]; then
        print_error "This script must be run from the XcodeTemplate project root directory."
        print_error "Expected to find '${OLD_NAME}/' and '${OLD_NAME}.xcodeproj/' directories."
        exit 1
    fi

    # Parse command line arguments
    parse_args "$@"

    # If no project name provided, enter interactive mode
    if [[ -z "$PROJECT_NAME" ]]; then
        interactive_mode
    else
        print_header
    fi

    # Validate and set defaults
    validate_inputs

    # Show confirmation
    confirm_settings

    echo ""

    # Perform replacements and renames
    replace_in_files
    rename_files_and_dirs
    update_readme
    update_agents

    echo ""
    echo -e "${GREEN}╔════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║           Setup Complete! 🎉                               ║${NC}"
    echo -e "${GREEN}╚════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "Your project '${GREEN}${PROJECT_NAME}${NC}' is ready!"
    echo -e "Open it with: ${BLUE}open ${PROJECT_NAME}.xcodeproj${NC}"
    echo ""

    cleanup
}

main "$@"
