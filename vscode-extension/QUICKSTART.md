# Code2Doce MCP VSCode 扩展 - 快速开始

## 🎯 概述

这个 VSCode 扩展让 Code2Doce MCP 服务器的集成变得简单,提供:

1. **一键安装依赖** - 无需手动运行 pip install
2. **可视化配置** - 在设置界面勾选启用/禁用
3. **侧边栏管理** - 直观查看状态和工具列表

## 📦 安装扩展

### 方法 1: 从源码安装 (推荐用于开发)

```powershell
# 1. 进入扩展目录
cd vscode-extension

# 2. 安装依赖
npm install

# 3. 编译
npm run compile

# 4. 打包成 VSIX
npm install -g @vscode/vsce
vsce package

# 5. 安装到 VSCode
code --install-extension code2doce-mcp-1.0.0.vsix
```

### 方法 2: 开发模式测试

```powershell
# 在 VSCode 中打开 vscode-extension 文件夹
code vscode-extension

# 按 F5 启动调试模式
# 会打开一个新的 VSCode 窗口,扩展已加载
```

## 🚀 使用流程

### 步骤 1: 安装依赖

打开命令面板 (`Ctrl+Shift+P`),输入:

```
Code2Doce: Install MCP Dependencies
```

扩展会自动:
- ✅ 安装 `mcp`, `playwright`, `requests`, `Pillow`
- ✅ 下载 Chromium 浏览器
- ✅ 显示安装进度

### 步骤 2: 启用 MCP 服务器

**方法 A: 使用命令**

命令面板 → `Code2Doce: Enable MCP Server`

**方法 B: 使用设置**

1. 打开设置 (`Ctrl+,`)
2. 搜索 `code2doce`
3. 勾选 `Code2doce Mcp: Enabled`

**方法 C: 使用侧边栏**

1. 点击活动栏的 "Code2Doce" 图标
2. 点击 "⚪ MCP Server Disabled" 切换为启用

### 步骤 3: 在 Copilot 中使用

1. 打开 GitHub Copilot Chat (`Ctrl+Alt+I`)
2. 使用 `@code2doce` 前缀调用工具:

```
@code2doce 你有哪些工具?

@code2doce 列出 LAF 类别下的所有文件

@code2doce 分析 library/LBC/LBC_AnalogInputCn.scl

@code2doce 将 README.md 转换为 PDF
```

## ⚙️ 配置选项

### `code2doce.mcp.enabled`

- **类型**: Boolean
- **默认**: `true`
- **说明**: 启用或禁用 MCP 服务器集成

### `code2doce.mcp.pythonPath`

- **类型**: String
- **默认**: `""` (自动检测)
- **说明**: 自定义 Python 可执行文件路径
- **示例**: `"C:/Python311/python.exe"`

### `code2doce.mcp.autoInstall`

- **类型**: Boolean
- **默认**: `true`
- **说明**: 当检测到依赖缺失时自动提示安装

## 🛠️ 可用命令

| 命令 | 说明 |
|------|------|
| `Code2Doce: Install MCP Dependencies` | 安装所有 MCP 依赖包 |
| `Code2Doce: Enable MCP Server` | 启用 MCP 服务器 |
| `Code2Doce: Disable MCP Server` | 禁用 MCP 服务器 |
| `Code2Doce: Check MCP Server Status` | 查看当前状态 |

## 📊 侧边栏视图

扩展在活动栏添加了 "Code2Doce" 部分,显示:

```
Code2Doce
├─ ✅ MCP Server Enabled      (点击切换)
├─ ✅ Dependencies Installed   (点击安装)
└─ 🛠️ Available Tools
   ├─ 📊 Render Mermaid Diagrams
   ├─ 📄 Generate PDF Documents
   ├─ 🔍 Analyze SCL Code
   ├─ 📁 List Library Files
   └─ 📝 Create Documentation
```

## 🔧 故障排除

### 问题: 找不到 Python

**解决方案**:
1. 安装 Python 扩展 (ms-python.python)
2. 或在设置中指定 `code2doce.mcp.pythonPath`

### 问题: 依赖安装失败

**解决方案**:
```powershell
# 手动安装
pip install -r requirements-mcp.txt
python -m playwright install chromium
```

### 问题: Copilot 看不到 @code2doce

**解决方案**:
1. 确保 MCP Server 已启用 (✅ 状态)
2. 重启 VSCode 窗口
3. 确保 GitHub Copilot 已登录

### 问题: 扩展未激活

**解决方案**:
- 确保打开了 Code2Doce 项目工作区
- 检查输出面板 → "Code2Doce MCP" 查看日志

## 📝 开发调试

### 查看扩展日志

1. 打开输出面板 (`Ctrl+Shift+U`)
2. 从下拉菜单选择 "Code2Doce MCP"

### 重新加载扩展

开发模式下:
- 按 `Ctrl+R` 重新加载扩展宿主窗口

### 调试断点

在 `src/extension.ts` 中设置断点,按 F5 启动调试

## 🎨 自定义图标

替换 `resources/icon.svg` 为您自己的图标 (推荐尺寸: 128x128)

## 📦 发布到市场

```powershell
# 1. 注册发布者
vsce create-publisher your-name

# 2. 登录
vsce login your-name

# 3. 发布
vsce publish
```

## 🔗 相关链接

- [VSCode Extension API](https://code.visualstudio.com/api)
- [MCP Protocol Spec](https://modelcontextprotocol.io)
- [Code2Doce Documentation](../README.md)

---

**享受使用 Code2Doce MCP 扩展!** 🎉

如有问题,请查看 [GitHub Issues](https://github.com/DaMccRee/Code2Doce/issues)
