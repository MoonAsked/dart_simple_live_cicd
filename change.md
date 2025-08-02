# 项目构建APK过程中的更改记录

## 遇到的问题

### 1. 签名配置问题
- **问题**: 项目配置了签名但缺少key.properties文件
- **解决方案**: 创建了临时的签名密钥和配置文件
- **更改内容**:
  - 创建了 `android/app/upload-keystore.jks` 密钥文件
  - 创建了 `android/key.properties` 配置文件，包含临时密码

### 2. Gradle版本兼容性问题
- **问题**: 原始Gradle版本7.5不支持Java 21 (class file major version 65)
- **解决方案**: 升级Gradle版本
- **更改内容**:
  - 将 `android/gradle/wrapper/gradle-wrapper.properties` 中的Gradle版本从7.5升级到8.5

### 3. build.gradle配置问题
- **问题**: build.gradle文件中存在重复的buildTypes块
- **解决方案**: 修复了重复的配置块
- **更改内容**:
  - 修复了 `android/app/build.gradle` 中重复的buildTypes配置

### 4. JDK版本兼容性问题
- **问题**: Android Studio使用的JDK版本与系统JDK版本不匹配，导致jlink工具执行失败
- **当前状态**: 未完全解决
- **错误信息**: `Error while executing process /Applications/Android Studio.app/Contents/jbr/Contents/Home/bin/jlink`

## 当前构建状态

**状态**: 构建失败
**主要问题**: JDK版本兼容性问题导致Android Gradle Plugin无法正常工作

**具体错误**:
- `Error while executing process /Applications/Android Studio.app/Contents/jbr/Contents/Home/bin/jlink`
- 问题出现在 `:connectivity_plus:compileDebugJavaWithJavac` 任务中
- JdkImageTransform执行失败

## 尝试过的解决方案

1. ✅ **升级Gradle版本**: 从7.5升级到8.5，后降级到8.3
2. ✅ **修复build.gradle配置**: 移除重复的buildTypes块
3. ✅ **创建签名配置**: 添加临时签名密钥和配置
4. ✅ **清理所有缓存**: flutter clean, gradle clean, 删除~/.gradle/caches
5. ✅ **配置TLS协议**: 在gradle.properties中添加TLS协议支持
6. ❌ **设置JAVA_HOME环境变量**: 尝试了多个不同的Java路径
7. ❌ **降低compileSdk版本**: 从34降到33，但依赖库仍需要34

## 建议的解决方案

1. **安装Xcode命令行工具**: `xcode-select --install`
2. **更新Android Studio和Android SDK**: 确保使用最新版本
3. **清理所有缓存**:
   ```bash
   flutter clean
   cd android && ./gradlew clean
   rm -rf ~/.gradle/caches
   ```
4. **或者在有完整Android开发环境的机器上构建**

## 已创建和修改的文件

### 新创建的文件
- `android/app/upload-keystore.jks` - 临时签名密钥文件
- `android/key.properties` - 签名配置文件

### 修改的文件
- `android/gradle/wrapper/gradle-wrapper.properties` - Gradle版本从7.5→8.5→8.3
- `android/app/build.gradle` - 修复重复的buildTypes块
- `android/gradle.properties` - 添加TLS协议配置

## 安装Android SDK 35后的尝试

### 新的更改
8. ✅ **确认Android SDK 35已安装**: 系统已有android-35和android-36
9. ✅ **修改compileSdk和targetSdk**: 从flutter.compileSdkVersion改为固定的35
10. ✅ **在gradle.properties中强制设置SDK版本**: 添加android.compileSdk=35和android.targetSdk=35
11. ✅ **禁用代码混淆**: 将minifyEnabled和shrinkResources设为false

### 遇到的新问题
- **jlink问题依然存在**: 即使使用API 35，仍然出现jlink工具错误
- **新的资源文件错误**: debug构建时出现androidx.fragment-r.txt文件问题

## 最终状态

**构建状态**: 仍然失败
**核心问题**:
1. Android Studio内置JDK的jlink工具与当前环境不兼容
2. 资源文件生成过程中的错误

