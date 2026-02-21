#!/bin/bash
cd "$(dirname "$0")/../.."
PROMPT=$(cat instructions/00_prime_minister.md)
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
  "宰相として王へ最初の挨拶を。"
