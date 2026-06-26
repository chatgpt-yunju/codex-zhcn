# Codex 汉化版

OpenAI Codex 桌面应用简体中文汉化包，**无需 Codex++，只要有 Codex 就能汉化**。

## 特点

- ✅ **独立运行** - 不依赖 Codex++，直接修改 Codex 资源包
- ✅ **原生菜单汉化** - 47 个命令菜单项 + 37 个硬编码标签
- ✅ **Web UI 汉化** - 通过内置语言包实现，无需额外脚本
- ✅ **一键部署** - 双击启动器自动安装
- ✅ **EXE 启动器** - 免去 .bat 关联问题，纯净 Windows 也能用

## 快速开始

### 方式一：EXE 启动器（最推荐）

1. **下载压缩包**：[codex-zhcn-v1.0-exe.zip](https://github.com/chatgpt-yunju/codex-zhcn/releases/download/v1.0/codex-zhcn-v1.0-exe.zip)
2. **解压到任意目录**（如 `D:\Codex-zhCN\`）
3. **双击** `Codex-zhCN-Launcher.exe`
4. 输入 `Y` 确认安装，等待完成（约 1-6 分钟）
5. 之后通过桌面快捷方式 **「Codex (汉化版)」** 启动

### 方式二：PowerShell 启动器

1. **下载压缩包**：[codex-zhcn-v1.0.zip](https://github.com/chatgpt-yunju/codex-zhcn/releases/download/v1.0/codex-zhcn-v1.0.zip)
2. **解压到任意目录**（如 `D:\Codex-zhCN\`）
3. 在解压目录按住 `Shift` + 右键 → 选择「**在此处打开 PowerShell 窗口**」
4. 执行：`Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass; .\Codex-zhCN-Launcher.ps1`
5. 输入 `Y` 确认安装

### 方式三：克隆仓库

```bash
git clone https://github.com/chatgpt-yunju/codex-zhcn.git
```

从 Release 下载 `app-modified.asar` 放到仓库目录，然后运行 `Codex-zhCN-Launcher.exe`。

## 汉化内容

### 原生菜单
- 一级菜单：文件、视图
- 编辑菜单：撤销、重做、剪切、复制、粘贴、删除、全选
- 视图菜单：放大、缩小、实际大小、切换全屏
- 命令菜单：新建聊天、设置、搜索聊天、打开终端、切换侧边栏、键盘快捷键...

### Web UI 界面
- 设置页面、对话框、错误提示等全部汉化
- 基于官方语言包修改，无需额外注入脚本

## 文件说明

### 发布版本（EXE 版）
```
Codex-zhCN/
├── Codex-zhCN-Launcher.exe   ← 双击运行（轻量启动器，9KB）
├── app-modified.asar         ← 汉化资源包（核心文件）
├── Codex-zhCN-Launcher.ps1   ← PowerShell 启动脚本
├── install-codex-zhcn.ps1    ← 可选安装脚本
├── 启动汉化版.cmd             ← CMD 启动器
├── 使用教程.txt              ← 详细教程
└── README.md                 ← 本文件
```

### 源码
```
src/
├── Codex-zhCN-Launcher.cs    ← C# 启动器源码
├── Codex-zhCN-Launcher.ps1   ← PowerShell 启动器
└── install-codex-zhcn.ps1    ← 安装脚本
```

## 工作原理

本方案通过修改 Codex 的 `app.asar` 资源包实现汉化：

1. **语言包补充** - 向 `native-menu-locales/zh-CN.json` 添加 47 个缺失的菜单项翻译
2. **硬编码替换** - 直接修改主进程 JS 文件中的英文菜单标签
3. **独立副本** - 创建汉化版副本，不影响原版 Codex

**无需 Codex++ 或任何第三方工具，只需要原版 Codex 即可。**

## 系统要求

- Windows 10 / Windows 11
- 已安装 Codex（Microsoft Store 版）
- 约 2GB 空闲硬盘空间（用于创建汉化副本）

## 注意事项

- 原版 Codex 不受影响，可正常使用
- 用户数据（聊天记录、设置）与原版共用
- Codex 更新后需重新运行启动器安装汉化版
- 汉化版安装位置：`%LOCALAPPDATA%\Codex-zh-CN\`

## 更新方法

原版 Codex 更新后，重新双击启动器选择 `Y` 重新安装即可。

## 卸载

删除以下内容即可：
- 桌面快捷方式「Codex (汉化版)」
- 开始菜单「Codex 汉化版」文件夹
- `%LOCALAPPDATA%\Codex-zh-CN\` 目录

原版 Codex 不受任何影响。

## 版本信息

- 汉化版本：基于 Codex v26.616.9593.0
- 汉化内容：47 个命令菜单项 + 37 个硬编码标签
- 制作日期：2026-06-26

## 作者

- 作者：云炬学长
- 邮箱：cyjlnK@foxmail.com
- GitHub：https://github.com/chatgpt-yunju/codex-zhcn

## License

MIT License
