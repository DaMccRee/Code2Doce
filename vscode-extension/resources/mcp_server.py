#!/usr/bin/env python3
"""
Code2Doce MCP Server
提供文档生成、Mermaid渲染和代码分析功能的 Model Context Protocol 服务器
"""

import asyncio
import json
import os
import subprocess
import sys
from pathlib import Path
from typing import Any, Dict, List, Optional

# MCP SDK
try:
    from mcp.server import Server
    from mcp.server.stdio import stdio_server
    from mcp.types import (
        Tool,
        TextContent,
        ImageContent,
        EmbeddedResource,
    )
except ImportError:
    print("Error: MCP SDK not installed. Please run: pip install mcp", file=sys.stderr)
    sys.exit(1)

# 项目根目录
PROJECT_ROOT = Path(__file__).parent


class Code2DoceServer:
    """Code2Doce MCP 服务器"""

    def __init__(self):
        self.server = Server("code2doce")
        self.setup_handlers()

    def setup_handlers(self):
        """设置请求处理器"""

        @self.server.list_tools()
        async def list_tools() -> List[Tool]:
            """列出可用工具"""
            return [
                Tool(
                    name="render_mermaid",
                    description="渲染 Markdown 文件中的 Mermaid 图表并下载网络图片",
                    inputSchema={
                        "type": "object",
                        "properties": {
                            "root_dir": {
                                "type": "string",
                                "description": "要扫描的根目录路径（默认为当前目录）",
                                "default": ".",
                            },
                            "img_dir": {
                                "type": "string",
                                "description": "图片保存目录（默认为 ./Builder/img）",
                                "default": "./Builder/img",
                            },
                            "scale": {
                                "type": "number",
                                "description": "Mermaid 图表缩放倍数（1.0-4.0，推荐 2.0）",
                                "default": 2.0,
                                "minimum": 1.0,
                                "maximum": 4.0,
                            },
                        },
                    },
                ),
                Tool(
                    name="generate_pdf",
                    description="将 Markdown 文件转换为 PDF 文档",
                    inputSchema={
                        "type": "object",
                        "properties": {
                            "input_file": {
                                "type": "string",
                                "description": "输入的 Markdown 文件路径",
                            },
                            "output_file": {
                                "type": "string",
                                "description": "输出的 PDF 文件路径（可选，默认与输入文件同名）",
                            },
                            "font": {
                                "type": "string",
                                "description": "中文字体名称（默认 SimSun）",
                                "default": "SimSun",
                            },
                        },
                        "required": ["input_file"],
                    },
                ),
                Tool(
                    name="analyze_scl_code",
                    description="分析 SCL/ST 代码文件，提取类型、函数块等结构信息",
                    inputSchema={
                        "type": "object",
                        "properties": {
                            "file_path": {
                                "type": "string",
                                "description": "SCL 代码文件路径",
                            },
                        },
                        "required": ["file_path"],
                    },
                ),
                Tool(
                    name="list_library_files",
                    description="列出 library 目录下的所有 SCL 代码文件",
                    inputSchema={
                        "type": "object",
                        "properties": {
                            "category": {
                                "type": "string",
                                "description": "类别筛选（LAF/LBC/LGF/LPMLV2022/LUC，可选）",
                            },
                        },
                    },
                ),
                Tool(
                    name="create_documentation",
                    description="为指定的 SCL 文件创建文档模板",
                    inputSchema={
                        "type": "object",
                        "properties": {
                            "scl_file": {
                                "type": "string",
                                "description": "SCL 源文件路径",
                            },
                            "output_file": {
                                "type": "string",
                                "description": "输出的 Markdown 文档路径（可选）",
                            },
                        },
                        "required": ["scl_file"],
                    },
                ),
            ]

        @self.server.call_tool()
        async def call_tool(name: str, arguments: Dict[str, Any]) -> List[TextContent]:
            """处理工具调用"""
            
            if name == "render_mermaid":
                return await self.render_mermaid(arguments)
            elif name == "generate_pdf":
                return await self.generate_pdf(arguments)
            elif name == "analyze_scl_code":
                return await self.analyze_scl_code(arguments)
            elif name == "list_library_files":
                return await self.list_library_files(arguments)
            elif name == "create_documentation":
                return await self.create_documentation(arguments)
            else:
                raise ValueError(f"Unknown tool: {name}")

    async def render_mermaid(self, args: Dict[str, Any]) -> List[TextContent]:
        """渲染 Mermaid 图表"""
        root_dir = args.get("root_dir", ".")
        img_dir = args.get("img_dir", "./Builder/img")
        scale = args.get("scale", 2.0)

        script_path = PROJECT_ROOT / "Builder" / "render-mermaid.py"
        
        try:
            result = subprocess.run(
                [
                    sys.executable,
                    str(script_path),
                    "--root-dir", root_dir,
                    "--img-dir", img_dir,
                    "--scale", str(scale),
                ],
                capture_output=True,
                text=True,
                cwd=PROJECT_ROOT,
            )

            if result.returncode == 0:
                return [
                    TextContent(
                        type="text",
                        text=f"✅ Mermaid 渲染成功!\n\n{result.stdout}",
                    )
                ]
            else:
                return [
                    TextContent(
                        type="text",
                        text=f"❌ Mermaid 渲染失败:\n{result.stderr}",
                    )
                ]
        except Exception as e:
            return [
                TextContent(
                    type="text",
                    text=f"❌ 执行错误: {str(e)}",
                )
            ]

    async def generate_pdf(self, args: Dict[str, Any]) -> List[TextContent]:
        """生成 PDF 文档"""
        input_file = args["input_file"]
        output_file = args.get("output_file", input_file.replace(".md", ".pdf"))
        font = args.get("font", "SimSun")

        lua_filter = PROJECT_ROOT / "Builder" / "pandoc-wrap-tables.lua"
        header_includes = PROJECT_ROOT / "Builder" / "pandoc-header-includes.tex"

        # 获取输入文件的目录作为资源路径，这样可以正确解析相对路径的图片
        input_path = Path(input_file)
        resource_path = input_path.parent if input_path.parent else Path(".")
        
        # 构建多个资源路径以支持不同位置的图片
        # 包括：当前目录、Builder目录、Builder/img目录
        resource_paths = f"{resource_path}:{resource_path}/Builder:{resource_path}/Builder/img"

        cmd = [
            "pandoc",
            input_file,
            "-o", output_file,
            "--from", "gfm",
            "--pdf-engine", "xelatex",
            "-V", f"CJKmainfont={font}",
            "-V", "documentclass=article",
            "-V", "papersize=a4",
            "--lua-filter", str(lua_filter),
            "--include-in-header", str(header_includes),
            "--resource-path", resource_paths,  # 使用多个资源路径
            "--standalone",  # 生成完整的文档
            "--verbose",
        ]

        try:
            result = subprocess.run(
                cmd,
                capture_output=True,
                text=True,
                cwd=str(resource_path),  # 在输入文件所在目录执行，确保相对路径正确
            )

            if result.returncode == 0:
                return [
                    TextContent(
                        type="text",
                        text=f"✅ PDF 生成成功: {output_file}",
                    )
                ]
            else:
                return [
                    TextContent(
                        type="text",
                        text=f"❌ PDF 生成失败:\n{result.stderr}",
                    )
                ]
        except FileNotFoundError:
            return [
                TextContent(
                    type="text",
                    text="❌ 错误: 未找到 pandoc 命令。请确保已安装 Pandoc。",
                )
            ]
        except Exception as e:
            return [
                TextContent(
                    type="text",
                    text=f"❌ 执行错误: {str(e)}",
                )
            ]

    async def analyze_scl_code(self, args: Dict[str, Any]) -> List[TextContent]:
        """分析 SCL 代码"""
        file_path = Path(args["file_path"])

        if not file_path.exists():
            return [
                TextContent(
                    type="text",
                    text=f"❌ 文件不存在: {file_path}",
                )
            ]

        try:
            content = file_path.read_text(encoding="utf-8")
            
            # 简单的 SCL 代码分析
            analysis = {
                "file_name": file_path.name,
                "total_lines": len(content.splitlines()),
                "types": [],
                "function_blocks": [],
                "functions": [],
            }

            # 提取 TYPE 定义
            import re
            type_pattern = r'TYPE\s+"([^"]+)"'
            for match in re.finditer(type_pattern, content):
                analysis["types"].append(match.group(1))

            # 提取 FUNCTION_BLOCK 定义
            fb_pattern = r'FUNCTION_BLOCK\s+"([^"]+)"'
            for match in re.finditer(fb_pattern, content):
                analysis["function_blocks"].append(match.group(1))

            # 提取 FUNCTION 定义
            func_pattern = r'FUNCTION\s+"([^"]+)"'
            for match in re.finditer(func_pattern, content):
                analysis["functions"].append(match.group(1))

            result_text = f"""📊 SCL 代码分析结果

📄 文件: {analysis['file_name']}
📏 总行数: {analysis['total_lines']}

🔷 类型定义 ({len(analysis['types'])}):
{chr(10).join(f"  - {t}" for t in analysis['types']) if analysis['types'] else "  (无)"}

🔶 功能块 ({len(analysis['function_blocks'])}):
{chr(10).join(f"  - {fb}" for fb in analysis['function_blocks']) if analysis['function_blocks'] else "  (无)"}

🔹 函数 ({len(analysis['functions'])}):
{chr(10).join(f"  - {f}" for f in analysis['functions']) if analysis['functions'] else "  (无)"}
"""

            return [TextContent(type="text", text=result_text)]

        except Exception as e:
            return [
                TextContent(
                    type="text",
                    text=f"❌ 分析错误: {str(e)}",
                )
            ]

    async def list_library_files(self, args: Dict[str, Any]) -> List[TextContent]:
        """列出库文件"""
        library_dir = PROJECT_ROOT / "library"
        category = args.get("category")

        if not library_dir.exists():
            return [
                TextContent(
                    type="text",
                    text="❌ library 目录不存在",
                )
            ]

        files = []
        search_dirs = [library_dir / category] if category else list(library_dir.iterdir())

        for dir_path in search_dirs:
            if dir_path.is_dir():
                for file_path in dir_path.glob("*.scl"):
                    rel_path = file_path.relative_to(PROJECT_ROOT)
                    files.append(str(rel_path))

        if not files:
            return [
                TextContent(
                    type="text",
                    text=f"📁 未找到 SCL 文件" + (f" (类别: {category})" if category else ""),
                )
            ]

        result_text = f"""📚 SCL 库文件列表 {f"(类别: {category})" if category else ""}

找到 {len(files)} 个文件:

{chr(10).join(f"  📄 {f}" for f in sorted(files))}
"""

        return [TextContent(type="text", text=result_text)]

    async def create_documentation(self, args: Dict[str, Any]) -> List[TextContent]:
        """创建文档模板"""
        scl_file = Path(args["scl_file"])
        output_file = args.get("output_file")

        if not scl_file.exists():
            return [
                TextContent(
                    type="text",
                    text=f"❌ SCL 文件不存在: {scl_file}",
                )
            ]

        if not output_file:
            output_file = scl_file.with_suffix(".md")
        else:
            output_file = Path(output_file)

        # 分析 SCL 文件
        content = scl_file.read_text(encoding="utf-8")
        
        import re
        types = re.findall(r'TYPE\s+"([^"]+)"', content)
        fbs = re.findall(r'FUNCTION_BLOCK\s+"([^"]+)"', content)
        funcs = re.findall(r'FUNCTION\s+"([^"]+)"', content)

        # 生成 Markdown 模板
        doc_template = f"""# {scl_file.stem} - 功能文档

> 📄 源文件: `{scl_file.name}`  
> 📅 生成日期: {__import__('datetime').datetime.now().strftime('%Y-%m-%d')}

## 📋 概述

{scl_file.stem} 提供了...

## 🔷 类型定义

{chr(10).join(f'''### `{t}`

**用途**: 

**结构**:
```scl
// TODO: 添加类型定义说明
```
''' for t in types) if types else "无类型定义"}

## 🔶 功能块

{chr(10).join(f'''### `{fb}`

**功能**: 

**输入参数**:
- `param1`: 说明

**输出参数**:
- `output1`: 说明

**使用示例**:
```scl
// TODO: 添加使用示例
```
''' for fb in fbs) if fbs else "无功能块"}

## 🔹 函数

{chr(10).join(f'''### `{func}`

**功能**: 

**参数**: 

**返回值**: 

''' for func in funcs) if funcs else "无函数"}

## 📊 流程图

```mermaid
graph TD
    Start[开始] --> Process[处理]
    Process --> End[结束]
```

## 💡 使用建议

1. TODO
2. TODO

## ⚠️ 注意事项

- TODO

---
*此文档由 Code2Doce MCP 服务器自动生成*
"""

        try:
            output_file.write_text(doc_template, encoding="utf-8")
            return [
                TextContent(
                    type="text",
                    text=f"✅ 文档模板已创建: {output_file}\n\n请编辑模板并填充详细信息。",
                )
            ]
        except Exception as e:
            return [
                TextContent(
                    type="text",
                    text=f"❌ 创建文档失败: {str(e)}",
                )
            ]

    async def run(self):
        """运行服务器"""
        async with stdio_server() as (read_stream, write_stream):
            await self.server.run(
                read_stream,
                write_stream,
                self.server.create_initialization_options(),
            )


async def main():
    """主函数"""
    server = Code2DoceServer()
    await server.run()


if __name__ == "__main__":
    asyncio.run(main())
