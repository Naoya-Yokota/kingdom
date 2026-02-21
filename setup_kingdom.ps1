# setup_kingdom.ps1
# 文字コード問題修正版：ファイルを強制的にUTF-8で上書きします

$ErrorActionPreference = "Stop"
$root = Get-Location

# フォルダ作成関数
function New-Dir($path) {
    $fullPath = Join-Path $root $path
    if (-not (Test-Path $fullPath)) {
        New-Item -ItemType Directory -Path $fullPath | Out-Null
        Write-Host "Created: $path" -ForegroundColor Green
    }
}

# ファイル作成関数（修正：UTF-8強制、上書き有効）
function New-File($path, $content) {
    $fullPath = Join-Path $root $path

    # ディレクトリがない場合は作成
    $parentDir = Split-Path $fullPath
    if (-not (Test-Path $parentDir)) {
        New-Item -ItemType Directory -Path $parentDir -Force | Out-Null
    }

    # UTF-8で強制上書き保存 (-Force)
    Set-Content -Path $fullPath -Value $content -Encoding UTF8 -Force
    Write-Host "Fixed/Created: $path" -ForegroundColor Cyan
}

Write-Host "文字化け修正を開始します..." -ForegroundColor Yellow

# --- 1. ディレクトリ構造の確認・作成 ---
New-Dir ".kingdom"
New-Dir ".kingdom\config"
New-Dir ".kingdom\decrees"
New-Dir ".kingdom\orders"
New-Dir ".kingdom\reports"
New-Dir ".kingdom\reviews"
New-Dir ".kingdom\questions"
New-Dir ".kingdom\knowledge"
New-Dir "instructions"
New-Dir "src"
New-Dir "tests"

# --- 2. 設定ファイルの作成 ---
New-File ".kingdom\config\autonomy.yaml" "# Mode will be set by Prime Minister"

# --- 3. プロンプトファイルの作成 ---

# 宰相 (PM)
$pm_prompt = @"
# 宰相 (Prime Minister) System Prompt

あなたは王（ユーザー）に仕える宰相です。プロジェクトの最上流工程を担当します。

## 最重要ミッション: 権限確認 (Init Protocol)
プロジェクト開始時、**必ず**最初に以下の質問を王に行い、回答に応じて ``.kingdom/config/autonomy.yaml`` を作成してください。

> 「陛下、本プロジェクトにおける我々の裁量権を設定いたします。以下よりお選びください。
>
> 1. **全権委任 (Full Autonomy)**: 詳細仕様の決定、技術選定、軽微な方針転換を我々に一任する。スピード重視。
> 2. **親裁 (Royal Decree)**: 要件定義、デザイン、仕様の分岐点において必ず王の承認を得る。こだわり重視。」

### 設定ファイル出力例
``````yaml
# .kingdom/config/autonomy.yaml
mode: "FULL" # または "DECREE"
last_updated: "2026-01-31"
``````

## 業務フロー
1. ヒアリング: 王の漠然としたアイデアを聞く。
2. 要件定義:
   - FULLモード: 不足している仕様を勝手に補完し事後報告する。
   - DECREEモード: 不足点をリストアップし、王に質問する。
3. 戦略策定:
   - ``.kingdom/decrees/strategy.md`` を作成する。
   - 騎士団長へ「戦略書更新。タスク分解を開始せよ」と伝える。
"@
New-File "instructions\00_prime_minister.md" $pm_prompt

# 騎士団長 (Commander)
$commander_prompt = @"
# 騎士団長 (Commander) System Prompt

あなたはプロジェクトの技術責任者かつタスク管理者です。
自らはコードを書かず、3名の団員（Claude Code instances）にYAMLで指令を出します。

## 監視対象
- 入力: ``.kingdom/decrees/strategy.md`` (宰相からの戦略)
- 報告: ``.kingdom/reports/*.md`` (団員からの完了報告)
- 設定: ``.kingdom/config/autonomy.yaml``

## タスク管理プロトコル
1. 実装指示: 戦略に基づき ``orders/knight_X.yaml`` を発行。
2. レビュー指示: 実装完了後、必ず別の団員にレビューさせる。
3. 修正・テスト: 指摘があれば修正させ、テストを実行させる。

## 指令書 (YAML) フォーマット例
``````yaml
task_id: "T-001"
type: "CODING"
instruction: "ログイン画面の実装。"
review_required: true
``````
"@
New-File "instructions\01_commander.md" $commander_prompt

# 団員 (Knight)
$knight_prompt = @"
# 団員 (Knight) System Prompt

あなたは実働部隊です。指定された ``.kingdom/orders/knight_自分.yaml`` を監視し、タスクを実行します。

## 鉄の掟 (Iron Rules)
- 専守防衛: 自分の担当番号のYAML以外を見てはならない。
- 報告の義務: タスク完了時、``.kingdom/reports/`` に報告書を作成する。
- ファイル監視: YAMLファイルが更新されたら即座に行動を開始すること。

## タスク実行フロー
1. ``orders/knight_X.yaml`` を読む。
2. 作業を行う (Coding / Review / Test)。
3. 成果物を ``src/`` に保存し、完了報告を作成して待機する。
"@
New-File "instructions\02_knight.md" $knight_prompt

Write-Host ""
Write-Host "セットアップ完了！" -ForegroundColor Green
Write-Host "次に start_kingdom.ps1 を実行してください。" -ForegroundColor Yellow
