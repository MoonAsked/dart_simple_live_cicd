#!/bin/bash

# 快速部署脚本 - 手动版
# 准备所有文件并提供部署指令

echo "🚀 快速部署CI/CD - 手动版"

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}📁 添加所有CI/CD文件到Git...${NC}"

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
    echo -e "${GREEN}✅ 添加了签名配置文件${NC}"
fi

if [ -f "android/app/upload-keystore.jks" ]; then
    git add android/app/upload-keystore.jks
    echo -e "${GREEN}✅ 添加了签名密钥文件${NC}"
fi

echo -e "${BLUE}💾 提交更改...${NC}"

git commit -m "feat: 添加CI/CD自动构建配置

🚀 新增功能：
- GitHub Actions工作流（3个版本：简化版、完整版、优化版）
- GitLab CI/CD配置
- Bitbucket Pipelines配置
- 完整的CI/CD使用指南

🔧 构建优化：
- 修复Android构建配置错误
- 升级Gradle版本（7.5 → 8.4）
- 添加APK签名配置
- 支持多ABI构建

📚 文档：
- 详细的CI/CD部署指南
- 完整的修改记录
- 故障排除说明

现在可以通过CI/CD服务自动构建APK，解决本地环境兼容性问题！"

echo -e "${GREEN}✅ 文件已准备完成！${NC}"
echo ""
echo -e "${YELLOW}📋 接下来请按以下步骤操作：${NC}"
echo ""
echo -e "${BLUE}1. 创建您自己的GitHub仓库：${NC}"
echo "   - 访问 https://github.com/new"
echo "   - 仓库名称：dart_simple_live_fork（或您喜欢的名称）"
echo "   - 设置为Public（免费CI/CD额度更多）"
echo "   - 不要初始化README、.gitignore或LICENSE"
echo ""
echo -e "${BLUE}2. 更新远程仓库地址：${NC}"
echo "   git remote set-url origin https://github.com/YOUR_USERNAME/YOUR_REPO_NAME.git"
echo ""
echo -e "${BLUE}3. 推送到您的仓库：${NC}"
echo "   git push -u origin master"
echo ""
echo -e "${BLUE}4. 启用GitHub Actions：${NC}"
echo "   - 访问您的仓库页面"
echo "   - 点击 Actions 标签"
echo "   - 如果需要，点击启用Actions"
echo ""
echo -e "${BLUE}5. 触发构建：${NC}"
echo "   - 在Actions页面选择工作流"
echo "   - 点击 'Run workflow' 手动触发"
echo "   - 或者推送新代码自动触发"
echo ""
echo -e "${GREEN}🎉 完成后您就可以自动构建APK了！${NC}"
echo -e "${BLUE}📖 详细说明请查看：CI_CD_GUIDE.md${NC}"
