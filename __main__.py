"""
Code2Doce MCP Server - 主入口
允许通过 python -m mcp_server 运行
"""

from mcp_server import main
import asyncio

if __name__ == "__main__":
    asyncio.run(main())
