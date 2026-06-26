# Codex 汉化版安装脚本
# 用法：以管理员身份运行 PowerShell，然后执行此脚本

param(
    [switch]$UseSymbolicLink
)

$ErrorActionPreference = "Stop"

# 查找 Codex 安装路径
Write-Host "正在查找 Codex 安装位置..." -ForegroundColor Cyan

$codexPackages = Get-AppxPackage -Name "*Codex*" -ErrorAction SilentlyContinue
if (-not $codexPackages) {
    Write-Host "错误：未找到 Codex 应用包" -ForegroundColor Red
    Write-Host "请先安装 Codex"
    exit 1
}

$codexPackage = $codexPackages | Sort-Object Version -Descending | Select-Object -First 1
$installLocation = $codexPackage.InstallLocation
$appSource = Join-Path $installLocation "app"

Write-Host "找到 Codex: $($codexPackage.Name) v$($codexPackage.Version)"
Write-Host "安装位置: $installLocation"
Write-Host ""

# 目标目录
$targetRoot = Join-Path $env:LOCALAPPDATA "Codex-zh-CN"
$targetApp = Join-Path $targetRoot "app"
$targetResources = Join-Path $targetApp "resources"
$targetAsar = Join-Path $targetResources "app.asar"

# 修改后的 asar 路径
$modifiedAsar = "d:\Backup\Documents\app-modified.asar"
if (-not (Test-Path $modifiedAsar)) {
    Write-Host "错误：找不到修改后的 asar 文件: $modifiedAsar" -ForegroundColor Red
    exit 1
}

# 创建目标目录
if (Test-Path $targetRoot) {
    $answer = Read-Host "目标目录 $targetRoot 已存在，是否删除并重新安装？(y/N)"
    if ($answer -eq 'y' -or $answer -eq 'Y') {
        Write-Host "正在删除旧版本..."
        Remove-Item $targetRoot -Recurse -Force
    } else {
        Write-Host "安装已取消"
        exit 0
    }
}

New-Item -ItemType Directory -Path $targetRoot -Force | Out-Null
New-Item -ItemType Directory -Path $targetApp -Force | Out-Null

Write-Host ""
Write-Host "正在复制文件到 $targetApp ..." -ForegroundColor Cyan

if ($UseSymbolicLink) {
    Write-Host "使用符号链接模式（需要管理员权限）"
    
    # 检查管理员权限
    $isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    if (-not $isAdmin) {
        Write-Host "错误：符号链接模式需要管理员权限" -ForegroundColor Red
        Write-Host "请以管理员身份运行 PowerShell 后重试"
        exit 1
    }
    
    # 复制顶层文件和目录，大部分用符号链接
    $topLevelItems = Get-ChildItem $appSource -Force
    foreach ($item in $topLevelItems) {
        $destPath = Join-Path $targetApp $item.Name
        if ($item.PSIsContainer) {
            # 目录：创建符号链接
            New-Item -ItemType SymbolicLink -Path $destPath -Target $item.FullName -Force | Out-Null
        } else {
            # 文件：创建符号链接
            New-Item -ItemType HardLink -Path $destPath -Target $item.FullName -ErrorAction SilentlyContinue -Force | Out-Null
            if (-not (Test-Path $destPath)) {
                Copy-Item $item.FullName $destPath -Force
            }
        }
    }
    
    # 但是 resources 目录需要特殊处理，因为我们要替换 app.asar
    # 先删除刚才创建的 resources 链接，重新创建
    $resLink = Join-Path $targetApp "resources"
    if (Test-Path $resLink) {
        Remove-Item $resLink -Force
    }
    New-Item -ItemType Directory -Path $targetResources -Force | Out-Null
    
    # 复制/链接 resources 目录下的内容，但 app.asar 用我们修改后的
    $resItems = Get-ChildItem (Join-Path $appSource "resources") -Force
    foreach ($item in $resItems) {
        $destPath = Join-Path $targetResources $item.Name
        if ($item.Name -eq "app.asar") {
            # 用修改后的替换
            Write-Host "  替换 app.asar (汉化版)" -ForegroundColor Green
            Copy-Item $modifiedAsar $destPath -Force
        } else {
            if ($item.PSIsContainer) {
                New-Item -ItemType SymbolicLink -Path $destPath -Target $item.FullName -Force | Out-Null
            } else {
                New-Item -ItemType HardLink -Path $destPath -Target $item.FullName -ErrorAction SilentlyContinue -Force | Out-Null
                if (-not (Test-Path $destPath)) {
                    Copy-Item $item.FullName $destPath -Force
                }
            }
        }
    }
} else {
    # 完整复制模式
    Write-Host "使用完整复制模式（无需管理员权限，约 1.6GB）"
    
    # 用 robocopy 复制
    $result = robocopy $appSource $targetApp /E /COPY:DAT /R:0 /W:0 /NFL /NDL /NJH /NP
    
    if ($result -ge 8) {
        Write-Host "警告：复制过程中可能有错误 (exit code: $result)" -ForegroundColor Yellow
    }
    
    # 替换 app.asar
    Write-Host "  替换 app.asar (汉化版)" -ForegroundColor Green
    Copy-Item $modifiedAsar $targetAsar -Force
}

Write-Host ""
Write-Host "文件复制完成！" -ForegroundColor Green

# 创建桌面快捷方式
Write-Host ""
Write-Host "正在创建快捷方式..." -ForegroundColor Cyan

$shell = New-Object -ComObject WScript.Shell
$codexExe = Join-Path $targetApp "Codex.exe"

# 桌面快捷方式
$desktopPath = [Environment]::GetFolderPath("Desktop")
$desktopLnk = Join-Path $desktopPath "Codex (汉化版).lnk"
$shortcut = $shell.CreateShortcut($desktopLnk)
$shortcut.TargetPath = $codexExe
$shortcut.WorkingDirectory = $targetApp
$shortcut.Description = "Codex 汉化版（中文菜单）"
$shortcut.IconLocation = $codexExe
$shortcut.Save()
Write-Host "  已创建桌面快捷方式: Codex (汉化版).lnk"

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
Write-Host "  已创建开始菜单快捷方式: Codex 汉化版\Codex (汉化版).lnk"

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host "  Codex 汉化版安装完成！" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "安装位置: $targetRoot"
Write-Host "主程序: $codexExe"
Write-Host ""
Write-Host "你可以通过以下方式启动："
Write-Host "  1. 双击桌面的「Codex (汉化版)」"
Write-Host "  2. 从开始菜单的「Codex 汉化版」文件夹启动"
Write-Host ""
Write-Host "注意："
Write-Host "  - 这是独立的汉化副本，不影响原版 Codex"
Write-Host "  - 原版 Codex 更新后，需要重新运行此脚本更新汉化版"
Write-Host "  - 用户数据（聊天记录、设置等）与原版共用"
Write-Host ""
