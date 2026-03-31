# 上传到 GitHub 指南

## 方法一：使用 GitHub CLI（推荐，最简单）

```bash
cd /mnt/d/PAPERS/agent/claude-code-analysis
./upload_to_github.sh
```

这个脚本会自动：
- 初始化 Git 仓库
- 创建 GitHub 仓库
- 推送所有文件

**前提条件：**
- 安装 GitHub CLI: `brew install gh` (macOS)
- 登录: `gh auth login`

---

## 方法二：手动操作

### 1. 初始化本地仓库

```bash
cd /mnt/d/PAPERS/agent/claude-code-analysis
git init
git add .
git commit -m "Initial commit: Claude Code analysis"
```

### 2. 在 GitHub 创建仓库

访问: https://github.com/new
- 仓库名: `claude-code-analysis`
- 设置为 Public
- 不要勾选任何初始化选项

### 3. 推送到 GitHub

```bash
git remote add origin https://github.com/你的用户名/claude-code-analysis.git
git branch -M main
git push -u origin main
```

完成！
