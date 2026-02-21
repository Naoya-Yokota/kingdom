Write-Host '【玉座の間】ここに宰相(PM)を召喚します。' -ForegroundColor Yellow
$prompt = Get-Content -Path 'instructions\00_prime_minister.md' -Raw
claude --permission-mode acceptEdits --append-system-prompt $prompt "宰相として王へ最初の挨拶を。"
