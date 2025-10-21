#!/usr/bin/env python3
"""
Mermaid图表渲染和网络图片下载脚本

此脚本将：
1. 扫描Markdown文件中的Mermaid代码块，渲染为PNG图片
2. 下载Markdown文件中的网络图片，转换为PNG格式并保存到img目录
3. 更新Markdown文件中的图片链接为本地路径

使用方法:
    python render-mermaid.py [--root-dir DIR] [--img-dir DIR] [--scale SCALE]
"""

import argparse
import hashlib
import os
import re
import subprocess
import sys
import tempfile
import urllib.parse
from pathlib import Path
from typing import List, Tuple, Optional
import requests
from PIL import Image
import io


class MermaidRenderer:
    def __init__(self, root_dir: str = ".", img_dir: str = "./Builder/img", scale: float = 2.0):
        self.root_dir = Path(root_dir).resolve()
        self.img_dir = Path(img_dir).resolve()
        self.scale = scale
        self.mermaid_bin = self._find_mermaid_bin()
        
        # 确保图片目录存在
        self.img_dir.mkdir(parents=True, exist_ok=True)
        
        # 支持的网络图片格式
        self.supported_formats = {'.jpg', '.jpeg', '.png', '.gif', '.bmp', '.webp', '.svg'}
        
    def _find_mermaid_bin(self) -> Optional[str]:
        """查找Mermaid二进制文件"""
        # 检查环境变量
        mermaid_bin = os.environ.get('MERMAID_BIN')
        if mermaid_bin and Path(mermaid_bin).exists():
            print(f"Found mermaid from environment: {mermaid_bin}")
            return mermaid_bin
            
        # 可能的wrapper位置
        script_dir = Path(__file__).parent
        possible_wrappers = [
            script_dir / 'mermaid-wrapper.cmd',
            self.root_dir / 'mermaid-wrapper.cmd',
            Path.cwd() / 'mermaid-wrapper.cmd'
        ]
        
        for wrapper in possible_wrappers:
            if wrapper.exists():
                print(f"Found mermaid wrapper at: {wrapper}")
                return str(wrapper)
                
        # 尝试使用PATH中的mmdc (Windows下需要加.cmd扩展名)
        mmdc_commands = ['mmdc', 'mmdc.cmd'] if sys.platform == 'win32' else ['mmdc']
        
        for cmd in mmdc_commands:
            try:
                result = subprocess.run([cmd, '--version'], 
                                      capture_output=True, text=True, timeout=10,
                                      shell=True if sys.platform == 'win32' else False)
                if result.returncode == 0:
                    print(f"Using {cmd} from PATH (version: {result.stdout.strip()})")
                    return cmd
            except (subprocess.TimeoutExpired, FileNotFoundError) as e:
                print(f"Debug: Failed to find {cmd}: {e}")
                continue
            
        print("Warning: No mermaid renderer found. Mermaid blocks will be skipped.")
        print("Please install mermaid-cli: npm install -g @mermaid-js/mermaid-cli")
        return None
    
    def _compute_hash(self, content: str, file_path: str) -> str:
        """计算内容的MD5哈希值"""
        combined = f"{content}|{file_path}"
        return hashlib.md5(combined.encode('utf-8')).hexdigest().lower()
    
    def _render_mermaid_diagram(self, diagram: str, output_path: Path, block_num: int) -> bool:
        """渲染Mermaid图表为PNG"""
        if not self.mermaid_bin:
            return False
        
        # 如果图片已存在，跳过渲染
        if output_path.exists():
            print(f"✓ Mermaid block #{block_num}: PNG already exists, skipping render")
            return True
            
        # 创建临时mmd文件
        with tempfile.NamedTemporaryFile(mode='w', suffix='.mmd', delete=False, encoding='utf-8') as f:
            f.write(diagram)
            temp_mmd = f.name
            
        try:
            # 调用mermaid-cli渲染
            cmd = [self.mermaid_bin, '-i', temp_mmd, '-o', str(output_path), '-s', str(self.scale)]
            print(f"Rendering mermaid block #{block_num} -> {output_path.name}")
            print(f"Command: {' '.join(cmd)}")
            
            # Windows下使用shell=True来确保能找到.cmd文件
            use_shell = sys.platform == 'win32'
            result = subprocess.run(cmd, capture_output=True, text=True, timeout=60, shell=use_shell)
            
            if result.returncode != 0:
                print(f"✗ Mermaid rendering failed (exit code: {result.returncode})")
                if result.stderr:
                    print(f"  Error output: {result.stderr[:500]}")
                if result.stdout:
                    print(f"  Standard output: {result.stdout[:500]}")
                return False
            
            if output_path.exists():
                print(f"✓ Successfully rendered mermaid block #{block_num}")
                return True
            else:
                print(f"✗ Render command succeeded but output file not found: {output_path}")
                return False
            
        except subprocess.TimeoutExpired:
            print(f"✗ Mermaid rendering timed out for block #{block_num}")
            return False
        except Exception as e:
            print(f"✗ Error running mermaid: {type(e).__name__}: {e}")
            import traceback
            traceback.print_exc()
            return False
        finally:
            # 清理临时文件
            try:
                os.unlink(temp_mmd)
            except OSError:
                pass
    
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
    
    def process_markdown_file(self, file_path: Path) -> None:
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
        content = self._process_mermaid_blocks(content, file_path)
        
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
    
    def _process_mermaid_blocks(self, content: str, file_path: Path) -> str:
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
            if self._render_mermaid_diagram(diagram, png_path, original_index):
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
    
    def process_all_markdown_files(self) -> None:
        """处理所有Markdown文件"""
        print(f"Scanning directory: {self.root_dir}")
        print(f"Image directory: {self.img_dir}")
        print(f"Mermaid scale: {self.scale}")
        
        # 查找所有Markdown文件
        md_files = list(self.root_dir.rglob("*.md"))
        
        if not md_files:
            print("No Markdown files found.")
            return
        
        print(f"Found {len(md_files)} Markdown files")
        
        for md_file in md_files:
            self.process_markdown_file(md_file)
        
        print("Processing complete.")


def main():
    parser = argparse.ArgumentParser(description="Render Mermaid diagrams and download network images in Markdown files")
    parser.add_argument('--root-dir', default='.', help='Root directory to scan for Markdown files (default: current directory)')
    parser.add_argument('--img-dir', default='./Builder/img', help='Directory to save images (default: ./Builder/img)')
    parser.add_argument('--scale', type=float, default=2.0, help='Scale factor for Mermaid diagrams (default: 2.0)')
    
    args = parser.parse_args()
    
    # 支持通过环境变量设置缩放倍数
    scale = float(os.environ.get('MERMAID_PNG_SCALE', args.scale))
    
    try:
        renderer = MermaidRenderer(args.root_dir, args.img_dir, scale)
        renderer.process_all_markdown_files()
    except KeyboardInterrupt:
        print("\nOperation cancelled by user.")
        sys.exit(1)
    except Exception as e:
        print(f"Error: {e}")
        sys.exit(1)


if __name__ == "__main__":
    main()