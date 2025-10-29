# Code2Doce MCP 扩展发布快速指南

## 🚀 5分钟快速发布

### 第一步: 创建 Publisher（仅需一次）

1. **访问** [marketplace.visualstudio.com/manage](https://marketplace.visualstudio.com/manage)
2. **登录** Microsoft 账号
3. **创建 Publisher**
   - ID: 建议使用 `liangxuewen` 或 `code2doce`（需唯一）
   - Name: `Code2Doce` 或你的名字
   - Email: 你的邮箱

### 第二步: 创建 Personal Access Token

1. **访问** [dev.azure.com](https://dev.azure.com/)
2. **点击** 右上角头像 → User Settings → Personal Access Tokens
3. **新建 Token**
   - Name: `vscode-marketplace`
   - Scopes: **Marketplace** → ✅ Acquire + ✅ Manage
   - Expiration: 90天或更长
4. **复制保存** Token（只显示一次！）

### 第三步: 更新配置

编辑 `package.json`，修改 `publisher` 字段：

```json
{
  "publisher": "你在第一步创建的Publisher ID"
}
```

### 第四步: 打包测试（可选）

```powershell
# 在 vscode-extension 目录下运行
.\publish.ps1 package
```

这会生成 `.vsix` 文件，可以本地测试：

```powershell
code --install-extension code2doce-mcp-1.0.0.vsix
```

### 第五步: 发布到市场

```powershell
# 首次发布需要登录
vsce login 你的Publisher-ID
# 输入第二步创建的 Personal Access Token

# 发布
.\publish.ps1 patch   # 或 minor / major
```

等待几分钟后，扩展将在 [VS Code Marketplace](https://marketplace.visualstudio.com/) 上线！

---

## 📋 发布前检查清单

在运行 `publish.ps1` 之前，请确认：

- [ ] ✅ 已创建 Publisher
- [ ] ✅ 已创建 Personal Access Token
- [ ] ✅ package.json 中的 `publisher` 字段已更新
- [ ] ✅ 已添加扩展图标 `resources/icon.png`（128x128 PNG）
- [ ] ✅ README.md 内容完整
- [ ] ✅ CHANGELOG.md 已更新
- [ ] ✅ 代码编译无错误

---

## 🛠️ 常用命令

```powershell
# 仅打包（不发布）- 用于本地测试
.\publish.ps1 package

# 发布并增加版本号
.\publish.ps1 patch   # 1.0.0 -> 1.0.1 (bug修复)
.\publish.ps1 minor   # 1.0.0 -> 1.1.0 (新功能)
.\publish.ps1 major   # 1.0.0 -> 2.0.0 (重大更新)

# 查看扩展信息
vsce show <publisher>.<extension-name>

# 取消发布
vsce unpublish <publisher>.<extension-name>
```

---

## ❓ 遇到问题？

### 问题1: "Publisher not found"
**解决**: 确认 package.json 中的 `publisher` 与你创建的 Publisher ID 完全一致

### 问题2: "Personal Access Token is invalid"
**解决**: 
- 检查 Token 是否过期
- 确认 Token 的 Scope 包含 Marketplace (Manage & Acquire)

### 问题3: "Make sure to edit the README.md"
**解决**: README.md 内容太少，需要添加更多实质性内容（至少几百字）

### 问题4: 图标不显示
**解决**: 
- 确保 `resources/icon.png` 存在
- 图标必须是 PNG 格式，建议 128x128 像素

---

## 📚 更多信息

- 详细发布指南: [PUBLISHING.md](./PUBLISHING.md)
- 扩展开发文档: [VS Code Extension API](https://code.visualstudio.com/api)
- 管理已发布扩展: [Marketplace 管理页面](https://marketplace.visualstudio.com/manage)

---

**祝你发布顺利！** 🎉
