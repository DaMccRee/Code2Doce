 #!/usr/bin/env python3
"""
Mermaid图表渲染和网络图片下载脚本

此脚本将：
1. 扫描Markdown文件中的Mermaid代码块，渲染为PNG图片（使用纯Python实现，无需Node.js）
2. 下载Markdown文件中的网络图片，转换为PNG格式并保存到img目录
3. 更新Markdown文件中的图片链接为本地路径

使用方法:
    python render-mermaid.py [--root-dir DIR] [--img-dir DIR] [--scale SCALE]
    
    参数说明：
    --root-dir: 扫描Markdown文件的根目录（默认：当前目录）
    --img-dir:  保存图片的目录（默认：./Builder/img）
    --scale:    Mermaid图表渲染倍率（默认：2.0，建议范围：1.0-4.0）
                倍率越高图片质量越好，但文件也越大
                - 1.0: 标准分辨率（最小文件）
                - 2.0: 2倍分辨率（推荐，清晰且文件适中）
                - 3.0: 3倍分辨率（高清）
                - 4.0: 4倍分辨率（超高清，文件较大）
    
    示例：
    python render-mermaid.py --scale 3.0
    python render-mermaid.py --root-dir ./docs --img-dir ./docs/images --scale 2.5
    
首次运行需要安装依赖:
    pip install playwright requests Pillow
    playwright install chromium
"""

import argparse
import hashlib
import os
import re
import sys
import urllib.parse
from pathlib import Path
from typing import Optional
import requests
from PIL import Image
import io
import asyncio
from playwright.async_api import async_playwright


