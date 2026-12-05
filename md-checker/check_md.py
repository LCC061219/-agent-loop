#!/usr/bin/env python3
"""检查 Markdown 任务文件是否包含三个必需部分。

用法: python3 md-checker/check_md.py <文件路径>

退出码:
    0  全部三个必需部分齐全
    1  缺少一个或多个必需部分
    2  参数错误或文件无法读取
"""

import re
import sys

REQUIRED_SECTIONS = ("任务名称", "目标", "验收标准")

_HEADING_RE = re.compile(r"^[ \t]{0,3}(#{1,6})[ \t]+(.+?)[ \t]*$")


def heading_title(line):
    """返回 ATX 标题的纯文本；不是标题时返回 None。"""
    match = _HEADING_RE.match(line.rstrip("\r\n"))
    if not match:
        return None
    # 去掉可选的结尾 #（如 "## 目标 ##"）
    return re.sub(r"[ \t]+#+[ \t]*$", "", match.group(2)).strip()


def find_missing_sections(text):
    """返回 text 中缺失的必需部分列表，顺序与 REQUIRED_SECTIONS 一致。"""
    present = set()
    fence = None
    for raw_line in text.splitlines():
        line = raw_line.strip()
        if fence:
            if line.startswith(fence):
                fence = None
            continue
        if line.startswith("```") or line.startswith("~~~"):
            fence = line[:3]
            continue
        title = heading_title(raw_line)
        if title is None:
            continue
        # 标题中包含该名称即视为该部分存在，如 "背景与目标" 含有 "目标"
        for name in REQUIRED_SECTIONS:
            if name in title:
                present.add(name)
    return [name for name in REQUIRED_SECTIONS if name not in present]


def check_file(path):
    """读取并检查文件，返回缺失的必需部分列表。"""
    with open(path, "r", encoding="utf-8-sig") as handle:
        return find_missing_sections(handle.read())


def main(argv=None):
    argv = sys.argv[1:] if argv is None else argv
    if len(argv) != 1:
        print("用法: python3 md-checker/check_md.py <文件路径>", file=sys.stderr)
        return 2

    path = argv[0]
    try:
        missing = check_file(path)
    except OSError as exc:
        print("错误：无法读取文件 {!r}：{}".format(path, exc), file=sys.stderr)
        return 2

    if not missing:
        print("PASS: {} 包含全部三个必需部分：任务名称、目标、验收标准".format(path))
        return 0

    print("FAIL: {} 缺少以下必需部分：".format(path))
    for name in missing:
        print("  - {}".format(name))
    return 1


if __name__ == "__main__":
    sys.exit(main())
