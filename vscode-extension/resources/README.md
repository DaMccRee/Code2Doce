# Code2Doce 扩展图标

## 🎨 图标设计

已创建专业的 Code2Doce MCP 扩展图标，包含以下元素：

### 设计元素
- **背景**: 深蓝色渐变（#1E90FF → #0066CC）- 代表专业与科技
- **文档图标**: 白色文档形状 - 代表代码和文档
- **代码行**: 蓝色线条 - 象征 SCL 代码
- **转换箭头**: 金色箭头 - 象征 Code to Document 的转换过程
- **C2D 标识**: 白色粗体文字 - 品牌标识
- **齿轮图标**: 右上角金色齿轮 - 代表自动化工具

### 颜色方案
- 主色: 道奇蓝 (#1E90FF)
- 辅色: 金色 (#FFD700)
- 背景: 深蓝色 (#0066CC)
- 文本: 白色 (#FFFFFF)

## 📁 文件列表

- `resources/icon.svg` - 矢量图标源文件（已创建）
- `resources/icon.png` - 128x128 PNG 图标（需生成）
- `generate_icon.html` - 图标生成工具（已创建）

## 🚀 生成 PNG 图标

### 方法 1: 使用浏览器工具（推荐）

1. **打开生成器**
   - 文件已在浏览器中打开，或手动打开 `generate_icon.html`
   - 或运行: `Start-Process "generate_icon.html"`

2. **下载 PNG**
   - 点击 "📥 下载 PNG (128x128)" 按钮
   - 图标会自动下载到你的下载文件夹

3. **保存到正确位置**
   - 找到下载的 `icon-128x128.png` 文件
   - 重命名为 `icon.png`
   - 移动到 `vscode-extension/resources/` 目录
   - 覆盖现有文件（如果有）

### 方法 2: 使用在线工具

如果浏览器方法不工作，可以使用以下在线工具：

1. **CloudConvert** - https://cloudconvert.com/svg-to-png
   - 上传 `resources/icon.svg`
   - 设置尺寸为 128x128
   - 下载转换后的 PNG

2. **Convertio** - https://convertio.co/svg-png/
   - 上传 SVG 文件
   - 转换并下载 PNG

3. **ezgif.com** - https://ezgif.com/svg-to-png
   - 上传 SVG
   - 设置宽度/高度为 128
   - 下载结果

### 方法 3: 使用 VS Code 扩展

如果你安装了 SVG 相关的 VS Code 扩展（如 "SVG Viewer"），可以：
1. 右键点击 `icon.svg`
2. 选择 "Export to PNG"
3. 设置尺寸为 128x128

## ✅ 验证

生成 PNG 后，确认：
- ✅ 文件名为 `icon.png`
- ✅ 位于 `vscode-extension/resources/` 目录
- ✅ 尺寸为 128x128 像素
- ✅ 格式为 PNG
- ✅ 背景不透明（非透明）

## 🔍 预览

你可以在以下位置预览图标：
1. **生成器页面**: 打开 `generate_icon.html`
2. **文件管理器**: 直接查看 `icon.svg`
3. **VS Code**: 右键 `icon.svg` → "Open Preview"

## 📦 打包验证

生成图标后，运行打包命令验证：

```powershell
cd vscode-extension
npm run compile
vsce package
```

检查生成的 `.vsix` 文件，图标应该正确显示。

## 💡 提示

- SVG 文件保留作为源文件，方便将来修改
- 如需不同尺寸，可以在生成器页面下载 256x256 或 512x512
- package.json 中的 `icon` 字段已设置为 `resources/icon.png`

## 🎨 自定义设计

如果需要修改图标设计：
1. 编辑 `resources/icon.svg` 文件
2. 更新 `generate_icon.html` 中的 SVG 内容
3. 重新生成 PNG 文件

---

**状态**: 
- ✅ SVG 源文件已创建
- ⚠️ PNG 文件需要通过生成器生成
- ✅ 生成工具已就绪
