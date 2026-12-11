#!/bin/bash
# Start tmux in a new kitty window (SUPER + Q).
# Attaches to the "main" session when no other window shows it. Otherwise starts
# a new session, so two kitty windows never mirror the same session.
# Detached sessions keep running: list and switch with prefix + s.

# Number of clients attached to "main"; empty when "main" (or the server) doesn't exist
attached=$(tmux list-sessions -F '#{session_name} #{session_attached}' 2>/dev/null \
    | awk '$1 == "main" { print $2 }')

if [ -z "$attached" ]; then
    exec tmux new-session -s main
elif [ "$attached" -eq 0 ]; then
    exec tmux attach-session -t =main
else
    exec tmux new-session
fi
