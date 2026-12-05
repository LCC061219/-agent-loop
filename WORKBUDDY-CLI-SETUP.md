# WorkBuddy CLI 自动触发配置清单

目标：Muse 把派活写进 GitHub 仓库后，你电脑上的 WorkBuddy CLI 自动发现并执行，你不用再手动在 WorkBuddy 界面里喊它。不用 Orca，本地目录结构复刻视频第一步（同一父目录下两个独立工作区、交叉绑定）。

整体流程：
1. Muse 写 `tasks/DISPATCH.md`（派活指令）并提交到仓库
2. 你电脑上的监听脚本每 5 分钟检查一次仓库
3. 发现新派活 → 自动调用 `codebuddy -p -y` 无头执行
4. WorkBuddy 把结果写回仓库 → Muse 巡检自动接手初审

---

## 快速通道：运行一键配置脚本（推荐）

仓库根目录有现成脚本 `setup-agent-loop.ps1`，会自动完成：建目录结构、克隆仓库、写入监听脚本、注册定时任务、检查 CLI。

### 第一步：安装 WorkBuddy Code CLI（只需做一次）

打开 PowerShell，任选一种方式：

**方式 A（推荐，不需要 Node.js）：**
```powershell
irm https://www.codebuddy.cn/cli/install.ps1 | iex
```

**方式 B（需要 Node.js 18.20+）：**
```powershell
npm install -g @tencent-ai/codebuddy-code
```

验证安装成功：
```powershell
codebuddy --version
```

如果提示找不到命令，把安装路径加到环境变量 PATH：
`%USERPROFILE%\AppData\Local\codebuddy\bin`

### 第二步：登录（只需做一次）

在 PowerShell 里运行：
```powershell
codebuddy
```
首次启动会提示登录方式（中国站 / 国际站 / 企业域名），按提示用你的账号登录即可。登录状态会保存到 `%USERPROFILE%\.codebuddy`，之后脚本调用不需要再登录。

### 第三步：运行一键配置脚本

把仓库里的 `setup-agent-loop.ps1` 下载到电脑任意位置，在 PowerShell 里运行：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\setup-agent-loop.ps1
```

脚本会依次完成：
1. 创建目录结构 `%USERPROFILE%\AI-Headquarters\Codex-Workspace` 和 `WorkBuddy-Workspace`
2. 把仓库分别克隆到两个工作区（`Codex-Workspace\-agent-loop` 和 `WorkBuddy-Workspace\-agent-loop`）
3. 在 WorkBuddy 工作区写入 `auto-trigger.ps1` 监听脚本
4. 注册 Windows 定时任务 `WorkBuddyAutoTrigger`（每 5 分钟跑一次）
5. 检查 `codebuddy` 是否安装

### 第四步：交叉绑定双目录（手动，约 2 分钟）

复刻视频第一步"两边工作台交叉绑定双目录、各自设主目录"：

- 在 **Codex** 里：主目录设为 `...\Codex-Workspace\-agent-loop`，再把 `...\WorkBuddy-Workspace\-agent-loop` 挂载为附加目录
- 在 **WorkBuddy** 里：主目录设为 `...\WorkBuddy-Workspace\-agent-loop`，再把 `...\Codex-Workspace\-agent-loop` 挂载为附加目录

### 第五步：测试一遍

手动跑一次监听脚本（仓库里已有待执行的 DISPATCH.md，这次会直接开跑 T1-T3）：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\AI-Headquarters\WorkBuddy-Workspace\-agent-loop\auto-trigger.ps1"
```

之后你只需要：告诉 Muse 派活 → 最多等 5 分钟 WorkBuddy 自动开工 → Muse 巡检自动初审 → 你看审查结论。

---

## 手动配置（备选，不想跑脚本时）

### 第一步：安装 + 登录

同快速通道第一步、第二步。

### 第二步：建目录结构并克隆仓库

```powershell
$root = "$HOME\AI-Headquarters"
New-Item -ItemType Directory -Force -Path "$root\Codex-Workspace", "$root\WorkBuddy-Workspace"
git clone https://github.com/LCC061219/-agent-loop.git "$root\WorkBuddy-Workspace\-agent-loop"
git clone https://github.com/LCC061219/-agent-loop.git "$root\Codex-Workspace\-agent-loop"
```

### 第三步：创建自动触发脚本

在 `WorkBuddy-Workspace\-agent-loop` 目录下新建文件 `auto-trigger.ps1`（仓库根目录也有同名文件，可直接下载）：

```powershell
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
```

说明：
- `-p -y` 是无头模式必需参数：`-p` 非交互运行，`-y` 跳过权限确认（否则文件读写会被拦截）
- 脚本用文件哈希判断是不是新派活，处理过一次就不再重复跑；换了新的 DISPATCH.md 内容会重新触发
- 运行日志写在同目录的 `auto-trigger.log`，排查问题先看它
- WorkBuddy 执行完会自己 git 提交结果，Muse 这边巡检会自动发现并初审

### 第四步：设置 Windows 定时任务（每 5 分钟自动跑一次脚本）

打开 PowerShell（不需要管理员），执行：

```powershell
$repo = "$HOME\AI-Headquarters\WorkBuddy-Workspace\-agent-loop"
$action = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-NoProfile -ExecutionPolicy Bypass -File `"$repo\auto-trigger.ps1`""
$trigger = New-ScheduledTaskTrigger -Once -At (Get-Date) -RepetitionInterval (New-TimeSpan -Minutes 5) -RepetitionDuration (New-TimeSpan -Days 3650)
Register-ScheduledTask -TaskName "WorkBuddyAutoTrigger" -Action $action -Trigger $trigger -Description "监听 agent-loop 仓库新派活并自动触发 WorkBuddy CLI"
```

设置完成后，电脑开着机、联网的情况下，脚本会每 5 分钟自动检查一次。

查看任务是否在跑：
```powershell
Get-ScheduledTask -TaskName "WorkBuddyAutoTrigger" | Select-Object State
```

### 第五步：交叉绑定 + 测试

同快速通道第四步、第五步。

---

## 注意事项

- **电脑要开着**：定时任务只在电脑开机联网时运行。关机期间的派活会在下次开机后自动补上（脚本每次都先 git pull）。
- **-y 参数的风险**：无头模式跳过了所有权限确认，WorkBuddy 可以直接读写文件、跑命令。只在你自己的仓库目录里用，不要在不信任的目录跑。
- **换任务时**：Muse 换一份新的 DISPATCH.md（内容变了），哈希会变，脚本会自动重新触发，不用手动删标记文件。
- **想停掉自动触发**：
  ```powershell
  Unregister-ScheduledTask -TaskName "WorkBuddyAutoTrigger" -Confirm:$false
  ```
- **备选方案**：WorkBuddy CLI 本身也支持 `/loop 5m <指令>` 定时任务，但会话退出后任务会清除，不如 Windows 定时任务可靠，所以这里用系统定时任务。
- **不用 Orca 的代价**：没有统一监控面板和自动 worktree 隔离；多窗口并行时靠"每个 Agent 用自己的目录"防冲突。手机上看进度：直接问 Muse，或打开 GitHub 仓库看结果文件。

## 参考

- 无头模式官方文档：https://www.workbuddy.cn/docs/cli/headless
- 安装指南：https://www.workbuddy.cn/docs/cli/installation
