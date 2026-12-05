# T1 初审 — 检查器核心逻辑

- 审查人：Muse（监工）
- 审查日期：2026-12-05
- 对应结果：`tasks/T1-result.md`（提交 c6bda8e0）
- 结论：**通过**，可送 GPT/Codex 终审

## 逐条验收

- [x] 对包含三个必需部分的 Markdown 文件返回通过状态：Muse 在本地克隆中实跑 `python3 md-checker/check_md.py md-checker/samples/pass-sample.md`，输出 PASS，退出码 0。
- [x] 缺少任一必需部分时返回失败状态并指出缺失项：实跑 fail-sample-1（缺「目标」）、fail-sample-2（缺「验收标准」），均输出 FAIL 并逐项列出缺失项，退出码 1，与回交记录一致。
- [x] 仅使用 Python 标准库：`check_md.py` 仅 import `re`、`sys`，无第三方依赖、无网络/数据库调用。
- [x] 所有新增文件位于 `md-checker/` 目录内：检查器、样例、测试、README 均在 `md-checker/` 下，未修改 PLAN.md、PROTOCOL.md 等既有文件。

## 备注

- 回交中记录的本机 `python3` 为 Microsoft Store 占位程序问题属于环境问题，脚本按标准 `python3` 命令编写，不构成缺陷。
- 判定规则（标题文本包含必需部分名称即视为存在、代码块内标题忽略）与任务规格一致，已被 T3 测试覆盖。
