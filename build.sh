#!/usr/bin/env bash
# 从 https://github.com/iakud/knoll 的 kdsync/client 编译 Kdsync.dll，
# 并把编译产物复制到本包的 Runtime/ 目录下供 Unity 使用。
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"
ROOT_DIR="$(pwd -P)"

KNOLL_REPO_URL="https://github.com/iakud/knoll.git"
LOCAL_DIR="local"
KNOLL_DIR="$LOCAL_DIR/knoll"
KDSYNC_DIR="$KNOLL_DIR/kdsync/client"
OUT_DIR="$LOCAL_DIR/out"

if ! command -v dotnet >/dev/null 2>&1; then
    echo "错误：未找到 dotnet，请先安装 .NET SDK。" >&2
    exit 1
fi

if [[ ! -d "$KNOLL_DIR/.git" ]]; then
    echo "克隆 knoll 仓库到 $KNOLL_DIR ..."
    mkdir -p "$LOCAL_DIR"
    git clone --depth 1 "$KNOLL_REPO_URL" "$KNOLL_DIR"
else
    # local/knoll 由脚本管理，直接对齐到远端最新提交（兼容浅克隆和强制推送）
    git -C "$KNOLL_DIR" fetch --depth 1 origin HEAD
    git -C "$KNOLL_DIR" reset --hard FETCH_HEAD
fi

# 将 PDB 中的源码路径映射为 /Kdsync/...，避免暴露本机绝对路径
PATH_MAP="$ROOT_DIR/$KDSYNC_DIR/=/Kdsync/"

rm -rf "$OUT_DIR"
dotnet build -c Release \
    --nologo \
    -p:CopyLocalLockFileAssemblies=true \
    -p:PathMap="$PATH_MAP" \
    -p:EnableSourceLink=false \
    -o "$OUT_DIR" \
    "$KDSYNC_DIR/Kdsync.csproj"

for file in Kdsync.dll Kdsync.pdb System.Runtime.CompilerServices.Unsafe.dll; do
    cp -f "$OUT_DIR/$file" "Runtime/$file"
    chmod 644 "Runtime/$file"
done

echo "已更新 Runtime/Kdsync.dll、Runtime/Kdsync.pdb 和 Runtime/System.Runtime.CompilerServices.Unsafe.dll"
