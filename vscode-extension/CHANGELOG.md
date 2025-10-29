# Change Log

所有关于 "Code2Doce MCP Server" 扩展的重要更改都将记录在此文件中。

## [1.1.3] - 2025-10-29

### 📚 文档更新

- 📖 **全面更新 README 文档**
  - 添加版本徽章和 License 徽章
  - 详细说明通用配置特性和三种安装模式
  - 突出 PDF 图片支持功能
  - 新增问题排查章节（PDF 缺图、服务器未找到等）
  - 完善安装指南（Marketplace/命令行/VSIX）
  - 更新开发者指南和发布流程
  - 添加完整的版本发布历史
  - 优化链接和支持渠道说明

### 🔧 配置改进

- 🔗 更新 package.json 仓库链接为 GitHub（改进 Marketplace 集成）
- 🌐 统一文档中的链接引用

---

## [1.1.2] - 2025-10-29

### 🐛 Bug修复

- 🖼️ **完善PDF生成图片路径支持（重要修复）**
  - 使用多个资源路径 `--resource-path ".:./Builder:./Builder/img"` 支持子目录图片
  - 确保Mermaid渲染的图片（位于Builder/img/）能正确包含到PDF中
  - 支持不同位置的图片文件（当前目录、Builder目录、Builder/img目录）
  - 添加诊断脚本用于测试和验证PDF生成配置

### 技术改进

- 📁 改进资源路径解析逻辑，支持多级目录图片引用
- 🧪 增加测试脚本验证不同Pandoc配置的效果

---

## [1.1.1] - 2025-10-29

### 🐛 Bug修复

- 🖼️ **修复PDF生成时图片未包含的问题**
  - 添加 `--resource-path` 参数以正确解析Markdown中的图片路径
  - 添加 `--standalone` 参数生成完整文档
  - 在输入文件目录执行Pandoc，确保相对路径图片正确加载
  - 添加 `documentclass` 和 `papersize` 参数优化PDF排版

### 改进

- 📄 更好的PDF文档格式输出
- 🎯 改进的图片路径解析逻辑

---

## [1.1.0] - 2025-10-29

### 🎉 重大更新：通用配置支持

#### 新增功能

- ✨ **内嵌MCP服务器** - 插件现在包含完整的MCP服务器文件，无需依赖特定工作区
- 📦 **三种安装模式**
  - 扩展目录模式（推荐）：安装到VS Code扩展数据目录
  - 全局目录模式：安装到用户主目录 `~/.code2doce`
  - 自定义目录模式：用户指定任意安装位置
- 🛠️ **新增命令**
  - `Code2Doce: Setup MCP Server` - 设置服务器安装向导
  - `Code2Doce: Configure Server Path` - 配置自定义服务器路径
- ⚙️ **新增配置选项**
  - `code2doce.mcp.serverPath` - 自定义服务器路径
  - `code2doce.mcp.installLocation` - 安装位置模式选择
- 🎯 **智能设置向导** - 首次启动自动引导用户完成配置
- 🔍 **自动依赖检测** - 智能检测和安装Python依赖

#### 改进

- 🚀 **完全通用化** - 移除硬编码的工作区路径依赖
- 🗑️ **移除硬编码路径** - 删除特定的虚拟环境路径限制
- 📋 **改进的用户体验** - 更友好的安装和配置流程
- 🔄 **自动服务器设置** - 首次使用时自动复制必需文件
- 🎨 **优化的错误提示** - 更清晰的错误信息和解决建议

#### 技术变更

- 📁 内嵌资源：`mcp_server.py`、`requirements-mcp.txt`、`Builder/`、`library/`
- 🔧 改进的Python路径检测逻辑
- 💾 使用VS Code扩展存储API管理服务器文件
- 🛡️ 更好的错误处理和恢复机制

#### 文档

- 📖 新增 `UNIVERSAL_CONFIG_GUIDE.md` - 详细的通用配置指南
- 📝 更新安装和使用说明

### 破坏性变更

- ⚠️ 从v1.0.0升级需要重新运行设置向导
- ⚠️ 旧的工作区配置将不再自动使用（需手动迁移或重新配置）

### 迁移指南

如果从v1.0.0升级：

1. 卸载旧版本
2. 安装v1.1.0
3. 运行 `Code2Doce: Setup MCP Server`
4. 选择合适的安装模式
5. 插件会自动处理剩余配置

---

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
