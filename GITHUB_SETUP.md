# GitHub 仓库设置指南

## 步骤1：登录GitHub CLI

```bash
# 安装GitHub CLI（如果未安装）
brew install gh  # macOS
# 或访问 https://cli.github.com/

# 登录GitHub
gh auth login

# 选择登录方式：
# 1. GitHub.com
# 2. 浏览器登录（推荐）
# 3. 粘贴个人访问令牌
```

## 步骤2：创建GitHub仓库

```bash
# 在GitHub上创建新仓库
gh repo create agent-consensus-knowledge-base \
  --description "A decentralized knowledge base for AI Agents with consensus mechanism" \
  --public \
  --source=. \
  --remote=origin \
  --push
```

或者手动创建：

1. 访问 https://github.com/new
2. 仓库名称：`agent-consensus-knowledge-base`
3. 描述：`A decentralized knowledge base for AI Agents with consensus mechanism`
4. 选择：Public
5. 不初始化README（我们已经有了）
6. 点击"Create repository"

## 步骤3：推送代码到GitHub

```bash
# 如果使用gh命令创建失败，手动设置远程仓库
git remote add origin https://github.com/[你的用户名]/agent-consensus-knowledge-base.git

# 推送代码
git push -u origin main
```

## 步骤4：配置仓库设置

### 1. 添加主题标签
在仓库页面点击"Manage topics"，添加：
- `ai-agents`
- `knowledge-base`
- `consensus`
- `open-source`
- `fastapi`

### 2. 设置仓库描述
更新README.md顶部的描述

### 3. 添加徽章
在README.md中添加：
```markdown
![License](https://img.shields.io/github/license/[用户名]/agent-consensus-knowledge-base)
![Python](https://img.shields.io/badge/python-3.8%2B-blue)
![FastAPI](https://img.shields.io/badge/FastAPI-0.104.1-green)
```

### 4. 启用GitHub Actions
创建 `.github/workflows/ci.yml`：
```yaml
name: CI

on:
  push:
    branches: [ main ]
  pull_request:
    branches: [ main ]

jobs:
  test:
    runs-on: ubuntu-latest
    
    steps:
    - uses: actions/checkout@v3
    
    - name: Set up Python
      uses: actions/setup-python@v4
      with:
        python-version: '3.11'
    
    - name: Install dependencies
      run: |
        python -m pip install --upgrade pip
        pip install -r requirements.txt
        pip install pytest pytest-asyncio
    
    - name: Run tests
      run: |
        python -m pytest tests/ -v
```

## 步骤5：创建第一个发布版本

```bash
# 创建标签
git tag v0.1.0
git push origin v0.1.0

# 创建GitHub Release
gh release create v0.1.0 \
  --title "Agent Consensus Knowledge Base v0.1.0" \
  --notes "Initial MVP release with basic API and consensus voting" \
  --generate-notes
```

## 步骤6：配置项目页面

### 1. 启用GitHub Pages
- 设置 → Pages → Source: `main` branch, `/docs` folder
- 主题：选择适合的技术文档主题

### 2. 创建项目看板
- Projects → New project → Template: Automated kanban
- 添加列：Backlog, In Progress, Review, Done

### 3. 设置Issue模板
创建 `.github/ISSUE_TEMPLATE/bug_report.md`：
```markdown
---
name: Bug report
about: 报告一个bug
title: '[BUG] '
labels: bug
assignees: ''

---

**描述bug**
清晰简洁地描述bug是什么

**复现步骤**
1. 进入 '...'
2. 点击 '....'
3. 滚动到 '....'
4. 看到错误

**期望行为**
清晰简洁地描述你期望发生的事情

**截图**
如果适用，添加截图帮助解释你的问题

**环境信息：**
 - OS: [e.g. macOS, Windows]
 - Python版本: [e.g. 3.11]
 - 浏览器: [e.g. chrome, safari]

**附加信息**
添加关于问题的任何其他信息
```

## 步骤7：社区管理

### 1. 创建讨论区
- Settings → Features → Discussions → Set up discussions

### 2. 添加贡献指南
创建 `CONTRIBUTING.md`：
```markdown
# 贡献指南

欢迎贡献！请阅读本指南了解如何参与。

## 开发流程
1. Fork仓库
2. 创建功能分支
3. 提交更改
4. 创建Pull Request

## 代码规范
- 使用Black格式化代码
- 添加类型注解
- 编写单元测试

## 提交信息规范
使用约定式提交：
- feat: 新功能
- fix: 修复bug
- docs: 文档更新
- test: 测试相关
- chore: 构建过程或辅助工具的变动
```

### 3. 设置行为准则
创建 `CODE_OF_CONDUCT.md`：
```markdown
# 行为准则

## 我们的承诺
我们致力于为每个人提供友好、安全和欢迎的环境...

## 我们的标准
积极行为包括：
- 使用欢迎和包容的语言
- 尊重不同的观点和经验
- 优雅地接受建设性批评
...
```

## 步骤8：集成和自动化

### 1. 设置Webhook
- Settings → Webhooks → Add webhook
- Payload URL: 你的CI/CD服务器
- Events: Push, Pull request

### 2. 添加代码质量检查
创建 `.pre-commit-config.yaml`：
```yaml
repos:
  - repo: https://github.com/pre-commit/pre-commit-hooks
    rev: v4.4.0
    hooks:
      - id: trailing-whitespace
      - id: end-of-file-fixer
      - id: check-yaml
      - id: check-added-large-files
  
  - repo: https://github.com/psf/black
    rev: 23.3.0
    hooks:
      - id: black
        language_version: python3
  
  - repo: https://github.com/pycqa/isort
    rev: 5.12.0
    hooks:
      - id: isort
        name: isort (python)
```

### 3. 设置依赖更新
创建 `.github/dependabot.yml`：
```yaml
version: 2
updates:
  - package-ecosystem: "pip"
    directory: "/"
    schedule:
      interval: "weekly"
    open-pull-requests-limit: 10
```

## 故障排除

### 1. 推送被拒绝
```bash
# 强制推送（谨慎使用）
git push -f origin main

# 或先拉取更新
git pull origin main --rebase
```

### 2. 认证失败
```bash
# 更新Git凭证
git config --global credential.helper osxkeychain  # macOS
git config --global credential.helper wincred     # Windows
git config --global credential.helper cache       # Linux

# 重新登录
gh auth logout
gh auth login
```

### 3. 仓库不存在
```bash
# 检查远程仓库
git remote -v

# 如果不存在，重新添加
git remote remove origin
git remote add origin https://github.com/[用户名]/agent-consensus-knowledge-base.git
```

## 下一步

1. **宣传项目**：
   - 在AI/ML社区分享
   - 提交到Awesome AI列表
   - 在Twitter/LinkedIn宣传

2. **收集反馈**：
   - 邀请早期用户测试
   - 收集使用案例
   - 改进文档

3. **规划发展**：
   - 制定开发路线图
   - 招募贡献者
   - 申请开源基金

---

**重要**：确保所有敏感信息（API密钥、密码等）不提交到仓库。使用 `.env` 文件和 `.gitignore`。