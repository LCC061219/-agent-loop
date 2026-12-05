# 三 Agent 协同方法

Muse（监工）+ GPT/Codex（架构师）+ WorkBuddy（员工）的完整协同方法。
GitHub 仓库 `LCC061219/-agent-loop` 是唯一真相源，所有任务、结果、审查都落在这个仓库里。

## 一、角色分工

| 角色 | 工具 | 职责 |
|------|------|------|
| 架构师 | GPT / Codex | 和用户聊想法，输出 PLAN.md 大纲，做最终审查（终审） |
| 监工 | Muse | 读 PLAN.md → 拆成编号任务 → 派活 → 每 10 分钟巡检 → 第一轮审查（初审）→ 不合格打回 |
| 员工 | WorkBuddy | 按指令执行，交回结果 |
| 老板 | 用户 | 下达任务、最终拍板部署 |

## 二、完整流程

1. **下任务**：用户把想法发给 Muse（手机 App 或电脑都行）
2. **拆解派活**：Muse 把任务拆成编号任务（T1、T2…），写派活文件推到仓库
3. **自动执行**：用户电脑上的 WorkBuddy 监听脚本检测到新派活，自动开工，结果写回 `tasks/` 并推送
4. **初审**：Muse 巡检发现新结果，按验收标准逐条初审；通过写审查结论，不合格打回并给出修改指令
5. **自动终审**：初审通过后，Muse 更新 `reviews/FINAL_REVIEW_REQUEST.md`；用户电脑上的 Codex 监听脚本检测到变化，自动运行 Codex 做终审，结果写入 `reviews/final-review.md` 并推送
6. **拍板**：Muse 汇总终审结论通知用户，用户确认后部署/交付

全程用户只需要：开始时发一次任务，最后拍一次板。中间不用来回切三个 AI 界面。

## 三、自动接力机制（不用 Orca）

### 本地目录结构（用户电脑）

```
C:\Users\李诚城\AI-Headquarters\
├── Codex-Workspace\-agent-loop\      # Codex 工作区（终审）
└── WorkBuddy-Workspace\-agent-loop\  # WorkBuddy 工作区（执行）
```

### WorkBuddy 自动执行

- WorkBuddy Code CLI 无头模式：`codebuddy -p -y "指令"`（`-p` 非交互，`-y` 跳过权限确认）
- `auto-trigger.ps1` 监听脚本：`git pull` 后比对 `tasks/DISPATCH.md` 的 SHA256，与标记文件不同才触发执行，执行完记录标记避免重复
- Windows 定时任务 `WorkBuddyAutoTrigger`：每 5 分钟跑一次监听脚本
- 日志：`auto-trigger.log`

### Codex 自动终审

- Codex CLI 无头模式：`codex exec --sandbox workspace-write "指令"`（只读默认，加 `workspace-write` 才允许写文件）
- `codex-trigger.ps1` 监听脚本：比对 `reviews/FINAL_REVIEW_REQUEST.md` 的哈希，变化才触发 Codex 终审；Codex 只写 `reviews/final-review.md` 不自己提交，脚本负责 git 提交推送
- 失败自动重试最多 3 次，避免无限烧额度；带锁文件防并发
- Windows 定时任务 `CodexFinalReviewTrigger`：每 5 分钟跑一次
- 日志：`codex-trigger.log`

### Muse 巡检

- 定时巡检 `agent-loop-patrol`：每 10 分钟检查仓库新提交
- 有新大纲 → 自动拆任务；有新结果 → 自动初审；有终审意见 → 汇总通知用户
- 没有新内容时保持安静，不打扰

## 四、安装与配置

| 步骤 | 文档/脚本 |
|------|-----------|
| WorkBuddy CLI 安装 + 登录 | `WORKBUDDY-CLI-SETUP.md` |
| 一键配置本地协同（目录/克隆/监听/定时任务） | `setup-agent-loop.ps1` |
| Codex CLI 安装 + 登录 | `CODEX-CLI-SETUP.md` |
| Codex 自动终审配置 | `setup-codex-trigger.ps1` |

前置条件：

- 用户电脑开机联网（WorkBuddy 和 Codex 都在本地跑）
- WorkBuddy CLI 已登录一次（中国站）
- Codex CLI 已登录一次（ChatGPT 账号或 API key）
- git 已配置用户名和邮箱（脚本提交推送需要）
- Windows PowerShell 5.1 读取无 BOM 的 UTF-8 脚本会乱码，所以仓库里的 .ps1 都是纯 ASCII 版

## 五、派活与审查规则

### 派活指令格式

```
任务编号：T1
目标：（一句话）
输入：（文件/数据/上下文）
要求：（具体步骤或要点，编号列出）
输出格式：（文件类型/结构/字数等）
验收标准：（可勾选的检查点）
禁止：（不要做的事）
```

### 审查清单（Muse 初审用）

- [ ] 输出格式符合要求
- [ ] 验收标准逐条达成
- [ ] 没有编造数据/引用
- [ ] 没有超出范围（做了不该做的）
- [ ] 风格/语气与要求一致

### 打回规则

- 不合格直接打回，给出具体修改指令，不含糊放行
- 终审打回的问题修复后重新走初审 + 终审

## 六、目录结构

```
agent-loop/
├── README.md                  # 接入指南
├── PROTOCOL.md                # 协同协议（分工、流程、指令格式、审查清单）
├── COLLABORATION.md           # 本文件：完整协同方法
├── PLAN.md                    # 任务大纲
├── WORKBUDDY-CLI-SETUP.md     # WorkBuddy CLI 配置清单
├── CODEX-CLI-SETUP.md         # Codex CLI 配置清单
├── setup-agent-loop.ps1       # 一键配置本地协同
├── setup-codex-trigger.ps1    # 一键配置 Codex 自动终审
├── tasks/                     # 派活指令 + WorkBuddy 回交的结果
└── reviews/                   # 初审结论 + 终审请求 + 终审意见
```

## 七、注意事项

- 电脑要开机联网，定时任务才会跑；关机期间的派活会在下次开机后由定时任务接上
- `-y` / `workspace-write` 会跳过权限确认，只在自己的仓库目录里用
- WorkBuddy 用签到积分，Codex 用 ChatGPT/Codex 额度，注意消耗
- 最终部署/交付永远由用户拍板，Agent 不自动上线
- 详细协议见 `PROTOCOL.md`，接入步骤见 `README.md`
