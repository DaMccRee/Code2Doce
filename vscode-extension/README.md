# Code2Doce MCP VSCode Extension

VSCode extension for seamless integration of Code2Doce MCP server - SCL code documentation and analysis tools.

## Features

### 🎯 One-Click Installation
- Install all MCP dependencies with a single command
- Automatic detection of missing packages
- Progress notifications during installation

### ⚙️ Easy Configuration
- Enable/disable MCP server from settings or command palette
- Visual status indicator in sidebar
- Auto-install option for dependencies

### 🛠️ Available Tools via MCP

When enabled, you can use these tools through GitHub Copilot Chat with `@code2doce`:

- **📊 Render Mermaid Diagrams** - Convert Mermaid syntax to images
- **📄 Generate PDF Documents** - Create PDFs from Markdown
- **🔍 Analyze SCL Code** - Parse and analyze Siemens SCL code
- **📁 List Library Files** - Browse SCL library structure
- **📝 Create Documentation** - Generate documentation templates

## Installation

1. Install the extension from VSCode Marketplace (or load from VSIX)
2. Open Code2Doce project workspace
3. The extension will prompt to install dependencies if needed
4. Enable MCP server integration from settings or command palette

## Usage

### Quick Start

1. **Install Dependencies**
   - Command Palette → `Code2Doce: Install MCP Dependencies`
   - Or use the sidebar button when dependencies are missing

2. **Enable MCP Server**
   - Command Palette → `Code2Doce: Enable MCP Server`
   - Or toggle in VSCode Settings → `Code2doce Mcp: Enabled`

3. **Use with Copilot**
   - Open GitHub Copilot Chat (`Ctrl+Alt+I`)
   - Type `@code2doce` to access tools
   - Example: `@code2doce 列出 LAF 类别下的所有文件`

### Commands

- `Code2Doce: Install MCP Dependencies` - Install Python packages and browsers
- `Code2Doce: Enable MCP Server` - Enable MCP server integration
- `Code2Doce: Disable MCP Server` - Disable MCP server integration
- `Code2Doce: Check MCP Server Status` - View current status and configuration

### Settings

- `code2doce.mcp.enabled` - Enable/disable MCP server (default: `true`)
- `code2doce.mcp.pythonPath` - Custom Python path (default: auto-detect)
- `code2doce.mcp.autoInstall` - Auto-prompt for dependency installation (default: `true`)

## Sidebar View

The extension adds a "Code2Doce" section to your activity bar showing:

- ✅/⚪ MCP Server status (click to toggle)
- ✅/⚠️ Dependencies status (click to install if missing)
- 🛠️ Available tools list

## Requirements

- VSCode 1.95.0 or higher
- Python 3.8+
- Code2Doce project workspace

## Extension Settings

This extension contributes the following settings:

* `code2doce.mcp.enabled`: Enable/disable Code2Doce MCP server
* `code2doce.mcp.pythonPath`: Custom Python executable path
* `code2doce.mcp.autoInstall`: Automatically prompt to install missing dependencies

## Known Issues

- Requires Code2Doce project to be in workspace
- Python environment must have pip available

## Release Notes

### 1.0.0

Initial release:
- MCP server definition provider
- One-click dependency installation
- Configuration UI in settings and sidebar
- Auto-detection of Python environment
- Status monitoring

---

## For Developers

### Building

```bash
cd vscode-extension
npm install
npm run compile
```

### Testing

```bash
npm run test
```

### Packaging

```bash
npm install -g @vscode/vsce
vsce package
```

This creates a `.vsix` file you can install with:
```bash
code --install-extension code2doce-mcp-1.0.0.vsix
```

## License

MIT

## Contributing

Issues and pull requests welcome!

## 问题和需求

如有问题或需求，请访问：[Code2Doce 项目主页](http://www.type-typical.com:3000/liangxuewen/Code2Doce)
