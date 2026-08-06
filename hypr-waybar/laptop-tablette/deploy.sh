#!/bin/bash

# ============================================================
# Hyprland + Waybar Deployment Script with Symlinks
# ============================================================
# Creates symlinks to repo files AND dependencies from base repo
# 
# USAGE:
#   ./deploy.sh [OPTIONS]
#
# OPTIONS:
#   --repo-path PATH              Path to env-config/hypr-waybar/laptop-tablette
#   --user-home PATH              Path to target user home directory
#   --debian-hyprland PATH        Path to Debian-Hyprland repository
#   -h, --help                    Show this help message
#
# ENVIRONMENT VARIABLES (used as fallback if options not provided):
#   REPO_PATH                     (default: current directory)
#   USER_HOME                     (default: $HOME)
#   DEBIAN_HYPRLAND               (no default - must be set)
#
# EXAMPLES:
#   ./deploy.sh --help
#
#   ./deploy.sh \
#     --repo-path /path/to/env-config/hypr-waybar/laptop-tablette \
#     --user-home /home/username \
#     --debian-hyprland /path/to/Debian-Hyprland
#
#   export DEBIAN_HYPRLAND=/path/to/Debian-Hyprland
#   ./deploy.sh --repo-path /path/to/env-config/hypr-waybar/laptop-tablette
#
# ============================================================

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Default values
REPO_PATH="${REPO_PATH:-.}"
USER_HOME="${USER_HOME:-$HOME}"
DEBIAN_HYPRLAND="${DEBIAN_HYPRLAND}"

# Functions
print_header() {
    printf "${BLUE}====================================%s${NC}\n" ""
    printf "${BLUE}%s${NC}\n" "$1"
    printf "${BLUE}====================================%s${NC}\n" ""
}

print_success() {
    printf "${GREEN}✓ %s${NC}\n" "$1"
}

print_warning() {
    printf "${YELLOW}⚠ %s${NC}\n" "$1"
}

print_error() {
    printf "${RED}✗ %s${NC}\n" "$1"
}

print_info() {
    printf "${BLUE}ℹ %s${NC}\n" "$1"
}

show_help() {
    cat << 'HELP'

Hyprland + Waybar Deployment Script
====================================

USAGE:
  ./deploy.sh [OPTIONS]

OPTIONS:
  --repo-path PATH              Path to env-config/hypr-waybar/laptop-tablette
  --user-home PATH              Path to target user home directory  
  --debian-hyprland PATH        Path to Debian-Hyprland repository
  -h, --help                    Show this help message

ENVIRONMENT VARIABLES (fallback if options not provided):
  REPO_PATH                     (default: current directory)
  USER_HOME                     (default: $HOME)
  DEBIAN_HYPRLAND               (no default - must be set via option or env var)

EXAMPLES:

  1. Show this help:
     ./deploy.sh --help

  2. Full command with all options:
     ./deploy.sh \
       --repo-path /path/to/env-config/hypr-waybar/laptop-tablette \
       --user-home /home/username \
       --debian-hyprland /path/to/Debian-Hyprland

  3. Using environment variables + override repo path:
     export DEBIAN_HYPRLAND=/path/to/Debian-Hyprland
     export USER_HOME=/home/username
     ./deploy.sh --repo-path /path/to/env-config/hypr-waybar/laptop-tablette

  4. Using only environment variables:
     export REPO_PATH=/path/to/env-config/hypr-waybar/laptop-tablette
     export USER_HOME=/home/username
     export DEBIAN_HYPRLAND=/path/to/Debian-Hyprland
     ./deploy.sh

WHAT THIS SCRIPT DOES:
  - Links waybar configs and modules from the repository
  - Links tablet-specific styles and scripts
  - Links Debian-Hyprland base dependencies (gtk, xfce4, etc.)
  - Creates backups of existing configs before overwriting
  - Uses symlinks (not copies) so changes in repos are auto-synced

PREREQUISITES:
  - Debian-Hyprland repository cloned locally
  - env-config/hypr-waybar/laptop-tablette repository cloned
  - Target user home directory exists

HELP
    exit 0
}

backup_file() {
    local file=$1
    if [ -e "$file" ] && [ ! -L "$file" ]; then
        local backup="${file}.backup.$(date +%Y%m%d_%H%M%S)"
        mv "$file" "$backup"
        print_warning "Backed up to: $backup"
    fi
}

