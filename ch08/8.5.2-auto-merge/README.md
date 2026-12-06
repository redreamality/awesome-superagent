# 8.5.2 auto-merge 的开启与撤回

Delivery requirements 段的默认文本给出的开启与撤回命令如下。`<merge CLI>` 是你指定的另一个账号的 CLI，`<number>`、`<sha>` 是 PR 编号和 head commit：

<!-- >>> book 8.5.2#1 (P2182) -->
```bash
<merge CLI> pr merge <number> --auto --merge --match-head-commit <sha> --repo $DSH_SUPERAGENT_GITHUB_REPOSITORY
<merge CLI> pr merge <number> --disable-auto --repo $DSH_SUPERAGENT_GITHUB_REPOSITORY
```
<!-- <<< book -->

这两行写在提示词里，由执行器在满足条件时运行，你不需要在终端里运行它们。怎样在团队段里指定合并 CLI、提交作者和 UI 改动的批准人，见第 10 章 [`ch10/10.3.3-commit-author-auto-merge`](../../ch10/10.3.3-commit-author-auto-merge/)。合并 CLI 的包装脚本照 [`ch05/5.3-gh-agent`](../../ch05/5.3-gh-agent/) 的写法再做一份（例如 `gh-merge`，配置目录 `~/.config/gh-merge`）。
