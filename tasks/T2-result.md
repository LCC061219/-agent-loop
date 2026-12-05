# T2 结果 — 通过/失败样例

## 做了什么

在 `md-checker/samples/` 下新增三个样例文件，每个文件顶部均有 HTML 注释写明预期结果：

| 文件 | 顶部注释 | 内容构成 |
| --- | --- | --- |
| `pass-sample.md` | `<!-- 预期：通过 -->` | 包含「任务名称」「目标」「验收标准」三部分 |
| `fail-sample-1.md` | `<!-- 预期：失败，缺少：目标 -->` | 有任务名称、验收标准，缺「目标」 |
| `fail-sample-2.md` | `<!-- 预期：失败，缺少：验收标准 -->` | 有任务名称、目标，缺「验收标准」 |

两个失败样例的缺失项互不相同（分别为「目标」和「验收标准」）。未修改 T1 检查器代码，未修改任何既有文件。

## 运行命令

```
PY="/c/Users/李诚城/.cache/codex-runtimes/codex-primary-runtime/dependencies/python/python.exe"
for f in md-checker/samples/*.md; do "$PY" md-checker/check_md.py "$f"; echo "[exit=$?]"; done
```

## 预期与实际运行结果对照表

| 样例 | 预期结果 | 实际输出 | 退出码 | 是否一致 |
| --- | --- | --- | --- | --- |
| `pass-sample.md` | 通过 | `PASS: md-checker/samples/pass-sample.md 包含全部三个必需部分：任务名称、目标、验收标准` | 0 | 一致 |
| `fail-sample-1.md` | 失败，缺少：目标 | `FAIL: md-checker/samples/fail-sample-1.md 缺少以下必需部分：` + `  - 目标` | 1 | 一致 |
| `fail-sample-2.md` | 失败，缺少：验收标准 | `FAIL: md-checker/samples/fail-sample-2.md 缺少以下必需部分：` + `  - 验收标准` | 1 | 一致 |

完整终端输出：
```
===== md-checker/samples/pass-sample.md =====
PASS: md-checker/samples/pass-sample.md 包含全部三个必需部分：任务名称、目标、验收标准
[exit=0]
===== md-checker/samples/fail-sample-1.md =====
FAIL: md-checker/samples/fail-sample-1.md 缺少以下必需部分：
  - 目标
[exit=1]
===== md-checker/samples/fail-sample-2.md =====
FAIL: md-checker/samples/fail-sample-2.md 缺少以下必需部分：
  - 验收标准
[exit=1]
```

## 遇到的问题

- 编写失败样例时注意到一个陷阱：若标题（含 H1）里出现被断言为缺失的词（如 `# 示例：缺少目标`），检查器按标题文本包含规则会误判为该项存在。已调整样例标题措辞，确保只有注释中出现缺失项名称，标题中均不含该词，从而准确演示失败场景。样例按要求独立完成，未为此改动 T1 检查器。
- 本机 `python3` 为 Microsoft Store 占位程序，实际验证使用本机完整 Python 3.12.16（与 T1 相同）。
- 无其他问题。
