# auto-trigger.ps1 — 监听仓库新派活，自动触发 WorkBuddy CLI 执行
# 由 Windows 定时任务每 5 分钟调用一次，也可手动运行测试
$ErrorActionPreference = "Continue"
$repo = Split-Path -Parent $MyInvocation.MyCommand.Path
$logFile = Join-Path $repo "auto-trigger.log"
function Log($msg) {
    "$((Get-Date).ToString('yyyy-MM-dd HH:mm:ss')) $msg" | Tee-Object -FilePath $logFile -Append | Out-Null
}

Set-Location $repo
Log "check start"

# 拉取最新内容
git pull --quiet 2>$null

$dispatch = Join-Path $repo "tasks\DISPATCH.md"
$marker = Join-Path $repo ".dispatch-done"

if (Test-Path $dispatch) {
    $hash = (Get-FileHash $dispatch -Algorithm SHA256).Hash
    $oldHash = ""
    if (Test-Path $marker) { $oldHash = (Get-Content $marker -Raw).Trim() }

    if ($hash -ne $oldHash) {
        Log "new dispatch detected: $hash"
        # 调用 WorkBuddy 无头执行（-p 非交互，-y 跳过权限确认）
        codebuddy -p -y "读 tasks/DISPATCH.md 并严格按里面的指令执行，完成后把结果文件写回 tasks/ 并 git 提交推送到 main 分支。"

        # 记录已处理，避免重复执行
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
