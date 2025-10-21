# 🤖 Code2Doce

> 📚 专为AI生成程序设计的智能文档生成器

[![GitHub](https://img.shields.io/badge/GitHub-Code2Doce-blue?style=flat-square&logo=github)](https://github.com/DaMccRee/Code2Doce)
[![License](https://img.shields.io/badge/License-MIT-green?style=flat-square)](LICENSE)
[![Powered by](https://img.shields.io/badge/Powered%20by-Pandoc-orange?style=flat-square)](https://pandoc.org/)

## 🎯 项目简介

Code2Doce 是一个功能强大的文档自动化生成工具，专为处理复杂的技术文档和代码文档化需求而设计。它能够将Markdown源文件、Mermaid图表和SCL控制代码转换为专业的PDF文档，特别适合工业自动化、PLC编程和AI生成程序的文档化需求。

**核心特点**：
- 🚀 **智能渲染引擎**：自动处理Mermaid图表，无需手动转换
- 🌐 **网络图片缓存**：自动下载并转换网络图片，支持离线构建
- 🔤 **中文优化**：专为中文技术文档设计的排版系统
- ⚙️ **SCL代码支持**：完美支持西门子SCL/ST语言的代码高亮和排版
- 📊 **表格智能处理**：复杂表格自动换行和列宽优化

## ✨ 核心功能

### � Mermaid图表自动化
- **智能检测**：扫描Markdown中的所有Mermaid代码块
- **批量渲染**：自动转换为高清PNG图片（支持自定义缩放）
- **自动链接**：在文档中自动插入图片引用
- **哈希命名**：基于内容生成唯一文件名，避免冲突

### 🌐 网络图片本地化
- **自动下载**：检测并下载文档中的网络图片
- **格式转换**：统一转换为PNG格式，确保兼容性
- **智能缓存**：已下载的图片不重复下载
- **相对路径**：自动更新为本地相对路径

### 🔤 中文排版优化
- **字体配置**：默认使用SimSun宋体，可自定义
- **页面布局**：A4纸张，优化的边距（左20mm，右12mm）
- **XeLaTeX引擎**：完美支持中文字符和标点
- **表格处理**：智能换行和列宽自适应

### ⚙️ SCL/ST代码支持
- **语法高亮**：支持西门子PLC的SCL/ST语言
- **结构化显示**：TYPE、STRUCT、FUNCTION_BLOCK等结构清晰展示
- **注释保留**：完整保留代码注释和格式

## 📁 项目结构

```text
Code2Doce/
├── 📂 Builder/                         # 构建工具和资源
│   ├── 🔧 render-mermaid.cmd          # Windows批处理包装器
│   ├── � render-mermaid.py           # Python渲染脚本（Mermaid + 网络图片）
│   ├── 🎨 pandoc-header-includes.tex  # LaTeX头部配置文件
│   ├── 📊 pandoc-wrap-tables.lua      # 表格处理Lua过滤器
│   └── 🖼️ img/                        # 生成的图片存储目录
│       ├── mermaid-*.png              # 渲染的Mermaid图表
│       └── downloaded-*.png           # 下载的网络图片
├── 📂 SCL/                            # SCL示例代码
│   ├── ⚙️ LAF_ControlSclSequence.scl  # 序列控制类型定义
│   ├── 📊 LAF_StatusSclSequence.scl   # 状态序列类型定义
│   ├── 🔌 LBC_MotorStarterCn.scl      # 电机启动器连接
│   ├── 🎛️ LBC_TwoWayActuatorCn.scl    # 双向执行器连接
│   └── 🔗 LUC_InterfaceManager.scl    # 接口管理器
├── 📖 README.md                        # 项目说明文档
└── 📄 LICENSE                          # MIT开源许可证
```

## ⚙️ 环境要求与配置

### 必需软件

| 软件 | 版本要求 | 用途 | 安装方法 |
|------|---------|------|----------|
| **Pandoc** | 2.0+ | 文档转换核心引擎 | `choco install pandoc` 或 [官网下载](https://pandoc.org/) |
| **MiKTeX** | 最新版 | 提供XeLaTeX引擎 | `choco install miktex` 或 [官网下载](https://miktex.org/) |
| **Python** | 3.6+ | 运行渲染脚本 | `choco install python` 或 [官网下载](https://python.org/) |
| **Node.js** | 14+ | Mermaid CLI依赖 | `choco install nodejs` 或 [官网下载](https://nodejs.org/) |
| **Mermaid CLI** | 最新版 | 渲染Mermaid图表 | `npm install -g @mermaid-js/mermaid-cli` |

### Python依赖包

运行渲染脚本需要以下Python包：

```bash
# 自动安装（推荐）
python -m pip install requests Pillow

# 或使用requirements.txt（如果项目提供）
python -m pip install -r Builder/requirements.txt
```

**依赖说明**：
- `requests`：用于下载网络图片
- `Pillow`：用于图片格式转换和处理

### VSCode配置

在VSCode的 `settings.json` 中添加以下配置：

```json
{
  "pandoc.pdfOptString": "--from gfm --pdf-engine xelatex -V CJKmainfont=SimSun --lua-filter=.\\Builder\\pandoc-wrap-tables.lua --include-in-header=.\\Builder\\pandoc-header-includes.tex --verbose"
}
```

**配置说明**：
- `--from gfm`：使用GitHub Flavored Markdown格式
- `--pdf-engine xelatex`：使用XeLaTeX引擎（支持中文）
- `-V CJKmainfont=SimSun`：设置中文字体为宋体
- `--lua-filter`：应用表格处理过滤器
- `--include-in-header`：包含LaTeX头部配置
- `--verbose`：显示详细输出信息

### 字体配置

**Windows系统**：默认已安装SimSun字体，无需额外配置

**其他系统**：可修改 `pandoc-header-includes.tex` 中的字体设置：

```latex
% 将SimSun替换为系统中的其他中文字体
\setCJKmainfont{Microsoft YaHei}  % 或 NotoSansCJK, STSong等
```

## 🚀 使用方法

### 快速开始

#### 步骤1：环境准备

确保已安装所有必需软件（参见上方"环境要求与配置"章节）。

#### 步骤2：Python依赖安装

```powershell
# 进入项目目录
cd <项目根目录>

# 安装Python依赖
python -m pip install requests Pillow
```

#### 步骤3：渲染Mermaid和下载网络图片

**⚠️ 重要**：在生成PDF之前，必须先运行此脚本！

```powershell
# 使用Python直接运行
python .\Builder\render-mermaid.py --root-dir "." --img-dir ".\Builder\img" --scale 2

# 或使用Windows批处理包装器
.\Builder\render-mermaid.cmd --root-dir "." --img-dir ".\Builder\img" --scale 2
```

**参数说明**：
- `--root-dir`：要扫描的根目录（默认：当前目录）
- `--img-dir`：图片保存目录（默认：`./Builder/img`）
- `--scale`：Mermaid图表缩放倍数（默认：2.0，推荐值：1.5-3.0）

**脚本功能**：
1. 扫描所有Markdown文件中的Mermaid代码块
2. 将每个Mermaid图表渲染为PNG图片
3. 自动在代码块后插入图片引用
4. 检测并下载文档中的网络图片
5. 将网络图片转换为PNG并更新链接

#### 步骤4：生成PDF文档

**方式A：使用VSCode Pandoc插件**（推荐）

1. 在VSCode中打开Markdown文件（如 `README.md`）
2. 按下 `Ctrl+K` 然后按 `P`（或使用命令面板搜索"Pandoc Render"）
3. 选择 "pdf" 格式
4. 等待生成完成，PDF将保存在同一目录

**方式B：使用命令行**

```powershell
# 基础命令
pandoc README.md -o README.pdf `
  --from gfm `
  --pdf-engine xelatex `
  -V CJKmainfont=SimSun `
  --lua-filter=.\Builder\pandoc-wrap-tables.lua `
  --include-in-header=.\Builder\pandoc-header-includes.tex

# 添加详细输出（用于调试）
pandoc README.md -o README.pdf `
  --from gfm `
  --pdf-engine xelatex `
  -V CJKmainfont=SimSun `
  --lua-filter=.\Builder\pandoc-wrap-tables.lua `
  --include-in-header=.\Builder\pandoc-header-includes.tex `
  --verbose
```

### 完整工作流程示例

```powershell
# 1. 编写文档
code README.md  # 在VSCode中编写或编辑Markdown

# 2. 渲染图表和下载图片
python .\Builder\render-mermaid.py

# 3. 生成PDF（VSCode插件或命令行）
# 使用VSCode插件：Ctrl+K P 选择pdf
# 或命令行：
pandoc README.md -o README.pdf --from gfm --pdf-engine xelatex -V CJKmainfont=SimSun --lua-filter=.\Builder\pandoc-wrap-tables.lua --include-in-header=.\Builder\pandoc-header-includes.tex

# 4. 查看生成的PDF
start README.pdf
```

## ⚠️ 常见问题与解决方案

### 问题1：LaTeX图片错误

**错误信息**：
```
! LaTeX Error: Cannot determine size of graphic in ./mermaid-xxx.svg
```
或
```
! Package pdftex.def Error: File `./mermaid-xxx.svg' not found
```

**原因**：未运行Mermaid渲染脚本，或SVG文件未转换为PNG

**解决方案**：
```powershell
# 运行渲染脚本
python .\Builder\render-mermaid.py

# 确认图片已生成
dir .\Builder\img\*.png

# 检查Markdown文件中是否已插入PNG链接
```

### 问题2：中文显示为方块或乱码

**原因**：系统缺少指定的中文字体或字体配置错误

**解决方案**：

**方案A**：安装SimSun字体（Windows通常已安装）

**方案B**：更改为其他可用字体
```powershell
# 查看系统可用中文字体
fc-list :lang=zh

# 修改pandoc-header-includes.tex中的字体设置
# \setCJKmainfont{Microsoft YaHei}  # 微软雅黑
# \setCJKmainfont{STSong}  # 华文宋体
```

### 问题3：网络图片下载失败

**错误信息**：
```
Error downloading image from https://...
```

**原因**：网络连接问题、图片链接失效或需要代理

**解决方案**：
```powershell
# 检查网络连接
Test-NetConnection -ComputerName www.github.com -Port 443

# 如需代理，设置环境变量
$env:HTTP_PROXY="http://proxy.example.com:8080"
$env:HTTPS_PROXY="http://proxy.example.com:8080"

# 重新运行脚本
python .\Builder\render-mermaid.py
```

### 问题4：Mermaid CLI未找到

**错误信息**：
```
Warning: No mermaid renderer found. Mermaid blocks will be skipped.
```

**原因**：未安装Mermaid CLI或未添加到PATH

**解决方案**：
```powershell
# 安装Mermaid CLI
npm install -g @mermaid-js/mermaid-cli

# 验证安装
mmdc --version

# 如果仍无法找到,设置环境变量
$env:MERMAID_BIN="<npm全局安装路径>\mmdc.cmd"
```

### 问题5：表格超出页面宽度

**原因**：表格列过多或内容过长

**解决方案**：

**方案A**：使用Lua过滤器自动换行（已配置）

**方案B**：手动调整表格
```markdown
<!-- 使用较短的列标题 -->
| 短列1 | 短列2 | 短列3 |
|------|------|------|

<!-- 或拆分为多个小表格 -->
```

### 问题6：PDF生成速度慢

**原因**：首次运行时MiKTeX需要下载宏包

**解决方案**：
```powershell
# 设置MiKTeX自动安装宏包
initexmf --set-config-value [MPM]AutoInstall=1

# 或手动安装常用宏包
mpm --install=xecjk
mpm --install=ctex
mpm --install=fontspec
```

### 问题7：脚本路径错误

**错误信息**：
```
FileNotFoundError: [WinError 3] 系统找不到指定的路径
```

**原因**：不在项目根目录运行命令，或路径使用了错误的分隔符

**解决方案**：
```powershell
# 确保在项目根目录
cd <项目根目录>

# Windows PowerShell中使用反斜杠或点斜杠
python .\Builder\render-mermaid.py

# 或使用正斜杠（也支持）
python ./Builder/render-mermaid.py
```

### 问题8：Python依赖包未安装

**错误信息**：
```
ModuleNotFoundError: No module named 'requests'
```

**解决方案**：
```powershell
# 检查已安装的包
python -m pip list

# 安装缺失的包
python -m pip install requests Pillow

# 如果pip版本过旧，先升级pip
python -m pip install --upgrade pip
```

## 🎨 高级用法

### 自定义缩放比例

调整Mermaid图表的清晰度和大小：

```powershell
# 生成更高清的图片（适合打印）
python .\Builder\render-mermaid.py --scale 3

# 生成更小的图片（适合网页）
python .\Builder\render-mermaid.py --scale 1.5
```

### 自定义图片目录

将图片保存到其他位置：

```powershell
python .\Builder\render-mermaid.py --img-dir ".\docs\images"
```

### 仅处理特定目录

```powershell
# 只处理SCL目录下的Markdown文件
python .\Builder\render-mermaid.py --root-dir ".\SCL"
```

### 自定义LaTeX配置

编辑 `Builder/pandoc-header-includes.tex` 以自定义：

- **页边距**：修改 `\geometry{...}` 部分
- **字体**：修改 `\setCJKmainfont{...}` 部分
- **行距**：添加 `\linespread{1.5}` 等

示例：

```latex
% 自定义页边距为均匀的25mm
\geometry{a4paper, margin=25mm}

% 使用微软雅黑字体
\setCJKmainfont{Microsoft YaHei}

% 设置1.5倍行距
\linespread{1.5}
```

### 批量处理多个文档

创建批处理脚本 `build-all.ps1`：

```powershell
# build-all.ps1
$docs = @("README.md", "SCL\Documentation.md", "Builder\Guide.md")

# 渲染所有图表
python .\Builder\render-mermaid.py

# 生成所有PDF
foreach ($doc in $docs) {
    Write-Host "Generating PDF for $doc..."
    $output = $doc -replace '\.md$', '.pdf'
    pandoc $doc -o $output `
        --from gfm `
        --pdf-engine xelatex `
        -V CJKmainfont=SimSun `
        --lua-filter=.\Builder\pandoc-wrap-tables.lua `
        --include-in-header=.\Builder\pandoc-header-includes.tex
}

Write-Host "All PDFs generated successfully!"
```

使用：

```powershell
.\build-all.ps1
```

## 📖 示例

### Mermaid流程图示例

在Markdown中编写Mermaid代码：


```mermaid
graph TD
    A[开始] --> B{检查条件}
    B -->|是| C[执行操作]
    B -->|否| D[等待]
    C --> E[结束]
    D --> B
```

![mermaid-1](./Builder/img/mermaid-6d0f6eed8ac229e324616507afc19eb0.png)


运行渲染脚本后，将自动生成PNG并插入引用。

### 时序图示例


```mermaid
sequenceDiagram
    participant 用户
    participant 系统
    participant 数据库
    
    用户->>系统: 发送请求
    系统->>数据库: 查询数据
    数据库-->>系统: 返回结果
    系统-->>用户: 显示结果
```

![mermaid-2](./Builder/img/mermaid-9dc1bb61ca4d7e0d361f2379290e3baf.png)


### SCL代码示例

展示西门子PLC的SCL代码：

```C#
TYPE "LAF_typeSequenceCommands"
STRUCT
    setAutomaticMode : Bool;   // Set to Automatic Mode
    setSingleStepMode : Bool;  // Set to Single Step Mode
    off : Bool;                // Turn sequence off
    initialize : Bool;         // Go to IDLE step
    start : Bool;              // Start condition
END_STRUCT;
END_TYPE

FUNCTION_BLOCK "LAF_SequenceControl"
VAR_INPUT
    commands : "LAF_typeSequenceCommands";
    enable : Bool;
END_VAR
VAR_OUTPUT
    status : "LAF_typeSequenceStatus";
    error : Bool;
END_VAR
BEGIN
    // Sequence control logic here
    IF commands.initialize THEN
        currentStep := 0;
    END_IF;
END_FUNCTION_BLOCK
```

### 复杂表格示例

支持多行表头和长内容自动换行：

| 功能块名称 | 类型 | 描述 | 主要功能 |
|-----------|------|------|---------|
| LAF_ControlSclSequence | FB | 序列控制功能块 | 实现自动化流程的步进控制，支持自动/手动模式切换 |
| LBC_MotorStarterCn | FB | 电机启动器连接 | 电机启动、停止和状态监控 |
| LBC_TwoWayActuatorCn | FB | 双向执行器控制 | 阀门或执行器的开关控制 |

### 网络图片自动化

在Markdown中引用网络图片：

```markdown
![示例图片](https://example.com/image.jpg)
```

运行渲染脚本后，将自动下载并转换为：

```markdown
![示例图片](./Builder/img/downloaded-xxxxxxxx.png)
```

## 🤝 贡献指南

欢迎对本项目做出贡献！以下是参与方式：

### 报告问题

如果您发现bug或有功能建议：

1. 在 [GitHub Issues](https://github.com/DaMccRee/Code2Doce/issues) 中搜索是否已有相关问题
2. 如果没有，创建新Issue，详细描述问题或建议
3. 提供复现步骤、错误信息或期望行为

### 提交代码

1. Fork本仓库
2. 创建特性分支：`git checkout -b feature/your-feature`
3. 提交更改：`git commit -am 'Add some feature'`
4. 推送到分支：`git push origin feature/your-feature`
5. 创建Pull Request

### 改进文档

- 修正拼写或语法错误
- 添加更多使用示例
- 改进说明的清晰度
- 翻译为其他语言

## 📄 开源许可

本项目采用 **MIT License** 开源许可证。

这意味着您可以：
- ✅ 自由使用本软件用于商业或非商业目的
- ✅ 修改源代码以满足您的需求
- ✅ 分发原始或修改后的版本
- ✅ 将本软件纳入您的项目

唯一的要求是：
- 📋 在所有副本中保留原始版权声明和许可声明

详细信息请查看 [LICENSE](LICENSE) 文件。

## 🙏 致谢与感谢

本项目的实现离不开以下优秀的开源项目和社区：

### 核心依赖

- **[Pandoc](https://pandoc.org/)** - 由 John MacFarlane 开发的通用文档转换工具
- **[Mermaid](https://mermaid.js.org/)** - 强大的图表和可视化工具
- **[XeLaTeX](https://www.latex-project.org/)** - 支持Unicode和现代字体的LaTeX引擎
- **[MiKTeX](https://miktex.org/)** - Windows平台的TeX/LaTeX发行版

### Python生态

- **[Requests](https://requests.readthedocs.io/)** - 优雅的HTTP库
- **[Pillow](https://python-pillow.org/)** - Python图像处理库

### 灵感来源

- **AI代码生成社区** - 推动了自动化文档需求
- **工业自动化社区** - 提供了SCL/PLC编程的实践经验
- **开源社区** - 分享精神和协作文化

## � 联系方式

- 🐛 **问题反馈**：[GitHub Issues](https://github.com/DaMccRee/Code2Doce/issues)
- 💬 **讨论交流**：[GitHub Discussions](https://github.com/DaMccRee/Code2Doce/discussions)
- 📧 **邮件联系**：通过GitHub个人资料联系

## 🔗 相关资源

### 官方文档

- [Pandoc用户指南](https://pandoc.org/MANUAL.html)
- [Mermaid语法文档](https://mermaid.js.org/intro/)
- [LaTeX中文排版指南](https://www.latex-project.org/)

### 扩展阅读

- [Markdown语法参考](https://www.markdownguide.org/)
- [VSCode Pandoc插件](https://marketplace.visualstudio.com/items?itemName=DougFinke.vscode-pandoc)
- [SCL编程指南](https://www.siemens.com/)

---

<div align="center">

**⭐ 如果这个项目对您有帮助，请给一个Star！⭐**

Made with ❤️ by [DaMccRee](https://github.com/DaMccRee)

[🏠 返回顶部](#-code2doce)

</div>

# 西门子功能库程序模板文档

本仓库包含西门子工业自动化各类功能库的程序模板和详细文档。

## 📁 目录结构

```
library/
├── LUC/                           # Library of Unit Control
│   ├── LUC_Description.scl       # 功能库描述源文件
│   └── LUC.md                    # 功能库文档
└── [其他功能库]/
```

## 📚 功能库列表

### 1. Library of Unit Control (LUC)

**版本**: V1.2.0  
**SIOS ID**: 109974940  
**官方支持页面**: [https://support.industry.siemens.com/cs/ww/en/view/109974940](https://support.industry.siemens.com/cs/ww/en/view/109974940)

#### 功能描述

Library of Unit Control (LUC) 是一个用于简化 LPML OMAC 状态单元处理的功能块库，完全符合 ISA-88 标准。该库为单元级控制提供标准化的功能块，简化了 OMAC 状态模型的控制和监控。

**主要特性**:
- ✅ 符合 ISA-88 标准的单元控制
- ✅ OMAC PackML 状态模型管理
- ✅ 设备模块链接管理
- ✅ HMI 和 OPC UA 远程控制
- ✅ 信号堆栈可视化
- ✅ 模式和状态历史记录

**支持硬件**:
- SIMATIC S7-1200
- SIMATIC S7-1500(TF) / Software Controller
- S7-PLCSIM / PLCSIM Advanced
- WinCC Unified Panel

**软件要求**:
- TIA Portal V19 及以上
- STEP 7 Professional
- WinCC Unified

**核心功能块**:

| 功能块 | 版本 | 说明 |
|--------|------|------|
| LUC_InterfaceManager | V1.2 | 接口管理器，处理不同来源的命令 |
| LUC_StatusCollector | V1.2 | 状态收集器，评估设备模块命令 |
| LUC_InterlinkToParent | V1.2 | 设备模块链接管理 |
| LUC_StateMachineConfig | V1.2 | 状态机配置 |
| LUC_RemoteCtrl_OpcUa | V1.2 | OPC UA 远程控制 |
| LUC_SignalStack | V1.2 | 信号堆栈管理 |

**相关库**:
- [LPML OMAC PackML 库](https://support.industry.siemens.com/cs/ww/en/view/109821198)

**详细文档**: [LUC.md](./library/LUC/LUC.md)

---

## 🔗 西门子工业技术支持中心资源

### 通用资源
- **Industry Online Support 主页**: https://support.industry.siemens.com
- **编程风格指南**: https://support.industry.siemens.com/cs/ww/en/view/81318674
- **库处理指南**: https://support.industry.siemens.com/cs/ww/en/view/109747503
- **库主题页面**: https://support.industry.siemens.com/cs/ww/en/view/109738702

### 技术支持
- **技术支持请求**: https://www.siemens.com/industry/supportrequest
- **服务目录**: https://support.industry.siemens.com/cs/sc
- **SITRAIN 培训**: https://www.siemens.com/sitrain

### 库相关资源
- **如何打开库**: https://support.industry.siemens.com/cs/ww/en/view/37364723
- **全局库时间节省技巧**: https://support.industry.siemens.com/cs/ww/en/view/78529894
- **库元素存储方式**: https://support.industry.siemens.com/cs/ww/en/view/109476862
- **自动打开全局库**: https://support.industry.siemens.com/cs/ww/en/view/100451450
- **PLC 数据类型库 (LPD)**: https://support.industry.siemens.com/cs/ww/en/view/109482396

---

## 📖 使用说明

1. **浏览文档**: 每个功能库文件夹包含对应的 Markdown 文档，详细说明功能、使用方法和示例
2. **查看源文件**: Description.scl 文件包含原始的功能库描述信息
3. **访问官方支持**: 通过提供的 SIOS ID 和链接访问西门子官方技术支持页面

## 📝 文档更新

本文档会随着新功能库的添加而持续更新。

---

**维护**: 本仓库文档由自动化工具生成并维护  
**最后更新**: 2024








