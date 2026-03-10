#!/bin/bash

# AI学习资源项目设置脚本
# 此脚本帮助设置GitHub仓库和定时任务

set -e

echo "=== AI学习资源项目设置脚本 ==="
echo ""

# 检查必要工具
check_dependencies() {
    echo "检查依赖..."
    local missing=0

    if ! command -v git &> /dev/null; then
        echo "❌ Git未安装"
        missing=1
    else
        echo "✅ Git已安装"
    fi

    if ! command -v curl &> /dev/null; then
        echo "❌ curl未安装"
        missing=1
    else
        echo "✅ curl已安装"
    fi

    if [ $missing -eq 1 ]; then
        echo "请安装缺失的依赖后重试"
        exit 1
    fi
}

# 设置GitHub远程仓库
setup_github() {
    echo ""
    echo "=== 设置GitHub远程仓库 ==="

    # 检查是否已有远程仓库
    if git remote | grep -q origin; then
        echo "已配置远程仓库:"
        git remote -v
        read -p "是否重新配置? (y/N): " reconfigure
        if [[ ! $reconfigure =~ ^[Yy]$ ]]; then
            return
        fi
        git remote remove origin
    fi

    # 获取GitHub用户名
    local github_user=""
    if git config user.name &> /dev/null; then
        github_user=$(git config user.name)
        echo "检测到Git用户名: $github_user"
        read -p "这是你的GitHub用户名吗? (Y/n): " confirm
        if [[ $confirm =~ ^[Nn]$ ]]; then
            github_user=""
        fi
    fi

    if [ -z "$github_user" ]; then
        read -p "请输入GitHub用户名: " github_user
    fi

    # 选择协议
    echo ""
    echo "选择Git协议:"
    echo "1) HTTPS (需要输入密码/令牌)"
    echo "2) SSH (需要配置SSH密钥)"
    read -p "请选择 (1/2): " protocol_choice

    local repo_name="ai-learning-resources-zh"
    local repo_url=""

    case $protocol_choice in
        1)
            repo_url="https://github.com/$github_user/$repo_name.git"
            ;;
        2)
            repo_url="git@github.com:$github_user/$repo_name.git"
            ;;
        *)
            echo "无效选择，使用HTTPS"
            repo_url="https://github.com/$github_user/$repo_name.git"
            ;;
    esac

    echo "使用远程仓库: $repo_url"

    # 添加远程仓库
    git remote add origin "$repo_url"

    echo ""
    echo "⚠️  重要: 请确保GitHub仓库 '$repo_name' 已创建"
    echo "创建地址: https://github.com/new"
    echo "仓库名: $repo_name"
    echo "描述: 程序员学习AI知识的中文网站整理"
    echo ""
    echo "对于HTTPS: 需要GitHub个人访问令牌（替代密码）"
    echo "创建令牌: https://github.com/settings/tokens"
    echo "权限需要: repo (全部)"
    echo ""
    echo "对于SSH: 需要将SSH公钥添加到GitHub账户"
    echo "添加地址: https://github.com/settings/keys"
    echo ""

    read -p "是否已创建仓库并配置认证? (按Enter继续): " _

    # 尝试推送
    echo "尝试推送到GitHub..."
    if git push -u origin master 2>&1 | tee /tmp/push_output.txt; then
        echo "✅ 推送成功!"
        echo "仓库地址: https://github.com/$github_user/$repo_name"
    else
        echo "❌ 推送失败"
        echo "请检查:"
        echo "1. 仓库是否创建"
        echo "2. 认证是否配置正确"
        echo "3. 网络连接"
        echo ""
        echo "错误信息:"
        cat /tmp/push_output.txt
        echo ""
        echo "稍后可以手动运行: git push -u origin master"
    fi
}

