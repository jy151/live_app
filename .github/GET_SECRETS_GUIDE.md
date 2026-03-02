# iOS GitHub Actions Secrets 获取详细指南

本文档详细说明如何获取 workflow 中需要的所有 secrets 值。

## 在哪里配置 Secrets

1. 打开 GitHub 仓库：https://github.com/jy151/live_app
2. 进入 **Settings** > **Secrets and variables** > **Actions**
3. 点击 **New repository secret** 添加每个 secret

---

## 1. IOS_BUILD_CERTIFICATE_BASE64

### 说明
iOS 分发证书（.p12 文件）的 Base64 编码

### 获取步骤

#### 方法一：从 Keychain Access 导出（推荐）

1. **打开 Keychain Access**
   - 在 Mac 上打开"钥匙串访问"应用（Keychain Access）

2. **找到证书**
   - 在左侧选择"登录"（login）或"系统"（system）
   - 在右侧找到你的 **iOS Distribution** 证书
   - 证书名称通常类似：`Apple Distribution: Your Name (XXXXXXXXXX)`
   - 或者：`iPhone Distribution: Your Name (XXXXXXXXXX)`

3. **导出证书**
   - 右键点击证书，选择"导出..."
   - 选择保存位置，文件名例如：`certificate.p12`
   - **重要**：设置一个密码（记住这个密码，后面会用到）
   - 点击"存储"

4. **转换为 Base64**
   ```bash
   base64 -i certificate.p12 | pbcopy
   ```
   或者：
   ```bash
   base64 certificate.p12 | pbcopy
   ```
   这会自动复制到剪贴板

5. **添加到 GitHub Secrets**
   - 名称：`IOS_BUILD_CERTIFICATE_BASE64`
   - 值：粘贴刚才复制的 Base64 字符串

#### 方法二：从 Apple Developer 网站下载

