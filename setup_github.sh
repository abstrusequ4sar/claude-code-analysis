#!/bin/bash

# Claude Code 核心流程分析 - GitHub 仓库设置脚本
# 使用方法: ./setup_github.sh <your-github-username>

if [ -z "$1" ]; then
  echo "错误: 请提供 GitHub 用户名"
  echo "使用方法: ./setup_github.sh <your-github-username>"
  exit 1
fi

USERNAME=$1
REPO_NAME="claude-code-analysis"

echo "================================================"
echo "Claude Code 核心流程分析 - GitHub 仓库设置"
echo "================================================"
echo ""
echo "步骤 1: 初始化 Git 仓库..."
git init

echo ""
echo "步骤 2: 添加所有文件..."
git add .

echo ""
echo "步骤 3: 创建初始提交..."
git commit -m "Initial commit: Claude Code core flow analysis

- Hook event dispatch logic
- tool_response construction process
- Auto mode classifier interaction with hooks
- 33 core TypeScript files
- Complete documentation and flow diagrams"

echo ""
echo "步骤 4: 设置主分支..."
git branch -M main

echo ""
echo "================================================"
echo "接下来需要手动操作:"
echo "================================================"
echo ""
echo "1. 在 GitHub 上创建新仓库:"
echo "   访问: https://github.com/new"
echo "   仓库名: $REPO_NAME"
echo "   设置为 Public 或 Private"
echo "   不要初始化 README, .gitignore 或 license"
echo ""
echo "2. 创建完成后，运行以下命令:"
echo ""
echo "   git remote add origin https://github.com/$USERNAME/$REPO_NAME.git"
echo "   git push -u origin main"
echo ""
echo "或者使用 SSH:"
echo ""
echo "   git remote add origin git@github.com:$USERNAME/$REPO_NAME.git"
echo "   git push -u origin main"
echo ""
echo "================================================"
