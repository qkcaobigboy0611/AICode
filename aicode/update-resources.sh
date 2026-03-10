#!/bin/bash

# AI学习资源更新脚本
# 每天早上9点运行，更新资源列表

set -e

# 进入脚本所在目录
cd "$(dirname "$0")"

# 日志文件
LOG_FILE="update.log"
RESOURCE_FILE="ai-learning-resources-zh.md"

echo "=== 开始更新 AI 学习资源列表: $(date) ===" >> "$LOG_FILE"

# 备份当前文件
if [ -f "$RESOURCE_FILE" ]; then
    cp "$RESOURCE_FILE" "$RESOURCE_FILE.backup.$(date +%Y%m%d_%H%M%S)"
    echo "已备份原文件" >> "$LOG_FILE"
fi

# 更新最后修改日期
if [ -f "$RESOURCE_FILE" ]; then
    # 更新最后更新日期
    CURRENT_DATE=$(date +%Y年%m月%d日)
    sed -i.bak "s/最后更新:.*$/最后更新: $CURRENT_DATE/" "$RESOURCE_FILE" && rm -f "$RESOURCE_FILE.bak"
    echo "更新日期为: $CURRENT_DATE" >> "$LOG_FILE"
fi

# 检查Git状态
if git rev-parse --git-dir > /dev/null 2>&1; then
    echo "检测到Git仓库" >> "$LOG_FILE"

    # 检查是否有更改（只检查资源文件）
    if git status --porcelain "$RESOURCE_FILE" | grep -q "$RESOURCE_FILE"; then
        echo "检测到文件更改" >> "$LOG_FILE"

        # 添加更改
        git add "$RESOURCE_FILE" >> "$LOG_FILE" 2>&1

        # 提交更改
        git commit -m "自动更新: AI学习资源列表 $(date +%Y-%m-%d)" >> "$LOG_FILE" 2>&1

        # 推送到远程仓库（如果配置了远程仓库）
        if git remote | grep -q "origin"; then
            echo "尝试推送到远程仓库..." >> "$LOG_FILE"
            git push origin main 2>&1 | tail -5 >> "$LOG_FILE"
            echo "推送完成" >> "$LOG_FILE"
        else
            echo "未配置远程仓库，跳过推送" >> "$LOG_FILE"
        fi
    else
        echo "文件无更改" >> "$LOG_FILE"
    fi
else
    echo "未检测到Git仓库" >> "$LOG_FILE"
fi

# 添加其他更新逻辑
# 例如：检查链接有效性、添加新资源等
# 这里可以扩展更多功能

echo "=== 更新完成: $(date) ===" >> "$LOG_FILE"
echo "" >> "$LOG_FILE"

echo "更新脚本执行完成，详情查看 $LOG_FILE"