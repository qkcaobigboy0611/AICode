# AI学习资源中文网站整理

本项目整理了适合程序员学习人工智能（AI）相关知识的中文网站和平台，并提供了自动更新机制。

## 项目结构

- `ai-learning-resources-zh.md` - 主要资源列表文档
- `update-resources.sh` - 自动更新脚本
- `.github/workflows/daily-update.yml` - GitHub Actions每日更新工作流
- `update.log` - 更新脚本日志

## 功能特性

1. **全面的AI学习资源列表** - 涵盖在线学习平台、技术社区、视频教程、论文资源等
2. **自动更新机制** - 每天自动更新资源列表
3. **GitHub Actions集成** - 定时任务，每天早上9点（北京时间）自动运行
4. **版本控制** - 所有更改通过Git跟踪

## 快速开始

### 1. 本地使用

```bash
# 查看资源列表
open ai-learning-resources-zh.md

# 手动运行更新脚本
./update-resources.sh
```

### 2. 设置GitHub仓库

#### 方法一：使用GitHub CLI（推荐）

```bash
# 安装GitHub CLI
# macOS: brew install gh
# Ubuntu: sudo apt install gh

# 登录GitHub
gh auth login

# 创建新仓库
gh repo create ai-learning-resources-zh --public --description "程序员学习AI知识的中文网站整理" --push --source=. --remote=origin
```

#### 方法二：手动创建GitHub仓库

1. 访问 https://github.com/new
2. 仓库名称: `ai-learning-resources-zh`
3. 描述: "程序员学习AI知识的中文网站整理"
4. 选择公开（Public）
5. 不初始化README（因为本地已有）
6. 点击"Create repository"

然后推送本地代码：

```bash
# 添加远程仓库（替换YOUR_USERNAME为你的GitHub用户名）
git remote add origin https://github.com/YOUR_USERNAME/ai-learning-resources-zh.git

# 推送代码
git push -u origin master
```

#### 方法三：使用SSH

```bash
git remote add origin git@github.com:YOUR_USERNAME/ai-learning-resources-zh.git
git push -u origin master
```

### 3. 启用GitHub Actions

推送代码后，GitHub Actions会自动启用。每日更新工作流将在每天早上9点（北京时间）自动运行。

你可以手动触发更新：
1. 访问仓库的"Actions"标签页
2. 选择"Daily AI Resources Update"工作流
3. 点击"Run workflow"

## 自动更新机制

### 更新脚本 (`update-resources.sh`)

脚本执行以下操作：
1. 备份当前资源文件
2. 更新最后修改日期
3. 检查并提交Git更改
4. 推送到远程仓库（如果配置）

### GitHub Actions工作流

工作流配置：
- **触发时间**: 每天UTC时间01:00（北京时间09:00）
- **运行环境**: Ubuntu最新版
- **执行步骤**:
  1. 检出代码
  2. 设置Git用户
  3. 运行更新脚本
  4. 检查并提交更改
  5. 推送更新
  6. 上传更新日志

### 自定义更新

你可以扩展`update-resources.sh`脚本，添加更多自动更新逻辑：

1. **检查链接有效性**
2. **添加新发现的资源**
3. **更新分类和描述**
4. **生成统计信息**

## 贡献指南

欢迎贡献更多优质的中文AI学习资源！

### 贡献方式

1. **提交Issue** - 推荐新的学习网站或资源
2. **发起Pull Request** - 直接修改资源列表
3. **改进脚本** - 优化自动更新逻辑

### 资源添加标准

1. **中文内容** - 主要面向中文用户
2. **质量优先** - 内容准确、更新及时
3. **分类明确** - 符合现有分类体系
4. **描述清晰** - 简明扼要说明特点

## 本地开发

### 测试更新脚本

```bash
# 运行测试
./update-resources.sh

# 查看日志
cat update.log

# 检查Git状态
git status
```

### 测试GitHub Actions工作流

```bash
# 使用act工具本地测试GitHub Actions
# 安装: https://github.com/nektos/act
act -j update-resources
```

## 常见问题

### Q: 更新脚本没有推送到GitHub
A: 检查远程仓库是否正确配置，以及GitHub令牌是否有推送权限。

### Q: GitHub Actions没有自动运行
A: 检查工作流文件语法是否正确，以及仓库的Actions权限设置。

### Q: 如何修改更新时间？
A: 编辑`.github/workflows/daily-update.yml`中的cron表达式：
- 北京时间09:00: `0 1 * * *` (UTC 01:00)
- 使用[crontab.guru](https://crontab.guru/)调整时间

### Q: 如何添加新的自动更新功能？
A: 编辑`update-resources.sh`脚本，添加你的更新逻辑。

## 许可证

本项目采用MIT许可证。详见LICENSE文件（可添加）。

## 维护者

[你的名字/用户名]

## 更新记录

- 2026-03-10: 项目初始版本，包含基础资源列表和自动更新机制

---

**提示**: 本资源列表会通过GitHub Actions自动更新，建议定期拉取最新版本。