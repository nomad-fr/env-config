#!/bin/bash

# ============================================================
# Hyprland + Waybar Deployment Script with Symlinks
# ============================================================
# Creates symlinks to repo files AND dependencies from base repo
# 
# CONFIGURATION - Set these paths before running:
# ============================================================

# Path to env-config/hypr-waybar/laptop-tablette repo
REPO_PATH="${REPO_PATH:-.}"

# Path to user home directory
USER_HOME="${USER_HOME:-$HOME}"

# Path to Debian-Hyprland base repository
DEBIAN_HYPRLAND="${DEBIAN_HYPRLAND}"

# ============================================================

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

print_info() {
    echo -e "${BLUE}ℹ $1${NC}"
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
# VALIDATE PATHS
# ============================================================
print_header "Hyprland + Waybar Deployment"

# Resolve absolute paths
REPO_PATH="$( cd "$REPO_PATH" && pwd )"
USER_HOME="$( cd "$USER_HOME" && pwd )"

if [ -z "$DEBIAN_HYPRLAND" ]; then
    print_error "DEBIAN_HYPRLAND path not set!"
    echo ""
    echo "Set it before running:"
    echo "  export DEBIAN_HYPRLAND=/path/to/Debian-Hyprland"
    echo "  $0"
    echo ""
    echo "Or pass as environment variable:"
    echo "  DEBIAN_HYPRLAND=/path/to/Debian-Hyprland $0"
    exit 1
fi

DEBIAN_HYPRLAND="$( cd "$DEBIAN_HYPRLAND" && pwd )"

USERNAME=$(basename "$USER_HOME")

echo ""
echo -e "${YELLOW}Configuration:${NC}"
echo "  REPO_PATH:        $REPO_PATH"
echo "  USER_HOME:        $USER_HOME ($USERNAME)"
echo "  DEBIAN_HYPRLAND:  $DEBIAN_HYPRLAND"
echo ""

# Verify repo
if [ ! -d "$REPO_PATH/waybar" ] || [ ! -d "$REPO_PATH/bin" ]; then
    print_error "Invalid repo structure at: $REPO_PATH"
    exit 1
fi
print_success "Repo structure verified"

# Verify user home
if [ ! -d "$USER_HOME" ]; then
    print_error "User home not found: $USER_HOME"
    exit 1
fi

# Verify Debian-Hyprland
if [ ! -d "$DEBIAN_HYPRLAND" ]; then
    print_error "Debian-Hyprland not found: $DEBIAN_HYPRLAND"
    exit 1
fi

if [ ! -d "$DEBIAN_HYPRLAND/assets" ]; then
    print_warning "Debian-Hyprland assets not found - some configs will be skipped"
fi

print_success "All paths verified"
echo ""

# Confirmation
read -p "Deploy to $USERNAME? (y/n) " -n 1 -r
echo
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
echo ""
echo -e "${GREEN}Files linked to:${NC}"
echo "  Repo:              $REPO_PATH"
echo "  Dependencies:      $DEBIAN_HYPRLAND/assets"
echo ""
echo "Single source of truth - all changes sync automatically!"
echo ""
