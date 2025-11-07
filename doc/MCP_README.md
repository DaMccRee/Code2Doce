# Code2Doce MCP 服务器

🚀 **将 Code2Doce 打包为 Model Context Protocol (MCP) 服务器**

## 📋 简介

Code2Doce MCP 服务器将文档生成工具的核心功能封装为 MCP 协议服务,让 AI 助手可以直接调用以下功能:

- 📊 **渲染 Mermaid 图表** - 自动转换 Markdown 中的图表代码
- 📄 **生成 PDF 文档** - 将 Markdown 转换为专业 PDF
- 🔍 **分析 SCL 代码** - 提取类型、功能块、函数等结构信息
- 📚 **浏览代码库** - 列出和搜索 SCL 库文件
- ✍️ **创建文档模板** - 为 SCL 代码自动生成文档框架

## 🛠️ 安装

### 1. 安装 MCP SDK 和依赖

```bash
# 安装 MCP 和其他依赖
pip install -r requirements-mcp.txt

# 安装 Playwright 浏览器 (仅首次)
playwright install chromium
```

### 2. 验证安装

```bash
# 测试 MCP 服务器
python mcp_server.py
```

## 🔧 配置

### Claude Desktop 配置

编辑 Claude Desktop 配置文件:

**Windows**: `%APPDATA%\Claude\claude_desktop_config.json`

**macOS**: `~/Library/Application Support/Claude/claude_desktop_config.json`

**Linux**: `~/.config/Claude/claude_desktop_config.json`

添加以下配置:

```json
{
  "mcpServers": {
    "code2doce": {
      "command": "python",
      "args": [
        "C:\\Users\\YourName\\Documents\\Code2Doce\\mcp_server.py"
      ],
      "cwd": "C:\\Users\\YourName\\Documents\\Code2Doce",
      "env": {
        "PYTHONPATH": "C:\\Users\\YourName\\Documents\\Code2Doce"
      }
    }
  }
}
```

> ⚠️ 将路径替换为你的实际项目路径

### VSCode 配置

在项目根目录的 `.mcp/config.json` 已经包含配置,可以直接使用。

## 📖 使用方法

### 可用工具

#### 1. `render_mermaid` - 渲染 Mermaid 图表

渲染 Markdown 文件中的所有 Mermaid 图表并下载网络图片。

**参数**:
- `root_dir` (可选): 扫描目录,默认 "."
- `img_dir` (可选): 图片保存目录,默认 "./Builder/img"
- `scale` (可选): 缩放倍数 (1.0-4.0),默认 2.0

**示例**:
```
请帮我渲染所有 Mermaid 图表,使用 3.0 倍缩放
```

#### 2. `generate_pdf` - 生成 PDF

将 Markdown 文件转换为 PDF 文档。

**参数**:
- `input_file` (必需): Markdown 文件路径
- `output_file` (可选): PDF 输出路径
- `font` (可选): 中文字体,默认 "SimSun"

**示例**:
```
请将 README.md 转换为 PDF
```

#### 3. `analyze_scl_code` - 分析 SCL 代码

分析 SCL/ST 代码文件结构。

**参数**:
- `file_path` (必需): SCL 文件路径

**示例**:
```
分析 library/LAF/LAF_ControlSclSequence.scl 的代码结构
```

#### 4. `list_library_files` - 列出库文件

列出 library 目录下的 SCL 文件。

**参数**:
- `category` (可选): 类别筛选 (LAF/LBC/LGF/LPMLV2022/LUC)

**示例**:
```
列出 LAF 类别下的所有文件
```

#### 5. `create_documentation` - 创建文档模板

为 SCL 文件自动生成 Markdown 文档模板。

**参数**:
- `scl_file` (必需): SCL 源文件路径
- `output_file` (可选): 输出文档路径

**示例**:
```
为 library/LBC/LBC_MotorStarterCn.scl 创建文档模板
```

## 🎯 使用场景

### 场景 1: 自动化文档生成

```
AI: 请帮我完成以下任务:
1. 分析 library/LAF 目录下的所有 SCL 文件
2. 为每个文件创建文档模板
3. 渲染所有 Mermaid 图表
4. 生成最终的 PDF 文档集
```

### 场景 2: 代码审查助手

```
AI: 分析 library/LBC/LBC_MotorStarterCn.scl 并:
- 列出所有功能块和函数
- 说明代码的主要功能
- 创建一个文档模板
```

### 场景 3: 批量处理

```
AI: 请完成批量文档生成:
1. 列出 LUC 类别的所有文件
2. 为它们创建文档模板
3. 渲染图表后生成 PDF
```

## 🔍 调试

### 查看 MCP 服务器日志

MCP 服务器使用 stdio 通信,日志会输出到父进程。在 Claude Desktop 中,可以通过以下方式查看:

1. 打开 Claude Desktop 开发者工具
2. 查看 Console 标签
3. 搜索 "code2doce" 相关日志

### 测试单个工具

```python
# 创建测试脚本 test_mcp.py
import asyncio
import subprocess
import json

async def test_tool(tool_name, args):
    proc = subprocess.Popen(
        ["python", "mcp_server.py"],
        stdin=subprocess.PIPE,
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        text=True,
    )
    
    request = {
        "jsonrpc": "2.0",
        "method": "tools/call",
        "params": {
            "name": tool_name,
            "arguments": args,
        },
        "id": 1,
    }
    
    proc.stdin.write(json.dumps(request) + "\n")
    proc.stdin.flush()
    
    response = proc.stdout.readline()
    print(json.loads(response))

# 测试渲染功能
asyncio.run(test_tool("render_mermaid", {"scale": 2.0}))
```

## 📦 打包为独立可执行文件

如果需要打包为独立的可执行文件:

```bash
# 安装 PyInstaller
pip install pyinstaller

# 打包
pyinstaller --onefile --name code2doce-mcp mcp_server.py

# 生成的可执行文件在 dist/ 目录
```

然后在 MCP 配置中使用可执行文件路径:

```json
{
  "mcpServers": {
    "code2doce": {
      "command": "C:\\path\\to\\dist\\code2doce-mcp.exe"
    }
  }
}
```

## 🤝 贡献

欢迎贡献新的工具和功能!

添加新工具的步骤:

1. 在 `Code2DoceServer.setup_handlers()` 中的 `list_tools()` 添加工具定义
2. 在 `call_tool()` 中添加工具调用分支
3. 实现工具处理方法
4. 更新此文档

## 📄 许可证

MIT License - 与主项目相同

---

**🌟 提示**: 使用 MCP 服务器后,你可以对 AI 说:

- "帮我分析这个 SCL 文件并生成文档"
- "渲染所有图表并生成 PDF"
- "列出 LAF 类别下的所有功能块"

AI 会自动调用相应的工具完成任务!
