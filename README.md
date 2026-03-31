# Claude Code 核心流程分析文件

本文件夹包含了 Claude Code 中三个核心流程的所有相关文件：

## 1. Hook 事件分发逻辑

### 主要文件
- `services/tools/toolExecution.ts` - 工具执行主流程，调用 hook
- `services/tools/toolHooks.ts` - Hook 执行封装层
  - `runPreToolUseHooks()` - 工具执行前的 hook
  - `runPostToolUseHooks()` - 工具执行成功后的 hook
  - `runPostToolUseFailureHooks()` - 工具执行失败后的 hook
  - `resolveHookPermissionDecision()` - 解析 hook 权限决策

### 支持文件
- `utils/hooks.ts` - 实际执行 shell hook 命令
- `schemas/hooks.ts` - Hook 配置 schema 定义
- `types/hooks.ts` - Hook 类型定义
- `utils/attachments.ts` - 创建 hook 消息附件

## 2. tool_response 构建过程

### 主要文件
- `services/tools/toolExecution.ts` - 构建 tool_response 的主流程
- `Tool.ts` - 工具接口定义，包含 `mapToolResultToToolResultBlockParam()`

### 支持文件
- `utils/toolResultStorage.ts` - 处理工具结果存储
- `utils/messages.ts` - 创建用户消息
- `utils/toolErrors.ts` - 格式化工具错误
- `utils/slowOperations.ts` - JSON 序列化

## 3. Auto Mode 分类器与 Hook 交互

### 主要文件
- `utils/permissions/yoloClassifier.ts` - Auto mode 分类器主逻辑
  - `classifyYoloAction()` - 分类工具调用
  - `buildTranscriptEntries()` - 构建对话历史（只包含 tool_use）
  - `buildYoloSystemPrompt()` - 构建系统提示

### 支持文件
- `utils/permissions/permissions.ts` - 基于规则的权限检查
- `utils/permissions/PermissionResult.ts` - 权限决策结果类型
- `utils/permissions/bashClassifier.ts` - Bash 命令分类器
- `utils/permissions/classifierShared.ts` - 分类器共享工具

## 关键发现

### Hook 与分类器的关系
1. **分类器不直接看到 hook 执行**
   - `buildTranscriptEntries()` 只提取 `tool_use` 块
   - 明确排除 assistant 文本和 hook 结果

2. **Hook 可以影响权限决策**
   - Hook 返回 `allow` 仍需通过 `checkRuleBasedPermissions`
   - Hook 的 `allow` 不会绕过 settings.json 的 deny/ask 规则

3. **被 hook 拦截的工具调用不会进入分类器**
   - 分类器只看到实际执行的工具
   - Hook 在权限检查之前执行

## 文件统计

- 核心流程文件: 3 个
- 直接支持文件: 15 个
- 间接依赖文件: 15 个
- 总计: 33 个文件

## 未包含的文件

以下文件虽然在 `hooks/` 目录下，但不参与服务端 hook 分发：
- `hooks/toolPermission/*` - React UI 权限处理器
- `hooks/use*.ts` - 所有 React hooks（约 50+ 个）
- `hooks/notifs/*` - 通知系统

这些是前端 UI 逻辑，与服务端 hook 事件分发完全不同。
