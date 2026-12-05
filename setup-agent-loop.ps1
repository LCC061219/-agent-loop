# setup-agent-loop.ps1 — 一键配置三 Agent 本地协同（不用 Orca）
# 用法：把本文件下载到电脑任意位置，在 PowerShell 里运行：
#   powershell -NoProfile -ExecutionPolicy Bypass -File .\setup-agent-loop.ps1
$ErrorActionPreference = "Stop"

$root      = "$HOME\AI-Headquarters"
$codexWs   = "$root\Codex-Workspace"
$buddyWs   = "$root\WorkBuddy-Workspace"
$repoUrl   = "https://github.com/LCC061219/-agent-loop.git"
$buddyRepo = "$buddyWs\-agent-loop"
$codexRepo = "$codexWs\-agent-loop"

Write-Host "== 1/5 创建目录结构 ==" -ForegroundColor Cyan
New-Item -ItemType Directory -Force -Path $codexWs, $buddyWs | Out-Null
Write-Host "  $root"

Write-Host "== 2/5 克隆仓库 ==" -ForegroundColor Cyan
if (-not (Test-Path "$buddyRepo\.git")) {
    git clone $repoUrl $buddyRepo
} else {
    Write-Host "  WorkBuddy 仓库已存在，跳过"
}
if (-not (Test-Path "$codexRepo\.git")) {
    git clone $repoUrl $codexRepo
} else {
    Write-Host "  Codex 仓库已存在，跳过"
}

Write-Host "== 3/5 写入自动触发脚本 ==" -ForegroundColor Cyan
$trigger = @'
# auto-trigger.ps1 — 监听仓库新派活，自动触发 WorkBuddy CLI 执行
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
'@
Set-Content -Path "$buddyRepo\auto-trigger.ps1" -Value $trigger -Encoding UTF8
Write-Host "  $buddyRepo\auto-trigger.ps1"

Write-Host "== 4/5 注册 Windows 定时任务（每 5 分钟）==" -ForegroundColor Cyan
$action = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-NoProfile -ExecutionPolicy Bypass -File `"$buddyRepo\auto-trigger.ps1`""
$triggerDef = New-ScheduledTaskTrigger -Once -At (Get-Date) -RepetitionInterval (New-TimeSpan -Minutes 5) -RepetitionDuration (New-TimeSpan -Days 3650)
Register-ScheduledTask -TaskName "WorkBuddyAutoTrigger" -Action $action -Trigger $triggerDef -Description "监听 agent-loop 仓库新派活并自动触发 WorkBuddy CLI" -Force | Out-Null
Write-Host "  任务名：WorkBuddyAutoTrigger（每 5 分钟）"

Write-Host "== 5/5 检查 WorkBuddy CLI ==" -ForegroundColor Cyan
if (Get-Command codebuddy -ErrorAction SilentlyContinue) {
    Write-Host "  codebuddy 已安装：$(codebuddy --version)" -ForegroundColor Green
} else {
    Write-Host "  未检测到 codebuddy，请先安装：" -ForegroundColor Yellow
    Write-Host "  irm https://www.codebuddy.cn/cli/install.ps1 | iex" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "配置完成！" -ForegroundColor Green
Write-Host "Codex 工作区：$codexRepo"
Write-Host "WorkBuddy 工作区：$buddyRepo"
Write-Host ""
Write-Host "下一步（手动，约 2 分钟）："
Write-Host "1. 在 Codex 里把主目录设为 $codexRepo，并挂载 $buddyRepo"
Write-Host "2. 在 WorkBuddy 里把主目录设为 $buddyRepo，并挂载 $codexRepo"
Write-Host "3. 手动测试一次自动触发："
Write-Host "   powershell -NoProfile -ExecutionPolicy Bypass -File `"$buddyRepo\auto-trigger.ps1`""
Write-Host "   （仓库里已有待执行的 DISPATCH.md，这次测试会直接开跑 T1-T3）"
