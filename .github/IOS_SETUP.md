# iOS 自动构建和上传配置指南

本文档说明如何配置 GitHub Actions 来自动构建和上传 iOS 应用到 App Store Connect。

## 前置要求

1. Apple Developer 账号
2. App Store Connect API Key（推荐）或 App-Specific Password
3. 有效的 iOS 分发证书和配置文件

## GitHub Secrets 配置

在 GitHub 仓库的 Settings > Secrets and variables > Actions 中添加以下 Secrets：

### 1. iOS 证书相关

#### IOS_BUILD_CERTIFICATE_BASE64
- **说明**: iOS 分发证书（.p12 文件）的 Base64 编码
- **获取方式**:
  1. 在 Keychain Access 中导出证书为 .p12 格式
  2. 运行命令: `base64 -i YourCertificate.p12 | pbcopy`

#### IOS_P12_PASSWORD
- **说明**: .p12 证书的密码
- **获取方式**: 导出证书时设置的密码

#### IOS_KEYCHAIN_PASSWORD
- **说明**: 临时 Keychain 的密码（可以是任意字符串）
- **示例**: `temp_password_123`

#### IOS_BUILD_PROVISION_PROFILE_BASE64
- **说明**: App Store 分发配置文件（.mobileprovision）的 Base64 编码
- **获取方式**:
  1. 从 Apple Developer 网站下载配置文件
  2. 运行命令: `base64 -i YourProfile.mobileprovision | pbcopy`

#### IOS_TEAM_ID
- **说明**: Apple Developer Team ID
- **获取方式**: 在 Apple Developer 账号设置中查看

#### IOS_PROVISIONING_PROFILE_NAME
- **说明**: 配置文件的名称（通常是 UUID）
- **获取方式**: 从配置文件或 Xcode 中获取

### 2. App Store Connect API 相关（推荐方式）

#### APPSTORE_ISSUER_ID
- **说明**: App Store Connect API Issuer ID
- **获取方式**:
  1. 登录 [App Store Connect](https://appstoreconnect.apple.com)
  2. 进入 Users and Access > Keys
  3. 创建新的 API Key 或使用现有的
  4. 复制 Issuer ID

#### APPSTORE_KEY_ID
- **说明**: App Store Connect API Key ID
- **获取方式**: 同上，复制 Key ID

#### APPSTORE_KEY_CONTENT
- **说明**: App Store Connect API Key 内容（.p8 文件内容）
- **获取方式**:
  1. 创建 API Key 后下载 .p8 文件（只能下载一次）
  2. 复制文件内容（包括 BEGIN/END 行）

### 3. 替代方案：使用 App-Specific Password（不推荐）

如果不想使用 API Key，可以使用 App-Specific Password：

1. 在 Apple ID 账号设置中生成 App-Specific Password
2. 修改 workflow 文件，使用 `--username` 和 `--password` 参数替代 API Key

## 工作流程说明

### 自动触发
- **推送标签**: 当推送以 `v` 开头的标签时（如 `v1.0.0`），会自动构建并上传
- **主分支推送**: 推送到 `main` 或 `master` 分支时，会构建但不自动上传（除非手动触发）

### 手动触发
1. 进入 GitHub Actions 页面
2. 选择 "iOS Build and Upload" workflow
3. 点击 "Run workflow"
4. 可以选择是否上传到 App Store Connect

## 构建产物

构建完成后，IPA 文件会作为 Artifact 保存 30 天，可以从 Actions 页面下载。

## 常见问题

### 1. 证书或配置文件过期
- 定期更新证书和配置文件
- 更新后重新生成 Base64 编码并更新 Secrets

### 2. 上传失败
- 检查 API Key 权限是否正确
- 确认 Bundle ID 与 App Store Connect 中的应用匹配
- 查看 Actions 日志获取详细错误信息

### 3. 构建失败
- 检查 Flutter 版本是否兼容
- 确认所有依赖都已正确安装
- 查看 CocoaPods 是否正确安装

## 注意事项

1. **安全性**: 不要将证书、密钥等敏感信息提交到代码仓库
2. **版本号**: 确保 `pubspec.yaml` 中的版本号格式正确（如 `1.0.9+1`）
3. **配置文件**: 确保配置文件与 Bundle ID (`com.wangtuo.mall`) 匹配
4. **API Key 权限**: 确保 API Key 有上传应用的权限

## 参考链接

- [App Store Connect API 文档](https://developer.apple.com/documentation/appstoreconnectapi)
- [Flutter iOS 部署文档](https://docs.flutter.dev/deployment/ios)
- [GitHub Actions 文档](https://docs.github.com/en/actions)

