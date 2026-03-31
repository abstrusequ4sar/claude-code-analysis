#!/bin/bash

# 源目录
SRC="/mnt/d/PAPERS/agent/claude-code-main/src"
DEST="/mnt/d/PAPERS/agent/claude-code-analysis"

# 核心文件列表
files=(
  # 主要流程文件
  "services/tools/toolExecution.ts"
  "services/tools/toolHooks.ts"
  "utils/permissions/yoloClassifier.ts"

  # 工具和类型定义
  "Tool.ts"
  "types/hooks.ts"
  "types/message.ts"
  "types/permissions.ts"

  # Hook 相关
  "utils/hooks.ts"
  "schemas/hooks.ts"

  # 权限相关
  "utils/permissions/permissions.ts"
  "utils/permissions/PermissionResult.ts"
  "utils/permissions/permissionSetup.ts"

  # 工具结果处理
  "utils/toolResultStorage.ts"
  "utils/toolErrors.ts"

  # 消息和附件
  "utils/messages.ts"
  "utils/attachments.ts"

  # 分类器相关
  "utils/permissions/bashClassifier.ts"
  "utils/permissions/classifierShared.ts"

  # 辅助工具
  "utils/debug.ts"
  "utils/log.ts"
  "utils/errors.ts"
  "utils/slowOperations.ts"
  "utils/stream.ts"
  "utils/array.ts"
  "utils/sessionActivity.ts"

  # 分析和遥测
  "services/analytics/index.ts"
  "services/analytics/metadata.ts"
  "utils/telemetry/events.ts"
  "utils/telemetry/sessionTracing.ts"

  # MCP 相关
  "services/mcp/utils.ts"
  "services/mcp/client.ts"
  "services/mcp/types.ts"
  "services/mcp/mcpStringUtils.ts"
  "services/mcp/normalization.ts"
)

# 创建目录结构并复制文件
for file in "${files[@]}"; do
  src_file="$SRC/$file"
  dest_file="$DEST/$file"

  if [ -f "$src_file" ]; then
    mkdir -p "$(dirname "$dest_file")"
    cp "$src_file" "$dest_file"
    echo "✓ Copied: $file"
  else
    echo "✗ Not found: $file"
  fi
done

echo ""
echo "Done! Files copied to: $DEST"
