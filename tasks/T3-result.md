# T3 结果 — 自动化测试与使用说明

## 做了什么

- 新建 `md-checker/test_check_md.py`，使用 Python 标准库 `unittest`，共 13 个测试用例：
  - `TestFindMissingSections`（6 项）：三项齐全；分别缺少「任务名称」「目标」「验收标准」；标题文本包含名称（如 `## 背景与目标`）时视为存在；代码块内的标题被忽略。
  - `TestSampleFiles`（3 项）：直接调用 `check_file()` 校验 T2 三个样例的预期结果。
  - `TestCommandLine`（4 项）：CLI 通过路径、缺少「目标」、缺少「验收标准」、无参数时的用法提示与退出码。
  - 测试通过 `os.path.dirname(__file__)` 定位样例，不依赖当前工作目录；不访问网络，不依赖第三方库。
- 新建 `md-checker/README.md`：包含运行方式、退出码含义、判定规则、通过/失败两种示例命令及预期输出、测试命令、环境说明和文件清单。
- 未修改 T1 检查器与 T2 样例；未发现需要打回的缺陷；未修改任何既有文件。

## 测试运行命令与完整输出

命令一：
```
python3 -m unittest discover md-checker
```
实际（本机 `python3` 为 Store 占位程序，改用完整 Python 3.12.16）：
```
$ PY="/c/Users/李诚城/.cache/codex-runtimes/codex-primary-runtime/dependencies/python/python.exe"
$ "$PY" -m unittest discover md-checker
.............
----------------------------------------------------------------------
Ran 13 tests in 0.159s

OK
[exit=0]
```

命令二：
```
python3 md-checker/test_check_md.py
```
实际：
```
$ "$PY" md-checker/test_check_md.py
.............
----------------------------------------------------------------------
Ran 13 tests in 0.119s

OK
[exit=0]
```

两种运行方式均通过，13/13 测试成功，无失败、无错误、无跳过。

## 使用说明要点

- 运行：`python3 md-checker/check_md.py <文件路径>`。
- 退出码：`0` 三项齐全；`1` 缺失并逐项列出；`2` 参数错误或文件无法读取。
- 通过示例输出：`PASS: <路径> 包含全部三个必需部分：任务名称、目标、验收标准`（退出码 0）。
- 失败示例输出：`FAIL: <路径> 缺少以下必需部分：` 每行列出 `  - <缺失项>`（退出码 1）。
- 判定规则：标题文本包含必需部分名称即视为存在（如 `## 背景与目标` 含「目标」）；代码块内的标题不计入。
- 测试命令：`python3 -m unittest discover md-checker` 或 `python3 md-checker/test_check_md.py`。

## 遇到的问题

- PATH 中的 `python3`/`python` 是 Microsoft Store 占位程序，无法执行；Comfy Desktop 自带的 Python 3.13.12 缺少 `unittest` 模块，最初导致 `ModuleNotFoundError: No module named 'unittest'`。已改用本机完整的 Python 3.12.16（`C:\Users\李诚城\.cache\codex-runtimes\codex-primary-runtime\dependencies\python\python.exe`）运行，13 项测试全部通过。此问题属于本机环境，与代码无关；README 已写入环境说明。
- T1 检查器与 T2 样例均满足要求，无需打回。
