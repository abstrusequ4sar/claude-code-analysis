# 核心流程图

## 1. Hook 事件分发流程

```
用户请求
  ↓
toolExecution.ts::runToolUse()
  ↓
toolExecution.ts::checkPermissionsAndCallTool()
  ↓
┌─────────────────────────────────────────┐
│ PreToolUse Hook 阶段                     │
├─────────────────────────────────────────┤
│ toolHooks.ts::runPreToolUseHooks()      │
│   ↓                                     │
│ utils/hooks.ts::executePreToolHooks()   │
│   ↓                                     │
│ 执行 shell 命令 (settings.json 配置)    │
│   ↓                                     │
│ 返回结果:                                │
│   - hookPermissionResult (allow/deny)   │
│   - updatedInput (修改参数)             │
│   - preventContinuation (停止执行)      │
│   - message (进度消息)                   │
└─────────────────────────────────────────┘
  ↓
toolHooks.ts::resolveHookPermissionDecision()
  ├─ 如果 hook 返回 allow
  │   ↓
  │ permissions.ts::checkRuleBasedPermissions()
  │   ↓
  │ 检查 settings.json 规则 (deny/ask 仍生效)
  ↓
canUseTool() - 权限检查/用户确认
  ↓
tool.call() - 执行工具
  ↓
┌─────────────────────────────────────────┐
│ PostToolUse Hook 阶段 (成功)             │
├─────────────────────────────────────────┤
│ toolHooks.ts::runPostToolUseHooks()     │
│   ↓                                     │
│ utils/hooks.ts::executePostToolHooks()  │
│   ↓                                     │
│ 可以修改 MCP 工具输出                    │
│   - updatedMCPToolOutput                │
└─────────────────────────────────────────┘
  ↓
构建 tool_response
  ↓
返回给用户

如果工具执行失败:
  ↓
┌─────────────────────────────────────────┐
│ PostToolUseFailure Hook 阶段             │
├─────────────────────────────────────────┤
│ toolHooks.ts::runPostToolUseFailureHooks│
│   ↓                                     │
│ 处理错误情况                             │
└─────────────────────────────────────────┘
```

## 2. tool_response 构建流程

```
tool.call() 执行完成
  ↓
返回 result 对象
  ↓
tool.mapToolResultToToolResultBlockParam(result.data, toolUseID)
  ↓
生成 mappedToolResultBlock
  ↓
toolResultStorage.ts::processPreMappedToolResultBlock()
或
toolResultStorage.ts::processToolResultBlock()
  ↓
构建 contentBlocks 数组:
  ├─ toolResultBlock (工具结果)
  ├─ acceptFeedback (用户反馈，如果有)
  └─ contentBlocks (权限决策中的内容，如图片)
  ↓
messages.ts::createUserMessage({
  content: contentBlocks,
  toolUseResult: result.data,
  mcpMeta: mcpMeta,
  sourceToolAssistantUUID: assistantMessage.uuid
})
  ↓
返回 MessageUpdateLazy 对象

错误情况:
  ↓
toolErrors.ts::formatError(error)
  ↓
createUserMessage({
  content: [{
    type: 'tool_result',
    content: errorContent,
    is_error: true,
    tool_use_id: toolUseID
  }]
})
```

## 3. Auto Mode 分类器流程

```
工具调用请求
  ↓
yoloClassifier.ts::classifyYoloAction()
  ↓
┌─────────────────────────────────────────┐
│ 构建分类器输入                           │
├─────────────────────────────────────────┤
│ buildTranscriptEntries(messages)        │
│   ↓                                     │
│ 遍历消息历史:                            │
│   - 提取 user 文本消息                   │
│   - 提取 assistant tool_use 块          │
│   - 排除 assistant 文本 (防止操纵)       │
│   - 排除 hook 执行结果                   │
│   ↓                                     │
│ 返回 TranscriptEntry[]                  │
└─────────────────────────────────────────┘
  ↓
buildYoloSystemPrompt(context)
  ├─ 加载权限模板
  ├─ 插入用户自定义规则 (settings.autoMode)
  └─ 添加 Bash 分类器规则
  ↓
formatActionForClassifier(toolName, toolInput)
  ↓
调用 Claude API (sideQuery)
  ├─ 两阶段 XML 分类器 (如果启用)
  │   ├─ Stage 1: 快速决策 (64 tokens)
  │   └─ Stage 2: 深度推理 (4096 tokens)
  └─ 或单阶段 tool_use 分类器
  ↓
返回 YoloClassifierResult:
  - shouldBlock: boolean
  - reason: string
  - thinking: string (可选)
  ↓
┌─────────────────────────────────────────┐
│ 权限决策整合                             │
├─────────────────────────────────────────┤
│ toolHooks.ts::resolveHookPermissionDecision│
│   ↓                                     │
│ 如果 hook 返回 allow:                    │
│   ↓                                     │
│ permissions.ts::checkRuleBasedPermissions│
│   ↓                                     │
│ 检查 settings.json 规则                  │
│   - deny 规则覆盖 hook allow            │
│   - ask 规则需要用户确认                 │
└─────────────────────────────────────────┘
  ↓
最终权限决策
```

## 关键交互点

### Hook 与分类器的交互

```
┌──────────────┐
│ 用户请求工具  │
└──────┬───────┘
       ↓
┌──────────────────────────────────┐
│ PreToolUse Hook                  │
│ - 可以返回 allow/deny/ask        │
│ - 可以修改 input                 │
└──────┬───────────────────────────┘
       ↓
┌──────────────────────────────────┐
│ resolveHookPermissionDecision    │
│                                  │
│ 如果 hook 返回 allow:            │
│   ↓                              │
│ checkRuleBasedPermissions        │
│   ↓                              │
│ 如果有 deny/ask 规则 → 覆盖 hook │
│ 如果没有规则 → 使用 hook 决策    │
└──────┬───────────────────────────┘
       ↓
┌──────────────────────────────────┐
│ Auto Mode 分类器 (如果需要)       │
│                                  │
│ 注意:                             │
│ - 分类器看不到 hook 执行过程      │
│ - 分类器只看到历史 tool_use       │
│ - 被 hook 拦截的调用不会进入分类器│
└──────┬───────────────────────────┘
       ↓
┌──────────────────────────────────┐
│ 最终权限决策                      │
│                                  │
│ 优先级:                           │
│ 1. settings.json deny 规则        │
│ 2. Auto mode 分类器 block         │
│ 3. Hook allow                    │
│ 4. settings.json ask 规则         │
└──────────────────────────────────┘
```
