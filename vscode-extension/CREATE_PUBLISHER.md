# 创建 VS Code Marketplace Publisher - 详细步骤

## 🎯 为什么必须创建 Publisher？

Publisher 是你在 VS Code Marketplace 上的"身份证"，就像：
- GitHub 的用户名
- npm 的账号名
- 应用商店的开发者账号

**必须创建才能发布扩展！**

---

## 📝 创建步骤（5分钟）

### 第一步: 准备 Microsoft 账号

你需要一个 Microsoft 账号（免费）：
- **有账号？** 直接使用（Outlook、Hotmail、Xbox、Office 365 账号都可以）
- **没账号？** 访问 [signup.live.com](https://signup.live.com) 注册（2分钟）

### 第二步: 访问 Marketplace 管理页面

1. **打开浏览器**，访问：
   ```
   https://marketplace.visualstudio.com/manage
   ```

2. **点击右上角 "Sign in"** 按钮

3. **使用 Microsoft 账号登录**

### 第三步: 创建 Publisher

登录后，你会看到管理页面：

1. **点击 "Create publisher"** 按钮（如果是第一次）

2. **填写 Publisher 信息**：

   | 字段 | 说明 | 建议值 |
   |------|------|--------|
   | **ID** | Publisher 唯一标识符<br>（只能包含字母、数字、连字符）<br>⚠️ **创建后不能修改！** | `liangxuewen` 或 `code2doce` 或 `damccree` |
   | **Name** | 显示名称（可以修改） | `Code2Doce` 或 `梁学文` |
   | **Email** | 联系邮箱 | 你的邮箱地址 |

3. **点击 "Create"** 按钮

4. **记下你的 Publisher ID**（非常重要！）

---

## 🔑 创建 Personal Access Token (PAT)

创建 Publisher 后，需要生成访问令牌：

### 第一步: 访问 Azure DevOps

1. **打开新标签页**，访问：
   ```
   https://dev.azure.com
   ```

2. **使用同一个 Microsoft 账号登录**

3. 如果提示创建组织：
   - Organization name: 随便填（如 `code2doce-org`）
   - 点击 "Continue"

### 第二步: 创建 Token

1. **点击右上角用户头像** → **User settings** (齿轮图标)

2. **选择 "Personal Access Tokens"**

3. **点击 "+ New Token"** 按钮

4. **配置 Token**：
   
   - **Name**: `vscode-marketplace`（或任意名称）
   - **Organization**: 选择 **All accessible organizations**
   - **Expiration**: 选择 **Custom defined**，设置为 **90天** 或更长
   - **Scopes**: 
     1. 点击 **"Custom defined"**
     2. 找到 **"Marketplace"** 部分
     3. 勾选 ✅ **Acquire**
     4. 勾选 ✅ **Manage**

5. **点击 "Create"** 按钮

6. **⚠️ 立即复制 Token！**
   - Token 只显示一次，关闭后无法再查看
   - 复制并保存到安全的地方（如密码管理器或记事本）

---

## 🔧 更新 package.json

创建 Publisher 后，需要更新配置文件：

### 自动更新（推荐）

在 PowerShell 中运行：

```powershell
cd C:\Users\DHY\Documents\Code2Doce\vscode-extension

# 替换为你创建的 Publisher ID
$publisherId = "你的Publisher-ID"

# 读取 package.json
$content = Get-Content package.json -Raw | ConvertFrom-Json

# 更新 publisher
$content.publisher = $publisherId

# 保存
$content | ConvertTo-Json -Depth 10 | Set-Content package.json
```

### 手动更新

编辑 `package.json`，找到第 6 行：

```json
"publisher": "code2doce",
```

改为：

```json
"publisher": "你创建的Publisher-ID",
```

---

## ✅ 验证配置

完成后，检查：

- [ ] ✅ 已在 marketplace.visualstudio.com 创建 Publisher
- [ ] ✅ 记住了 Publisher ID
- [ ] ✅ 已在 dev.azure.com 创建 Personal Access Token
- [ ] ✅ Token 已保存到安全位置
- [ ] ✅ package.json 中的 `publisher` 字段已更新

---

## 🚀 下一步：发布扩展

配置完成后，就可以发布了！

### 登录 vsce

```powershell
# 安装 vsce（如果还没安装）
npm install -g @vscode/vsce

# 登录（使用你的 Publisher ID）
vsce login 你的Publisher-ID
```

系统会提示输入 Personal Access Token，粘贴刚才创建的 Token。

### 发布

```powershell
# 使用自动化脚本
.\publish.ps1 patch

# 或手动发布
vsce publish
```

---

## ❓ 常见问题

### Q1: 我可以使用别人的 Publisher 吗？
**答**: 不可以。每个 Publisher 都绑定到特定的 Microsoft 账号，只有所有者可以发布。

### Q2: Publisher ID 可以修改吗？
**答**: 不可以。ID 一旦创建就永久绑定，所以请谨慎选择。

### Q3: 我忘记了 Publisher ID 怎么办？
**答**: 访问 [marketplace.visualstudio.com/manage](https://marketplace.visualstudio.com/manage)，登录后可以看到你的 Publisher。

### Q4: Token 过期了怎么办？
**答**: 重新在 dev.azure.com 创建一个新的 Token，然后运行 `vsce login` 重新登录。

### Q5: 可以不创建 Publisher 直接发布吗？
**答**: **不可以**。这是强制要求，没有 Publisher 无法发布到 Marketplace。

---

## 📞 需要帮助？

如遇到问题：
1. 查看 [官方文档](https://code.visualstudio.com/api/working-with-extensions/publishing-extension)
2. 访问项目主页: http://www.type-typical.com:3000/liangxuewen/Code2Doce
3. 检查 PUBLISHING.md 中的故障排除部分

---

**准备好后，开始创建你的 Publisher 吧！** 🎉

记住：
1. 访问 marketplace.visualstudio.com/manage
2. 创建 Publisher（记住 ID）
3. 访问 dev.azure.com 创建 Token
4. 更新 package.json
5. 运行 vsce login
6. 发布！
