# 书中的上游摘录

书里有 13 段代码是从原型仓库摘出来给你**读**的，不需要运行。本仓库不复制它们，只列出处，点链接可以在本书核对的版本（`8c32a9d`，见 [`upstream.lock`](../upstream.lock)）里看到上下文。编号“小节#序号”与仓库其他文件的 `>>> book` 标记一致。

“原样”一列是书中这段里有多少行（不足 12 个字符的行不计）能在上游文件里原样找到：书中有时删去注释、加中文注释或省略一段，所以不一定是全部。

| 编号 | 书中段号 | 上游文件与行 | 原样 | 书中第一行 |
|---|---|---|---|---|
| 3.1.3#1 | P581 | `cordis.patch.yml:40-74` | 10/13 | `# 前台命令等待时间的上限为5秒，之后由shell工具把它转为后台作业`（中文注释为书中所加） |
| 3.2.2#1 | P607 | `prompts/team/communication.md:31-69` | 3/3 | `By default, send one short sentence containing only the user-visible result…` |
| 4.5.2#1 | P972 | `cordis.patch.yml:5-12` | 8/8 | `- insert:` |
| 7.4.4#1 | P1790 | `src/policy.ts:63` | 1/1 | `Explicit requests to correct a typo, wording, punctuation…`（copy 规则） |
| 7.4.4#2 | P1793 | `src/policy.ts:64` | 1/1 | `Explicit implementation requests for local spacing…`（visual 规则） |
| 8.3.2#1 | P2080 | `src/executor/dsh.ts:192-195` | 4/4 | `reserve(ticketId: string, by: 'launch' \| 'wake' \| 'person'): void {` |
| 8.4.1#1 | P2132 | `src/core/stage.ts:9-20` | 12/12 | `export function ticketStage(ticket: Ticket): TicketStage {` |
| 8.6.5#1 | P2220 | `src/core/assignments.ts:21` | 1/1 | `The host restarted during this ticket. …`（`RECOVERY_NOTE`） |
| 11.3.1#1 | P3065 | `src/sources/kind.ts:24-112` | 16/16 | `export interface SourceKind<…> {`（书中删去了注释） |
| 11.3.2#1 | P3105 | `src/sources/github.ts:110-120` | 11/11 | `export const name = 'dsh-superagent-github'` |
| 11.6.4#1 | P3305 | `src/app/tools/tool.ts:6-10` | 4/4 | `export interface Tool<S extends z.ZodType = z.ZodType> {` |
| 13.3.3#1 | P3886 | `src/infra/environment.ts:47-56` | 7/7 | `return {`（书中省略了 3 行注释） |
| 13.3.5#1 | P3894 | `src/app/http.ts:75-78` | 4/4 | `export function sameOrigin(req: Pick<IncomingMessage, 'headers'>, port: number): boolean {` |

链接（固定在 `8c32a9d`）：

- 3.1.3#1、4.5.2#1：https://github.com/deepseek-ai/dsh-superagent-prototype/blob/8c32a9dc5d72c033816c6a8110b37f40cf94fba4/cordis.patch.yml
- 3.2.2#1：https://github.com/deepseek-ai/dsh-superagent-prototype/blob/8c32a9dc5d72c033816c6a8110b37f40cf94fba4/prompts/team/communication.md
- 7.4.4#1、7.4.4#2：https://github.com/deepseek-ai/dsh-superagent-prototype/blob/8c32a9dc5d72c033816c6a8110b37f40cf94fba4/src/policy.ts#L63-L64
- 8.3.2#1：https://github.com/deepseek-ai/dsh-superagent-prototype/blob/8c32a9dc5d72c033816c6a8110b37f40cf94fba4/src/executor/dsh.ts#L192-L195
- 8.4.1#1：https://github.com/deepseek-ai/dsh-superagent-prototype/blob/8c32a9dc5d72c033816c6a8110b37f40cf94fba4/src/core/stage.ts#L9-L20
- 8.6.5#1：https://github.com/deepseek-ai/dsh-superagent-prototype/blob/8c32a9dc5d72c033816c6a8110b37f40cf94fba4/src/core/assignments.ts#L21
- 11.3.1#1：https://github.com/deepseek-ai/dsh-superagent-prototype/blob/8c32a9dc5d72c033816c6a8110b37f40cf94fba4/src/sources/kind.ts#L24-L112
- 11.3.2#1：https://github.com/deepseek-ai/dsh-superagent-prototype/blob/8c32a9dc5d72c033816c6a8110b37f40cf94fba4/src/sources/github.ts#L110-L120
- 11.6.4#1：https://github.com/deepseek-ai/dsh-superagent-prototype/blob/8c32a9dc5d72c033816c6a8110b37f40cf94fba4/src/app/tools/tool.ts#L6-L10
- 13.3.3#1：https://github.com/deepseek-ai/dsh-superagent-prototype/blob/8c32a9dc5d72c033816c6a8110b37f40cf94fba4/src/infra/environment.ts#L47-L56
- 13.3.5#1：https://github.com/deepseek-ai/dsh-superagent-prototype/blob/8c32a9dc5d72c033816c6a8110b37f40cf94fba4/src/app/http.ts#L75-L78

书中其余引用上游原文的段落（如 10.3.1 节 Communication 段的两句、10.5.1 节的 policy 模板、5.5.2 节和 12.2 节的报错原文）直接放在了对应章节的 README 里，因为做实操时要对照它们。
