# 4.5.5 实操：在本地构建原型并完成检查

**目标**：不部署、不接入 GitHub，先验证本地原型代码能正常构建并通过全部测试。

**前提**：Linux 或 macOS（Windows 用 WSL）；Node.js 22.19.0 及以上或 24.0.0 及以上、pnpm、Git、Python 3.8 及以上。测试会通过 `python3` 运行服务脚本，缺了它 `pnpm check` 会失败。

| 文件 | 作用 |
|---|---|
| [`build-check.sh`](build-check.sh) | 检查版本，然后在检出目录里依次运行书中的两条命令，最后核对 `lib/` 下的 4 个文件 |

## 步骤

（1）准备代码并进入检出目录。还没有克隆时，用 [`ch01/1.6.2-clone-and-plan/clone.sh`](../../ch01/1.6.2-clone-and-plan/clone.sh)；已经克隆过、想更新时，在仓库目录里 `git pull`。

（2）在检出目录里安装依赖，然后依次执行类型检查、测试和构建：

<!-- >>> book 4.5.5#1 (P1042) -->
```bash
pnpm install
pnpm check
```
<!-- <<< book -->

或者：

```bash
SUPERAGENT_CHECKOUT=~/src/dsh-superagent ch04/4.5.5-build-and-check/build-check.sh
```

**验证**：`pnpm check` 退出码为 0，仓库下出现 `lib/` 目录，里面有 `index.js`、`github-watch.js`、`feishu-watch.js` 和 `client.js`，分别对应主插件、两个 Source 插件和面板。

> 注：`pnpm check` 会跑原型自带的 1000 多个测试。本仓库在 CI 里跑同一条命令时，偶尔会遇到上游 `tests/followups.spec.ts` 里一个对时间敏感的用例超时（机器负载高时出现，单独重跑能通过），这不是你的环境问题。

## 本章其他代码

| 书中位置 | 内容 | 仓库里 |
|---|---|---|
| 4.5.2 节 | bundle 的 `cordis.patch.yml` 开头（插入 3 个服务端插件） | 上游摘录，见 [`reference/upstream-refs.md`](../../reference/upstream-refs.md) |
