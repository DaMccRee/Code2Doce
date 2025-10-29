# 发布 Code2Doce MCP 扩展到 VS Code 市场

本指南详细说明如何将 Code2Doce MCP 扩展发布到 Visual Studio Marketplace。

## 📋 前期准备

### 1. 创建 Azure DevOps 账号和 Publisher

#### 1.1 注册 Azure DevOps
1. 访问 [Azure DevOps](https://dev.azure.com/)
2. 使用 Microsoft 账号登录（如果没有则注册一个）
3. 创建一个组织（Organization）

#### 1.2 创建 Personal Access Token (PAT)
1. 登录 Azure DevOps
2. 点击右上角用户图标 → **User Settings** → **Personal Access Tokens**
3. 点击 **New Token**
4. 配置如下：
   - **Name**: `vscode-marketplace` (任意名称)
   - **Organization**: 选择你的组织或 **All accessible organizations**
   - **Expiration**: 自定义过期时间（建议至少 90 天）
   - **Scopes**: 选择 **Custom defined**
     - 勾选 **Marketplace** → **Acquire** 和 **Manage**
5. 点击 **Create** 并**立即复制保存 Token**（只显示一次！）

#### 1.3 创建 Publisher
1. 访问 [Visual Studio Marketplace 管理页面](https://marketplace.visualstudio.com/manage)
2. 使用同一个 Microsoft 账号登录
3. 点击 **Create Publisher**
4. 填写信息：
   - **ID**: `code2doce` 或 `liangxuewen`（需唯一，建议使用你的 GitHub 用户名）
   - **Name**: `Code2Doce` 或你的个人/公司名称
   - **Email**: 你的邮箱
5. 点击 **Create**

**重要**: 记住你的 Publisher ID，需要更新到 `package.json` 中！

---

## 🔧 准备扩展文件

### 2. 更新 package.json

需要确保以下字段正确填写：

```json
{
  "name": "code2doce-mcp",
  "displayName": "Code2Doce MCP Server",
  "description": "SCL code documentation and analysis tools via MCP for Siemens EPLAN",
  "version": "1.0.0",
  "publisher": "你的Publisher ID",  // ⚠️ 必须更新为你创建的 Publisher ID
  "icon": "resources/icon.png",      // ⚠️ 建议添加扩展图标
  "repository": {
    "type": "git",
    "url": "http://www.type-typical.com:3000/liangxuewen/Code2Doce.git"
  },
  "bugs": {
    "url": "http://www.type-typical.com:3000/liangxuewen/Code2Doce/issues"
  },
  "homepage": "http://www.type-typical.com:3000/liangxuewen/Code2Doce#readme",
  "license": "MIT",
  "engines": {
    "vscode": "^1.95.0"
  },
  "categories": [
    "Programming Languages",
    "Documentation",
    "Other"
  ],
  "keywords": [
    "mcp",
    "scl",
    "siemens",
    "eplan",
    "documentation",
    "ai",
    "copilot"
  ],
  "galleryBanner": {
    "color": "#C80000",
    "theme": "dark"
  }
}
```

### 3. 添加必需文件

#### 3.1 添加扩展图标
创建 `resources/icon.png`：
- 尺寸: 128x128 像素
- 格式: PNG
- 建议: 使用 Code2Doce 的 Logo

#### 3.2 确保有 LICENSE 文件
在 `vscode-extension/` 目录下创建 `LICENSE` 文件（MIT 许可证）：

```text
MIT License

Copyright (c) 2025 梁学文

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

#### 3.3 添加 .vscodeignore
创建 `.vscodeignore` 文件，排除不需要打包的文件：

```
.vscode/**
.vscode-test/**
src/**
.gitignore
.yarnrc
vsc-extension-quickstart.md
**/tsconfig.json
**/.eslintrc.json
**/*.map
**/*.ts
!out/**/*.js
node_modules/**
*.vsix
PUBLISHING.md
```

#### 3.4 创建 CHANGELOG.md
创建 `CHANGELOG.md` 记录版本历史：

```markdown
# Change Log

All notable changes to the "Code2Doce MCP Server" extension will be documented in this file.

## [1.0.0] - 2025-01-29

### Added
- Initial release
- MCP server definition provider for Code2Doce
- One-click dependency installation
- Enable/disable MCP server from settings
- Status monitoring in sidebar
- Support for Siemens SCL code analysis
- PDF generation from Markdown
- Mermaid diagram rendering
```

---

## 📦 安装打包工具

### 4. 安装 vsce (Visual Studio Code Extensions)

在 `vscode-extension` 目录下运行：

```powershell
npm install -g @vscode/vsce
```

如果遇到权限问题，使用管理员权限运行 PowerShell。

---

## 🏗️ 构建和打包

### 5. 编译和打包扩展

#### 5.1 编译 TypeScript
```powershell
cd C:\Users\DHY\Documents\Code2Doce\vscode-extension
npm install
npm run compile
```

#### 5.2 测试扩展
```powershell
npm run test
```

#### 5.3 打包扩展
```powershell
vsce package
```

这会生成 `code2doce-mcp-1.0.0.vsix` 文件。

**可选**: 本地测试 VSIX 包：
```powershell
code --install-extension code2doce-mcp-1.0.0.vsix
```

---

## 🚀 发布到 Marketplace

### 6. 使用 vsce 发布

#### 6.1 首次发布
```powershell
vsce publish -p <你的Personal Access Token>
```

#### 6.2 使用登录方式（推荐）
```powershell
# 登录（只需一次）
vsce login <你的Publisher ID>
# 系统会提示输入 PAT，输入后会保存

# 发布
vsce publish
```

#### 6.3 发布特定版本
```powershell
# 发布并自动增加版本号
vsce publish patch   # 1.0.0 -> 1.0.1
vsce publish minor   # 1.0.0 -> 1.1.0
vsce publish major   # 1.0.0 -> 2.0.0

# 发布指定版本号
vsce publish 1.0.1
```

---

## 📝 发布检查清单

在发布前，请确保：

- [ ] **package.json** 中的 `publisher` 字段已更新
- [ ] 已添加扩展图标 (`icon.png`)
- [ ] `README.md` 内容完整且准确
- [ ] 已创建 `CHANGELOG.md`
- [ ] 已创建 `LICENSE` 文件
- [ ] 已配置 `.vscodeignore`
- [ ] 代码已编译无错误 (`npm run compile`)
- [ ] 测试通过 (`npm run test`)
- [ ] 版本号正确 (`package.json` 中的 `version`)
- [ ] 已创建 Personal Access Token
- [ ] 已创建 Publisher

---

## 🔄 更新已发布的扩展

### 7. 发布新版本

1. **更新代码和文档**
   - 修改源代码
   - 更新 `README.md`（如有新功能）
   - 更新 `CHANGELOG.md`（记录变更）

2. **增加版本号**
   - 手动编辑 `package.json` 中的 `version`
   - 或使用 `npm version patch/minor/major`

3. **编译和测试**
   ```powershell
   npm run compile
   npm run test
   ```

4. **发布**
   ```powershell
   vsce publish
   ```

---

## 🔍 发布后管理

### 8. 管理你的扩展

#### 8.1 访问管理页面
1. 访问 [Marketplace 管理页面](https://marketplace.visualstudio.com/manage)
2. 登录后可以看到你的扩展

#### 8.2 查看统计数据
- 下载次数
- 安装次数
- 评分和评论
- 每日趋势

#### 8.3 取消发布
```powershell
# 取消发布（扩展将从市场移除）
vsce unpublish <publisher>.<extension-name>

# 示例
vsce unpublish code2doce.code2doce-mcp
```

---

## ⚠️ 常见问题

### Q1: 发布失败 "Error: Make sure to edit the README.md file"
**解决**: README.md 内容太少或为默认模板，需要添加实质性内容。

### Q2: "Error: Publisher not found"
**解决**: 
- 确认 `package.json` 中的 `publisher` 字段正确
- 确认已在 marketplace.visualstudio.com 创建 Publisher

### Q3: "Error: Personal Access Token is invalid"
**解决**:
- 检查 Token 是否过期
- 确认 Token 的 Scope 包含 **Marketplace (Manage & Acquire)**
- 重新生成 Token

### Q4: 图标不显示
**解决**:
- 确保 `icon` 路径正确（相对于扩展根目录）
- 图标必须是 PNG 格式，建议 128x128 像素
- 检查 `.vscodeignore` 没有排除图标文件

### Q5: 本地测试成功但发布后不工作
**解决**:
- 检查 `.vscodeignore` 是否排除了必要的文件
- 确认 `vscode:prepublish` 脚本正确执行
- 查看 `out/` 目录是否包含编译后的 JS 文件

---

## 📚 参考资源

- [VS Code Extension API](https://code.visualstudio.com/api)
- [Publishing Extensions](https://code.visualstudio.com/api/working-with-extensions/publishing-extension)
- [Extension Manifest Reference](https://code.visualstudio.com/api/references/extension-manifest)
- [Marketplace Publishing](https://marketplace.visualstudio.com/manage)
- [vsce Documentation](https://github.com/microsoft/vscode-vsce)

---

## 🎯 快速命令参考

```powershell
# 安装 vsce
npm install -g @vscode/vsce

# 编译
npm run compile

# 打包（本地测试）
vsce package

# 登录
vsce login <publisher-id>

# 发布
vsce publish

# 发布并增加版本
vsce publish patch/minor/major

# 查看当前版本
vsce show <publisher>.<extension-name>

# 取消发布
vsce unpublish <publisher>.<extension-name>
```

---

## 📧 需要帮助？

如有问题，请访问：[Code2Doce 项目主页](http://www.type-typical.com:3000/liangxuewen/Code2Doce)
