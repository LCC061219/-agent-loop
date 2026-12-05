# md-checker

轻量命令行检查器，检查 Markdown 任务文件是否包含三个必需部分：「任务名称」「目标」「验收标准」。仅使用 Python 标准库，无第三方依赖，不访问网络。

## 运行方式

```bash
python3 md-checker/check_md.py <文件路径>
```

退出码：

| 退出码 | 含义 |
| --- | --- |
| 0 | 三个必需部分齐全 |
| 1 | 缺少一个或多个必需部分（逐项列出缺失项） |
| 2 | 参数错误或文件无法读取 |

判定规则：解析 Markdown ATX 标题（`#` 至 `######`），标题文本中包含某个必需部分名称即视为该部分存在，例如 `## 背景与目标` 视为包含「目标」；代码块（三反引号或三波浪号）内的标题不计入。

## 示例

通过示例：

```bash
$ python3 md-checker/check_md.py md-checker/samples/pass-sample.md
PASS: md-checker/samples/pass-sample.md 包含全部三个必需部分：任务名称、目标、验收标准
# 退出码 0
```

失败示例（缺少「目标」）：

```bash
$ python3 md-checker/check_md.py md-checker/samples/fail-sample-1.md
FAIL: md-checker/samples/fail-sample-1.md 缺少以下必需部分：
  - 目标
# 退出码 1
```

失败示例（缺少「验收标准」）：

```bash
$ python3 md-checker/check_md.py md-checker/samples/fail-sample-2.md
FAIL: md-checker/samples/fail-sample-2.md 缺少以下必需部分：
  - 验收标准
# 退出码 1
```

## 自动化测试

```bash
python3 -m unittest discover md-checker
# 或
python3 md-checker/test_check_md.py
```

测试覆盖三项齐全、分别缺少「任务名称」「目标」「验收标准」、标题包含名称的宽松匹配、代码块内标题忽略，以及 CLI 的通过与失败路径。

## 环境说明

需要 Python 3。若系统 `python3` 是 Microsoft Store 占位程序（执行无输出、退出码 49），请改用本机实际安装的 Python 解释器，例如：

```bash
PY="/c/Users/李诚城/.cache/codex-runtimes/codex-primary-runtime/dependencies/python/python.exe"
"$PY" md-checker/check_md.py <文件路径>
```

## 文件清单

- `check_md.py`：检查器主脚本
- `test_check_md.py`：`unittest` 自动化测试
- `README.md`：本说明
- `samples/pass-sample.md`：通过样例
- `samples/fail-sample-1.md`：失败样例（缺少「目标」）
- `samples/fail-sample-2.md`：失败样例（缺少「验收标准」）
