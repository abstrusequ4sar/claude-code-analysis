# 文件清单

## 总计：33 个 TypeScript 文件

### 核心流程文件 (3个)

1. **services/tools/toolExecution.ts** (1746 行)
   - 工具执行主流程
   - 调用所有 hook
   - 构建 tool_response

2. **services/tools/toolHooks.ts** (651 行)
   - Hook 执行封装
   - runPreToolUseHooks, runPostToolUseHooks, runPostToolUseFailureHooks
   - resolveHookPermissionDecision

3. **utils/permissions/yoloClassifier.ts** (1496 行)
   - Auto mode 分类器
   - buildTranscriptEntries (只提取 tool_use)
   - classifyYoloAction

### Hook 系统 (4个)

4. **utils/hooks.ts**
   - 执行 shell hook 命令
   - executePreToolHooks, executePostToolHooks

5. **schemas/hooks.ts**
   - Hook 配置 schema

6. **types/hooks.ts**
   - Hook 类型定义

7. **utils/attachments.ts**
   - 创建 hook 消息附件

### 权限系统 (5个)

8. **utils/permissions/permissions.ts**
   - checkRuleBasedPermissions
   - 检查 settings.json 规则

9. **utils/permissions/PermissionResult.ts**
   - 权限决策结果类型

10. **utils/permissions/permissionSetup.ts**
    - 权限系统初始化

11. **utils/permissions/bashClassifier.ts**
    - Bash 命令分类器

12. **utils/permissions/classifierShared.ts**
    - 分类器共享工具

### 工具结果处理 (3个)

13. **utils/toolResultStorage.ts**
    - processToolResultBlock, processPreMappedToolResultBlock

14. **utils/toolErrors.ts**
    - formatError, formatZodValidationError

15. **utils/messages.ts**
    - createUserMessage, createProgressMessage

### 工具定义 (1个)

16. **Tool.ts**
    - 工具接口定义
    - mapToolResultToToolResultBlockParam

### 类型定义 (1个)

17. **types/permissions.ts**
    - 权限相关类型定义

### 工具函数 (8个)

18. **utils/debug.ts** - 调试日志
19. **utils/log.ts** - 日志记录
20. **utils/errors.ts** - 错误处理
21. **utils/slowOperations.ts** - JSON 序列化
22. **utils/stream.ts** - 流处理
23. **utils/array.ts** - 数组工具
24. **utils/sessionActivity.ts** - 会话活动跟踪
25. **utils/telemetry/events.ts** - 遥测事件
26. **utils/telemetry/sessionTracing.ts** - 会话追踪

### 分析和遥测 (2个)

27. **services/analytics/index.ts** - 分析服务
28. **services/analytics/metadata.ts** - 元数据处理

### MCP 相关 (5个)

29. **services/mcp/utils.ts** - MCP 工具函数
30. **services/mcp/client.ts** - MCP 客户端
31. **services/mcp/types.ts** - MCP 类型定义
32. **services/mcp/mcpStringUtils.ts** - MCP 字符串工具
33. **services/mcp/normalization.ts** - MCP 名称规范化

---

## 文件大小统计

```bash
# 查看文件大小
find . -name "*.ts" -exec wc -l {} + | sort -n
```

## 核心依赖关系

```
toolExecution.ts (主入口)
  ├─ toolHooks.ts (hook 封装)
  │   └─ utils/hooks.ts (执行 shell)
  ├─ yoloClassifier.ts (分类器)
  │   └─ permissions.ts (规则检查)
  └─ toolResultStorage.ts (结果处理)
```
