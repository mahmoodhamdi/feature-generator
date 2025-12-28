#!/bin/bash
# Flutter Feature Generator - macOS/Linux Installation Script
# ============================================================

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

echo ""
echo -e "${CYAN}========================================"
echo " Flutter Feature Generator Installer"
echo -e "========================================${NC}"
echo ""

# Check if Dart is installed
if ! command -v dart &> /dev/null; then
    echo -e "${RED}[ERROR] Dart SDK not found!${NC}"
    echo "Please install Flutter/Dart first."
    echo "Download from: https://flutter.dev"
    exit 1
fi

echo -e "${GREEN}[1/4]${NC} Checking Dart version..."
dart --version
echo ""

# Get script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
echo -e "${GREEN}[2/4]${NC} Tool directory: $SCRIPT_DIR"
echo ""

# Install dependencies
echo -e "${GREEN}[3/4]${NC} Installing dependencies..."
cd "$SCRIPT_DIR"
dart pub get
echo ""

# Activate globally
echo -e "${GREEN}[4/4]${NC} Activating globally..."
dart pub global activate --source path "$SCRIPT_DIR"

# Check if pub cache bin is in PATH
PUB_CACHE_BIN="$HOME/.pub-cache/bin"
if [[ ":$PATH:" != *":$PUB_CACHE_BIN:"* ]]; then
    echo ""
    echo -e "${YELLOW}[WARNING] Pub cache bin not in PATH${NC}"
    echo ""
    echo "Add this line to your ~/.bashrc, ~/.zshrc, or ~/.profile:"
    echo ""
    echo -e "  ${CYAN}export PATH=\"\$PATH:\$HOME/.pub-cache/bin\"${NC}"
    echo ""
    echo "Then run: source ~/.bashrc (or restart your terminal)"
    echo ""
fi

echo ""
echo -e "${GREEN}========================================"
echo " Installation Complete!"
echo -e "========================================${NC}"
echo ""
echo "You can now use 'fgen' from anywhere:"
echo ""
echo "  fgen user_profile"
echo "  fgen product --pagination"
echo "  fgen -i  (interactive mode)"
echo ""
echo "For help: fgen --help"
echo ""

# Test the installation
echo "Testing installation..."
if command -v fgen &> /dev/null; then
    fgen --version
else
    echo -e "${YELLOW}Note: You may need to restart your terminal or update your PATH.${NC}"
fi
echo ""
