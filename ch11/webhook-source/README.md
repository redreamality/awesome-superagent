# 第 11 章 webhook Source：完整代码与测试

书中 11.4～11.6 节按原型扩展手册（`docs/008-cookbook.md`）一步步写出一个名为 `webhook` 的 Source。书里的代码是分段印的；这里把它们拼成能编译、能通过 `pnpm check` 的完整文件，并补上书里只描述、没有印出来的部分。

| 文件 | 内容 | 书中位置 |
|---|---|---|
| [`src/sources/webhook.ts`](src/sources/webhook.ts) | kind、翻译、scope、Channel、Thread 上下文、Policy 部分、执行变量、插件入口与轮询循环 | 11.4.3～11.5.5，共 16 段，全部原样 |
| [`tests/webhook.spec.ts`](tests/webhook.spec.ts) | `host()`、`queue()` 和一整轮轮询的用例（原样），加上表 11-9 其余各行的用例 | 11.6.2 |
| [`prototype.patch`](prototype.patch) | 对原型的改动：KV 条目、构建入口、导出、bundle 插入、插件顺序的测试期望、007 架构文档的两张表 | 11.5.6、11.6.1 |
| [`apply.sh`](apply.sh) | 把以上放进原型检出目录；`--check` 时接着 `pnpm install` 和 `pnpm check` | — |
| [`fake-hookq/`](fake-hookq/) | 按表 11-7 契约实现的假 `hookq`，练习 11-1 和手动联调用；`test.sh` 是它的自测 | 11.4.1、练习 11-1 |

文件里的 `>>> book 11.x.y#n` 到 `<<< book` 之间是书中原样的代码段（`#n` 表示该小节的第 n 段）。区间外的内容是本仓库补的，书里没有。

## 用法

```bash
scripts/fetch-prototype.sh ~/src/dsh-superagent-webhook          # 原型的一份独立检出，钉在本书核对的版本
ch11/webhook-source/apply.sh ~/src/dsh-superagent-webhook --check
```

`pnpm check` 依次运行 `pnpm typecheck`（`tsc --noEmit`）、`pnpm test`（`vitest run`）和 `pnpm build`（`tsdown`），任何一步失败都会停下。构建后 `lib/` 下多出 `webhook-watch.js`。本仓库的 CI 每次提交都在钉住的原型上跑这一步。

> 原型自带的 `tests/followups.spec.ts` 里有一个对时间敏感的用例，机器负载高时偶尔超时，单独重跑能通过；它和 webhook Source 无关。

## 书里没有印出来、这里补上的部分

1. `tests/webhook.spec.ts` 的导入和 `message(id, fields)` 辅助函数。书中 11.6.2 节只描述了它：默认构造一条“alice 在 ops 对话里 @ Agent 的人类消息”。
2. 表 11-9 其余各行的用例：翻译；被打断的一轮保留游标；`send` 成功为 `sent`、只有 410 为 `gone`、其他失败抛出；经 `SourceRegistry.threadContext` 读 Thread 上下文；插件注册、`setupPending`、注销和逃出循环的失败变成健康状态；Policy 部分与准入行。另加一组用假 `hookq` 端到端跑的用例（不用 mock）。
3. `docs/007-architecture.md` 的模块表和测试表各加一行，否则 `tests/docs.spec.ts` 失败（检查清单第 10 项）。
4. `repliesTo`（11.5.2 节）照书写进了 kind。示例的 `hookq` 没有 `reply_to` 字段，`meta.replyTo` 永远不会被设置，所以它总是返回 `undefined`，不影响行为。

## 四处注册（11.5.6、11.6.1）

`prototype.patch` 里的改动，对应书中这几段。游标键登记到 `src/kv.ts` 的 `KV` 对象：

<!-- >>> book 11.5.6#1 (P3234) -->
```ts
  webhook: { cursor: record<number>('webhook-cursor') },
```
<!-- <<< book -->

第一处，`tsdown.config.ts` 给新模块加一个独立的构建入口：

<!-- >>> book 11.6.1#1 (P3242) -->
```ts
entry: { index: 'src/index.ts', 'github-watch': 'src/sources/github.ts', 'feishu-watch': 'src/sources/feishu.ts',
  'webhook-watch': 'src/sources/webhook.ts' },
```
<!-- <<< book -->

第二处，`package.json` 的 `exports`：

<!-- >>> book 11.6.1#2 (P3244) -->
```json
"./webhook-watch": "./lib/webhook-watch.js"
```
<!-- <<< book -->

第三处，bundle 自带的 `cordis.patch.yml` 的 `insert` 列表，放在飞书条目之后，默认禁用：

<!-- >>> book 11.6.1#3 (P3246) -->
```yaml
    - id: dsh-superagent-webhook
      name: dsh-superagent/webhook-watch
      disabled: true
```
<!-- <<< book -->

第四处，`tests/bundle-patch.spec.ts` 里插件顺序的期望：

<!-- >>> book 11.6.1#4 (P3248) -->
```ts
  expect(rows.map(row => row.id)).toEqual(['dsh-superagent', 'dsh-superagent-github', 'dsh-superagent-feishu', 'dsh-superagent-webhook',
    'dsh-superagent-worker-preset', 'dsh-superagent-router-preset'])
```
<!-- <<< book -->

写完后在原型目录运行：

<!-- >>> book 11.6.2#4 (P3288) -->
```bash
pnpm check
```
<!-- <<< book -->

## 本章其他代码

| 书中位置 | 内容 | 仓库里 |
|---|---|---|
| 11.3.1 节 | `SourceKind` 接口 | 上游摘录，见 [`reference/upstream-refs.md`](../../reference/upstream-refs.md) |
| 11.3.2 节 | GitHub Source 的插件入口 | 同上 |
| 11.6.4 节 | `Tool` 抽象 | 同上 |
| 11.6.1 节实操框 | 在 superagent profile 中启用 webhook Source | [`../11.6.1-enable-webhook/`](../11.6.1-enable-webhook/) |
| 动手练习 11-1 | 实现 webhook Source 并用脚本模拟 hookq | 参考答案就是本目录；步骤见 [`solutions/ch11-webhook/`](../../solutions/ch11-webhook/) |
