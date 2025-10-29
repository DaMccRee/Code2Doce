# 🚀 Code2Doce MCP 快速开始

## 一键安装

```powershell
# 进入项目目录
cd C:\Users\DHY\Documents\Code2Doce

# 运行安装脚本
.\install-mcp.ps1
```

## 手动安装

### 1. 安装依赖

```powershell
pip install -r requirements-mcp.txt
playwright install chromium
```

### 2. 测试服务器

```powershell
python mcp_server.py
# 或
python -m mcp_server
```

### 3. 配置 Claude Desktop

编辑 `%APPDATA%\Claude\claude_desktop_config.json`:

```json
{
  "mcpServers": {
    "code2doce": {
      "command": "python",
      "args": [
        "C:\\Users\\DHY\\Documents\\Code2Doce\\mcp_server.py"
      ],
      "cwd": "C:\\Users\\DHY\\Documents\\Code2Doce"
    }
  }
}
```

### 4. 重启 Claude Desktop

重启后,工具会自动加载,你可以对 Claude 说:

- "列出 LAF 类别下的所有 SCL 文件"
- "分析 library/LBC/LBC_MotorStarterCn.scl"
- "渲染所有 Mermaid 图表并生成 PDF"

## 🛠️ 可用工具

| 工具 | 功能 | 示例 |
|------|------|------|
| `render_mermaid` | 渲染 Mermaid 图表 | "用 3.0 倍缩放渲染图表" |
| `generate_pdf` | 生成 PDF 文档 | "将 README.md 转为 PDF" |
| `analyze_scl_code` | 分析 SCL 代码 | "分析这个 SCL 文件" |
| `list_library_files` | 列出代码库文件 | "列出 LUC 类别的文件" |
| `create_documentation` | 创建文档模板 | "为这个文件创建文档" |

## 📖 完整文档

查看 [MCP_README.md](MCP_README.md) 获取详细信息。

---

**提示**: MCP 服务器让 AI 助手能够直接操作 Code2Doce 的所有功能!
