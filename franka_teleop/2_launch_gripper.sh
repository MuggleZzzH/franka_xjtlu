#!/bin/bash
set -e

echo ">>> 激活 conda 环境 franka_teleop ..."
source "$(conda info --base)/etc/profile.d/conda.sh"
conda activate franka_teleop || { echo "❌ 激活失败"; exit 1; }

POLY_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")"; pwd)/polymetis"

WORK_DIR="$POLY_ROOT/polymetis/python/polymetis"
if [[ ! -d "$WORK_DIR/conf" ]]; then
    echo "❌ 配置目录 $WORK_DIR/conf 不存在"
    exit 1
fi

echo ">>> 启动 Franka 客户端 ..."
cd "$WORK_DIR"
python ../scripts/launch_gripper.py gripper=franka_hand

# franka_hand
# none
