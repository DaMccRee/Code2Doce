# Code2Doce MCP Setup Verification

$python = "C:/Users/DHY/Documents/EDataPortal/.venv/Scripts/python.exe"

Write-Host "Checking Python..." -ForegroundColor Yellow
& $python --version

Write-Host ""
Write-Host "Checking MCP SDK..." -ForegroundColor Yellow
& $python -c "import mcp; print('MCP SDK: OK')"

Write-Host ""
Write-Host "Checking Playwright..." -ForegroundColor Yellow
& $python -c "import playwright; print('Playwright: OK')"

Write-Host ""
Write-Host "Checking config files..." -ForegroundColor Yellow
Test-Path .mcp\config.json
Test-Path .vscode\settings.json
Test-Path mcp_server.py

Write-Host ""
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "1. Run: .\install-mcp.ps1 (if any checks failed)"
Write-Host "2. Open VSCode: code ."
Write-Host "3. Use Copilot Chat with @code2doce"
