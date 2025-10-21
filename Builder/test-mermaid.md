# Mermaid 渲染测试文档

本文档用于测试 Mermaid 图表渲染和 PDF 生成功能。

## 测试 1: 流程图

下面是一个简单的流程图示例:

```mermaid
graph TD
    A[开始] --> B{检查环境}
    B -->|已安装| C[运行渲染]
    B -->|未安装| D[安装依赖]
    D --> C
    C --> E{渲染成功?}
    E -->|是| F[生成PDF]
    E -->|否| G[查看错误]
    G --> C
    F --> H[完成]
```

![mermaid-1](./img/mermaid-3fe166f2c4d26a3fd6dc13a8b417985e.png)





## 测试 2: 时序图

下面是一个时序图示例:

```mermaid
sequenceDiagram
    participant 用户
    participant 脚本
    participant Mermaid
    participant Pandoc
    
    用户->>脚本: 运行 render-mermaid.py
    脚本->>Mermaid: 渲染图表
    Mermaid-->>脚本: 返回PNG
    脚本->>脚本: 更新MD文件
    用户->>Pandoc: 生成PDF
    Pandoc->>Pandoc: 处理Markdown
    Pandoc-->>用户: 输出PDF
```

![mermaid-2](./img/mermaid-3fe88531fe7820978ad88e8a8781f825.png)





## 测试 3: 类图

下面是一个类图示例:

```mermaid
classDiagram
    class MermaidRenderer {
        +root_dir: Path
        +img_dir: Path
        +scale: float
        +process_markdown_file()
        +_render_mermaid_diagram()
        +_download_and_convert_image()
    }
    
    class Pandoc {
        +convert_to_pdf()
        +apply_filters()
    }
    
    MermaidRenderer --> Pandoc: 生成图片
```

![mermaid-3](./img/mermaid-84df316121ad9636171048121f80e468.png)





## 测试 4: 甘特图

下面是一个项目进度甘特图:

```mermaid
gantt
    title 文档生成流程
    dateFormat YYYY-MM-DD
    section 准备
    安装依赖         :a1, 2024-01-01, 1d
    配置环境         :a2, after a1, 1d
    section 开发
    编写Markdown     :b1, after a2, 3d
    添加图表         :b2, after b1, 2d
    section 生成
    渲染图表         :c1, after b2, 1d
    生成PDF          :c2, after c1, 1d
```

![mermaid-4](./img/mermaid-498cfe2b82c726d9fb9d2dea8a2af482.png)




## 测试 5: 状态图

下面是一个状态机示例:

```mermaid
stateDiagram-v2
    [*] --> 初始化
    初始化 --> 准备就绪: 配置完成
    准备就绪 --> 渲染中: 开始渲染
    渲染中 --> 成功: 渲染完成
    渲染中 --> 失败: 发生错误
    失败 --> 准备就绪: 重试
    成功 --> [*]
```

![mermaid-5](./img/mermaid-43b9e233ef0c57ae74457406433beceb.png)





## 测试说明

### 测试步骤

1. **安装依赖**
   ```powershell
   # 安装 Python 依赖
   python -m pip install requests Pillow
   
   # 安装 Node.js (如果没有)
   # 访问 https://nodejs.org/ 下载
   
   # 安装 Mermaid CLI
   npm install -g @mermaid-js/mermaid-cli
   ```

2. **渲染 Mermaid 图表**
   ```powershell
   # 运行渲染脚本
   python .\render-mermaid.py --root-dir . --img-dir .\img --scale 2
   ```

3. **生成 PDF**
   ```powershell
   # 使用 Pandoc 生成 PDF
   pandoc test-mermaid.md -o test-mermaid.pdf `
     --from gfm `
     --pdf-engine xelatex `
     -V CJKmainfont=SimSun `
     --lua-filter=.\pandoc-wrap-tables.lua `
     --include-in-header=.\pandoc-header-includes.tex `
     --verbose
   ```

### 预期结果

- ✓ 所有 Mermaid 代码块都被渲染为 PNG 图片
- ✓ 图片保存在 `./img/` 目录下
- ✓ Markdown 文件中自动插入了图片链接
- ✓ PDF 正确显示所有图表
- ✓ 中文字符正确显示

### 常见问题

**问题 1**: Mermaid CLI 未找到
```
解决方案: 确保 Node.js 和 npm 已安装，然后运行:
npm install -g @mermaid-js/mermaid-cli
```

**问题 2**: Python 依赖缺失
```
解决方案: 运行以下命令安装:
python -m pip install requests Pillow
```

**问题 3**: PDF 中文显示异常
```
解决方案: 确保系统安装了 SimSun 字体，或修改配置使用其他中文字体
```

## 版本信息

- Python: 3.6+
- Pandoc: 2.0+
- Node.js: 14+
- Mermaid CLI: 最新版
- MiKTeX/TeX Live: 最新版

## 参考链接

- [Pandoc 官方文档](https://pandoc.org/)
- [Mermaid 官方文档](https://mermaid.js.org/)
- [Mermaid CLI GitHub](https://github.com/mermaid-js/mermaid-cli)
