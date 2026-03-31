#!/bin/bash

# 一键上传到 GitHub
# 使用 GitHub CLI (gh) 自动创建仓库并推送

REPO_NAME="claude-code-analysis"

echo "检查 GitHub CLI..."
if ! command -v gh &> /dev/null; then
    echo "❌ 未安装 GitHub CLI"
    echo "请安装: https://cli.github.com/"
    echo ""
    echo "macOS: brew install gh"
    echo "Linux: 参考 https://github.com/cli/cli/blob/trunk/docs/install_linux.md"
    exit 1
fi

echo "✓ GitHub CLI 已安装"
echo ""

# 检查是否已登录
if ! gh auth status &> /dev/null; then
    echo "请先登录 GitHub:"
    gh auth login
fi

echo "初始化 Git 仓库..."
git init
git add .
git commit -m "Initial commit: Claude Code core flow analysis

- Hook event dispatch logic (toolExecution.ts, toolHooks.ts)
- tool_response construction process
- Auto mode classifier interaction
- 33 core TypeScript files
- Complete documentation and flow diagrams"

echo ""
echo "创建 GitHub 仓库并推送..."
gh repo create $REPO_NAME --public --source=. --remote=origin --push

echo ""
echo "✅ 完成！"
echo "仓库地址: https://github.com/$(gh api user -q .login)/$REPO_NAME"
