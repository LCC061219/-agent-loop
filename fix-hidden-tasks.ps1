# fix-hidden-tasks.ps1 - Make the two agent-loop scheduled tasks run silently (no console window flash)
# ASCII-only. Run once:
#   powershell -NoProfile -ExecutionPolicy Bypass -File .\fix-hidden-tasks.ps1

$ErrorActionPreference = "Continue"
$base = Join-Path $env:USERPROFILE "AI-Headquarters"

function Fix-Task($taskName, $repoSubDir, $triggerScript, $vbsName) {
    $repo = Join-Path $base $repoSubDir
    $triggerPath = Join-Path $repo $triggerScript
    if (-not (Test-Path $triggerPath)) {
        Write-Host "SKIP $taskName : trigger script not found ($triggerPath)"
        return
    }
    $existing = Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue
    if (-not $existing) {
        Write-Host "SKIP $taskName : scheduled task not found"
        return
    }
    $vbsPath = Join-Path $repo $vbsName
    $runLine = 'CreateObject("WScript.Shell").Run "powershell.exe -NoProfile -ExecutionPolicy Bypass -File """ & dir & "\' + $triggerScript + '""", 0, False'
    $vbs = @(
        'Set fso = CreateObject("Scripting.FileSystemObject")',
        'dir = fso.GetParentFolderName(WScript.ScriptFullName)',
        $runLine
    )
    Set-Content -Path $vbsPath -Value $vbs -Encoding ASCII
    $action = New-ScheduledTaskAction -Execute "wscript.exe" -Argument "//B `"$vbsPath`""
    try {
        Set-ScheduledTask -TaskName $taskName -Action $action | Out-Null
        Write-Host "OK: $taskName now runs silently via $vbsName"
    } catch {
        Write-Host "FAILED: $taskName - $($_.Exception.Message)"
    }
}

Fix-Task "WorkBuddyAutoTrigger" "WorkBuddy-Workspace\-agent-loop" "auto-trigger.ps1" "run-auto-hidden.vbs"
Fix-Task "CodexFinalReviewTrigger" "Codex-Workspace\-agent-loop" "codex-trigger.ps1" "run-codex-hidden.vbs"

Write-Host "Done. Both tasks keep working on the same schedule, just without the popping window."
