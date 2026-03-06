#!/bin/bash

# Session Logger Installation Script

SCRIPT_NAME="session-logger.sh"
TARGET_DIR="${HOME}/.session-logger"
BIN_DIR="${HOME}/bin"

# Check if script exists
if [ ! -f "$SCRIPT_NAME" ]; then
    echo "Error: $SCRIPT_NAME not found in current directory"
    exit 1
fi

# Make script executable
chmod +x "$SCRIPT_NAME"

# Create target directory if it doesn't exist
mkdir -p "$TARGET_DIR"
mkdir -p "$BIN_DIR"

# Copy script to target directory
cp "$SCRIPT_NAME" "$TARGET_DIR/session-logger.sh"

# Create symlink in user's bin directory for easy access
ln -sf "$TARGET_DIR/session-logger.sh" "$BIN_DIR/session-logger"

# Add bin directory to PATH if not already there
if [ -f "$HOME/.bashrc" ] && ! grep -q 'export PATH="$HOME/bin:$PATH"' "$HOME/.bashrc"; then
    echo 'export PATH="$HOME/bin:$PATH"' >> "$HOME/.bashrc"
    echo "Added $HOME/bin to PATH in .bashrc"
fi

if [ -f "$HOME/.zshrc" ] && ! grep -q 'export PATH="$HOME/bin:$PATH"' "$HOME/.zshrc"; then
    echo 'export PATH="$HOME/bin:$PATH"' >> "$HOME/.zshrc"
    echo "Added $HOME/bin to PATH in .zshrc"
fi

echo "Session Logger installed successfully!"
echo "===================================="
echo "To use, run: session-logger [command]"
echo ""
echo "Commands:"
echo "  session-logger start    - Start a new coding session"
echo "  session-logger end      - End current session and update notes"
echo "  session-logger show     - Display current session notes"
echo "  session-logger serve    - Serve notes as static HTML (port 8000)"
echo "  session-logger help     - Show help message"
echo ""
echo "Notes will be stored in: $TARGET_DIR/session-notes.md"
echo "HTML version will be in: $TARGET_DIR/session-notes.html"
echo ""
echo "If you're using bash or zsh, you may need to run 'source ~/.bashrc' or 'source ~/.zshrc' to update your PATH."