#!/bin/bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SESSION_NAME="franka_teleop_$(date +%Y%m%d_%H%M%S)"
COMMANDS=(
    "./1_launch_robot.sh"
    "./2_launch_gripper.sh"
    "./3_launch_node.sh"
    "./4_run_env.sh"
)

if command -v tmux >/dev/null 2>&1; then
    echo ">>> 检测到 tmux，正在创建会话 $SESSION_NAME ..."
    tmux new-session -d -s "$SESSION_NAME" -c "$SCRIPT_DIR" "${COMMANDS[0]}"
    for cmd in "${COMMANDS[@]:1}"; do
        tmux new-window -t "$SESSION_NAME" -c "$SCRIPT_DIR" "$cmd"
    done
    tmux select-window -t "$SESSION_NAME:0"
    echo "✅ 所有脚本已在 tmux 会话 $SESSION_NAME 中启动，按 Ctrl-b d 可退出会话。"
    exec tmux attach -t "$SESSION_NAME"
else
    echo "⚠️ 未检测到 tmux，脚本将顺序在当前终端运行。"
    for cmd in "${COMMANDS[@]}"; do
        echo ">>> 运行 $cmd ..."
        (cd "$SCRIPT_DIR" && "$cmd")
    done
    echo "✅ 所有脚本已顺序执行完成。"
fi
