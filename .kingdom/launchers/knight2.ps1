Write-Host '【兵舎】団員2号 (Knight 2)' -ForegroundColor Green
$prompt = Get-Content -Path 'instructions\02_knight.md' -Raw
claude --permission-mode acceptEdits --append-system-prompt $prompt "団員2号として待機を開始せよ。担当ファイル: .kingdom/orders/knight_2.yaml"
