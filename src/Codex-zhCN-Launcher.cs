// Codex-zhCN 启动器 (轻量版)
// 此 exe 不会嵌入 asar，需要和 app-modified.asar 放在同一目录

using System;
using System.IO;
using System.Diagnostics;

class Program
{
    [STAThread]
    static int Main(string[] args)
    {
        Console.Title = "Codex 汉化版启动器";
        
        try
        {
            // 设置控制台输出编码为 UTF-8
            Console.OutputEncoding = System.Text.Encoding.UTF8;
            
            PrintHeader();
            
            // 获取 exe 所在目录
            string exeDir = AppDomain.CurrentDomain.BaseDirectory;
            string modifiedAsar = Path.Combine(exeDir, "app-modified.asar");
            
            // 查找 Codex 安装位置
            string codexApp = FindCodexInstall();
            if (string.IsNullOrEmpty(codexApp))
            {
                PrintError("未找到 Codex 安装位置！");
                PrintInfo("请先从 Microsoft Store 安装 Codex");
                WaitExit();
                return 1;
            }
            
            PrintSuccess("找到 Codex: " + codexApp);
            
            // 汉化版安装目录
            string installPath = Path.Combine(
                Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
                "Codex-zh-CN");
            string codexExe = Path.Combine(installPath, "app", "Codex.exe");
            string targetAsar = Path.Combine(installPath, "app", "resources", "app.asar");
            
            // 检查是否已经安装
            if (!File.Exists(codexExe))
            {
                PrintInfo("检测到首次运行，需要先安装汉化版");
                Console.WriteLine();
                Console.Write("是否开始安装？(Y/n): ");
                string input = Console.ReadLine();
                if (input.Trim().ToLower() == "n")
                {
                    PrintInfo("已取消");
                    WaitExit();
                    return 0;
                }
                
                if (!File.Exists(modifiedAsar))
                {
                    PrintError("未找到 app-modified.asar！");
                    PrintInfo("请确保 app-modified.asar 与启动器在同一目录");
                    WaitExit();
                    return 1;
                }
                
                // 安装
                if (!InstallChinese(codexApp, installPath, modifiedAsar))
                {
                    PrintError("安装失败");
                    WaitExit();
                    return 1;
                }
                
                PrintSuccess("安装完成！");
                Console.WriteLine();
            }
            
            // 启动 Codex
            PrintInfo("正在启动 Codex 汉化版...");
            Process.Start(new ProcessStartInfo
            {
                FileName = codexExe,
                WorkingDirectory = Path.GetDirectoryName(codexExe),
                UseShellExecute = true
            });
            
            return 0;
        }
        catch (Exception ex)
        {
            PrintError("错误: " + ex.Message);
            Console.WriteLine(ex.StackTrace);
            WaitExit();
            return 1;
        }
    }
    
    static void PrintHeader()
    {
        Console.ForegroundColor = ConsoleColor.Cyan;
        Console.WriteLine("========================================");
        Console.WriteLine("  Codex 汉化版启动器 v1.0");
        Console.WriteLine("  作者：云炬学长 <cyjlnK@foxmail.com>");
        Console.WriteLine("========================================");
        Console.ResetColor();
        Console.WriteLine();
    }
    
    static void PrintSuccess(string msg)
    {
        Console.ForegroundColor = ConsoleColor.Green;
        Console.WriteLine("[成功] " + msg);
        Console.ResetColor();
    }
    
    static void PrintInfo(string msg)
    {
        Console.ForegroundColor = ConsoleColor.Cyan;
        Console.WriteLine("[信息] " + msg);
        Console.ResetColor();
    }
    
    static void PrintError(string msg)
    {
        Console.ForegroundColor = ConsoleColor.Red;
        Console.WriteLine("[错误] " + msg);
        Console.ResetColor();
    }
    
    static void WaitExit()
    {
        Console.WriteLine();
        Console.WriteLine("按任意键退出...");
        try { Console.ReadKey(); } catch { }
    }
    
    static string FindCodexInstall()
    {
        try
        {
            var psi = new ProcessStartInfo
            {
                FileName = "powershell",
                Arguments = "-NoProfile -Command \"(Get-AppxPackage -Name '*Codex*' | Sort-Object Version -Descending | Select-Object -First 1).InstallLocation\"",
                RedirectStandardOutput = true,
                UseShellExecute = false,
                CreateNoWindow = true
            };
            using (var p = Process.Start(psi))
            {
                string output = p.StandardOutput.ReadToEnd();
                p.WaitForExit();
                string installLocation = output.Trim();
                if (!string.IsNullOrEmpty(installLocation))
                {
                    return Path.Combine(installLocation, "app");
                }
            }
        }
        catch { }
        return null;
    }
    
