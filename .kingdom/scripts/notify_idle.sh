#!/bin/bash
# Kingdom idle notification hook
# Fires when Claude Code instance goes idle (60s+ waiting for input)
# Routes notification to the appropriate supervisor based on tmux pane index

PANE_INDEX=$(tmux display-message -p '#{pane_index}' 2>/dev/null)

# Debounce: don't fire again within 300 seconds
LOCK="/tmp/kingdom_idle_pane${PANE_INDEX}.lock"
if [ -f "$LOCK" ]; then
  LAST=$(cat "$LOCK" 2>/dev/null)
  NOW=$(date +%s)
  DIFF=$((NOW - LAST))
  if [ "$DIFF" -lt 300 ]; then
    exit 0
  fi
fi
date +%s > "$LOCK"

case "$PANE_INDEX" in
  2) tmux send-keys -t kingdom:Kingdom.1 "【自動通知】団員1号 作業完了・待機中" Enter ;;
  3) tmux send-keys -t kingdom:Kingdom.1 "【自動通知】団員2号 作業完了・待機中" Enter ;;
  4) tmux send-keys -t kingdom:Kingdom.1 "【自動通知】団員3号 作業完了・待機中" Enter ;;
  1) tmux send-keys -t kingdom:Kingdom.0 "【自動通知】騎士団長 作業完了・待機中" Enter ;;
  0) ;; # Pane 0 = 宰相。陛下が直接見ているため通知不要
esac
