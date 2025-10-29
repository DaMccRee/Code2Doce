# Code2Doce MCP 插件通用配置指南

## 概述

Code2Doce MCP插件现在支持通用配置，无需依赖特定的工作区。用户可以在任何环境中安装和使用此插件。

## 新功能特性

### 🚀 通用配置支持
- **内嵌服务器**: 插件包含完整的MCP服务器文件，无需额外下载
- **灵活安装位置**: 支持三种安装模式
- **自动依赖管理**: 智能检测和安装Python依赖
- **用户友好界面**: 简化的设置向导

### 📦 安装模式

#### 1. 扩展目录模式 (推荐)
- **位置**: VS Code扩展数据目录
- **优点**: 完全隔离，不影响系统其他部分
- **适用**: 大多数用户

#### 2. 全局目录模式
- **位置**: 用户主目录 `~/.code2doce`
- **优点**: 可被多个VS Code实例共享
- **适用**: 多工作区用户

#### 3. 自定义目录模式
- **位置**: 用户指定的任意目录
- **优点**: 完全控制安装位置
- **适用**: 高级用户或特殊需求

## 安装步骤

### 1. 安装插件
```bash
# 方法1: 从VSIX文件安装
code --install-extension code2doce-mcp-1.0.0.vsix

# 方法2: 在VS Code扩展市场搜索"Code2Doce MCP"
```

### 2. 首次配置
插件激活后会自动提示配置：

1. **选择安装模式**
   - 打开命令面板 (`Ctrl+Shift+P`)
   - 运行 `Code2Doce: Setup MCP Server`
   - 选择合适的安装模式

2. **自动安装依赖**
   - 插件会自动检测Python环境
   - 安装必要的依赖包
   - 配置Playwright浏览器

### 3. 验证安装
- 运行 `Code2Doce: Check MCP Server Status`
- 查看状态面板确认所有组件正常

## 配置选项

### VS Code 设置

在 VS Code 设置中搜索 "code2doce" 可找到以下配置项：

```json
{
    // 启用/禁用MCP服务器
    "code2doce.mcp.enabled": true,
    
    // 自定义Python路径（留空自动检测）
    "code2doce.mcp.pythonPath": "",
    
    // 自定义服务器路径（仅自定义模式）
    "code2doce.mcp.serverPath": "",
    
    // 自动安装依赖
    "code2doce.mcp.autoInstall": true,
    
    // 安装位置模式
    "code2doce.mcp.installLocation": "extension"
}
```

### 命令列表

| 命令 | 功能 |
|------|------|
| `Code2Doce: Setup MCP Server` | 设置服务器安装位置 |
| `Code2Doce: Install MCP Dependencies` | 安装Python依赖 |
| `Code2Doce: Configure Server Path` | 配置自定义服务器路径 |
| `Code2Doce: Enable MCP Server` | 启用MCP服务器 |
| `Code2Doce: Disable MCP Server` | 禁用MCP服务器 |
| `Code2Doce: Check MCP Server Status` | 检查服务器状态 |

## 功能特性

### 📊 SCL代码分析
- 分析Siemens SCL代码结构
- 提取函数块、数据类型信息
- 生成代码文档

### 📄 文档生成
- 自动生成Markdown文档
- 支持PDF导出
- 包含代码结构图表

### 🎨 Mermaid图表渲染
- 自动渲染流程图
- 支持多种图表类型
- 高质量图片输出

### 📁 库文件管理
- 浏览SCL库文件
- 按类别筛选
- 快速定位代码

## 故障排除

### 常见问题

#### 1. Python依赖安装失败
**解决方案**:
- 确保Python已正确安装
- 检查网络连接
- 尝试手动安装: `pip install -r requirements-mcp.txt`

#### 2. MCP服务器启动失败
**解决方案**:
- 运行 `Code2Doce: Check MCP Server Status` 检查详细错误
- 确认Python路径配置正确
- 重新运行 `Code2Doce: Setup MCP Server`

#### 3. 权限问题
**解决方案**:
- 使用管理员权限运行VS Code
- 选择用户有写权限的自定义目录
- 检查防病毒软件设置

### 日志查看
- 打开VS Code开发者工具 (`Ctrl+Shift+I`)
- 查看控制台输出
- 搜索 "Code2Doce" 相关日志

## 版本更新

### 从旧版本升级
如果从需要特定工作区的旧版本升级：

1. 卸载旧版本插件
2. 安装新版本 `code2doce-mcp-1.0.0.vsix`
3. 运行 `Code2Doce: Setup MCP Server`
4. 选择合适的安装模式

### 保持更新
- 插件会自动检查更新
- 关注GitHub发布页面获取最新版本

## 技术支持

- **GitHub Issues**: [提交问题](http://www.type-typical.com:3000/liangxuewen/Code2Doce/issues)
- **文档**: [项目文档](http://www.type-typical.com:3000/liangxuewen/Code2Doce)
- **邮件**: 联系开发者获取技术支持

---

**享受Code2Doce带来的高效SCL代码文档化体验！** 🚀