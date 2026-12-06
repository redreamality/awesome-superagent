# 5.3 实操：为Agent账号创建gh包装脚本

**目标**：得到一个只使用 Agent 账号凭据的 `gh-agent` 命令。

**前提**：Agent 账号已建好，对目标仓库有写权限；`gh` 版本不低于 2.48。

| 文件 | 作用 |
|---|---|
| [`create-gh-agent.sh`](create-gh-agent.sh) | 书中第（1）步的命令原样：创建包装脚本、登录、读 login |
| [`gh-agent`](gh-agent) | 包装脚本本身，想手动安装时复制到 `~/.local/bin/` 并加执行权限 |

## 步骤

（1）运行下面的命令，创建包装脚本、登录并读取 login（即 `ch05/5.3-gh-agent/create-gh-agent.sh`）：

<!-- >>> book 5.3#1 (P1152) -->
```bash
mkdir -p ~/.local/bin
cat > ~/.local/bin/gh-agent <<'EOF'
#!/bin/sh
GH_CONFIG_DIR="$HOME/.config/gh-agent" exec gh "$@"
EOF
chmod +x ~/.local/bin/gh-agent
gh-agent auth login
gh-agent api user --jq .login
```
<!-- <<< book -->

（2）执行 `gh-agent auth login` 时，按提示用 **Agent 账号**登录，不要用你的账号。提示 `command not found` 说明 `~/.local/bin` 不在 PATH 上，改用 `~/.local/bin/gh-agent auth login`。面板里要填绝对路径。

（3）记下 `gh-agent` 的绝对路径（例如 `/home/me/.local/bin/gh-agent`），后面要填进面板：

```bash
echo "$HOME/.local/bin/gh-agent"
```

**验证**：最后一条命令打印的是 Agent 账号的 login，不是你自己的。

第 10 章“指定提交作者并开启 auto-merge”要用的第二个账号（`gh-merge`）照这个写法再做一份，只把 `gh-agent` 换成 `gh-merge`。
