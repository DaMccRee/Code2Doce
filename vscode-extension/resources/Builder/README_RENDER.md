# Mermaid 渲染脚本使用说明

本脚本使用纯 Python 实现 Mermaid 图表渲染,**无需安装 Node.js 和 mermaid-cli**!

## ✨ 特性

- ✅ 纯 Python 实现,无需 Node.js 环境
- ✅ 使用 Playwright 在无头浏览器中渲染 Mermaid 图表
- ✅ 自动下载并转换网络图片为 PNG 格式
- ✅ 自动更新 Markdown 文件中的图片链接
- ✅ 支持所有 Mermaid 图表类型(流程图、时序图、类图、甘特图、状态图等)

## 📦 安装依赖

### 第一步: 安装 Python 依赖包

```powershell
pip install -r requirements.txt
```

或手动安装:

```powershell
pip install playwright requests Pillow
```

### 第二步: 安装 Chromium 浏览器

```powershell
playwright install chromium
```

> **注意**: 只需要安装一次,Playwright 会自动下载和管理 Chromium 浏览器。

## 🚀 使用方法

### 基本用法

在项目根目录下渲染所有 Markdown 文件:

```powershell
python .\Builder\render-mermaid.py
```

### 指定目录

渲染特定目录下的 Markdown 文件:

```powershell
python .\Builder\render-mermaid.py --root-dir ./library/LUC
```

### 自定义图片目录

指定图片保存位置:

```powershell
python .\Builder\render-mermaid.py --img-dir ./custom-images
```

### 调整图片缩放比例

设置渲染图片的缩放比例(默认 2.0):

```powershell
python .\Builder\render-mermaid.py --scale 3.0
```

### 完整示例

```powershell
python .\Builder\render-mermaid.py `
  --root-dir . `
  --img-dir ./Builder/img `
  --scale 2.0
```

## 📝 工作原理

1. **扫描 Markdown 文件**: 递归搜索指定目录下的所有 `.md` 文件
2. **提取 Mermaid 代码块**: 使用正则表达式提取 ` ```mermaid ... ```

![mermaid-1](./C:/Users/liangxuewen/Documents/githubRes/Code2Doce/Builder/img/mermaid-ffd14a76cb81bf3ddbfbf8884fabf746.png)


![mermaid-1](./img/mermaid-a65e7005fcdad5e3608ea0d5ea4cd6ea.png)
 ` 代码块
3. **渲染为 PNG**: 使用 Playwright 在无头浏览器中加载 Mermaid.js 并渲染图表
4. **生成唯一文件名**: 基于图表内容和文件路径的 MD5 哈希值生成文件名
5. **更新 Markdown**: 在代码块后自动插入图片引用链接
6. **处理网络图片**: 下载网络图片并转换为本地 PNG 文件

## 📋 示例

### 在 Markdown 中使用 Mermaid

```markdown
# 我的文档

这是一个流程图:

\```mermaid
graph LR
    A[开始] --> B[处理]
    B --> C[结束]
\```

![mermaid-2](./C:/Users/liangxuewen/Documents/githubRes/Code2Doce/Builder/img/mermaid-d20d4c16fa579c88b7912bee8378a7dc.png)

```

### 渲染后的效果

```markdown
# 我的文档

这是一个流程图:

\```mermaid
graph LR
    A[开始] --> B[处理]
    B --> C[结束]
\```

![mermaid-3](./C:/Users/liangxuewen/Documents/githubRes/Code2Doce/Builder/img/mermaid-d20d4c16fa579c88b7912bee8378a7dc.png)


![mermaid-3](./img/mermaid-06bdf2fde9b06e58b539e9fb59428365.png)


![mermaid-1](./Builder/img/mermaid-abc123def456.png)
```

## ⚙️ 配置选项

| 参数 | 说明 | 默认值 |
|------|------|--------|
| `--root-dir` | 扫描 Markdown 文件的根目录 | `.` (当前目录) |
| `--img-dir` | 保存图片的目录 | `./Builder/img` |
| `--scale` | 图片缩放比例 | `2.0` |

### 环境变量

- `MERMAID_PNG_SCALE`: 设置默认缩放比例

```powershell
$env:MERMAID_PNG_SCALE = "3.0"
python .\Builder\render-mermaid.py
```

## 🔍 测试

运行测试文件:

```powershell
cd Builder
python render-mermaid.py --root-dir . --img-dir ./img
```

这将渲染 `test-mermaid.md` 中的所有 Mermaid 图表。

## 🐛 常见问题

### 1. Playwright 未安装

**错误信息**:
```
Failed to initialize browser: Executable doesn't exist
```

**解决方案**:
```powershell
playwright install chromium
```

### 2. 渲染超时

**错误信息**:
```
Timeout 30000ms exceeded
```

**解决方案**: Mermaid 语法可能有错误,检查代码块语法是否正确。

### 3. 图片已存在

如果图片文件已存在,脚本会自动跳过渲染。如需重新渲染,删除对应的 PNG 文件。

## 📚 支持的 Mermaid 图表类型

- ✅ 流程图 (Flowchart)
- ✅ 时序图 (Sequence Diagram)
- ✅ 类图 (Class Diagram)
- ✅ 状态图 (State Diagram)
- ✅ 甘特图 (Gantt Chart)
- ✅ 饼图 (Pie Chart)
- ✅ ER图 (Entity Relationship Diagram)
- ✅ 用户旅程图 (User Journey)
- ✅ Git 图 (Git Graph)
- ✅ 需求图 (Requirement Diagram)

## 🎯 优势对比

| 特性 | mermaid-cli (Node.js) | render-mermaid.py (Python) |
|------|----------------------|---------------------------|
| 需要 Node.js | ✅ 是 | ❌ 否 |
| 需要 npm | ✅ 是 | ❌ 否 |
| 安装复杂度 | 高 | 低 |
| 跨平台 | 是 | 是 |
| 渲染质量 | 高 | 高 |
| 图片处理 | 有限 | 强大 (Pillow) |
| 网络图片下载 | 否 | 是 |

## 📄 许可证

本脚本遵循项目主许可证。

## 🔗 相关链接

- [Mermaid 官方文档](https://mermaid.js.org/)
- [Playwright Python 文档](https://playwright.dev/python/)
- [Pillow 文档](https://pillow.readthedocs.io/)
