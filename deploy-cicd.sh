#!/bin/bash

# CI/CD自动部署脚本
# 用于将项目部署到您自己的GitHub仓库并启用CI/CD

echo "🚀 开始部署CI/CD服务..."

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 检查必要工具
check_tools() {
    echo -e "${BLUE}📋 检查必要工具...${NC}"
    
    if ! command -v git &> /dev/null; then
        echo -e "${RED}❌ Git未安装${NC}"
        exit 1
    fi
    
    if ! command -v gh &> /dev/null; then
        echo -e "${YELLOW}⚠️  GitHub CLI未安装，将使用手动方式${NC}"
        MANUAL_MODE=true
    else
        echo -e "${GREEN}✅ GitHub CLI已安装${NC}"
        MANUAL_MODE=false
    fi
}

# 准备文件
prepare_files() {
    echo -e "${BLUE}📁 准备CI/CD文件...${NC}"
    
    # 添加所有CI/CD相关文件
    git add .github/workflows/
    git add .gitlab-ci.yml
    git add bitbucket-pipelines.yml
    git add CI_CD_GUIDE.md
    git add change.md
    
    # 添加修改的构建文件
    git add simple_live_app/android/app/build.gradle
    git add simple_live_app/android/gradle/wrapper/gradle-wrapper.properties
    
    # 添加签名文件（如果存在）
    if [ -f "android/key.properties" ]; then
        git add android/key.properties
    fi
    
    if [ -f "android/app/upload-keystore.jks" ]; then
        git add android/app/upload-keystore.jks
    fi
    
    echo -e "${GREEN}✅ 文件准备完成${NC}"
}

# 提交更改
commit_changes() {
    echo -e "${BLUE}💾 提交更改...${NC}"
    
    git commit -m "feat: 添加CI/CD自动构建配置

- 添加GitHub Actions工作流（简化版、完整版、优化版）
- 添加GitLab CI和Bitbucket Pipelines配置
- 修复Android构建配置
- 升级Gradle版本以支持新Java版本
- 添加APK签名配置
- 添加详细的CI/CD使用指南

🚀 现在可以通过CI/CD服务自动构建APK"
    
    echo -e "${GREEN}✅ 更改已提交${NC}"
}

# 自动创建GitHub仓库（如果有GitHub CLI）
create_github_repo() {
    if [ "$MANUAL_MODE" = false ]; then
        echo -e "${BLUE}🏗️  创建GitHub仓库...${NC}"
        
        read -p "请输入新仓库名称 (默认: dart_simple_live_fork): " REPO_NAME
        REPO_NAME=${REPO_NAME:-dart_simple_live_fork}
        
        read -p "仓库描述 (默认: Flutter直播应用 - 支持CI/CD自动构建): " REPO_DESC
        REPO_DESC=${REPO_DESC:-"Flutter直播应用 - 支持CI/CD自动构建"}
        
        # 创建仓库
        gh repo create "$REPO_NAME" --description "$REPO_DESC" --public
        
        # 更新远程仓库
        git remote set-url origin "https://github.com/$(gh api user --jq .login)/$REPO_NAME.git"
        
        echo -e "${GREEN}✅ GitHub仓库创建完成${NC}"
    fi
}

# 推送到仓库
push_to_repo() {
    echo -e "${BLUE}📤 推送到仓库...${NC}"
    
    if [ "$MANUAL_MODE" = true ]; then
        echo -e "${YELLOW}⚠️  请手动创建GitHub仓库，然后运行：${NC}"
        echo -e "${YELLOW}git remote set-url origin https://github.com/YOUR_USERNAME/YOUR_REPO_NAME.git${NC}"
        echo -e "${YELLOW}git push -u origin master${NC}"
        return
    fi
    
    # 推送到远程仓库
    git push -u origin master
    
    echo -e "${GREEN}✅ 推送完成${NC}"
}

# 显示部署结果
show_results() {
    echo -e "${GREEN}🎉 CI/CD部署完成！${NC}"
    echo ""
    echo -e "${BLUE}📋 部署摘要：${NC}"
    echo -e "✅ GitHub Actions工作流已配置"
    echo -e "✅ GitLab CI配置已添加"
    echo -e "✅ Bitbucket Pipelines配置已添加"
    echo -e "✅ Android构建配置已优化"
    echo -e "✅ 详细使用指南已创建"
    echo ""
    echo -e "${BLUE}🚀 下一步：${NC}"
    echo -e "1. 访问您的GitHub仓库"
    echo -e "2. 进入Actions页面"
    echo -e "3. 手动触发工作流或推送代码"
    echo -e "4. 在Artifacts中下载构建的APK"
    echo ""
    echo -e "${BLUE}📖 详细说明请查看：CI_CD_GUIDE.md${NC}"
}

# 主函数
main() {
    source ~/.zshrc
    echo -e "${GREEN}🚀 CI/CD自动部署脚本${NC}"
    echo -e "${BLUE}将为您的项目配置完整的CI/CD流程${NC}"
    echo ""
    
    check_tools
    prepare_files
    commit_changes
    create_github_repo
    push_to_repo
    show_results
}

# 运行主函数
main
