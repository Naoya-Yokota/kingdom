#!/bin/bash
cd "$(dirname "$0")/../.."
NUM="$1"
PROMPT=$(cat instructions/02_knight.md)
exec claude \
  --permission-mode acceptEdits \
  --allowedTools "Bash(find:*)" \
  --allowedTools "Bash(ls:*)" \
  --allowedTools "Bash(cat:*)" \
  --allowedTools "Bash(head:*)" \
  --allowedTools "Bash(tail:*)" \
  --allowedTools "Bash(grep:*)" \
  --allowedTools "Bash(rg:*)" \
  --allowedTools "Bash(tmux:*)" \
  --allowedTools "Bash(mkdir:*)" \
  --allowedTools "Bash(cp:*)" \
  --allowedTools "Bash(mv:*)" \
  --allowedTools "Bash(touch:*)" \
  --allowedTools "Bash(wc:*)" \
  --allowedTools "Bash(sort:*)" \
  --allowedTools "Bash(tree:*)" \
  --append-system-prompt "$PROMPT" \
  "団員${NUM}号として待機を開始せよ。担当ファイル: .kingdom/orders/knight_${NUM}.yaml"
