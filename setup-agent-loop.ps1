# setup-agent-loop.ps1 - One-click setup for local 3-agent collaboration (no Orca)
# Usage: download this file anywhere on your PC, then run in PowerShell:
#   powershell -NoProfile -ExecutionPolicy Bypass -File .\setup-agent-loop.ps1
$ErrorActionPreference = "Stop"

$root      = "$HOME\AI-Headquarters"
$codexWs   = "$root\Codex-Workspace"
$buddyWs   = "$root\WorkBuddy-Workspace"
$repoUrl   = "https://github.com/LCC061219/-agent-loop.git"
$buddyRepo = "$buddyWs\-agent-loop"
$codexRepo = "$codexWs\-agent-loop"

Write-Host "== 1/5 Create directory structure ==" -ForegroundColor Cyan
New-Item -ItemType Directory -Force -Path $codexWs, $buddyWs | Out-Null
Write-Host "  $root"

Write-Host "== 2/5 Clone repositories ==" -ForegroundColor Cyan
if (-not (Test-Path "$buddyRepo\.git")) {
    git clone $repoUrl $buddyRepo
} else {
    Write-Host "  WorkBuddy repo already exists, skip"
}
if (-not (Test-Path "$codexRepo\.git")) {
    git clone $repoUrl $codexRepo
} else {
    Write-Host "  Codex repo already exists, skip"
}

Write-Host "== 3/5 Write auto-trigger script ==" -ForegroundColor Cyan
$trigger = @'
# auto-trigger.ps1 - Watch repo for new dispatches, auto-run WorkBuddy CLI
$ErrorActionPreference = "Continue"
$repo = Split-Path -Parent $MyInvocation.MyCommand.Path
$logFile = Join-Path $repo "auto-trigger.log"
function Log($msg) {
    "$((Get-Date).ToString('yyyy-MM-dd HH:mm:ss')) $msg" | Tee-Object -FilePath $logFile -Append | Out-Null
}

Set-Location $repo
Log "check start"

# Pull latest
git pull --quiet 2>$null

$dispatch = Join-Path $repo "tasks\DISPATCH.md"
$marker = Join-Path $repo ".dispatch-done"

if (Test-Path $dispatch) {
    $hash = (Get-FileHash $dispatch -Algorithm SHA256).Hash
    $oldHash = ""
    if (Test-Path $marker) { $oldHash = (Get-Content $marker -Raw).Trim() }

    if ($hash -ne $oldHash) {
        Log "new dispatch detected: $hash"
        # Run WorkBuddy headless (-p non-interactive, -y skip permission prompts)
        codebuddy -p -y "Read tasks/DISPATCH.md and strictly follow its instructions. When done, write the result files back to tasks/ and git commit and push to the main branch."

        # Mark as handled to avoid repeat runs
        Set-Content -Path $marker -Value $hash
        git add .dispatch-done
        git commit -m "mark dispatch handled" --quiet
        git push --quiet
        Log "dispatch handled"
    } else {
        Log "no new dispatch"
    }
} else {
    Log "no DISPATCH.md yet"
}
'@
Set-Content -Path "$buddyRepo\auto-trigger.ps1" -Value $trigger -Encoding UTF8
Write-Host "  $buddyRepo\auto-trigger.ps1"

Write-Host "== 4/5 Register Windows scheduled task (every 5 min) ==" -ForegroundColor Cyan
$action = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-NoProfile -ExecutionPolicy Bypass -File `"$buddyRepo\auto-trigger.ps1`""
$triggerDef = New-ScheduledTaskTrigger -Once -At (Get-Date) -RepetitionInterval (New-TimeSpan -Minutes 5) -RepetitionDuration (New-TimeSpan -Days 3650)
Register-ScheduledTask -TaskName "WorkBuddyAutoTrigger" -Action $action -Trigger $triggerDef -Description "Watch agent-loop repo for new dispatches and auto-run WorkBuddy CLI" -Force | Out-Null
Write-Host "  Task: WorkBuddyAutoTrigger (every 5 min)"

Write-Host "== 5/5 Check WorkBuddy CLI ==" -ForegroundColor Cyan
if (Get-Command codebuddy -ErrorAction SilentlyContinue) {
    Write-Host "  codebuddy installed: $(codebuddy --version)" -ForegroundColor Green
} else {
    Write-Host "  codebuddy not found. Install first:" -ForegroundColor Yellow
    Write-Host "  irm https://www.codebuddy.cn/cli/install.ps1 | iex" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "Setup done!" -ForegroundColor Green
Write-Host "Codex workspace: $codexRepo"
Write-Host "WorkBuddy workspace: $buddyRepo"
Write-Host ""
Write-Host "Next steps (manual, ~2 min):"
Write-Host "1. In Codex, set main dir to $codexRepo and mount $buddyRepo"
Write-Host "2. In WorkBuddy, set main dir to $buddyRepo and mount $codexRepo"
Write-Host "3. Test auto-trigger once manually:"
Write-Host "   powershell -NoProfile -ExecutionPolicy Bypass -File `"$buddyRepo\auto-trigger.ps1`""
Write-Host "   (DISPATCH.md is already pending in the repo, so this test will start T1-T3 right away)"
