# start_kingdom.ps1
$ErrorActionPreference = "Stop"

$CurrentDir = (Get-Location).Path
$launchers = "$CurrentDir\.kingdom\launchers"

# Windows Terminal で各タブ・ペインを起動
# ラッパースクリプト経由で実行し、wt.exe のセミコロン解釈問題を回避
$wtArgs = @(
    "-w", "0",
    "new-tab", "-p", "Windows PowerShell", "-d", $CurrentDir, "--title", "Throne Room",
    "powershell", "-NoExit", "-File", "$launchers\throne_room.ps1",
    ";",
    "new-tab", "-p", "Windows PowerShell", "-d", $CurrentDir, "--title", "War Room",
    "powershell", "-NoExit", "-File", "$launchers\war_room.ps1",
    ";",
    "new-tab", "-p", "Windows PowerShell", "-d", $CurrentDir, "--title", "Barracks",
    "powershell", "-NoExit", "-File", "$launchers\knight1.ps1",
    ";",
    "split-pane", "-V", "-p", "Windows PowerShell", "-d", $CurrentDir,
    "powershell", "-NoExit", "-File", "$launchers\knight2.ps1",
    ";",
    "split-pane", "-H", "-p", "Windows PowerShell", "-d", $CurrentDir,
    "powershell", "-NoExit", "-File", "$launchers\knight3.ps1"
)

& wt.exe $wtArgs
