Write-Host '【兵舎】団員3号 (Knight 3)' -ForegroundColor Green
$prompt = Get-Content -Path 'instructions\02_knight.md' -Raw
claude --permission-mode acceptEdits --append-system-prompt $prompt "団員3号として待機を開始せよ。担当ファイル: .kingdom/orders/knight_3.yaml"