create_symlink() {
    local source=$1
    local target=$2
    local optional=${3:-false}
    
    if [ ! -e "$source" ]; then
        if [ "$optional" = "true" ]; then
            print_warning "Optional source not found: $source"
            return 0
        else
            print_error "Source not found: $source"
            return 1
        fi
    fi
    
    if [ -e "$target" ] && [ ! -L "$target" ]; then
        backup_file "$target"
    elif [ -L "$target" ]; then
        rm -f "$target"
    fi
    
    ln -sf "$source" "$target"
    print_success "Linked: $(basename $target)"
}

# ============================================================
# PARSE COMMAND LINE OPTIONS
# ============================================================

while [[ $# -gt 0 ]]; do
    case $1 in
        -h|--help)
            show_help
            ;;
        --repo-path)
            REPO_PATH="$2"
            shift 2
            ;;
        --user-home)
            USER_HOME="$2"
            shift 2
            ;;
        --debian-hyprland)
            DEBIAN_HYPRLAND="$2"
            shift 2
            ;;
        *)
            print_error "Unknown option: $1"
            printf "Use --help for usage information\n"
            exit 1
            ;;
    esac
done

# ============================================================
# VALIDATE PATHS
# ============================================================
print_header "Hyprland + Waybar Deployment"

# Resolve absolute paths
REPO_PATH="$( cd "$REPO_PATH" 2>/dev/null && pwd )" || {
    print_error "REPO_PATH does not exist: $REPO_PATH"
    exit 1
}

USER_HOME="$( cd "$USER_HOME" 2>/dev/null && pwd )" || {
    print_error "USER_HOME does not exist: $USER_HOME"
    exit 1
}

if [ -z "$DEBIAN_HYPRLAND" ]; then
    print_error "DEBIAN_HYPRLAND path not set!"
    printf "\n"
    printf "Provide it via option or environment variable:\n"
    printf "  ./deploy.sh --debian-hyprland /path/to/Debian-Hyprland\n"
    printf "  OR\n"
    printf "  export DEBIAN_HYPRLAND=/path/to/Debian-Hyprland\n"
    printf "  ./deploy.sh\n"
    printf "\n"
    printf "Use --help for more information\n"
    exit 1
fi

DEBIAN_HYPRLAND="$( cd "$DEBIAN_HYPRLAND" 2>/dev/null && pwd )" || {
    print_error "DEBIAN_HYPRLAND does not exist: $DEBIAN_HYPRLAND"
    exit 1
}

USERNAME=$(basename "$USER_HOME")

printf "\n"
printf "${YELLOW}Configuration:${NC}\n"
printf "  REPO_PATH:        %s\n" "$REPO_PATH"
printf "  USER_HOME:        %s (%s)\n" "$USER_HOME" "$USERNAME"
printf "  DEBIAN_HYPRLAND:  %s\n" "$DEBIAN_HYPRLAND"
printf "\n"

# Verify repo
if [ ! -d "$REPO_PATH/waybar" ] || [ ! -d "$REPO_PATH/bin" ]; then
    print_error "Invalid repo structure at: $REPO_PATH"
    printf "Expected: waybar/ and bin/ subdirectories\n"
    exit 1
fi
print_success "Repo structure verified"

# Verify Debian-Hyprland
if [ ! -d "$DEBIAN_HYPRLAND" ]; then
    print_error "Debian-Hyprland not found: $DEBIAN_HYPRLAND"
    exit 1
fi

if [ ! -d "$DEBIAN_HYPRLAND/assets" ]; then
    print_warning "Debian-Hyprland assets not found - some configs will be skipped"
fi

print_success "All paths verified"
printf "\n"

# Confirmation
read -p "Deploy to $USERNAME? (y/n) " -n 1 -r
printf "\n"
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    print_error "Deployment cancelled"
    exit 1
fi

# ============================================================
# DEPLOYMENT
# ============================================================

print_header "Step 1: Create directories"
mkdir -p "$USER_HOME/.config/waybar/style"
mkdir -p "$USER_HOME/.config/gtk-3.0"
mkdir -p "$USER_HOME/.config/xfce4"
mkdir -p "$USER_HOME/bin"
print_success "Directories created"

print_header "Step 2: Link Debian-Hyprland dependencies"

