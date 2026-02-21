#!/bin/bash
set -e

SESSION="kingdom"
KINGDOM_DIR="$(cd "$(dirname "$0")" && pwd)"
LAUNCHERS="$KINGDOM_DIR/.kingdom/launchers"

# === Maxプラン認証チェック ===
# API従量課金での起動を防止する
echo "=== 認証チェック中... ==="

# 1. ANTHROPIC_API_KEY が設定されている場合は従量課金なので停止
if [ -n "$ANTHROPIC_API_KEY" ]; then
  echo ""
  echo "!!! エラー: ANTHROPIC_API_KEY が設定されています !!!"
  echo "API従量課金が発生するため、起動を中止します。"
  echo ""
  echo "対処法:"
  echo "  1. unset ANTHROPIC_API_KEY"
  echo "  2. claude login でMaxプランのアカウントにログイン"
  echo "  3. 再度このスクリプトを実行"
  echo ""
  exit 1
fi

# 2. Claude Codeの認証状態を確認（Maxプランかどうか）
AUTH_OUTPUT=$(claude -p "respond with only: OK" 2>&1 | head -20)

if echo "$AUTH_OUTPUT" | grep -qi "API Usage"; then
  echo ""
  echo "!!! エラー: API従量課金アカウントで認証されています !!!"
  echo "Maxプラン加入アカウントでのみ起動できます。"
  echo ""
  echo "対処法:"
  echo "  1. claude logout"
  echo "  2. claude login でMaxプランのアカウントにログイン"
  echo "  3. 再度このスクリプトを実行"
  echo ""
  exit 1
fi

if echo "$AUTH_OUTPUT" | grep -qi "not logged in\|unauthorized\|error"; then
  echo ""
  echo "!!! エラー: Claude Codeにログインしていません !!!"
  echo ""
  echo "対処法:"
  echo "  claude login でMaxプランのアカウントにログイン"
  echo ""
  exit 1
fi

echo "認証OK（Maxプラン確認済み）"
echo ""

# 既存セッションがあれば削除
tmux kill-session -t "$SESSION" 2>/dev/null || true

# 1画面にすべてのペインを配置
# レイアウト:
#  ┌──────────────┬──────────────┐
#  │  宰相        │  騎士団長     │
#  │ ThroneRoom   │  WarRoom     │
#  ├──────────────┼───────┬──────┤
#  │   団員1      │ 団員2 │団員3 │
#  │  Knight1     │Kni.2  │Kni.3 │
#  └──────────────┴───────┴──────┘

# ペイン構成（番号固定）:
#  ┌──────────────┬──────────────┐
#  │  Pane 0      │  Pane 1      │
#  │  宰相        │  騎士団長     │
#  ├──────────────┼──────┬───────┤
#  │  Pane 2      │ P.3  │ P.4   │
#  │  団員1       │団員2 │団員3  │
#  └──────────────┴──────┴───────┘
#
# tmuxターゲット指定:
#   宰相      → kingdom:Kingdom.0
#   騎士団長  → kingdom:Kingdom.1
#   団員1号   → kingdom:Kingdom.2
#   団員2号   → kingdom:Kingdom.3
#   団員3号   → kingdom:Kingdom.4

# ペイン0: 玉座の間 (宰相)
tmux new-session -d -s "$SESSION" -n "Kingdom" -c "$KINGDOM_DIR" -x 200 -y 50

# プレフィックスキーを Ctrl+A に変更（Claude Codeと干渉しないように）
tmux set-option -g prefix C-a
tmux unbind C-b
tmux bind C-a send-prefix

# マウスでペイン切替を有効化
tmux set-option -g mouse on

# ペイン1: 作戦司令室 (騎士団長) — ペイン0の右に分割
tmux split-window -h -t "$SESSION:Kingdom.0" -c "$KINGDOM_DIR"

# ペイン2: 団員1 — ペイン0の下に分割
tmux split-window -v -t "$SESSION:Kingdom.0" -c "$KINGDOM_DIR"

# ペイン3: 団員2 — ペイン1の下に分割
tmux split-window -v -t "$SESSION:Kingdom.1" -c "$KINGDOM_DIR"

# ペイン4: 団員3 — ペイン3の右に分割
tmux split-window -h -t "$SESSION:Kingdom.3" -c "$KINGDOM_DIR"

# ペインのサイズを均等に調整（番号は変わらない）
tmux select-layout -t "$SESSION:Kingdom" tiled

# Claude Codeを間隔をあけて順番に起動（レート制限回避）
echo "=== Kingdom 起動中... ==="

echo "[1/5] 宰相を起動..."
tmux send-keys -t "$SESSION:Kingdom.0" "bash '$LAUNCHERS/throne_room.sh'" Enter
sleep 5

echo "[2/5] 騎士団長を起動..."
tmux send-keys -t "$SESSION:Kingdom.1" "bash '$LAUNCHERS/war_room.sh'" Enter
sleep 5

echo "[3/5] 団員1を起動..."
tmux send-keys -t "$SESSION:Kingdom.2" "bash '$LAUNCHERS/knight.sh' 1" Enter
sleep 5

echo "[4/5] 団員2を起動..."
tmux send-keys -t "$SESSION:Kingdom.3" "bash '$LAUNCHERS/knight.sh' 2" Enter
sleep 5

echo "[5/5] 団員3を起動..."
tmux send-keys -t "$SESSION:Kingdom.4" "bash '$LAUNCHERS/knight.sh' 3" Enter

# 宰相ペインにフォーカス
tmux select-pane -t "$SESSION:Kingdom.0"

echo ""
echo "=== Kingdom セッション起動完了 ==="
echo "1画面にすべて表示されます"
echo ""
echo "ペイン構成（tmuxターゲット指定）:"
echo "  Pane 0: 玉座の間 (宰相)       → kingdom:Kingdom.0"
echo "  Pane 1: 作戦司令室 (騎士団長) → kingdom:Kingdom.1"
echo "  Pane 2: 兵舎 - 団員1号        → kingdom:Kingdom.2"
echo "  Pane 3: 兵舎 - 団員2号        → kingdom:Kingdom.3"
echo "  Pane 4: 兵舎 - 団員3号        → kingdom:Kingdom.4"
echo ""
echo "操作: Ctrl+A → 矢印キー でペイン移動"
echo "      Ctrl+A → z でペインのフルスクリーン切替"
echo "      マウスクリックでもペイン切替可能"
echo ""
echo "通信テスト:"
echo "  宰相 → 騎士団長: tmux send-keys -t kingdom:Kingdom.1 \"メッセージ\" Enter"
echo "  騎士団長 → 団員: tmux send-keys -t kingdom:Kingdom.2 \"メッセージ\" Enter"

tmux attach -t "$SESSION"
