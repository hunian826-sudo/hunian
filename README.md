# hunian — 多 agent 协作工作区

这个仓库约定了 **Claude、Codex、DeepSeek** 三个 AI agent 如何在同一个项目里配合干活。
核心思想：**Git 仓库就是它们的共享桌面**，所有沟通都通过文件和分支完成。

## 文件说明

| 文件 | 作用 |
|---|---|
| `AGENTS.md` | 三个 agent 共用的唯一指令：项目背景、分工、协作规则。**只维护这一份。** |
| `CLAUDE.md` | 让 Claude 自动读取 `AGENTS.md`（Codex 会直接读 `AGENTS.md`） |
| `tasks/TEMPLATE.md` | 任务卡模板 |
| `tasks/todo/` `doing/` `done/` | 看板：任务卡在三个目录间移动 |
| `scripts/ai.sh` | 一条命令调用任意 agent 做任务 / 审查 / 拆需求 |

## 第一次使用

1. 填好 `AGENTS.md` 里「项目简介」和「代码规范」两节。
2. 让 DeepSeek harness 也读 `AGENTS.md`：如果它不会自动读，就在它的项目指令文件里
   写一句「先完整阅读 AGENTS.md 并遵守；你的身份是 deepseek，分支前缀 deepseek/」。
3. 设置 DeepSeek 的命令名（按你本机实际情况）：
   ```bash
   export DEEPSEEK_CMD="deepseek -p"   # 换成你的 harness 非交互运行命令
   ```

## 日常流程

```bash
# 1. 让 Claude 把需求拆成任务卡（写进 tasks/todo/）
scripts/ai.sh plan claude "做一个带登录的待办事项网页"

# 2. 分派任务，可以开多个终端并行跑
scripts/ai.sh do codex    tasks/todo/001-xxx.md
scripts/ai.sh do deepseek tasks/todo/002-xxx.md

# 3. 交叉审查：谁写的就换另一个人审
scripts/ai.sh review claude codex/001-xxx

# 4. 你看一眼审查结论，没问题就合并到 main
```

不想用脚本也完全可以：直接打开任意一个 agent 说「读 AGENTS.md，做 tasks/todo/001」，
效果一样。脚本只是省得每次重复说这句话。

## 为什么这样设计

- **一份指令**：改一次规则，三个 agent 同时生效，不会各说各话。
- **任务卡上的交接记录**：切换 agent 时不用重新解释上下文，下一个人读卡片就知道进度。
- **每个 agent 独立分支**：互不覆盖，出问题可以单独回滚。
- **交叉审查**：不同模型的盲点不同，互相审查能发现自己看不到的问题。
