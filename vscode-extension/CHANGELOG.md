# Change Log

所有关于 "Code2Doce MCP Server" 扩展的重要更改都将记录在此文件中。

## [1.0.0] - 2025-01-29

### 新增功能

- ✨ 初始版本发布
- 🔌 MCP 服务器定义提供器，集成 Code2Doce 工具
- 📦 一键安装 MCP 依赖项
- ⚙️ 通过设置或命令面板启用/禁用 MCP 服务器
- 📊 侧边栏状态监控
- 🔍 支持 Siemens SCL 代码分析
- 📄 从 Markdown 生成 PDF 文档
- 🎨 Mermaid 图表渲染支持
- 🛠️ 与 GitHub Copilot 深度集成，通过 `@code2doce` 调用工具

### 支持的工具

通过 `@code2doce` 可使用以下工具：

- `analyze_scl_code` - 分析 SCL 代码结构
- `create_documentation` - 创建文档模板
- `generate_pdf` - 生成 PDF 文档
- `list_library_files` - 列出库文件
- `render_mermaid` - 渲染 Mermaid 图表

### 技术细节

- 需要 VS Code 1.95.0 或更高版本
- 需要 Python 3.8+ 环境
- 自动检测 Python 环境
- 支持自定义 Python 路径配置
