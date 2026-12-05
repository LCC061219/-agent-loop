# T1 结果 — 检查器核心逻辑

## 做了什么

- 新建 `md-checker/check_md.py`，仅使用 Python 标准库 `re` 与 `sys`，无第三方依赖、无网络/数据库调用。
- 用法：`python3 md-checker/check_md.py <文件路径>`。
- 检测规则：逐行解析 Markdown ATX 标题（`#` ~ `######`），标题文本中包含「任务名称」「目标」「验收标准」之一即视为该部分存在（例如 `## 背景与目标` 视为包含「目标」）。忽略 fenced code block 内的标题，避免误判。
- 退出码：`0` 表示三项齐全；`1` 表示缺失并逐项列出缺失名称；`2` 表示参数错误或文件无法读取。
- 新增文件全部位于 `md-checker/` 目录内，未修改 PLAN.md、PROTOCOL.md 等既有文件。

关键函数：`heading_title()`（解析标题文本）、`find_missing_sections()`（返回缺失项列表）、`check_file()`（读文件并检查）、`main()`（CLI 与退出码）。

## 运行命令

标准命令（任务规格）：
```
python3 md-checker/check_md.py <文件路径>
```

本机 `python3` 是 Microsoft Store 占位程序（无法执行），因此实际验证使用本机完整 Python 3.12.16：
```
PY="/c/Users/李诚城/.cache/codex-runtimes/codex-primary-runtime/dependencies/python/python.exe"
"$PY" md-checker/check_md.py md-checker/samples/pass-sample.md
"$PY" md-checker/check_md.py md-checker/samples/fail-sample-1.md
```

## 实际输出

通过场景：
```
$ python3 md-checker/check_md.py md-checker/samples/pass-sample.md
PASS: md-checker/samples/pass-sample.md 包含全部三个必需部分：任务名称、目标、验收标准
[exit=0]
```

失败场景（缺少「目标」）：
```
$ python3 md-checker/check_md.py md-checker/samples/fail-sample-1.md
FAIL: md-checker/samples/fail-sample-1.md 缺少以下必需部分：
  - 目标
[exit=1]
```

失败场景（缺少「验收标准」）：
```
$ python3 md-checker/check_md.py md-checker/samples/fail-sample-2.md
FAIL: md-checker/samples/fail-sample-2.md 缺少以下必需部分：
  - 验收标准
[exit=1]
```

附加验证（缺少「任务名称」，说明任意一项缺失都能被检出）：
```
$ python3 md-checker/check_md.py tasks/T1-checker-core.md
FAIL: tasks/T1-checker-core.md 缺少以下必需部分：
  - 任务名称
[exit=1]
```

参考文件（验证「背景与目标」可识别为「目标」）：
```
$ python3 md-checker/check_md.py tasks/AGENT_COLLAB_TEST_PLAN.md
PASS: tasks/AGENT_COLLAB_TEST_PLAN.md 包含全部三个必需部分：任务名称、目标、验收标准
[exit=0]
```

## 遇到的问题

- 本机 PATH 中的 `python3`/`python` 指向 Microsoft Store 占位程序，执行直接以退出码 49 结束且无输出。曾尝试 Comfy Desktop 自带的 Python 3.13.12，可运行检查器但缺少 `unittest` 模块；最终统一使用本机完整的 Python 3.12.16 完成验证。脚本本身按标准 `python3` 命令编写，换用任意正常 Python 3 环境即可运行。
- 无其他问题，无缺陷需打回。
