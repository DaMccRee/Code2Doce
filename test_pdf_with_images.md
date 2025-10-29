# PDF图片测试文档

## 测试说明

这个文档用于测试PDF生成时是否正确包含图片。

## 测试内容

### 1. 本地图片引用

如果Builder/img目录中有图片，会在下面显示：



### 2. Mermaid图表



![mermaid-1](./Builder/img/mermaid-6ccc6b0f2f48e4fde03ad4eab2d587ac.png)


### 3. 表格测试

| 功能 | 状态 | 说明 |
|------|------|------|
| 图片包含 | ✅ | 支持本地图片 |
| Mermaid渲染 | ✅ | 自动渲染为图片 |
| 中文支持 | ✅ | 完整中文字体 |

### 4. 代码块测试

```python
def generate_pdf(input_file, output_file):
    """生成PDF文档"""
    print(f"正在生成PDF: {input_file} -> {output_file}")
    return True
```

## 测试结果

- [ ] 图片正确显示
- [ ] Mermaid图表已渲染
- [ ] 表格格式正确
- [ ] 代码高亮正常
- [ ] 中文显示正常

---

*生成时间: 2025-10-29*
