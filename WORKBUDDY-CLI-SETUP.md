# WorkBuddy CLI 自动触发配置清单

目标：Muse 把派活写进 GitHub 仓库后，你电脑上的 WorkBuddy CLI 自动发现并执行，你不用再手动在 WorkBuddy 界面里喊它。

整体流程：
1. Muse 写 `tasks/DISPATCH.md`（派活指令）并提交到仓库
2. 你电脑上的监听脚本每 5 分钟检查一次仓库
3. 发现新派活 → 自动调用 `codebuddy -p -y` 无头执行
4. WorkBuddy 把结果写回仓库 → Muse 巡检自动接手初审

---

## 第一步：安装 WorkBuddy Code CLI（只需做一次）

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

## 第二步：登录（只需做一次）

在 PowerShell 里运行：
```powershell
codebuddy
```
首次启动会提示登录方式（中国站 / 国际站 / 企业域名），按提示用你的账号登录即可。登录状态会保存到 `%USERPROFILE%\.codebuddy`，之后脚本调用不需要再登录。

## 第三步：把仓库克隆到电脑上（只需做一次）

```powershell
cd $HOME
git clone https://github.com/LCC061219/-agent-loop.git
cd -agent-loop
```

## 第四步：创建自动触发脚本

在仓库目录下新建文件 `auto-trigger.ps1`，内容如下：

```powershell
# auto-trigger.ps1 — 监听仓库新派活，自动触发 WorkBuddy CLI 执行
$ErrorActionPreference = "Continue"
$repo = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $repo

# 拉取最新内容
git pull --quiet 2>$null

# 检查是否有未处理的派活文件
$dispatch = Join-Path $repo "tasks\DISPATCH.md"
$marker = Join-Path $repo ".dispatch-done"

if ((Test-Path $dispatch) -and (-not (Test-Path $marker))) {
    $hash = (Get-FileHash $dispatch -Algorithm SHA256).Hash
    $oldHash = ""
    if (Test-Path $marker) { $oldHash = Get-Content $marker -Raw }

    if ($hash -ne $oldHash) {
        # 发现新派活，调用 WorkBuddy 无头执行
        codebuddy -p -y "读 tasks/DISPATCH.md 并按里面的指令执行 T1、T2、T3，结果分别写到 tasks/T1-result.md、tasks/T2-result.md、tasks/T3-result.md，然后 git 提交并推送到 main 分支。"

        # 记录已处理，避免重复执行
        Set-Content -Path $marker -Value $hash
        git add .dispatch-done
        git commit -m "mark dispatch handled" --quiet
        git push --quiet
    }
}
```

说明：
- `-p -y` 是无头模式必需参数：`-p` 非交互运行，`-y` 跳过权限确认（否则文件读写会被拦截）
- 脚本用文件哈希判断是不是新派活，处理过一次就不再重复跑
- WorkBuddy 执行完会自己 git 提交结果，Muse 这边巡检会自动发现并初审

## 第五步：设置 Windows 定时任务（每 5 分钟自动跑一次脚本）

打开 PowerShell（不需要管理员），执行：

```powershell
$repo = "$HOME\-agent-loop"
$action = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-NoProfile -ExecutionPolicy Bypass -File `"$repo\auto-trigger.ps1`""
$trigger = New-ScheduledTaskTrigger -Once -At (Get-Date) -RepetitionInterval (New-TimeSpan -Minutes 5) -RepetitionDuration (New-TimeSpan -Days 3650)
Register-ScheduledTask -TaskName "WorkBuddyAutoTrigger" -Action $action -Trigger $trigger -Description "监听 agent-loop 仓库新派活并自动触发 WorkBuddy CLI"
```

设置完成后，电脑开着机、联网的情况下，脚本会每 5 分钟自动检查一次。

查看任务是否在跑：
```powershell
Get-ScheduledTask -TaskName "WorkBuddyAutoTrigger" | Select-Object State
```

## 第六步：测试一遍

1. 先手动跑一次脚本，确认没报错：
   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\-agent-loop\auto-trigger.ps1"
   ```
2. 然后告诉 Muse「派活」，Muse 会把新的 DISPATCH.md 写进仓库
3. 最多等 5 分钟，WorkBuddy 会自动开工，结果自动回写仓库
4. Muse 巡检（每 10 分钟）发现结果后自动初审，你只需要在最后看审查结论

---

## 注意事项

- **电脑要开着**：定时任务只在电脑开机联网时运行。关机期间的派活会在下次开机后自动补上（脚本每次都先 git pull）。
- **-y 参数的风险**：无头模式跳过了所有权限确认，WorkBuddy 可以直接读写文件、跑命令。只在你自己的仓库目录里用，不要在不信任的目录跑。
- **换任务时**：如果 Muse 换了一份新的 DISPATCH.md（内容变了），哈希会变，脚本会自动重新触发，不用手动删标记文件。
- **想停掉自动触发**：
  ```powershell
  Unregister-ScheduledTask -TaskName "WorkBuddyAutoTrigger" -Confirm:$false
  ```
- **备选方案**：WorkBuddy CLI 本身也支持 `/loop 5m <指令>` 定时任务，但会话退出后任务会清除，不如 Windows 定时任务可靠，所以这里用系统定时任务。

## 参考

- 无头模式官方文档：https://www.workbuddy.cn/docs/cli/headless
- 安装指南：https://www.workbuddy.cn/docs/cli/installation