1. 访问 [Apple Developer](https://developer.apple.com/account)
2. 登录你的开发者账号
3. 进入 **Certificates, Identifiers & Profiles**
4. 选择 **Certificates** > **Production**
5. 找到或创建 **Apple Distribution** 证书
6. 下载证书文件（.cer 格式）
7. 双击安装到 Keychain
8. 然后按照方法一的步骤 2-5 导出为 .p12

---

## 2. IOS_P12_PASSWORD

### 说明
导出 .p12 证书时设置的密码

### 获取方式
- 这就是你在导出证书时（步骤 1.3）设置的那个密码
- 如果忘记了，需要重新导出证书

### 添加到 GitHub Secrets
- 名称：`IOS_P12_PASSWORD`
- 值：你设置的密码（例如：`MyPassword123`）

---

## 3. IOS_KEYCHAIN_PASSWORD

### 说明
临时 Keychain 的密码（可以是任意字符串，用于 GitHub Actions 内部）

### 获取方式
- 这是你自己设置的任意密码
- 建议使用强密码，例如：`GitHubActions2024!`

### 添加到 GitHub Secrets
- 名称：`IOS_KEYCHAIN_PASSWORD`
- 值：你设置的任意密码

---

## 4. IOS_BUILD_PROVISION_PROFILE_BASE64

### 说明
App Store 分发配置文件（.mobileprovision）的 Base64 编码

### 获取步骤

1. **访问 Apple Developer**
   - 登录 [Apple Developer](https://developer.apple.com/account)
   - 进入 **Certificates, Identifiers & Profiles**

2. **找到配置文件**
   - 选择 **Profiles** > **Distribution**
   - 找到你的 App Store 分发配置文件
   - 确保配置文件：
     - 类型是 **App Store**
     - Bundle ID 是 `com.wangtuo.mall`
     - 状态是 **Active**（激活状态）

3. **下载配置文件**
   - 点击配置文件名称
   - 点击 **Download** 按钮
   - 保存文件，例如：`profile.mobileprovision`

4. **转换为 Base64**
   ```bash
   base64 -i profile.mobileprovision | pbcopy
   ```
   或者：
   ```bash
   base64 profile.mobileprovision | pbcopy
   ```

5. **添加到 GitHub Secrets**
   - 名称：`IOS_BUILD_PROVISION_PROFILE_BASE64`
   - 值：粘贴 Base64 字符串

### 获取配置文件 UUID（用于下一步）

运行以下命令查看配置文件的 UUID：
```bash
# 方法一：使用 security 命令
security cms -D -i profile.mobileprovision | grep -A1 UUID | grep string | sed 's/.*<string>\(.*\)<\/string>.*/\1/'

# 方法二：使用 grep
grep -aA1 UUID profile.mobileprovision | grep -o "[-A-Z0-9]\{36\}"
```

---

## 5. IOS_TEAM_ID

### 说明
Apple Developer Team ID（团队 ID）

### 获取方式

#### 方法一：从 Apple Developer 网站
1. 登录 [Apple Developer](https://developer.apple.com/account)
2. 在右上角点击你的账号名称
3. 在 **Membership** 部分可以看到 **Team ID**
4. 格式类似：`XXXXXXXXXX`（10 位字母数字）

#### 方法二：从 Xcode
1. 打开 Xcode
2. 进入 **Preferences** > **Accounts**
3. 选择你的 Apple ID
4. 在右侧可以看到 **Team ID**

#### 方法三：从配置文件
配置文件中的 `<key>TeamIdentifier</key>` 后面的值

### 添加到 GitHub Secrets
- 名称：`IOS_TEAM_ID`
- 值：你的 Team ID（例如：`222T2ZPQ59`）

---

## 6. IOS_PROVISIONING_PROFILE_NAME

### 说明
配置文件的 UUID（不是文件名）

### 获取方式

#### 方法一：从下载的配置文件
```bash
# 如果你已经下载了配置文件
grep -aA1 UUID profile.mobileprovision | grep -o "[-A-Z0-9]\{36\}"
```

#### 方法二：从 Apple Developer 网站
1. 进入 **Profiles** > **Distribution**
2. 点击你的配置文件
3. 在详情页面可以看到 **UUID**

#### 方法三：从 Xcode
1. 打开 Xcode
2. 选择项目 > **Signing & Capabilities**
3. 在 **Provisioning Profile** 下拉菜单中可以看到 UUID

### 添加到 GitHub Secrets
- 名称：`IOS_PROVISIONING_PROFILE_NAME`
- 值：配置文件的 UUID（例如：`12345678-1234-1234-1234-123456789ABC`）

---

## 7. APPSTORE_ISSUER_ID

### 说明
App Store Connect API Issuer ID

### 获取步骤

1. **登录 App Store Connect**
   - 访问 [App Store Connect](https://appstoreconnect.apple.com)
   - 使用你的 Apple ID 登录

2. **进入 API Keys 页面**
   - 点击右上角你的名字
   - 选择 **Users and Access**
   - 点击 **Keys** 标签页

3. **查看 Issuer ID**
   - 在页面顶部可以看到 **Issuer ID**
   - 格式类似：`xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx`（UUID 格式）

### 添加到 GitHub Secrets
- 名称：`APPSTORE_ISSUER_ID`
- 值：Issuer ID

---

## 8. APPSTORE_KEY_ID

### 说明
App Store Connect API Key ID

### 获取步骤

1. **创建或选择 API Key**
   - 在 App Store Connect 的 **Keys** 页面
   - 如果还没有 Key，点击 **Generate API Key** 或 **+** 按钮
   - 输入 Key 名称（例如：`GitHub Actions`）
   - 选择 **Access** 权限：**App Manager** 或 **Admin**
   - 点击 **Generate**

2. **复制 Key ID**
   - 创建后，在 Key 列表中可以看到 **Key ID**
   - 格式类似：`XXXXXXXXXX`（10 位字母数字）

### 添加到 GitHub Secrets
- 名称：`APPSTORE_KEY_ID`
- 值：Key ID

---

## 9. APPSTORE_KEY_CONTENT

### 说明
App Store Connect API Key 的 .p8 文件内容

### 获取步骤

1. **下载 .p8 文件**
   - 在创建 API Key 后，点击 **Download API Key** 按钮
   - **重要**：这个文件只能下载一次，请妥善保存
   - 文件格式：`AuthKey_XXXXXXXXXX.p8`

2. **复制文件内容**
   ```bash
   cat AuthKey_XXXXXXXXXX.p8 | pbcopy
   ```
   或者直接打开文件，复制全部内容（包括 `-----BEGIN PRIVATE KEY-----` 和 `-----END PRIVATE KEY-----` 行）

3. **添加到 GitHub Secrets**
   - 名称：`APPSTORE_KEY_CONTENT`
   - 值：粘贴完整的 .p8 文件内容

---

## 快速检查清单

在配置完所有 secrets 后，检查以下内容：

- [ ] `IOS_BUILD_CERTIFICATE_BASE64` - 证书 Base64（很长的一串字符）
- [ ] `IOS_P12_PASSWORD` - 证书密码
- [ ] `IOS_KEYCHAIN_PASSWORD` - 临时密码（任意设置）
- [ ] `IOS_BUILD_PROVISION_PROFILE_BASE64` - 配置文件 Base64（很长的一串字符）
- [ ] `IOS_TEAM_ID` - 10 位字母数字（例如：`222T2ZPQ59`）
- [ ] `IOS_PROVISIONING_PROFILE_NAME` - UUID 格式（例如：`12345678-1234-1234-1234-123456789ABC`）
- [ ] `APPSTORE_ISSUER_ID` - UUID 格式
- [ ] `APPSTORE_KEY_ID` - 10 位字母数字
- [ ] `APPSTORE_KEY_CONTENT` - 包含 BEGIN/END 的私钥内容

---

## 常见问题

### Q: 证书过期了怎么办？
A: 重新导出新的证书，更新 `IOS_BUILD_CERTIFICATE_BASE64` 和 `IOS_P12_PASSWORD`

### Q: 配置文件过期了怎么办？
A: 从 Apple Developer 下载新的配置文件，更新 `IOS_BUILD_PROVISION_PROFILE_BASE64` 和 `IOS_PROVISIONING_PROFILE_NAME`

### Q: 找不到证书怎么办？
A: 确保你使用的是 **Distribution** 证书，不是 Development 证书。如果没有，需要在 Apple Developer 网站创建。

### Q: Base64 编码太长怎么办？
A: 这是正常的，证书和配置文件的 Base64 编码通常有几千个字符。

### Q: 如何验证 Base64 是否正确？
```bash
# 验证证书
echo "你的Base64字符串" | base64 -d > test.p12
file test.p12  # 应该显示：test.p12: data

# 验证配置文件
echo "你的Base64字符串" | base64 -d > test.mobileprovision
file test.mobileprovision  # 应该显示：test.mobileprovision: XML 1.0 document
```

---

## 参考链接

- [Apple Developer](https://developer.apple.com/account)
- [App Store Connect](https://appstoreconnect.apple.com)
- [GitHub Secrets 文档](https://docs.github.com/en/actions/security-guides/encrypted-secrets)

