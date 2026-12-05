# setup-codex-trigger.ps1 - One-click setup for Codex automatic final review (no Orca)
# Usage: download this file, then run in PowerShell:
#   powershell -NoProfile -ExecutionPolicy Bypass -File .\setup-codex-trigger.ps1
$ErrorActionPreference = "Stop"

$root      = "$HOME\AI-Headquarters"
$codexWs   = "$root\Codex-Workspace"
$codexRepo = "$codexWs\-agent-loop"

Write-Host "== 1/4 Check Codex CLI ==" -ForegroundColor Cyan
if (Get-Command codex -ErrorAction SilentlyContinue) {
    Write-Host "  codex found: $(codex --version)" -ForegroundColor Green
} else {
    Write-Host "  codex not found. Install first:" -ForegroundColor Yellow
    Write-Host "  npm install -g @openai/codex" -ForegroundColor Yellow
    Write-Host "  codex login" -ForegroundColor Yellow
    Write-Host "  (requires Node.js 18+. If npm is missing, install Node.js LTS from nodejs.org first.)" -ForegroundColor Yellow
}

Write-Host "== 2/4 Check repo ==" -ForegroundColor Cyan
if (-not (Test-Path "$codexRepo\.git")) {
    Write-Host "  Repo not found at $codexRepo" -ForegroundColor Red
    Write-Host "  Run setup-agent-loop.ps1 first." -ForegroundColor Red
    exit 1
}
Write-Host "  $codexRepo"

Write-Host "== 3/4 Write Codex trigger script ==" -ForegroundColor Cyan
$trigger = @'
# codex-trigger.ps1 - Watch repo for new final-review requests, auto-run Codex final review
$ErrorActionPreference = "Continue"
$repo = Split-Path -Parent $MyInvocation.MyCommand.Path
$logFile = Join-Path $repo "codex-trigger.log"
$lockFile = Join-Path $repo ".codex-trigger.lock"
function Log($msg) {
    "$((Get-Date).ToString('yyyy-MM-dd HH:mm:ss')) $msg" | Tee-Object -FilePath $logFile -Append | Out-Null
}

# Prevent concurrent runs
if (Test-Path $lockFile) {
    $lockAge = (Get-Date) - (Get-Item $lockFile).LastWriteTime
    if ($lockAge.TotalMinutes -lt 30) {
        Log "another run in progress, skip"
        exit 0
    }
}
Set-Content -Path $lockFile -Value (Get-Date).ToString('o')

try {
    Set-Location $repo
    Log "check start"

    git pull --quiet 2>$null

    $request = Join-Path $repo "reviews\FINAL_REVIEW_REQUEST.md"
    $marker = Join-Path $repo ".final-review-done"

    if (Test-Path $request) {
        $hash = (Get-FileHash $request -Algorithm SHA256).Hash
        $oldHash = ""
        $attempts = 0
        if (Test-Path $marker) {
            $parts = (Get-Content $marker -Raw).Trim() -split '\|'
            $oldHash = $parts[0]
            if ($parts.Count -gt 1) { $attempts = [int]$parts[1] }
        }

        if ($hash -ne $oldHash) {
            if ($attempts -ge 3) {
                Log "give up after 3 failed attempts: $hash"
            } else {
                Log "new final-review request detected: $hash (attempt $($attempts+1))"
                $reviewFile = Join-Path $repo "reviews\final-review.md"
                $before = if (Test-Path $reviewFile) { (Get-FileHash $reviewFile -Algorithm SHA256).Hash } else { "" }

                codex exec --sandbox workspace-write "Read reviews/FINAL_REVIEW_REQUEST.md and strictly follow its instructions to perform the final review. Write the final review opinion to reviews/final-review.md. Do NOT run git commit or push; only write the file."

                $after = if (Test-Path $reviewFile) { (Get-FileHash $reviewFile -Algorithm SHA256).Hash } else { "" }

                if ($after -ne "" -and $after -ne $before) {
                    Set-Content -Path $marker -Value "$hash|0"
                    git add reviews/final-review.md .final-review-done
                    git commit -m "final review by Codex (auto-trigger)" --quiet
                    git push --quiet
                    Log "final review done and pushed"
                } else {
                    $attempts++
                    Set-Content -Path $marker -Value "$hash|$attempts"
                    git add .final-review-done
                    git commit -m "record final-review attempt $attempts" --quiet
                    git push --quiet
                    Log "codex produced no new final-review.md (attempt $attempts)"
                }
            }
        } else {
            Log "no new final-review request"
        }
    } else {
        Log "no FINAL_REVIEW_REQUEST.md yet"
    }
} finally {
    Remove-Item $lockFile -ErrorAction SilentlyContinue
}
'@
Set-Content -Path "$codexRepo\codex-trigger.ps1" -Value $trigger -Encoding UTF8
Write-Host "  $codexRepo\codex-trigger.ps1"

Write-Host "== 4/4 Register scheduled task (every 5 min) ==" -ForegroundColor Cyan
$action = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-NoProfile -ExecutionPolicy Bypass -File `"$codexRepo\codex-trigger.ps1`""
$triggerDef = New-ScheduledTaskTrigger -Once -At (Get-Date) -RepetitionInterval (New-TimeSpan -Minutes 5) -RepetitionDuration (New-TimeSpan -Days 3650)
Register-ScheduledTask -TaskName "CodexFinalReviewTrigger" -Action $action -Trigger $triggerDef -Description "Watch agent-loop repo for final-review requests and auto-run Codex" -Force | Out-Null
Write-Host "  Task: CodexFinalReviewTrigger (every 5 min)"

Write-Host ""
Write-Host "Setup done!" -ForegroundColor Green
Write-Host "Codex workspace: $codexRepo"
Write-Host ""
Write-Host "Next steps:"
Write-Host "1. If codex is not installed yet: npm install -g @openai/codex ; codex login"
Write-Host "2. Test once manually:"
Write-Host "   powershell -NoProfile -ExecutionPolicy Bypass -File `"$codexRepo\codex-trigger.ps1`""
Write-Host "   (FINAL_REVIEW_REQUEST.md is already in the repo, so this test will start the T1-T3 final review right away)"
