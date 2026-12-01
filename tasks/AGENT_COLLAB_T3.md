# 任务编号：T3

目标：为 Markdown 检查器编写自动化测试，覆盖通过场景和缺失内容场景。

输入：
- 架构师计划文件 `tasks/AGENT_COLLAB_TEST_PLAN.md`。
- T1 任务文件 `tasks/AGENT_COLLAB_T1.md`（检查器行为定义）。
- T2 样例文件（`markdown_checker/samples/`，可直接复用）。

要求：
1. 测试文件放在 `markdown_checker/` 项目目录内（建议 `markdown_checker/test_checker.py`），使用 Python 标准库（`unittest` 或等效方式），不引入第三方依赖。
2. 至少覆盖以下场景：
   - 包含三个必需部分的输入 → 判定通过；
   - 分别缺少“任务名称”“目标”“验收标准” → 判定失败且指出对应缺失项；
   - 文件不存在或参数缺失 → 给出错误提示而非崩溃。
3. 测试应能一条命令运行（如 `python3 -m unittest` 或 `python3 markdown_checker/test_checker.py`），并在结果文件中记录运行命令与完整输出。
4. 测试不得依赖网络，不得修改仓库现有文件。

输出格式：
- 新增测试文件到 `markdown_checker/` 目录。
- 完成后在 `tasks/` 下新建 `AGENT_COLLAB_T3-result.md`，写明：测试文件清单、覆盖场景列表、运行命令与完整输出（全部通过）。

验收标准：
- [ ] 自动化测试覆盖通过场景和缺失内容场景（三个必需部分逐个缺失）。
- [ ] 测试可一条命令运行且全部通过，结果文件中附完整输出。
- [ ] 只使用 Python 标准库，无网络依赖。
- [ ] 未修改 `PLAN.md`、`PROTOCOL.md`，未覆盖现有模板文件。
- [ ] `tasks/AGENT_COLLAB_T3-result.md` 已提交。

禁止：
- 不接入网络、数据库或第三方 API。
- 不增加与本次检查无关的功能。
- 不修改 `PLAN.md`、`PROTOCOL.md`。
- 不把尚未执行的阶段标记为已完成。
