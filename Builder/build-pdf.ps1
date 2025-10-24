# Pandoc PDF 生成脚本
# 使用全宽度水平线 Lua filter
# 用法: .\build-pdf.ps1 -InputFile "文件.md" [-OutputFile "输出.pdf"]

param(
    [Parameter(Mandatory=$false)]
    [string]$InputFile = "生活工作状态评估框架.md",
    
    [Parameter(Mandatory=$false)]
    [string]$OutputFile = ""
)

# 脚本所在目录
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path

# 如果未指定输出文件,自动生成
if ([string]::IsNullOrEmpty($OutputFile)) {
    $OutputFile = [System.IO.Path]::ChangeExtension($InputFile, ".pdf")
}

# 文件路径
$LuaFilter = Join-Path $ScriptDir "fullwidth-hr.lua"
$HeaderFile = Join-Path $ScriptDir "pandoc-header-includes.tex"

Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan
Write-Host "Pandoc PDF 生成工具 (全宽度水平线)" -ForegroundColor Green
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Cyan
Write-Host ""
Write-Host "输入文件: " -NoNewline -ForegroundColor Yellow
Write-Host $InputFile
Write-Host "输出文件: " -NoNewline -ForegroundColor Yellow
Write-Host $OutputFile
Write-Host ""

# 检查文件是否存在
if (-not (Test-Path $InputFile)) {
    Write-Host "✗ 错误: 输入文件不存在!" -ForegroundColor Red
    exit 1
}

if (-not (Test-Path $LuaFilter)) {
    Write-Host "✗ 错误: Lua filter 文件不存在: $LuaFilter" -ForegroundColor Red
    exit 1
}

if (-not (Test-Path $HeaderFile)) {
    Write-Host "✗ 错误: LaTeX 头文件不存在: $HeaderFile" -ForegroundColor Red
    exit 1
}

# 执行 Pandoc 转换
Write-Host "开始转换..." -ForegroundColor Cyan

try {
    & pandoc $InputFile -o $OutputFile `
        --pdf-engine=xelatex `
        --lua-filter=$LuaFilter `
        -H $HeaderFile `
        -V documentclass=article `
        -V papersize=a4 `
        --verbose `
        2>&1 | ForEach-Object {
            # 过滤掉 emoji 相关的警告
            if ($_ -notmatch "Missing character.*U\+1F[0-9A-F]{3}" -and 
                $_ -notmatch "hPutChar: invalid argument") {
                Write-Host $_
            }
        }
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host ""
        Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Green
        Write-Host "✓ PDF 生成成功!" -ForegroundColor Green
        Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Green
        Write-Host ""
        Write-Host "输出文件: $OutputFile" -ForegroundColor Cyan
        
        # 显示文件大小
        $FileSize = (Get-Item $OutputFile).Length / 1KB
        Write-Host "文件大小: $([math]::Round($FileSize, 2)) KB" -ForegroundColor Cyan
        
        # 询问是否打开文件
        $response = Read-Host "`n是否打开 PDF 文件? (Y/N)"
        if ($response -eq 'Y' -or $response -eq 'y') {
            Start-Process $OutputFile
        }
    } else {
        Write-Host ""
        Write-Host "✗ PDF 生成失败! 退出代码: $LASTEXITCODE" -ForegroundColor Red
        exit $LASTEXITCODE
    }
} catch {
    Write-Host ""
    Write-Host "✗ 发生错误: $_" -ForegroundColor Red
    exit 1
}
