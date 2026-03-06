# Session Logger

A simple bash script that captures and displays git diff information from your coding sessions, allowing you to showcase your work in your LinkedIn featured section or anywhere else.

## Features

- 📝 **Session Tracking**: Start and end coding sessions to track your work
- 📊 **Git Diff Capture**: Automatically captures git diff information when you end a session
- 🎨 **Readable Notes**: Formats session information into a clean markdown file
- 🌐 **Static HTML**: Generates a static HTML version of your notes for easy sharing
- 🚀 **Easy Access**: Simple command-line interface for quick use
- 💾 **Portable**: Works in any git repository across different environments

## Installation

1. Clone or download this repository
2. Navigate to the `session-logger` directory
3. Run the installation script:

```bash
cd session-logger
chmod +x install.sh
./install.sh
```

The installation will:
- Make the script executable
- Create a `.session-logger` directory in your home folder to store notes
- Create a symlink in `~/bin` for easy access
- Add `~/bin` to your PATH if it's not already there

## Usage

### Start a new session

```bash
session-logger start
```

### End a session and update notes

```bash
session-logger end
```

This will capture the git diff from your current repository (if you're in one) and add it to your session notes.

### Display session notes

```bash
session-logger show
```

This will display your session notes in the terminal.

### Serve notes as static HTML

```bash
session-logger serve
```

This will serve your notes as a static HTML page on port 8000. You can access it at `http://localhost:8000/session-notes.html`.

### Show help

```bash
session-logger help
```

## File Locations

- **Notes File**: `~/.session-logger/session-notes.md` - Markdown version of your session notes
- **HTML File**: `~/.session-logger/session-notes.html` - Static HTML version of your notes
- **Script**: `~/.session-logger/session-logger.sh` - Main script file
- **Symlink**: `~/bin/session-logger` - Symlink to the script for easy access

## Sharing Your Notes on LinkedIn

### Option 1: Host on GitHub Pages

1. Create a new public repository on GitHub
2. Copy your `session-notes.html` file to the repository
3. Enable GitHub Pages in the repository settings
4. Add a link to your GitHub Pages site in your LinkedIn featured section

### Option 2: Host on a Personal Website

1. Upload your `session-notes.html` file to your personal website
2. Add a link to the file in your LinkedIn featured section

### Option 3: Share as an Image

1. Take a screenshot of your session notes
2. Upload the screenshot to your LinkedIn featured section

## Customization

You can customize the appearance of your HTML notes by modifying the CSS styles in the `generate_html` function of `session-logger.sh`.

## Requirements

- Git (required for capturing diff information)
- Python (for serving HTML files)
- Pandoc (optional, for enhanced markdown-to-HTML conversion)

## Troubleshooting

### Script not found

If you get an error like "command not found" when trying to run `session-logger`, try:
1. Restarting your terminal
2. Running `source ~/.bashrc` or `source ~/.zshrc`
3. Verifying that `~/bin` is in your PATH

### No changes captured

If no changes are being captured when you end a session:
1. Verify that you're in a git repository
2. Check that you have uncommitted changes
3. Make sure you started the session with `session-logger start`

## License

MIT License - feel free to use this tool for your own purposes.