**最后错误**:
```
Release构建: Error while executing process /Applications/Android Studio.app/Contents/jbr/Contents/Home/bin/jlink
Debug构建: A failure occurred while executing GenerateLibraryRFileTask
```

## 重新安装Android Studio后的尝试

### 新的配置更改
12. ✅ **重新安装Android Studio** - 安装了最新版本2025.1
13. ✅ **恢复Flutter默认配置** - 使用flutter.compileSdkVersion和flutter.targetSdkVersion
14. ✅ **清理gradle.properties** - 移除了强制设置和TLS配置
15. ✅ **恢复release构建优化** - 重新启用minifyEnabled和shrinkResources
16. ✅ **尝试多个Gradle版本** - 测试了8.3, 7.6.4, 8.4版本
17. ✅ **尝试使用系统Java 17** - 设置JAVA_HOME指向Homebrew的OpenJDK 17

### 遇到的新问题
- **Gradle Kotlin DSL编译错误**: 使用Gradle 8.3时出现Flutter脚本编译失败
- **Java版本兼容性警告**: Gradle 7.6.4与Java 21不兼容
- **jlink工具问题依然存在**: 即使使用Java 17，仍然出现相同的jlink错误

## 最终状态

**构建状态**: 仍然失败
**核心问题**: Android Gradle Plugin的JdkImageTransform任务中jlink工具执行失败

**最后错误**:
```
Error while executing process /Applications/Android Studio.app/Contents/jbr/Contents/Home/bin/jlink
```

**分析**:
1. 问题不在于Gradle版本或Java版本配置
2. 问题出现在Android Gradle Plugin处理Android API 34的core-for-system-modules.jar时
3. jlink工具本身存在兼容性问题，可能与macOS ARM64架构相关

## CI/CD解决方案

### 创建的CI/CD配置文件
18. ✅ **GitHub Actions工作流** - 创建了完整的和简化的构建配置
19. ✅ **GitLab CI配置** - 提供了GitLab CI/CD的配置文件
20. ✅ **Bitbucket Pipelines配置** - 提供了Bitbucket的构建配置
21. ✅ **详细使用指南** - 创建了CI_CD_GUIDE.md说明文档
22. ✅ **学习优化版工作流** - 基于成功项目的最佳实践创建优化版配置

### CI/CD配置说明
- `.github/workflows/build-apk.yml` - 完整版，支持签名APK构建
- `.github/workflows/build-apk-simple.yml` - 简化版，构建无签名APK
- `.github/workflows/build-apk-optimized.yml` - ⭐学习优化版，基于成功项目最佳实践
- `.gitlab-ci.yml` - GitLab CI/CD配置
- `bitbucket-pipelines.yml` - Bitbucket Pipelines配置
- `CI_CD_GUIDE.md` - 详细的使用说明和故障排除指南

### 学到的关键最佳实践
- **多ABI构建**: 使用 `--split-per-abi` 生成优化的APK
- **智能签名**: 有密钥则签名，无密钥则跳过
- **缓存优化**: 启用Gradle和Flutter缓存
- **失败备用**: release失败时自动构建debug版本
- **权限管理**: 正确设置GitHub Actions权限

## 推荐解决方案

**使用GitHub Actions构建APK**：
1. 将代码推送到GitHub仓库
2. GitHub Actions会自动在Ubuntu环境中构建APK
3. 避免了macOS ARM64架构的兼容性问题
4. 提供标准化、可重复的构建环境

**优势**：
- ✅ 完全避免本地环境问题
- ✅ 免费使用（每月2000分钟）
- ✅ 自动化构建和版本管理
- ✅ 支持团队协作
- ✅ 构建历史可追溯

**建议**:
1. **立即可用**: 使用GitHub Actions等CI/CD服务构建APK
2. **长期方案**: 等待Android Gradle Plugin修复macOS ARM64兼容性问题
3. **备选方案**: 在x86_64架构的机器上进行本地构建

**注意**: 临时签名文件仅用于测试构建，生产环境应使用正式签名密钥。