class MermaidRenderer:
    def __init__(self, root_dir: str = ".", img_dir: str = "./Builder/img", scale: float = 2.0):
        self.root_dir = Path(root_dir).resolve()
        self.img_dir = Path(img_dir).resolve()
        self.scale = scale
        self.playwright_browser = None
        self.browser_context = None
        
        # 确保图片目录存在
        self.img_dir.mkdir(parents=True, exist_ok=True)
        
        # 支持的网络图片格式
        self.supported_formats = {'.jpg', '.jpeg', '.png', '.gif', '.bmp', '.webp', '.svg'}
        
        print("Using Python-based Mermaid renderer (Playwright)")
    
    async def _init_browser(self):
        """初始化浏览器"""
        if self.playwright_browser is None:
            try:
                from playwright.async_api import async_playwright
                self.playwright = await async_playwright().start()
                self.playwright_browser = await self.playwright.chromium.launch(headless=True)
                self.browser_context = await self.playwright_browser.new_context(
                    viewport={'width': 1920, 'height': 1080},
                    device_scale_factor=self.scale
                )
                print("✓ Browser initialized successfully")
            except Exception as e:
                print(f"✗ Failed to initialize browser: {e}")
                print("Please install Playwright: pip install playwright && playwright install chromium")
                raise
    
    async def _close_browser(self):
        """关闭浏览器"""
        if self.browser_context:
            await self.browser_context.close()
        if self.playwright_browser:
            await self.playwright_browser.close()
        if hasattr(self, 'playwright'):
            await self.playwright.stop()
    
    def _compute_hash(self, content: str, file_path: str) -> str:
        """计算内容的MD5哈希值"""
        combined = f"{content}|{file_path}"
        return hashlib.md5(combined.encode('utf-8')).hexdigest().lower()
    
    async def _render_mermaid_diagram(self, diagram: str, output_path: Path, block_num: int) -> bool:
        """渲染Mermaid图表为PNG（使用Playwright）"""
        # 如果图片已存在，跳过渲染
        if output_path.exists():
            print(f"✓ Mermaid block #{block_num}: PNG already exists, skipping render")
            return True
        
        try:
            await self._init_browser()
            
            print(f"Rendering mermaid block #{block_num} -> {output_path.name}")
            
            # 创建新页面
            page = await self.browser_context.new_page()
            
            # HTML模板，包含Mermaid.js
            html_content = f"""
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <script type="module">
        import mermaid from 'https://cdn.jsdelivr.net/npm/mermaid@10/dist/mermaid.esm.min.mjs';
        mermaid.initialize({{ 
            startOnLoad: true,
            theme: 'default',
            securityLevel: 'loose'
        }});
    </script>
    <style>
        body {{
            margin: 0;
            padding: 20px;
            background: white;
            display: flex;
            justify-content: center;
            align-items: center;
        }}
        .mermaid {{
            display: inline-block;
        }}
    </style>
</head>
<body>
    <div class="mermaid">
{diagram}
    </div>
</body>
</html>
"""
            
            # 加载HTML内容
            await page.set_content(html_content)
            
            # 等待Mermaid渲染完成
            await page.wait_for_selector('svg', timeout=30000)
            
            # 等待额外的时间确保渲染完成
            await asyncio.sleep(0.5)
            
            # 获取SVG元素
            svg_element = await page.query_selector('.mermaid svg')
            
            if svg_element:
                # 截图
                await svg_element.screenshot(path=str(output_path), type='png')
                print(f"✓ Successfully rendered mermaid block #{block_num}")
                await page.close()
                return True
            else:
                print(f"✗ SVG element not found for block #{block_num}")
                await page.close()
                return False
                
        except Exception as e:
            print(f"✗ Error rendering mermaid block #{block_num}: {type(e).__name__}: {e}")
            import traceback
            traceback.print_exc()
            return False
    
    def _download_and_convert_image(self, url: str, output_path: Path) -> bool:
        """下载网络图片并转换为PNG格式"""
        try:
            print(f"Downloading image from: {url}")
            
            # 设置请求头，模拟浏览器
            headers = {
                'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36'
            }
            
            # 下载图片
            response = requests.get(url, headers=headers, timeout=30)
            response.raise_for_status()
            
            # 使用PIL打开图片
            image = Image.open(io.BytesIO(response.content))
            
            # 如果是RGBA模式，转换为RGB（PNG支持透明度，但为了统一转换为RGB）
            if image.mode in ('RGBA', 'LA'):
                # 创建白色背景
                background = Image.new('RGB', image.size, (255, 255, 255))
                if image.mode == 'RGBA':
                    background.paste(image, mask=image.split()[-1])  # 使用alpha通道作为mask
                else:
                    background.paste(image)
                image = background
            elif image.mode != 'RGB':
                image = image.convert('RGB')
            
            # 保存为PNG
            image.save(output_path, 'PNG', optimize=True)
            print(f"Image saved as: {output_path}")
            return True
            
        except requests.RequestException as e:
            print(f"Error downloading image from {url}: {e}")
            return False
        except Exception as e:
            print(f"Error processing image from {url}: {e}")
            return False
    
    def _get_relative_path(self, target_path: Path, base_path: Path) -> str:
        """获取相对路径"""
        try:
            rel_path = target_path.relative_to(base_path)
            # 转换为Unix风格路径（适用于Markdown）
            return str(rel_path).replace('\\', '/')
        except ValueError:
            # 如果无法计算相对路径，返回绝对路径
            return str(target_path).replace('\\', '/')
    
    def _is_network_url(self, url: str) -> bool:
        """检查是否为网络URL"""
        parsed = urllib.parse.urlparse(url)
        return parsed.scheme in ('http', 'https')
    
    def _extract_file_extension_from_url(self, url: str) -> str:
        """从URL中提取文件扩展名"""
        parsed = urllib.parse.urlparse(url)
        path = parsed.path.lower()
        
        # 检查已知的图片扩展名
        for ext in self.supported_formats:
            if ext in path:
                return ext
        
        # 默认返回.png
        return '.png'
    
    async def process_markdown_file(self, file_path: Path) -> None:
        """处理单个Markdown文件"""
        print(f"Processing: {file_path}")
        
        try:
            # 读取文件内容
            with open(file_path, 'r', encoding='utf-8') as f:
                content = f.read()
        except Exception as e:
            print(f"Error reading {file_path}: {e}")
            return
        
        original_content = content
        
        # 处理Mermaid代码块
        content = await self._process_mermaid_blocks(content, file_path)
        
        # 处理网络图片
        content = self._process_network_images(content, file_path)
        
        # 如果内容有变化，写回文件
        if content != original_content:
            try:
                with open(file_path, 'w', encoding='utf-8') as f:
                    f.write(content)
                print(f"Updated: {file_path}")
            except Exception as e:
                print(f"Error writing {file_path}: {e}")
    
    async def _process_mermaid_blocks(self, content: str, file_path: Path) -> str:
        """处理Mermaid代码块"""
        # 匹配Mermaid代码块的正则表达式
        pattern = r'```mermaid\s*(.*?)```'
        matches = list(re.finditer(pattern, content, re.DOTALL))
        
        if not matches:
            print(f"No mermaid blocks found in {file_path.name}")
            return content
        
        print(f"Found {len(matches)} mermaid block(s) in {file_path.name}")
        
        # 按索引逆序处理，避免修改内容导致后续索引错位
        matches_reversed = list(enumerate(matches, 1))
        matches_reversed.reverse()
        
        for original_index, match in matches_reversed:
            diagram = match.group(1).strip()
            
            # 计算哈希值
            hash_value = self._compute_hash(diagram, str(file_path))
            
            # 生成PNG文件名和路径
            png_name = f"mermaid-{hash_value}.png"
            png_path = self.img_dir / png_name
            
            # 渲染Mermaid图表
            if await self._render_mermaid_diagram(diagram, png_path, original_index):
                # 计算相对路径
                rel_path = self._get_relative_path(png_path, file_path.parent)
                if not rel_path.startswith('./'):
                    rel_path = './' + rel_path.lstrip('./')
                
                img_markdown = f"![mermaid-{original_index}]({rel_path})"
                
                # 检查是否已经添加了图片链接
                insert_pos = match.end()
                # 向前查看最多200个字符，看是否已经存在图片链接
                lookahead_content = content[insert_pos:insert_pos+200]
                
                if img_markdown not in lookahead_content and f"]({rel_path})" not in lookahead_content:
                    # 在代码块后添加图片链接
                    insertion = f"\n\n{img_markdown}\n"
                    content = content[:insert_pos] + insertion + content[insert_pos:]
                    print(f"✓ Appended image reference for mermaid block #{original_index}")
                else:
                    print(f"✓ Image already referenced for mermaid block #{original_index}, skipping.")
            else:
                print(f"✗ Failed to render mermaid block #{original_index}")
        
        return content
    
    def _process_network_images(self, content: str, file_path: Path) -> str:
        """处理网络图片链接"""
        # 匹配Markdown图片语法的正则表达式
        pattern = r'!\[([^\]]*)\]\(([^)]+)\)'
        matches = list(re.finditer(pattern, content))
        
        if not matches:
            return content
        
        # 按索引逆序处理，避免修改内容导致后续索引错位
        matches.reverse()
        
        for match in matches:
            alt_text = match.group(1)
            url = match.group(2).strip()
            
            # 只处理网络URL
            if not self._is_network_url(url):
                continue
            
            # 生成本地文件名
            url_hash = hashlib.md5(url.encode('utf-8')).hexdigest()[:8]
            file_ext = self._extract_file_extension_from_url(url)
            local_filename = f"downloaded-{url_hash}.png"  # 统一转换为PNG
            local_path = self.img_dir / local_filename
            
            # 如果本地文件已存在，跳过下载
            if local_path.exists():
                print(f"Local image already exists: {local_path}")
            else:
                # 下载并转换图片
                if not self._download_and_convert_image(url, local_path):
                    print(f"Failed to download image from: {url}")
                    continue
            
            # 计算相对路径
            rel_path = self._get_relative_path(local_path, file_path.parent)
            if not rel_path.startswith('./'):
                rel_path = './' + rel_path.lstrip('./')
            
            # 替换URL为本地路径
            new_markdown = f"![{alt_text}]({rel_path})"
            content = content[:match.start()] + new_markdown + content[match.end():]
        
        return content
    
    async def process_all_markdown_files(self) -> None:
        """处理所有Markdown文件"""
        print(f"\n{'='*60}")
        print(f"Scanning directory: {self.root_dir}")
        print(f"Image directory: {self.img_dir}")
        print(f"Render scale: {self.scale}x (Higher = Better Quality)")
        print(f"{'='*60}\n")
        
        # 查找所有Markdown文件
        md_files = list(self.root_dir.rglob("*.md"))
        
        if not md_files:
            print("No Markdown files found.")
            return
        
        print(f"Found {len(md_files)} Markdown files")
        
        try:
            for md_file in md_files:
                await self.process_markdown_file(md_file)
        finally:
            # 关闭浏览器
            await self._close_browser()
        
        print("Processing complete.")


