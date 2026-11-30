# agent-loop — 三 Agent 协同工作区

Muse（监工）+ GPT（架构师）+ WorkBuddy（员工）共用的 GitHub 工作区。
所有任务、结果、审查都落在这个仓库里，它是唯一真相源。

## 目录结构

```
agent-loop/
├── README.md        # 本文件：接入指南
├── PLAN.md          # GPT 填写的任务大纲
├── PROTOCOL.md      # 协同协议（分工、流程、指令格式、审查清单）
├── tasks/           # Muse 拆解的任务指令 + WorkBuddy 回交的结果
└── reviews/         # Muse 的审查记录
```

## 三个 App 怎么接入

### Muse（监工）
- 已连接：通过 GitHub 连接器读写本仓库
- 职责：读 PLAN.md → 拆任务 → 派活 → 巡检 → 初审 → 打回不合格

### GPT（架构师）
- 在 ChatGPT 里连接 GitHub（设置 → 连接器 → GitHub），授权访问本仓库
- 和 GPT 聊想法，让它按 PLAN.md 模板输出大纲
- 把大纲内容贴进 PLAN.md 提交（或让 GPT 通过 GitHub 连接器直接更新文件）
- 终审：把 Muse 初审通过的结果发给 GPT 做最终审查

### WorkBuddy（员工）
- 在 WorkBuddy 里连接 GitHub（设置 → 连接器 → GitHub），授权访问本仓库
- 从 tasks/ 目录读取 Muse 拆好的任务指令执行
- 把结果写回 tasks/ 目录（文件名带任务编号，如 T1-result.md）
- 也可以用 WorkBuddy 的微信远程控制：手机微信发任务，桌面端执行

## 工作流

1. GPT 输出 PLAN.md 大纲
2. Muse 拆成编号任务写入 tasks/
3. WorkBuddy 执行并回交结果到 tasks/
4. Muse 巡检、初审，不合格打回重做
5. GPT 终审 → 用户拍板

详细协议见 PROTOCOL.md。
