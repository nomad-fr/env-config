#!/bin/bash

# Deployment script for Hyprland + Waybar laptop/tablette configuration
# Creates symlinks to repo files instead of copying
# Usage: ./deploy.sh [USER_HOME]

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Functions
print_header() {
    echo -e "${BLUE}====================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}====================================${NC}"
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
    
    if [ ! -e "$source" ]; then
        print_error "Source not found: $source"
        return 1
    fi
    
    # Remove existing file/link if not a symlink
    if [ -e "$target" ] && [ ! -L "$target" ]; then
        backup_file "$target"
    elif [ -L "$target" ]; then
        rm -f "$target"
    fi
    
    # Create symlink
    ln -sf "$source" "$target"
    print_success "Linked: $(basename $target) → $source"
}

# Get user home
if [ -z "$1" ]; then
    USER_HOME="$HOME"
    USERNAME="$USER"
else
    USER_HOME="$1"
    USERNAME=$(basename "$USER_HOME")
fi

print_header "Hyprland + Waybar Deployment Script (Symlinks)"
echo "Target user: ${YELLOW}$USERNAME${NC}"
echo "Home: ${YELLOW}$USER_HOME${NC}"
echo ""

# Confirm
read -p "Continue deployment? (y/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    print_error "Deployment cancelled"
    exit 1
fi

# Get script directory (absolute path)
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

print_header "Step 1: Verify paths"
echo "Repo: ${YELLOW}$SCRIPT_DIR${NC}"
if [ ! -d "$SCRIPT_DIR/waybar" ] || [ ! -d "$SCRIPT_DIR/bin" ]; then
    print_error "Invalid repo structure!"
    exit 1
fi
print_success "Repo structure verified"

print_header "Step 2: Create .config directories"
mkdir -p "$USER_HOME/.config/waybar/style"
mkdir -p "$USER_HOME/bin"
print_success "Directories created"

print_header "Step 3: Create symlinks for Waybar configs"
create_symlink "$SCRIPT_DIR/config/config" "$USER_HOME/.config/waybar/config"
create_symlink "$SCRIPT_DIR/config/config-tablet" "$USER_HOME/.config/waybar/config-tablet"
create_symlink "$SCRIPT_DIR/config/config-tablet-top" "$USER_HOME/.config/waybar/config-tablet-top"
create_symlink "$SCRIPT_DIR/config/config-tablet-bot" "$USER_HOME/.config/waybar/config-tablet-bot"

print_header "Step 4: Create symlinks for Waybar modules"
create_symlink "$SCRIPT_DIR/waybar/modules/Modules" "$USER_HOME/.config/waybar/Modules"
create_symlink "$SCRIPT_DIR/waybar/modules/ModulesTablet" "$USER_HOME/.config/waybar/ModulesTablet"
create_symlink "$SCRIPT_DIR/waybar/modules/ModulesWorkspaces" "$USER_HOME/.config/waybar/ModulesWorkspaces"
create_symlink "$SCRIPT_DIR/waybar/modules/ModulesCustom" "$USER_HOME/.config/waybar/ModulesCustom"
create_symlink "$SCRIPT_DIR/waybar/modules/ModulesGroups" "$USER_HOME/.config/waybar/ModulesGroups"
if [ -f "$SCRIPT_DIR/waybar/modules/UserModules" ]; then
    create_symlink "$SCRIPT_DIR/waybar/modules/UserModules" "$USER_HOME/.config/waybar/UserModules"
fi

print_header "Step 5: Create symlinks for Waybar styles"
create_symlink "$SCRIPT_DIR/waybar/style/tablet.css" "$USER_HOME/.config/waybar/style/tablet.css"
# Symlink all available CSS files
for css in "$SCRIPT_DIR/waybar/style/"*.css; do
    if [ -f "$css" ]; then
        filename=$(basename "$css")
        create_symlink "$css" "$USER_HOME/.config/waybar/style/$filename"
    fi
done

print_header "Step 6: Create symlinks for scripts"
create_symlink "$SCRIPT_DIR/bin/tablet_util.sh" "$USER_HOME/bin/tablet_util.sh"
chmod +x "$SCRIPT_DIR/bin/tablet_util.sh"

print_header "Step 7: Create symlink for watch_tablet config"
create_symlink "$SCRIPT_DIR/config/watch_tablet.yml" "$USER_HOME/.config/watch_tablet.yml"

print_header "Step 8: Create symlink for Hyprland wallust (if exists)"
if [ -f "$SCRIPT_DIR/hypr/wallust/wallust-hyprland.conf" ]; then
    mkdir -p "$USER_HOME/.config/hypr/wallust"
    backup_file "$USER_HOME/.config/hypr/wallust/wallust-hyprland.conf"
    create_symlink "$SCRIPT_DIR/hypr/wallust/wallust-hyprland.conf" "$USER_HOME/.config/hypr/wallust/wallust-hyprland.conf"
fi

print_header "✓ Deployment Complete!"
echo ""
echo "All files are now linked to the repo:"
echo "  ${YELLOW}$SCRIPT_DIR${NC}"
echo ""
echo "Changes to the repo will be reflected immediately!"
echo ""
echo "Next steps:"
echo "1. Sync Debian-Hyprland base to ~/.config/hypr/"
echo "2. Copy missing base files if needed"
echo "3. Restart Hyprland or reload configuration"
echo "4. Start watch_tablet daemon:"
echo "   ${YELLOW}ruby /home/nomad/bin/watch_tablet${NC}"
echo ""
