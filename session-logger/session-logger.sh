#!/bin/bash

# Session Logger - Capture and display git diff information from your coding sessions
# Author: Your Name
# Version: 1.0.0

# Configuration
LOG_DIR="${HOME}/.session-logger"
NOTES_FILE="${LOG_DIR}/session-notes.md"
HTML_FILE="${LOG_DIR}/session-notes.html"

# Ensure log directory exists
mkdir -p "$LOG_DIR"

# Function to log messages
log_message() {
    echo "[$(date +"%Y-%m-%d %H:%M:%S")] $1"
}

# Function to display help
show_help() {
    cat << EOF
Session Logger - Capture and display git diff information from your coding sessions

Usage: session-logger [command]

Commands:
  start     Start a new coding session
  end       End current session and update notes
  show      Display current session notes
  serve     Serve notes as a static HTML page (on port 8000)
  help      Show this help message

EOF
}

# Function to start a new session
start_session() {
    # Create a timestamp file to track session start time
    echo "$(date +"%Y-%m-%d %H:%M:%S")" > "${LOG_DIR}/session-start.txt"
    
    log_message "Session started at $(cat "${LOG_DIR}/session-start.txt")"
}

# Function to end current session and update notes
end_session() {
    if [ ! -f "${LOG_DIR}/session-start.txt" ]; then
        log_message "No active session found. Start a session first with 'session-logger start'"
        return 1
    fi
    
    # Check if we're in a git repository
    if ! git rev-parse --is-inside-work-tree &> /dev/null; then
        log_message "Not in a git repository. Cannot capture changes."
        # Still allow ending the session without changes
        rm "${LOG_DIR}/session-start.txt"
        return 0
    fi
    
    # Get git diff
    GIT_DIFF=$(git diff)
    
    if [ -z "$GIT_DIFF" ]; then
        log_message "No changes detected in this session."
        rm "${LOG_DIR}/session-start.txt"
        return 0
    fi
    
    # Get session details
    SESSION_START=$(cat "${LOG_DIR}/session-start.txt")
    SESSION_END=$(date +"%Y-%m-%d %H:%M:%S")
    REPO_NAME=$(basename "$(git rev-parse --show-toplevel)")
    BRANCH=$(git rev-parse --abbrev-ref HEAD)
    
    # Create note entry
    NOTE_ENTRY="# Session: ${SESSION_START} to ${SESSION_END}
## Repository: ${REPO_NAME} (${BRANCH})

\`\`\`diff
${GIT_DIFF}
\`\`\`

---

"
    
    # Update notes file
    if [ ! -f "$NOTES_FILE" ]; then
        cat << EOF > "$NOTES_FILE"
# Session Notes

This file contains a log of your coding sessions, including changes made to your projects.

---

EOF
    fi
    
    # Prepend new entry to notes file
    tmp=$(mktemp)
    cat <(echo "$NOTE_ENTRY") "$NOTES_FILE" > "$tmp" && mv "$tmp" "$NOTES_FILE"
    
    log_message "Session ended. Notes updated at ${NOTES_FILE}"
    
    # Generate HTML file
    generate_html
    
    # Remove session start file
    rm "${LOG_DIR}/session-start.txt"
}

# Function to generate HTML from markdown
generate_html() {
    # Check if we have markdown-to-html converter
    if command -v pandoc &> /dev/null; then
        pandoc "$NOTES_FILE" -o "$HTML_FILE" -s -c "https://cdn.jsdelivr.net/npm/github-markdown-css@5.2.0/github-markdown.min.css"
    else
        # Fallback to simple HTML if pandoc not available
        cat << EOF > "$HTML_FILE"
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Session Notes</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            max-width: 800px;
            margin: 0 auto;
            padding: 20px;
            line-height: 1.6;
        }
        h1, h2 {
            color: #333;
        }
        pre {
            background-color: #f4f4f4;
            padding: 15px;
            border-radius: 5px;
            overflow-x: auto;
        }
        code {
            background-color: #f4f4f4;
            padding: 2px 4px;
            border-radius: 3px;
        }
        hr {
            border: 1px solid #ddd;
            margin: 30px 0;
        }
    </style>
</head>
<body>
EOF
        while read -r line; do
            if [[ $line == "# "* ]]; then
                echo "<h1>${line:2}</h1>" >> "$HTML_FILE"
            elif [[ $line == "## "* ]]; then
                echo "<h2>${line:3}</h2>" >> "$HTML_FILE"
            elif [[ $line == "\`\`\`diff" ]]; then
                echo "<pre><code>" >> "$HTML_FILE"
            elif [[ $line == "\`\`\`" ]]; then
                echo "</code></pre>" >> "$HTML_FILE"
            elif [[ $line == "---" ]]; then
                echo "<hr>" >> "$HTML_FILE"
            else
                echo "<p>$line</p>" >> "$HTML_FILE"
            fi
        done < "$NOTES_FILE"
        
        cat << EOF >> "$HTML_FILE"
</body>
</html>
EOF
    fi
    
    log_message "HTML version generated at ${HTML_FILE}"
}

# Function to display notes
show_notes() {
    if [ ! -f "$NOTES_FILE" ]; then
        log_message "No session notes found. Start a session first with 'session-logger start'"
        return 1
    fi
    
    cat "$NOTES_FILE"
}

# Function to serve notes as static HTML
serve_notes() {
    # Generate HTML if not already generated
    if [ ! -f "$HTML_FILE" ]; then
        generate_html
    fi
    
    log_message "Serving session notes on http://localhost:8000"
    log_message "Press Ctrl+C to stop the server"
    
    # Use Python to serve the HTML file
    if command -v python3 &> /dev/null; then
        cd "$LOG_DIR" && python3 -m http.server 8000
    elif command -v python &> /dev/null; then
        cd "$LOG_DIR" && python -m SimpleHTTPServer 8000
    else
        log_message "Python not found. Cannot serve notes."
        return 1
    fi
}

# Main script logic
case "${1:-help}" in
    start)
        start_session
        ;;
    end)
        end_session
        ;;
    show)
        show_notes
        ;;
    serve)
        serve_notes
        ;;
    help)
        show_help
        ;;
    *)
        log_message "Unknown command: $1"
        show_help
        exit 1
        ;;
esac

exit 0