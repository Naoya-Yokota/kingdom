Write-Host '【兵舎】団員1号 (Knight 1)' -ForegroundColor Green
$prompt = Get-Content -Path 'instructions\02_knight.md' -Raw
claude --permission-mode acceptEdits --append-system-prompt $prompt "団員1号として待機を開始せよ。担当ファイル: .kingdom/orders/knight_1.yaml"