async def async_main():
    """异步主函数"""
    parser = argparse.ArgumentParser(
        description="Render Mermaid diagrams and download network images in Markdown files (Pure Python)",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""
Examples:
  # 使用默认2倍渲染倍率
  python render-mermaid.py
  
  # 使用3倍渲染倍率获得更高质量
  python render-mermaid.py --scale 3.0
  
  # 指定特定目录和自定义倍率
  python render-mermaid.py --root-dir ./docs --img-dir ./docs/images --scale 2.5
  
  # 通过环境变量设置倍率
  set MERMAID_PNG_SCALE=3.0 && python render-mermaid.py
        """
    )
    parser.add_argument('--root-dir', default='.', 
                        help='Root directory to scan for Markdown files (default: current directory)')
    parser.add_argument('--img-dir', default='./Builder/img', 
                        help='Directory to save images (default: ./Builder/img)')
    parser.add_argument('--scale', type=float, default=4.0, 
                        help='Scale factor for Mermaid diagrams (default: 4.0, recommended: 1.0-4.0). Higher values produce better quality but larger files.')
    
    args = parser.parse_args()
    
    # 支持通过环境变量设置缩放倍数
    scale = float(os.environ.get('MERMAID_PNG_SCALE', args.scale))
    
    try:
        renderer = MermaidRenderer(args.root_dir, args.img_dir, scale)
        await renderer.process_all_markdown_files()
    except KeyboardInterrupt:
        print("\nOperation cancelled by user.")
        sys.exit(1)
    except Exception as e:
        print(f"Error: {e}")
        import traceback
        traceback.print_exc()
        sys.exit(1)


def main():
    """主函数入口"""
    asyncio.run(async_main())


if __name__ == "__main__":
    main()