if [ -d "$DEBIAN_HYPRLAND/assets/gtk-3.0" ]; then
    print_info "GTK-3.0 theme:"
    for file in "$DEBIAN_HYPRLAND/assets/gtk-3.0"/*; do
        filename=$(basename "$file")
        create_symlink "$file" "$USER_HOME/.config/gtk-3.0/$filename" "true"
    done
fi

if [ -d "$DEBIAN_HYPRLAND/assets/xfce4" ]; then
    print_info "Xfce4 configs:"
    for dir in "$DEBIAN_HYPRLAND/assets/xfce4"/*; do
        if [ -d "$dir" ]; then
            dirname=$(basename "$dir")
            mkdir -p "$USER_HOME/.config/xfce4/$dirname"
            for file in "$dir"/*; do
                filename=$(basename "$file")
                create_symlink "$file" "$USER_HOME/.config/xfce4/$dirname/$filename" "true"
            done
        fi
    done
fi

if [ -d "$DEBIAN_HYPRLAND/assets/Thunar" ]; then
    print_info "Thunar:"
    mkdir -p "$USER_HOME/.config/Thunar"
    for file in "$DEBIAN_HYPRLAND/assets/Thunar"/*; do
        filename=$(basename "$file")
        create_symlink "$file" "$USER_HOME/.config/Thunar/$filename" "true"
    done
fi

if [ -f "$DEBIAN_HYPRLAND/assets/fastfetch/config.jsonc" ]; then
    print_info "Fastfetch:"
    mkdir -p "$USER_HOME/.config/fastfetch"
    create_symlink "$DEBIAN_HYPRLAND/assets/fastfetch/config.jsonc" "$USER_HOME/.config/fastfetch/config.jsonc" "true"
fi

print_header "Step 3: Link laptop-tablette configs"
create_symlink "$REPO_PATH/config/config" "$USER_HOME/.config/waybar/config"
create_symlink "$REPO_PATH/config/config-tablet" "$USER_HOME/.config/waybar/config-tablet"
create_symlink "$REPO_PATH/config/config-tablet-top" "$USER_HOME/.config/waybar/config-tablet-top"
create_symlink "$REPO_PATH/config/config-tablet-bot" "$USER_HOME/.config/waybar/config-tablet-bot"

print_header "Step 4: Link waybar modules"
create_symlink "$REPO_PATH/waybar/modules/Modules" "$USER_HOME/.config/waybar/Modules"
create_symlink "$REPO_PATH/waybar/modules/ModulesTablet" "$USER_HOME/.config/waybar/ModulesTablet"
create_symlink "$REPO_PATH/waybar/modules/ModulesWorkspaces" "$USER_HOME/.config/waybar/ModulesWorkspaces"
create_symlink "$REPO_PATH/waybar/modules/ModulesCustom" "$USER_HOME/.config/waybar/ModulesCustom"
create_symlink "$REPO_PATH/waybar/modules/ModulesGroups" "$USER_HOME/.config/waybar/ModulesGroups"
if [ -f "$REPO_PATH/waybar/modules/UserModules" ]; then
    create_symlink "$REPO_PATH/waybar/modules/UserModules" "$USER_HOME/.config/waybar/UserModules"
fi

print_header "Step 5: Link waybar styles"
create_symlink "$REPO_PATH/waybar/style/tablet.css" "$USER_HOME/.config/waybar/style/tablet.css"

for css in "$REPO_PATH/waybar/style/"*.css; do
    if [ -f "$css" ]; then
        filename=$(basename "$css")
        create_symlink "$css" "$USER_HOME/.config/waybar/style/$filename" "true"
    fi
done

print_header "Step 6: Link scripts"
create_symlink "$REPO_PATH/bin/tablet_util.sh" "$USER_HOME/bin/tablet_util.sh"
chmod +x "$REPO_PATH/bin/tablet_util.sh"

print_header "Step 7: Link configs"
create_symlink "$REPO_PATH/config/watch_tablet.yml" "$USER_HOME/.config/watch_tablet.yml"

if [ -f "$REPO_PATH/hypr/wallust/wallust-hyprland.conf" ]; then
    mkdir -p "$USER_HOME/.config/hypr/wallust"
    create_symlink "$REPO_PATH/hypr/wallust/wallust-hyprland.conf" "$USER_HOME/.config/hypr/wallust/wallust-hyprland.conf"
fi

# ============================================================
# COMPLETE
# ============================================================
print_header "✓ Deployment Complete!"
printf "\n"
printf "${GREEN}Files linked to:${NC}\n"
printf "  Repo:              %s\n" "$REPO_PATH"
printf "  Dependencies:      %s/assets\n" "$DEBIAN_HYPRLAND"
printf "\n"
printf "Single source of truth - all changes sync automatically!\n"
printf "\n"
