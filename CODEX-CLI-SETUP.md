# Codex 自动终审配置清单

配合 WORKBUDDY-CLI-SETUP.md 使用。目标：Muse 初审通过后，自动触发 Codex 做终审，全程不用手动喊。

## 1. 安装 Codex CLI

需要 Node.js 18+。如果没有 npm，先去 nodejs.org 装 Node.js LTS。

```powershell
npm install -g @openai/codex
codex --version
```

## 2. 登录（只需一次）

```powershell
codex login
```

按提示用 ChatGPT 账号登录（或按官方文档用 API key）。登录状态会保存下来，之后脚本自动调用不用再登。

## 3. 运行一键配置脚本

从仓库下载 setup-codex-trigger.ps1，在 PowerShell 里运行：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\setup-codex-trigger.ps1
```

脚本会：把 codex-trigger.ps1 写入 Codex 工作区仓库、注册每 5 分钟的定时任务 CodexFinalReviewTrigger。

## 4. 测试

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File "C:\Users\李诚城\AI-Headquarters\Codex-Workspace\-agent-loop\codex-trigger.ps1"
```

仓库里已有待执行的 reviews/FINAL_REVIEW_REQUEST.md，这次测试会直接开跑 T1–T3 终审。日志在 codex-trigger.log。

## 工作原理

- Muse 初审通过后更新 reviews/FINAL_REVIEW_REQUEST.md 并推送
- 监听脚本检测到该文件内容变化，自动运行 `codex exec --sandbox workspace-write` 让 Codex 按请求文件做终审
- Codex 把终审意见写入 reviews/final-review.md（不自己提交），脚本负责 git 提交推送
- Muse 巡检发现终审结果后通知用户拍板
- 失败自动重试，最多 3 次，避免无限烧额度；带锁防并发

## 注意

- 电脑要开机联网，定时任务才会跑
- Codex 用的是你自己的 ChatGPT/Codex 额度
- workspace-write 沙箱只允许写工作区内文件，推送由脚本在沙箱外完成
