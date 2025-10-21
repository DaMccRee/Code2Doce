# 🚀 快速开始指南

本指南将帮助您在 **5 分钟内** 完成 Code2Doce 的安装和第一次使用。

## 📋 前提条件

在开始之前,请确保已安装:

- ✅ **Pandoc** 2.0+ - [下载安装](https://pandoc.org/installing.html)
- ✅ **MiKTeX** 或 **TeX Live** - [下载 MiKTeX](https://miktex.org/download)
- ✅ **Python** 3.6+ - [下载安装](https://www.python.org/downloads/)

> **💡 提示**: Windows 用户可以使用 Chocolatey 快速安装:
> ```powershell
> choco install pandoc miktex python
> ```

## 📦 第一步: 安装 Python 依赖

```powershell
# 克隆或下载本项目后,进入项目目录
cd Code2Doce

# 安装 Python 依赖包
pip install -r Builder/requirements.txt

# 下载 Chromium 浏览器 (用于渲染 Mermaid 图表)
playwright install chromium
```

**安装内容说明**:
- `playwright` - 无头浏览器,用于渲染 Mermaid 图表
- `requests` - 下载网络图片
- `Pillow` - 图片处理和格式转换

> **🎉 重要**: 现在使用纯 Python 实现,**无需安装 Node.js 和 mermaid-cli**!

## 📝 第二步: 测试渲染功能

```powershell
# 进入 Builder 目录
cd Builder

# 运行渲染脚本测试
python render-mermaid.py --root-dir . --img-dir ./img

# 查看生成的图片
dir img\*.png
```

如果看到类似以下输出,说明安装成功:

```text
✓ Browser initialized successfully
Found 3 Markdown files
Processing: test-mermaid.md
Found 5 mermaid block(s)
✓ Successfully rendered mermaid block #1
✓ Successfully rendered mermaid block #2
...
Processing complete.
```

## 📄 第三步: 生成 PDF

### 方式 A: 使用 VSCode (推荐)

1. 安装 VSCode 扩展: [vscode-pandoc](https://marketplace.visualstudio.com/items?itemName=DougFinke.vscode-pandoc)

2. 在 VSCode 设置 (`settings.json`) 中添加:

```json
{
  "pandoc.pdfOptString": "--from gfm --pdf-engine xelatex -V CJKmainfont=SimSun --lua-filter=.\\Builder\\pandoc-wrap-tables.lua --include-in-header=.\\Builder\\pandoc-header-includes.tex --verbose"
}
```

3. 打开任意 Markdown 文件,按 `Ctrl+K P`,选择 `pdf`

### 方式 B: 使用命令行

```powershell
# 返回项目根目录
cd ..

# 渲染 Mermaid 图表
python .\Builder\render-mermaid.py

# 生成 PDF
pandoc README.md -o README.pdf `
  --from gfm `
  --pdf-engine xelatex `
  -V CJKmainfont=SimSun `
  --lua-filter=.\Builder\pandoc-wrap-tables.lua `
  --include-in-header=.\Builder\pandoc-header-includes.tex

# 打开生成的 PDF
start README.pdf
```

## 🎯 完整工作流程

```powershell
# 1. 编写或编辑 Markdown 文档
code my-document.md

# 2. 添加 Mermaid 图表 (在 Markdown 中)
# ```mermaid
# graph LR
#     A --> B
# ```

![mermaid-1](./Builder/img/mermaid-c2591a4619dc3885e52566113e7de0fa.png)


# 3. 渲染所有 Mermaid 图表
python .\Builder\render-mermaid.py

# 4. 生成 PDF
pandoc my-document.md -o my-document.pdf `
  --from gfm `
  --pdf-engine xelatex `
  -V CJKmainfont=SimSun `
  --lua-filter=.\Builder\pandoc-wrap-tables.lua `
  --include-in-header=.\Builder\pandoc-header-includes.tex

# 5. 完成!
```

## 🔧 自定义选项

### 调整图片清晰度

```powershell
# 更高清 (适合打印)
python .\Builder\render-mermaid.py --scale 3.0

# 标准清晰度 (默认)
python .\Builder\render-mermaid.py --scale 2.0

# 较小文件 (适合网页)
python .\Builder\render-mermaid.py --scale 1.5
```

### 指定处理目录

```powershell
# 只处理特定目录
python .\Builder\render-mermaid.py --root-dir ./library/LUC

# 自定义图片保存位置
python .\Builder\render-mermaid.py --img-dir ./docs/images
```

### 更改 PDF 字体

编辑命令中的 `-V CJKmainfont=字体名称`:

```powershell
# 使用微软雅黑
-V CJKmainfont="Microsoft YaHei"

# 使用黑体
-V CJKmainfont=SimHei

# 使用楷体
-V CJKmainfont=KaiTi
```

## ❓ 常见问题

### 问题: "Executable doesn't exist"

**解决**:

```powershell
playwright install chromium
```

### 问题: "LaTeX Error: File not found"

**解决**:

```powershell
# 确保先渲染 Mermaid
python .\Builder\render-mermaid.py

# 检查图片是否生成
dir .\Builder\img\*.png
```

### 问题: 中文显示为方块

**解决**:

```powershell
# 查看可用的中文字体
fc-list :lang=zh

# 更改为其他字体
-V CJKmainfont="Microsoft YaHei"
```

### 问题: MiKTeX 首次运行慢

**解决**: 这是正常的,MiKTeX 会自动下载需要的宏包,只在首次运行时发生。

```powershell
# 可以预先配置自动安装
initexmf --set-config-value [MPM]AutoInstall=1
```

## 📚 下一步

- 📖 阅读完整的 [README.md](README.md) 了解详细功能
- 🎨 查看 [Builder/README_RENDER.md](Builder/README_RENDER.md) 了解渲染脚本详情
- 🧪 尝试编辑 [Builder/test-mermaid.md](Builder/test-mermaid.md) 体验更多 Mermaid 图表类型
- ⚙️ 自定义 [Builder/pandoc-header-includes.tex](Builder/pandoc-header-includes.tex) 调整 PDF 样式

## 🆘 需要帮助?

- 🐛 [报告问题](https://github.com/DaMccRee/Code2Doce/issues)
- 💬 [参与讨论](https://github.com/DaMccRee/Code2Doce/discussions)
- 📧 通过 GitHub 个人资料联系维护者

---

**祝您使用愉快! 🎉**

如果觉得有用,请给项目一个 ⭐ Star!
