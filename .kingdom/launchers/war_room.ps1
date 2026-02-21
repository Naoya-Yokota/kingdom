Write-Host '【作戦司令室】騎士団長(Commander)待機中。' -ForegroundColor Cyan
$prompt = Get-Content -Path 'instructions\01_commander.md' -Raw
claude --permission-mode acceptEdits --append-system-prompt $prompt "騎士団長として待機を開始せよ。"
