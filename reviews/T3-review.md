# T3 初审 — 自动化测试与使用说明

- 审查人：Muse（监工）
- 审查日期：2026-12-05
- 对应结果：`tasks/T3-result.md`（提交 c6bda8e0）
- 结论：**通过**，可送 GPT/Codex 终审

## 逐条验收

- [x] 自动化测试覆盖通过场景和至少两种缺失内容场景，全部通过：`md-checker/test_check_md.py` 共 13 个用例（核心逻辑 6 项、样例文件 3 项、命令行 4 项）。Muse 本地实跑 `python3 -m unittest discover md-checker`，13/13 通过，退出码 0，与回交记录一致。
- [x] 使用说明包含运行方式和示例：`md-checker/README.md` 包含运行方式、退出码含义、判定规则，以及通过/失败两种示例命令及预期输出。
- [x] 测试不依赖网络和第三方库：测试仅用标准库 `unittest`、`os`、`subprocess`、`sys`，不访问网络。
- [x] 所有新增文件位于 `md-checker/` 目录内，未修改 T1 检查器与 T2 样例。

## 备注

- 回交中记录的本机 Python 环境问题（Store 占位程序、Comfy 自带 Python 缺 `unittest`）属于环境问题，已在 README 中说明，不构成缺陷。
- T1、T2、T3 三项结果相互一致，无需打回。
