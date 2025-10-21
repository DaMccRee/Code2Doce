# 🤖 Code2Doce

> 📚 A Documentation Generator for AI-Generated Programs

[![GitHub](https://img.shields.io/badge/GitHub-Code2Doce-blue?style=flat-square&logo=github)](https://github.com/DaMccRee/Code2Doce)
[![License](https://img.shields.io/badge/License-MIT-green?style=flat-square)](LICENSE)
[![Powered by](https://img.shields.io/badge/Powered%20by-Pandoc-orange?style=flat-square)](https://pandoc.org/)

## 🎯 简介

Code2Doce 是一个专为AI生成程序设计的程序文档生成器，它能够将您的代码和文档转换为高质量的PDF文档。该工具基于VSCode-Pandoc，通过Mermaid图表渲染和LaTeX排版，为自动化控制程序提供专业的文档输出。

## ✨ 特性

- 🔄 **自动化文档生成** - 从Markdown源文件生成专业PDF文档
- 📊 **Mermaid图表支持** - 自动渲染流程图、时序图等图表为PNG格式
- 🎨 **中文排版优化** - 专为中文文档设计的LaTeX模板
- 📄 **表格自动换行** - 智能处理复杂表格布局
- 🔧 **SCL代码支持** - 专为西门子SCL控制代码优化
- 🚀 **一键构建** - 简单的PowerShell脚本执行

## 📁 项目结构

```text
Code2Doce/
├── 📂 Bulider/                    # 构建工具和脚本
│   ├── 🔧 mermaid-wrapper.cmd     # Mermaid CLI包装器
│   ├── 📜 render-mermaid.ps1      # Mermaid图表渲染脚本
│   ├── 🎨 pandoc-header-includes.tex  # LaTeX头部配置
│   ├── 📊 pandoc-wrap-tables.lua  # 表格处理Lua过滤器
│   └── 🖼️ img/                    # 生成的图片目录
├── 📂 SCL/                        # SCL控制代码示例
│   ├── ⚙️ LAF_ControlSclSequence.scl     # 控制序列定义
│   ├── 📊 LAF_StatusSclSequence.scl      # 状态序列定义
│   ├── 🔌 LBC_MotorStarterCn.scl         # 电机启动器控制
│   ├── 🎛️ LBC_TwoWayActuatorCn.scl       # 双向执行器控制
│   └── 🔗 LUC_InterfaceManager.scl       # 接口管理器
└── 📖 README.md                   # 项目说明文档
```

## ⚙️ 配置要求

### VSCode Pandoc 配置

在VSCode的`settings.json`中添加以下配置：

```json
{
  "pandoc.pdfOptString": "--from gfm --pdf-engine xelatex -V CJKmainfont=SimSun --lua-filter=.\\Builder\\pandoc-wrap-tables.lua --include-in-header=.\\Builder\\pandoc-header-includes.tex --verbose"
}
```

### 依赖工具

- 📘 **Pandoc** - 文档转换核心引擎
- 🎨 **XeLaTeX** - 支持中文的LaTeX引擎  
- 📊 **Mermaid CLI** - 图表渲染工具
- 🔤 **SimSun字体** - 中文宋体字体

## 🚀 使用方法

### 1. 环境准备

确保已安装必要的依赖工具：

```powershell
# 安装 Pandoc
choco install pandoc

# 安装 MiKTeX (包含 XeLaTeX)
choco install miktex

# 安装 Mermaid CLI
npm install -g @mermaid-js/mermaid-cli
```

### 2. 文档编写

在Markdown文件中编写您的文档，支持：

- 📝 标准Markdown语法
- 📊 Mermaid图表
- 📋 复杂表格
- 🔤 中文内容

### 3. 图表渲染

**重要**：在生成PDF之前，必须先运行Mermaid渲染脚本：

```powershell
# 从项目根目录运行
.\Builder\render-mermaid.ps1 -RootDir "." -ImgDir ".\Builder\img" -Scale 2
```

### 4. PDF生成

使用VSCode Pandoc插件或命令行生成PDF：

```powershell
# 命令行方式（从项目根目录运行）
pandoc README.md -o README.pdf --from gfm --pdf-engine xelatex -V CJKmainfont=SimSun --lua-filter=.\Builder\pandoc-wrap-tables.lua --include-in-header=.\Builder\pandoc-header-includes.tex
```

### ⚠️ 故障排除

如果遇到LaTeX图片错误（如 "Cannot determine size of graphic" 或 SVG/SVGZ 文件错误）：

1. **确保先运行Mermaid渲染脚本**：这会将Mermaid代码块转换为PNG图片
2. **检查工作目录**：确保从项目根目录运行所有命令  
3. **验证图片路径**：生成的PNG文件应该在`Builder/img/`目录中
4. **清理缓存**：删除临时文件并重新生成
5. **检查VSCode配置**：确保`settings.json`中的路径指向正确的Builder目录

## 🎨 功能特色

### Mermaid图表自动化

- 🔍 **智能检测** - 自动扫描Markdown文件中的Mermaid代码块
- 🖼️ **PNG生成** - 将图表转换为高质量PNG图片
- 🔗 **自动链接** - 在原文档中插入图片引用
- 📏 **缩放控制** - 支持自定义图片缩放比例

### 中文排版优化

- 🔤 **字体配置** - 默认使用SimSun宋体
- 📐 **页面布局** - A4纸张，优化的边距设置
- 📋 **表格处理** - 智能换行和列宽调整
- 🎯 **LaTeX优化** - 专业的中文排版效果

### SCL代码支持

- ⚙️ **控制序列** - 支持LAF系列控制功能块
- 🔌 **设备控制** - 电机、执行器等设备控制代码
- 🔗 **接口管理** - 模块化接口设计
- 📊 **状态管理** - 完整的状态机实现

## 📖 示例

### Mermaid流程图示例

```mermaid
graph TD
    A[开始] --> B{检查条件}
    B -->|是| C[执行操作]
    B -->|否| D[等待]
    C --> E[结束]
    D --> B
```

![mermaid](./Builder/img/mermaid-6d0f6eed8ac229e324616507afc19eb0-1.png)


![mermaid](./Builder/img/mermaid-18f039026d721dd7a9dca6d43289cdb4-1.png)


![mermaid](.\img\mermaid-18f039026d721dd7a9dca6d43289cdb4-1.png)


### SCL代码示例

```scl
TYPE "LAF_typeSequenceCommands"
STRUCT
    setAutomaticMode : Bool;
    setSingleStepMode : Bool;
    off : Bool;
    initialize : Bool;
    start : Bool;
END_STRUCT;
END_TYPE
```

## 🤝 贡献

欢迎提交Issue和Pull Request来改进这个项目！

## 📄 许可证

本项目采用 MIT 许可证 - 查看 [LICENSE](LICENSE) 文件了解详情。

## 🙏 致谢

- 🚀 **Pandoc团队** - 提供强大的文档转换工具
- 📊 **Mermaid项目** - 优秀的图表绘制工具
- 🎨 **XeLaTeX社区** - 支持中文的LaTeX引擎
- 🤖 **AI社区** - 为自动化代码生成提供灵感

---

🔗 **项目链接**: [https://github.com/DaMccRee/Code2Doce](https://github.com/DaMccRee/Code2Doce)

📧 **联系方式**: 如有问题或建议，请通过GitHub Issues联系我们。


















