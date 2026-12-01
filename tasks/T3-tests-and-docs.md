# T3 — 自动化测试与使用说明

## 目标
为检查器提供自动化测试和使用说明，覆盖通过场景和缺失内容场景。

## 输入
- `tasks/T1-checker-core.md`（检查器规格）
- `tasks/T2-samples.md`（样例文件）

## 输出格式
- 测试文件：`md-checker/test_check_md.py`，使用 Python 标准库 `unittest`，可通过 `python3 -m unittest discover md-checker` 或 `python3 md-checker/test_check_md.py` 运行
- 使用说明：`md-checker/README.md`，包含运行方式和示例（含通过与失败两种示例命令及预期输出）

## 验收标准
- [ ] 自动化测试覆盖通过场景和至少两种缺失内容场景，全部通过
- [ ] 使用说明包含运行方式和示例
- [ ] 测试不依赖网络和第三方库
- [ ] 所有新增文件位于 `md-checker/` 目录内

## 禁止事项
- 不修改 T1 检查器和 T2 样例来迁就测试；如发现缺陷，在回交中报告并打回 T1
- 不修改根目录 PLAN.md、PROTOCOL.md 及其他既有文件

## 回交
完成后将结果写入 `tasks/T3-result.md`，包含：测试运行命令与完整输出、使用说明要点。
