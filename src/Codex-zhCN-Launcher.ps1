# Codex 汉化版启动器
# 第一次运行会自动安装（复制文件），之后直接启动
# 用法：右键 -> 使用 PowerShell 运行
# 参数：-AutoInstall 自动安装，不询问

param(
    [switch]$AutoInstall
)

$ErrorActionPreference = "Stop"

# 脚本所在目录
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path

# 汉化版安装目录
$targetRoot = Join-Path $env:LOCALAPPDATA "Codex-zh-CN"
$targetApp = Join-Path $targetRoot "app"
$codexExe = Join-Path $targetApp "Codex.exe"
$modifiedAsar = Join-Path $scriptDir "app-modified.asar"

# 检查是否已经安装
function Test-Installed {
    return (Test-Path $codexExe) -and (Test-Path (Join-Path $targetApp "resources\app.asar"))
}

# 查找 Codex 原始安装路径
function Find-CodexPath {
    Write-Host "正在查找 Codex 原始安装位置..." -ForegroundColor Cyan
    
    $codexPackages = Get-AppxPackage -Name "*Codex*" -ErrorAction SilentlyContinue
    if (-not $codexPackages) {
        Write-Host "错误：未找到 Codex 应用包" -ForegroundColor Red
        Write-Host "请先从 Microsoft Store 安装 Codex"
        return $null
    }
    
    $codexPackage = $codexPackages | Sort-Object Version -Descending | Select-Object -First 1
    $installLocation = $codexPackage.InstallLocation
    $appSource = Join-Path $installLocation "app"
    
    Write-Host "找到 Codex: $($codexPackage.Name) v$($codexPackage.Version)"
    Write-Host "安装位置: $installLocation"
    
    return $appSource
}

# 安装汉化版
function Install-CodexZhCN {
    param([string]$SourcePath)
    
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "  正在安装 Codex 汉化版..." -ForegroundColor Cyan
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host ""
    
    # 创建目录
    if (Test-Path $targetRoot) {
        Remove-Item $targetRoot -Recurse -Force
    }
    New-Item -ItemType Directory -Path $targetRoot -Force | Out-Null
    New-Item -ItemType Directory -Path $targetApp -Force | Out-Null
    
    Write-Host "正在复制文件（约 1.6GB，需要几分钟）..." -ForegroundColor Yellow
    
    # 用 robocopy 复制
    $result = robocopy $SourcePath $targetApp /E /COPY:DAT /R:0 /W:0 /NFL /NDL /NJH /NP 2>&1
    
    if ($LASTEXITCODE -ge 8) {
        Write-Host "警告：复制过程中可能有问题" -ForegroundColor Yellow
    }
    
    # 替换 app.asar
    Write-Host "正在替换中文语言包..." -ForegroundColor Green
    $targetAsar = Join-Path $targetApp "resources\app.asar"
    Copy-Item $modifiedAsar $targetAsar -Force
    
    # 创建快捷方式
    Write-Host "正在创建快捷方式..." -ForegroundColor Cyan
    
    $shell = New-Object -ComObject WScript.Shell
    
    # 桌面快捷方式
    $desktopPath = [Environment]::GetFolderPath("Desktop")
    $desktopLnk = Join-Path $desktopPath "Codex (汉化版).lnk"
    $shortcut = $shell.CreateShortcut($desktopLnk)
    $shortcut.TargetPath = $codexExe
    $shortcut.WorkingDirectory = $targetApp
    $shortcut.Description = "Codex 汉化版（中文菜单）"
    $shortcut.IconLocation = $codexExe
    $shortcut.Save()
    
    # 开始菜单快捷方式
    $startMenuPath = Join-Path $env:APPDATA "Microsoft\Windows\Start Menu\Programs"
    $startMenuDir = Join-Path $startMenuPath "Codex 汉化版"
    New-Item -ItemType Directory -Path $startMenuDir -Force | Out-Null
    $startLnk = Join-Path $startMenuDir "Codex (汉化版).lnk"
    $shortcut = $shell.CreateShortcut($startLnk)
    $shortcut.TargetPath = $codexExe
    $shortcut.WorkingDirectory = $targetApp
    $shortcut.Description = "Codex 汉化版（中文菜单）"
    $shortcut.IconLocation = $codexExe
    $shortcut.Save()
    
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "  安装完成！" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host ""
}

# 主程序
Write-Host "Codex 汉化版启动器" -ForegroundColor Cyan
Write-Host "====================" -ForegroundColor Cyan
Write-Host ""

if (-not (Test-Path $modifiedAsar)) {
    Write-Host "错误：找不到汉化包文件: $modifiedAsar" -ForegroundColor Red
    Write-Host "请确保 app-modified.asar 与启动脚本在同一目录"
    if (-not $AutoInstall) { Read-Host "按回车键退出" }
    exit 1
}

if (-not (Test-Installed)) {
    Write-Host "检测到首次运行，需要先安装汉化版" -ForegroundColor Yellow
    Write-Host ""
    
    $appSource = Find-CodexPath
    if (-not $appSource) {
        if (-not $AutoInstall) { Read-Host "按回车键退出" }
        exit 1
    }
    
    if ($AutoInstall) {
        Write-Host "自动安装模式，开始安装..." -ForegroundColor Cyan
        Install-CodexZhCN -SourcePath $appSource
    } else {
        $answer = Read-Host "是否开始安装？(Y/n)"
        if ($answer -eq '' -or $answer -eq 'y' -or $answer -eq 'Y') {
            Install-CodexZhCN -SourcePath $appSource
        } else {
            Write-Host "安装已取消"
            Read-Host "按回车键退出"
            exit 0
        }
    }
}

# 启动 Codex 汉化版
Write-Host "正在启动 Codex 汉化版..." -ForegroundColor Green
Start-Process -FilePath $codexExe -WorkingDirectory $targetApp

# 等待几秒让程序启动，然后退出
Start-Sleep -Seconds 2
