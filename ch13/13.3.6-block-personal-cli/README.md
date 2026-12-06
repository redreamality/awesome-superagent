# 13.3.6 实操：禁止执行器按名字调用你的个人CLI

**目标**：让执行器 Session 按名字调用你个人账号登录的 CLI 时直接失败。

**前提**：服务已运行，`status` 退出码为 0；你知道个人 CLI 的命令名，下文记作 `<personal-cli>`。

| 文件 | 作用 |
|---|---|
| [`check-blocked.sh`](check-blocked.sh) | 第（2）～（3）步：确认 shim 目录里有同名文件，用执行器的 PATH 顺序调用它，核对输出和退出码（只读） |

## 步骤

（1）在面板单击“设置→执行”，在“禁止调用的命令”里填入 `<personal-cli>`，多个命令以空格分隔，然后保存。

（2）列出 shim 目录，确认多了一个同名文件。这个列表改动后，原型会立即重写 shim。

（3）用与执行器相同的 `PATH` 顺序调用它，并查看退出码：

```bash
ls <stateDir>/worker-bin
PATH="<stateDir>/worker-bin:$PATH" <personal-cli> --version; echo $?
```

脚本版（`<stateDir>` 是机器配置里的状态目录，第 5 章填的绝对路径）：

```bash
ch13/13.3.6-block-personal-cli/check-blocked.sh /home/me/.dsh/state/superagent gh
```

**验证**：第二条命令输出 `<personal-cli> is blocked in this installation; use gh, which acts as <agent-login>.`，随后打印 `1`。之后新建的 Ticket 里，执行变量 `DSH_SUPERAGENT_BLOCKED_COMMANDS` 也会列出这个命令，执行器提示词会要求执行器不要运行它。
