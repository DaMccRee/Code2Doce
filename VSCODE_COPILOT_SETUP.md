# VSCode + GitHub Copilot MCP 配置指南

## 🎯 配置完成!

Code2Doce MCP 服务器已配置到 VSCode,GitHub Copilot 现在可以调用所有工具!

## 📋 配置文件说明

### 1. `.vscode/settings.json`
启用 Copilot MCP 支持:
```json
{
    "github.copilot.chat.mcp.enabled": true,
    "github.copilot.chat.mcp.configFile": "${workspaceFolder}/.mcp/config.json"
}
```

### 2. `.mcp/config.json`
MCP 服务器配置:
- 服务器名: `code2doce`
- 命令: `python mcp_server.py`
- 工作目录: 项目根目录

### 3. `.vscode/tasks.json`
提供快捷任务:
- `Ctrl+Shift+B` → 测试渲染 Mermaid
- 任务面板 → "安装 MCP 依赖"
- 任务面板 → "启动 Code2Doce MCP 服务器"

### 4. `.vscode/launch.json`
调试配置:
- `F5` → 调试 MCP 服务器
- 断点调试支持

## 🚀 如何使用

### 方法 1: 使用 Copilot Chat (推荐)

1. 打开 Copilot Chat 面板 (`Ctrl+Alt+I` 或点击侧边栏图标)

2. 直接对 Copilot 说:

```
@code2doce 列出 LAF 类别下的所有文件
```

```
@code2doce 分析 library/LBC/LBC_MotorStarterCn.scl
```

```
@code2doce 用 3.0 倍缩放渲染所有 Mermaid 图表
```

```
@code2doce 将 README.md 转换为 PDF
```

```
@code2doce 为 library/LAF/LAF_ControlSclSequence.scl 创建文档模板
```

### 方法 2: 使用内联 Chat

1. 在编辑器中按 `Ctrl+I`
2. 输入命令,Copilot 会自动识别可用工具

### 方法 3: 使用命令面板

1. `Ctrl+Shift+P`
2. 输入 "GitHub Copilot: Chat"
3. 在聊天中使用 `@code2doce` 前缀

## 🛠️ 可用的 5 个工具

| 工具名 | 功能 | 示例提示词 |
|--------|------|------------|
| `render_mermaid` | 渲染 Mermaid 图表 | "@code2doce 渲染图表,使用 2.5 倍缩放" |
| `generate_pdf` | 生成 PDF 文档 | "@code2doce 将 README.md 转为 PDF" |
| `analyze_scl_code` | 分析 SCL 代码 | "@code2doce 分析这个 SCL 文件的结构" |
| `list_library_files` | 列出代码库文件 | "@code2doce 列出 LUC 类别的所有文件" |
| `create_documentation` | 创建文档模板 | "@code2doce 为这个文件创建文档" |

## ✅ 验证配置

### 1. 检查 MCP 服务器状态

打开 VSCode 输出面板:
- `View` → `Output`
- 选择 "GitHub Copilot Chat - MCP Servers"
- 查看 `code2doce` 是否成功启动

### 2. 测试工具调用

在 Copilot Chat 中输入:
```
@code2doce 列出所有可用工具
```

应该看到 5 个工具的列表。

### 3. 运行测试任务

- 按 `Ctrl+Shift+P`
- 输入 "Tasks: Run Task"
- 选择 "安装 MCP 依赖"
- 等待安装完成

## 🔧 故障排除

### 问题 1: Copilot 无法识别 @code2doce

**解决方案**:
1. 确保安装了最新版 GitHub Copilot 扩展
2. 重启 VSCode
3. 检查 `.vscode/settings.json` 中 MCP 配置是否正确
4. 查看输出面板的错误信息

### 问题 2: MCP 服务器启动失败

**解决方案**:
```powershell
# 检查依赖
pip list | Select-String "mcp|playwright|requests|Pillow"

# 重新安装
pip install -r requirements-mcp.txt

# 测试服务器
python mcp_server.py
```

### 问题 3: Python 路径错误

**解决方案**:
编辑 `.mcp/config.json`,确保路径正确:
```json
{
  "command": "python",  // 或 "python3", "C:\\Python312\\python.exe"
  "args": ["C:\\Users\\DHY\\Documents\\Code2Doce\\mcp_server.py"]
}
```

### 问题 4: 工具调用超时

**原因**: Playwright 首次渲染较慢

**解决方案**:
```powershell
# 预先下载 Chromium
playwright install chromium

# 测试渲染
python Builder/render-mermaid.py --scale 2.0
```

## 💡 使用技巧

### 1. 组合使用多个工具

```
@code2doce 请完成以下任务:
1. 列出 LAF 类别的所有文件
2. 分析每个文件的结构
3. 为它们创建文档模板
4. 渲染文档中的 Mermaid 图表
5. 生成 PDF 文档
```

### 2. 上下文感知

在编辑 SCL 文件时:
```
@code2doce 分析当前文件并创建文档
```

### 3. 批量处理

```
@code2doce 为 library/LBC 目录下的所有文件创建文档模板
```

### 4. 自定义参数

```
@code2doce 用 4.0 倍缩放渲染 Mermaid 图表,保存到 docs/images
```

## 📊 VSCode 快捷键

| 快捷键 | 功能 |
|--------|------|
| `Ctrl+Alt+I` | 打开 Copilot Chat |
| `Ctrl+I` | 内联 Chat |
| `Ctrl+Shift+B` | 运行默认构建任务 (渲染 Mermaid) |
| `F5` | 调试 MCP 服务器 |
| `Ctrl+Shift+P` | 命令面板 |

## 🎨 示例工作流

### 场景: 为新 SCL 文件创建完整文档

1. **分析代码**:
   ```
   @code2doce 分析 library/LAF/LAF_NewFeature.scl
   ```

2. **创建模板**:
   ```
   @code2doce 为这个文件创建文档模板
   ```

3. **编辑文档** (手动添加详细说明和 Mermaid 图表)

4. **渲染图表**:
   ```
   @code2doce 渲染文档中的 Mermaid 图表
   ```

5. **生成 PDF**:
   ```
   @code2doce 将文档转为 PDF,使用微软雅黑字体
   ```

## 📖 更多资源

- [MCP 详细文档](MCP_README.md)
- [快速开始](QUICKSTART_MCP.md)
- [主项目文档](README.md)

---

**✨ 提示**: 你现在可以像使用命令行工具一样,通过自然语言对话来使用 Code2Doce 的所有功能!

配置文件位置:
- VSCode 设置: `.vscode/settings.json`
- MCP 配置: `.mcp/config.json`
- 任务配置: `.vscode/tasks.json`
- 调试配置: `.vscode/launch.json`
