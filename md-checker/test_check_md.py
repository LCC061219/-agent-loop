#!/usr/bin/env python3
"""check_md.py 的自动化测试（仅使用标准库 unittest）。"""

import os
import subprocess
import sys
import unittest

from check_md import check_file, find_missing_sections

HERE = os.path.dirname(os.path.abspath(__file__))
SAMPLES_DIR = os.path.join(HERE, "samples")
CHECKER = os.path.join(HERE, "check_md.py")


def sample(name):
    return os.path.join(SAMPLES_DIR, name)


class TestFindMissingSections(unittest.TestCase):
    def test_all_sections_present(self):
        text = "\n".join([
            "# 示例", "## 任务名称", "任务描述",
            "## 目标", "要做的事", "## 验收标准", "完成条件",
        ])
        self.assertEqual(find_missing_sections(text), [])

    def test_missing_goal(self):
        text = "\n".join(["# 示例", "## 任务名称", "任务描述", "## 验收标准", "完成条件"])
        self.assertEqual(find_missing_sections(text), ["目标"])

    def test_missing_criteria(self):
        text = "\n".join(["# 示例", "## 任务名称", "任务描述", "## 目标", "要做的事"])
        self.assertEqual(find_missing_sections(text), ["验收标准"])

    def test_missing_name(self):
        text = "\n".join(["# 示例", "## 目标", "要做的事", "## 验收标准", "完成条件"])
        self.assertEqual(find_missing_sections(text), ["任务名称"])

    def test_heading_containing_name_counts(self):
        text = "\n".join([
            "# 示例", "## 任务名称", "任务描述",
            "## 背景与目标", "要做的事", "## 验收标准", "完成条件",
        ])
        self.assertEqual(find_missing_sections(text), [])

    def test_heading_inside_code_block_is_ignored(self):
        text = "\n".join([
            "# 示例", "```markdown", "## 任务名称", "```",
            "## 目标", "要做的事", "## 验收标准", "完成条件",
        ])
        self.assertEqual(find_missing_sections(text), ["任务名称"])


class TestSampleFiles(unittest.TestCase):
    def test_pass_sample(self):
        self.assertEqual(check_file(sample("pass-sample.md")), [])

    def test_fail_sample_1(self):
        self.assertEqual(check_file(sample("fail-sample-1.md")), ["目标"])

    def test_fail_sample_2(self):
        self.assertEqual(check_file(sample("fail-sample-2.md")), ["验收标准"])


class TestCommandLine(unittest.TestCase):
    def run_checker(self, *args):
        return subprocess.run(
            [sys.executable, CHECKER] + list(args),
            capture_output=True, text=True,
        )

    def test_cli_pass(self):
        result = self.run_checker(sample("pass-sample.md"))
        self.assertEqual(result.returncode, 0)
        self.assertIn("PASS", result.stdout)

    def test_cli_fail_missing_goal(self):
        result = self.run_checker(sample("fail-sample-1.md"))
        self.assertEqual(result.returncode, 1)
        self.assertIn("FAIL", result.stdout)
        self.assertIn("  - 目标", result.stdout)

    def test_cli_fail_missing_criteria(self):
        result = self.run_checker(sample("fail-sample-2.md"))
        self.assertEqual(result.returncode, 1)
        self.assertIn("  - 验收标准", result.stdout)

    def test_cli_without_argument(self):
        result = self.run_checker()
        self.assertEqual(result.returncode, 2)
        self.assertIn("用法", result.stderr)


if __name__ == "__main__":
    unittest.main()
