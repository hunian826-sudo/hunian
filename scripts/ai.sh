#!/usr/bin/env bash
# 用指定 agent 执行一张任务卡，或审查一个分支。
#
# 用法：
#   scripts/ai.sh do     <agent> <任务卡路径>   # 让 agent 做任务
#   scripts/ai.sh review <agent> <分支名>       # 让 agent 审查分支
#   scripts/ai.sh plan   <agent> "<需求描述>"   # 让 agent 把需求拆成任务卡
#
# agent: claude | codex | deepseek
# 各 agent 的命令可用环境变量覆盖（默认值见下方）。DeepSeek harness 的命令名
# 请按你本机实际情况设置，例如：export DEEPSEEK_CMD="deepseek -p"
set -euo pipefail

CLAUDE_CMD="${CLAUDE_CMD:-claude -p}"
CODEX_CMD="${CODEX_CMD:-codex exec}"
DEEPSEEK_CMD="${DEEPSEEK_CMD:-deepseek -p}"

usage() { sed -n '2,11p' "$0" | sed 's/^# \{0,1\}//'; exit 1; }
[[ $# -eq 3 ]] || usage
mode="$1"; agent="$2"; arg="$3"

case "$agent" in
  claude)   cmd="$CLAUDE_CMD" ;;
  codex)    cmd="$CODEX_CMD" ;;
  deepseek) cmd="$DEEPSEEK_CMD" ;;
  *) echo "未知 agent: $agent" >&2; usage ;;
esac

intro="你是 ${agent}。先完整阅读 AGENTS.md 并严格遵守其中的协作规则。"

case "$mode" in
  do)
    [[ -f "$arg" ]] || { echo "找不到任务卡: $arg" >&2; exit 1; }
    prompt="${intro}
你的任务卡是 ${arg}。按规则领取任务、在 ${agent}/ 前缀的分支上完成它，
提交代码，并在任务卡的「交接记录」里追加本次记录。" ;;
  review)
    prompt="${intro}
请审查分支 ${arg} 相对 main 的改动（git diff main...${arg}）。
找出 bug、遗漏的验收标准和明显的设计问题；把审查意见追加到对应任务卡的
「交接记录」里，标明审查结论（通过 / 需修改）。不要修改代码。" ;;
  plan)
    prompt="${intro}
需求如下：${arg}
请把它拆成若干个小任务，每个任务按 tasks/TEMPLATE.md 的格式在 tasks/todo/
下建一个文件（文件名形如 001-简短描述.md，编号接着已有的往下排），
并按 AGENTS.md 的默认分工填写负责人和审查人。只建任务卡，不写代码。" ;;
  *) usage ;;
esac

echo ">>> [$agent] $mode: $arg" >&2
# shellcheck disable=SC2086
exec $cmd "$prompt"