# 设置定时任务
setup_cron() {
    echo ""
    echo "=== 设置定时任务 ==="

    # 获取脚本绝对路径
    local script_path="$(cd "$(dirname "$0")" && pwd)/update-resources.sh"

    echo "更新脚本路径: $script_path"
    echo ""
    echo "定时任务选项:"
    echo "1) 本地cron任务 (每天早上9点运行)"
    echo "2) 使用GitHub Actions (推荐)"
    echo "3) 都不设置"
    read -p "请选择 (1/2/3): " cron_choice

    case $cron_choice in
        1)
            setup_local_cron "$script_path"
            ;;
        2)
            echo "✅ GitHub Actions已配置"
            echo "推送代码后会自动启用"
            echo "工作流文件: .github/workflows/daily-update.yml"
            echo "运行时间: 每天早上9点 (北京时间)"
            ;;
        3)
            echo "跳过定时任务设置"
            ;;
        *)
            echo "无效选择，跳过定时任务设置"
            ;;
    esac
}

# 设置本地cron任务
setup_local_cron() {
    local script_path="$1"

    echo ""
    echo "设置本地cron任务..."

    # 检查当前用户是否有crontab
    if ! crontab -l 2>/dev/null; then
        echo "当前用户无crontab，将创建新crontab"
    fi

    # 创建cron条目
    local cron_entry="0 9 * * * $script_path >> $(dirname "$script_path")/cron.log 2>&1"

    echo "Cron条目: $cron_entry"
    echo ""
    echo "这将添加以下定时任务:"
    echo "- 每天上午9点运行"
    echo "- 执行脚本: $script_path"
    echo "- 日志文件: $(dirname "$script_path")/cron.log"
    echo ""

    read -p "是否添加此定时任务? (y/N): " confirm_cron
    if [[ $confirm_cron =~ ^[Yy]$ ]]; then
        # 添加cron任务
        (crontab -l 2>/dev/null | grep -v "$script_path"; echo "$cron_entry") | crontab -

        if crontab -l | grep -q "$script_path"; then
            echo "✅ cron任务添加成功!"
            echo ""
            echo "当前crontab内容:"
            crontab -l
        else
            echo "❌ cron任务添加失败"
        fi
    else
        echo "跳过cron任务设置"
    fi
}

# 显示摘要
show_summary() {
    echo ""
    echo "=== 设置摘要 ==="
    echo ""

    echo "📁 项目目录: $(pwd)"
    echo ""

    echo "📄 主要文件:"
    echo "  - ai-learning-resources-zh.md (主资源文件)"
    echo "  - update-resources.sh (更新脚本)"
    echo "  - README.md (说明文档)"
    echo "  - .github/workflows/daily-update.yml (GitHub Actions工作流)"
    echo ""

    echo "🔗 远程仓库:"
    git remote -v 2>/dev/null || echo "  未配置"
    echo ""

    echo "⏰ 定时更新:"
    if crontab -l 2>/dev/null | grep -q "update-resources.sh"; then
        echo "  ✅ 本地cron任务已配置"
    else
        echo "  ⚠️  本地cron任务未配置"
    fi
    echo "  ✅ GitHub Actions已配置 (推送后生效)"
    echo ""

    echo "🚀 后续步骤:"
    echo "1. 确保GitHub仓库创建并配置认证"
    echo "2. 运行: git push -u origin master (如果未自动推送)"
    echo "3. 访问GitHub仓库的Actions标签页启用工作流"
    echo "4. 手动运行更新测试: ./update-resources.sh"
    echo ""

    echo "📝 手动运行更新:"
    echo "  ./update-resources.sh"
    echo ""

    echo "🔍 查看日志:"
    echo "  cat update.log"
    echo ""

    echo "🔄 GitHub Actions手动触发:"
    echo "  仓库页面 → Actions → Daily AI Resources Update → Run workflow"
    echo ""

    echo "✅ 设置完成!"
}

# 主函数
main() {
    check_dependencies
    setup_github
    setup_cron
    show_summary
}

# 运行主函数
main "$@"