    static bool InstallChinese(string codexApp, string installPath, string modifiedAsar)
    {
        try
        {
            Console.WriteLine();
            PrintInfo("正在复制文件到: " + installPath);
            PrintInfo("复制过程可能需要几分钟，请耐心等待...");
            Console.WriteLine();
            
            Directory.CreateDirectory(installPath);
            string targetApp = Path.Combine(installPath, "app");
            
            // 复制 Codex 应用目录
            CopyDirectory(codexApp, targetApp);
            PrintSuccess("已复制 Codex 文件");
            
            // 替换 asar
            string targetAsar = Path.Combine(targetApp, "resources", "app.asar");
            File.Copy(modifiedAsar, targetAsar, true);
            PrintSuccess("已替换 app.asar (汉化版)");
            
            // 创建快捷方式
            string codexExe = Path.Combine(targetApp, "Codex.exe");
            CreateShortcuts(codexExe);
            
            return true;
        }
        catch (Exception ex)
        {
            PrintError("安装过程出错: " + ex.Message);
            return false;
        }
    }
    
    static void CopyDirectory(string source, string target)
    {
        Directory.CreateDirectory(target);
        
        // 复制文件
        foreach (string filePath in Directory.GetFiles(source, "*.*", SearchOption.AllDirectories))
        {
            string newPath = filePath.Replace(source, target);
            // 跳过已存在的目标文件（避免重复）
            if (File.Exists(newPath)) continue;
            
            Directory.CreateDirectory(Path.GetDirectoryName(newPath));
            File.Copy(filePath, newPath, true);
        }
        
        // 确保所有目录都存在
        foreach (string dirPath in Directory.GetDirectories(source, "*", SearchOption.AllDirectories))
        {
            string newPath = dirPath.Replace(source, target);
            Directory.CreateDirectory(newPath);
        }
    }
    
    static void CreateShortcuts(string codexExe)
    {
        try
        {
            string workingDir = Path.GetDirectoryName(codexExe);
            
            // 桌面快捷方式
            string desktop = Environment.GetFolderPath(Environment.SpecialFolder.Desktop);
            string desktopLnk = Path.Combine(desktop, "Codex (汉化版).lnk");
            CreateShortcut(desktopLnk, codexExe, workingDir, "Codex 汉化版（中文菜单）");
            PrintSuccess("已创建桌面快捷方式");
            
            // 开始菜单快捷方式
            string startMenu = Path.Combine(
                Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData),
                "Microsoft", "Windows", "Start Menu", "Programs", "Codex 汉化版");
            Directory.CreateDirectory(startMenu);
            string startLnk = Path.Combine(startMenu, "Codex (汉化版).lnk");
            CreateShortcut(startLnk, codexExe, workingDir, "Codex 汉化版（中文菜单）");
            PrintSuccess("已创建开始菜单快捷方式");
        }
        catch (Exception ex)
        {
            PrintError("创建快捷方式失败: " + ex.Message);
        }
    }
    
    static void CreateShortcut(string lnkPath, string target, string workingDir, string description)
    {
        string escapedLnk = lnkPath.Replace("\\", "\\\\").Replace("\"", "\\\"");
        string escapedTarget = target.Replace("\\", "\\\\").Replace("\"", "\\\"");
        string escapedWorkDir = workingDir.Replace("\\", "\\\\").Replace("\"", "\\\"");
        string escapedDesc = description.Replace("\"", "\\\"");
        
        string command = string.Format(
            "$s = New-Object -ComObject WScript.Shell; $lnk = $s.CreateShortcut(\"{0}\"); $lnk.TargetPath = \"{1}\"; $lnk.WorkingDirectory = \"{2}\"; $lnk.Description = \"{3}\"; $lnk.Save()",
            escapedLnk, escapedTarget, escapedWorkDir, escapedDesc);
        
        var psi = new ProcessStartInfo
        {
            FileName = "powershell",
            Arguments = "-NoProfile -Command \"" + command + "\"",
            UseShellExecute = false,
            CreateNoWindow = true,
            RedirectStandardOutput = true
        };
        using (var p = Process.Start(psi))
        {
            p.WaitForExit();
        }
    }
}
