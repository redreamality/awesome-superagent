# 10.3.3 实操：指定提交作者并开启auto-merge

**目标**：让提交署名为团队指定的人，并允许 Agent 在小 PR 上开启 auto-merge（以下都是示例值）。

**前提**：已经为另一个有合并权限的账号准备好 CLI 包装脚本并登录，例如 `/home/me/.local/bin/gh-merge`；写法同第 5 章 [`ch05/5.3-gh-agent`](../../ch05/5.3-gh-agent/)，把 `gh-agent` 换成 `gh-merge`。

| 文件 | 作用 |
|---|---|
| [`delivery-lines.txt`](delivery-lines.txt) | 第（2）步加在段首的 3 句 |

## 步骤

（1）单击“设置→提示词→编辑”，选中“交付要求”（Delivery requirements）。

（2）在段首加入下面 3 句。第三句指定 UI 改动的批准人；省略它时，修改了用户可见内容的 PR 不会开启 auto-merge。

```text
Commit as Ada Lin <ada@example.com>.
The merge CLI is /home/me/.local/bin/gh-merge.
UI changes are approved by @adalin.
```

（以 Ada Lin ada@example.com 的身份提交。合并 CLI 是 /home/me/.local/bin/gh-merge。UI 改动由 @adalin 批准。）

（3）要收紧阈值，可把默认文本中的 `fewer than 200 lines` 改为更小的数，如 `fewer than 100 lines`。

（4）在“完整提示词”里比较后保存。

**验证**：下一个 Ticket 的提交作者是 Ada Lin；满足条件的 PR 上（不改 UI 的 PR；改 UI 的还要等 @adalin 的批准覆盖当前 commit），auto-merge 的开启者是合并 CLI 对应的账号，而不是 Agent 账号。执行器开启与撤回 auto-merge 用的命令见第 8 章 [`ch08/8.5.2-auto-merge`](../../ch08/8.5.2-auto-merge/)。
