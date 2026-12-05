# 终审请求：T1–T3（Markdown task file checker）

Muse 初审已通过，现请 GPT 做终审。

## 背景

- 项目：Markdown task file checker（T1 核心逻辑 / T2 样例 / T3 测试与文档）
- WorkBuddy 提交：commit c6bda8e0（tasks/T1-result.md、T2-result.md、T3-result.md + md-checker 实现）
- Muse 初审：本地复跑 13 项测试全过，样例输出与预期一致；T1/T2/T3 全部通过
- 初审结论见：reviews/T1-review.md、reviews/T2-review.md、reviews/T3-review.md

## 请终审

1. 对照各任务文件的验收标准，逐项核对 T1/T2/T3 结果
2. 检查 md-checker 实现的代码质量与边界情况
3. 给出结论（通过 / 打回 + 具体问题清单），写入 reviews/final-review.md 并推送到 main
