# Claude Code 核心流程分析总结

## 📁 文件夹内容

已复制 **33 个核心文件** 到此文件夹，涵盖三个主要流程：

1. **Hook 事件分发逻辑**
2. **tool_response 构建过程**
3. **Auto Mode 分类器与 Hook 交互**

---

## 🔑 核心发现

### 1. Hook 事件分发机制

**执行顺序：**
```
PreToolUse Hook → 权限检查 → 工具执行 → PostToolUse Hook
                                    ↓ (失败)
                            PostToolUseFailure Hook
```

**关键点：**
- Hook 在 `toolExecution.ts` 中通过 `toolHooks.ts` 调用
- 实际执行由 `utils/hooks.ts` 完成（shell 命令）
- Hook 可以返回权限决策（allow/deny/ask）
- Hook 可以修改工具输入参数（updatedInput）

### 2. tool_response 构建

**构建流程：**
```
tool.call() → mapToolResultToToolResultBlockParam() 
→ processToolResultBlock() → createUserMessage()
```

**响应结构：**
- `tool_result` 块（必需）
- `acceptFeedback` 文本（可选）
- `contentBlocks` 图片等（可选）
- `mcpMeta` 元数据（MCP 工具）

### 3. Auto Mode 分类器的关键限制

**重要发现：**

❌ **分类器看不到 Hook 执行过程**
- `buildTranscriptEntries()` 只提取 `tool_use` 块
- 明确排除 assistant 文本（防止模型操纵）
- 不包含 hook 执行结果

✅ **Hook 可以影响权限决策**
- Hook 返回 `allow` 后仍需通过 `checkRuleBasedPermissions`
- settings.json 的 deny/ask 规则会覆盖 hook 的 allow
- 被 hook 拦截的工具调用不会进入分类器

**权限优先级（从高到低）：**
1. settings.json deny 规则
2. Auto mode 分类器 block
3. Hook allow
4. settings.json ask 规则（需用户确认）

---

## 📊 代码统计

- **总文件数**: 33 个 TypeScript 文件
- **核心流程**: 3 个文件（toolExecution.ts, toolHooks.ts, yoloClassifier.ts）
- **总代码行数**: 约 5000+ 行

---

## 🗂️ 文件组织

```
claude-code-analysis/
├── README.md                    # 项目说明
├── FLOW_DIAGRAM.md              # 流程图
├── FILE_LIST.md                 # 文件清单
├── ANALYSIS_SUMMARY.md          # 本文件
├── copy_files.sh                # 复制脚本
├── Tool.ts                      # 工具接口
├── services/
│   ├── tools/
│   │   ├── toolExecution.ts     # ⭐ 主流程
│   │   └── toolHooks.ts         # ⭐ Hook 封装
│   ├── analytics/
│   └── mcp/
├── utils/
│   ├── hooks.ts                 # ⭐ 执行 shell hook
│   ├── permissions/
│   │   ├── yoloClassifier.ts    # ⭐ 分类器
│   │   ├── permissions.ts       # 规则检查
│   │   └── ...
│   ├── toolResultStorage.ts
│   ├── messages.ts
│   └── ...
├── schemas/
│   └── hooks.ts
└── types/
    ├── hooks.ts
    └── permissions.ts
```

---

## 🎯 给 Claude 分析的建议

### 重点关注的文件

1. **toolExecution.ts** (1746 行)
   - 第 800-862 行: PreToolUse hook 调用
   - 第 1206-1474 行: tool_response 构建
   - 第 1483-1531 行: PostToolUse hook 调用

2. **toolHooks.ts** (651 行)
   - 第 435-650 行: runPreToolUseHooks
   - 第 39-191 行: runPostToolUseHooks
   - 第 332-433 行: resolveHookPermissionDecision

3. **yoloClassifier.ts** (1496 行)
   - 第 302-360 行: buildTranscriptEntries (关键!)
   - 第 1012-1306 行: classifyYoloAction
   - 第 484-540 行: buildYoloSystemPrompt

### 关键问题

1. **Hook 与分类器的交互边界在哪里？**
   - 答案在 `resolveHookPermissionDecision` 和 `buildTranscriptEntries`

2. **为什么分类器看不到 hook 执行？**
   - 答案在 `buildTranscriptEntries` 第 342-356 行的注释

3. **权限决策的优先级如何确定？**
   - 答案在 `resolveHookPermissionDecision` 和 `checkRuleBasedPermissions`

---

## ⚠️ 注意事项

### 未包含的文件

- `hooks/toolPermission/*` - React UI 组件
- `hooks/use*.ts` - React hooks (50+ 个)
- `hooks/notifs/*` - 通知系统

这些是**前端 UI 逻辑**，与**服务端 hook 事件分发**完全不同。

### 依赖说明

部分文件引用了未包含的模块：
- `@anthropic-ai/sdk` - Anthropic API SDK
- `zod` - 参数验证库
- `bun:bundle` - Bun 打包工具

这些是外部依赖，不影响核心逻辑理解。
