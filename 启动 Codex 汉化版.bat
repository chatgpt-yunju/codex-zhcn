@echo off
title Codex 汉化版启动器

cd /d "%~dp0"

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Codex-zhCN-Launcher.ps1"

if %errorlevel% neq 0 (
    echo.
    echo 启动失败，请检查错误信息
    pause
)