# CI/CD构建APK指南

由于本地环境存在Android Gradle Plugin与macOS ARM64架构的兼容性问题，推荐使用CI/CD服务来构建APK。

## 快速开始 (GitHub Actions)

### 1. 推送代码到GitHub

```bash
# 如果还没有Git仓库
git init
git add .
git commit -m "Initial commit"

# 创建GitHub仓库并推送
git remote add origin https://github.com/yourusername/dart_simple_live.git
git push -u origin main
```

### 2. 选择构建方式

我们提供了三个GitHub Actions工作流：

#### 简单构建（推荐开始使用）
- 文件：`.github/workflows/build-apk-simple.yml`
- 构建无签名的debug和release APK
- 无需额外配置

#### 学习优化版（推荐）⭐
- 文件：`.github/workflows/build-apk-optimized.yml`
- 基于成功项目的最佳实践
- 支持多ABI构建（arm64-v8a, armeabi-v7a, x86_64）
- 智能签名配置（有密钥则签名，无密钥则跳过）
- 失败时自动构建debug版本作为备用

#### 完整构建（生产使用）
- 文件：`.github/workflows/build-apk.yml`
- 构建签名的release APK
- 需要配置签名密钥

### 3. 触发构建

构建会在以下情况自动运行：
- 推送代码到main分支
- 手动触发：GitHub仓库 → Actions → 选择工作流 → "Run workflow"

### 4. 下载APK

构建完成后：
1. 进入GitHub仓库的Actions页面
2. 点击最新的构建任务
3. 在"Artifacts"部分下载APK文件

## 配置签名（可选）

如果需要构建签名的APK：

### 1. 准备签名文件

```bash
# 生成keystore（如果没有）
keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload

# 转换为base64
base64 -i upload-keystore.jks -o keystore.base64
```

### 2. 在GitHub设置Secrets

仓库设置 → Secrets and variables → Actions → New repository secret

添加以下secrets：
- `KEYSTORE_BASE64`: keystore文件的base64内容
- `KEYSTORE_PASSWORD`: keystore密码
- `KEY_PASSWORD`: 密钥密码
- `KEY_ALIAS`: 密钥别名（通常是"upload"）

## 其他CI/CD服务

### GitLab CI/CD
- 使用 `.gitlab-ci.yml` 文件
- 推送到GitLab仓库即可自动构建

### Bitbucket Pipelines
- 使用 `bitbucket-pipelines.yml` 文件
- 需要在Bitbucket中启用Pipelines

## 故障排除

### 构建失败
1. 检查Actions日志中的错误信息
2. 确认Flutter版本兼容性
3. 检查依赖是否正确

### 签名问题
1. 确认所有secrets都已正确设置
2. 检查keystore文件的base64编码是否正确
3. 验证密码和别名是否匹配

## 优势

使用CI/CD构建APK的优势：
- ✅ 避免本地环境兼容性问题
- ✅ 标准化的构建环境
- ✅ 自动化构建流程
- ✅ 构建历史和版本管理
- ✅ 团队协作友好
- ✅ 免费使用（GitHub Actions每月2000分钟免费）

## 学到的最佳实践

基于成功项目 `xiaoyaocz/dart_simple_live` 的经验：

### 1. 构建优化
- ✅ **使用 `--split-per-abi`**: 生成针对不同CPU架构的优化APK
- ✅ **缓存策略**: 启用Gradle和Flutter缓存，加速构建
- ✅ **Java版本**: 使用Java 17，兼容性最佳
- ✅ **Flutter版本**: 使用 `3.22.x` 稳定版本

### 2. 签名策略
- ✅ **智能签名**: 有密钥则签名，无密钥则跳过（使用 `continue-on-error: true`）
- ✅ **Base64编码**: 使用 `timheuer/base64-to-file` action处理密钥文件
- ✅ **环境变量**: 安全地传递敏感信息

### 3. 错误处理
- ✅ **失败备用**: release构建失败时自动构建debug版本
- ✅ **多ABI支持**: 同时构建arm64-v8a, armeabi-v7a, x86_64
- ✅ **权限设置**: 添加 `contents: write` 权限

### 4. 产物管理
- ✅ **分类上传**: 不同类型的APK分别上传
- ✅ **清晰命名**: 使用描述性的artifact名称
- ✅ **路径通配符**: 使用通配符匹配多个文件

## 注意事项

1. **首次构建**可能需要10-15分钟（下载依赖）
2. **后续构建**通常3-5分钟完成（有缓存）
3. **APK文件**会保存7天，及时下载
4. **私有仓库**的免费额度有限，公开仓库无限制
5. **多ABI构建**会生成3个APK文件，总大小约150MB
