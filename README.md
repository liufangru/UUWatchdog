# UU GameViewer Watchdog

用于在 Windows 11 下自动守护 UU 远程控制（GameViewer）进程。

当：

```text
GameViewer.exe
```

被意外关闭后，

本项目会自动重新启动 UU 远程控制，避免远程连接断开。

适用于：

- 误触关闭 UU 远程控制
- 被控主机长期无人值守
- 防止远程断连
- 远程维护环境
- 自动恢复 UU 远程控制

---

# 项目结构

```text
UUWatchdog\
├─ Install-UUWatchdog.ps1
├─ UUWatcherLoop.ps1
├─ Uninstall-UUWatchdog.ps1
└─ README.md
```

---

# 脚本说明

## Install-UUWatchdog.ps1

安装并启用 UU 自动守护。

功能：

- 创建 Windows 任务计划
- 设置为“用户登录后自动启动”
- 后台隐藏运行守护脚本
- 自动启动任务

安装后：

- 每次登录 Windows
- 会自动启动 UU 守护程序

---

## UUWatcherLoop.ps1

核心守护脚本。

功能：

- 每隔 10 秒检查一次 UU 是否运行
- 如果发现 UU 被关闭
- 自动重新启动：

```text
C:\Program Files\Netease\GameViewer\GameViewer.exe
```

脚本本身不会自动注册到系统。

它由任务计划程序自动调用。

启动、重启请求和启动失败记录在当前用户的 `%LOCALAPPDATA%\UUWatchdog\UUWatchdog.log`。

---

## Uninstall-UUWatchdog.ps1

卸载 UU 守护任务。

功能：

- 停止守护任务
- 删除任务计划
- 不删除脚本文件

适用于：

- 临时停用
- 修改脚本
- 重新安装
- 卸载守护功能

---

# 运行环境

支持：

- Windows 11
- Windows PowerShell 5.1

需要：

- 管理员权限
- 已安装 UU 远程控制

---

# 安装方法

## 1. 使用管理员 PowerShell

必须：

```text
右键 PowerShell
→ 以管理员身份运行
```

否则：

- 任务计划可能创建失败
- Program Files 权限可能被拒绝

---

## 2. 进入脚本目录

例如：

```powershell
cd "C:\Program Files\Netease\GameViewer\UUWatchdog"
```

---

## 3. 运行安装脚本

```powershell
powershell.exe -ExecutionPolicy Bypass -File ".\Install-UUWatchdog.ps1"
```

成功后会显示：

```text
任务已启动：UU GameViewer Watchdog
```

---

# 验证是否安装成功

执行：

```powershell
Get-ScheduledTask -TaskName "UU GameViewer Watchdog"
```

正常情况下会看到：

```text
TaskName : UU GameViewer Watchdog
State    : Running
```

---

# 卸载方法

在管理员 PowerShell 中进入脚本目录：

```powershell
cd "C:\Program Files\Netease\GameViewer\UUWatchdog"
```

执行：

```powershell
powershell.exe -ExecutionPolicy Bypass -File ".\Uninstall-UUWatchdog.ps1"
```

卸载后：

- 自动守护停止
- 任务计划删除
- 脚本文件仍会保留

---

# 修改检查间隔

打开：

```text
UUWatcherLoop.ps1
```

找到：

```powershell
Start-Sleep -Seconds 10
```

即可修改检查间隔。

例如：

```powershell
Start-Sleep -Seconds 30
```

表示：

- 每 30 秒检查一次 UU 是否运行

---

# 查看任务计划

按：

```text
Win + R
```

输入：

```text
taskschd.msc
```

打开：

```text
任务计划程序库
```

查看：

```text
UU GameViewer Watchdog
```

---

# 常用命令

## 手动启动任务

```powershell
Start-ScheduledTask -TaskName "UU GameViewer Watchdog"
```

---

## 手动停止任务

```powershell
Stop-ScheduledTask -TaskName "UU GameViewer Watchdog"
```

---

## 查看任务状态

```powershell
Get-ScheduledTask -TaskName "UU GameViewer Watchdog"
```

---

# 常见问题

## 1. 提示“找不到任务”

例如：

```text
Get-ScheduledTask : 找不到任何“TaskName”
```

原因：

- 安装脚本未成功执行
- 没有管理员权限
- 文件编码损坏
- 任务计划创建失败

解决：

- 使用管理员 PowerShell
- 重新运行 Install-UUWatchdog.ps1
- 确认 .ps1 文件采用带 BOM 的 UTF-8 编码

---

## 2. 中文乱码

例如：

```text
浠诲姟宸插惎鍔細
```

原因：

- UTF-8 / GBK 编码混乱

解决：

推荐：

- 使用 VS Code
- 将 .ps1 文件保存为带 BOM 的 UTF-8 编码，确保 Windows PowerShell 5.1 正确读取中文

不要使用：

- Word
- WPS
- 微信
- QQ 编辑脚本

---

## 3. Program Files 权限问题

当前项目位于：

```text
C:\Program Files\Netease\GameViewer
```

该目录受 Windows UAC 保护。

必须：

- 使用管理员 PowerShell

否则：

- ScheduledTask 可能创建失败

---

# GitHub 私有仓库备份（推荐）

建议：

使用 GitHub 私有仓库备份脚本。

优点：

- 防止误删
- 多设备同步
- 历史版本恢复
- 长期存档

推荐工具：

- Git
- TortoiseGit

---

# 注意事项

## 不要移动脚本目录

任务计划程序会记录：

```text
UUWatcherLoop.ps1
```

的绝对路径。

如果移动文件夹：

- 任务计划会失效
- 需要重新安装

---

## 建议保持自动登录

本方案默认：

```text
用户登录后启动
```

因为：

UU 属于图形界面程序。

如果 Windows 未登录用户：

- GUI 程序可能无法显示
- 远控可能不可用

---

## 资源占用很低

脚本：

- 默认每 10 秒检查一次
- 平时处于休眠状态
- CPU 占用极低

适合长期后台运行。

---

# 使用技术

本项目使用：

- PowerShell
- Windows Task Scheduler
- ScheduledTasks 模块

主要命令：

- Register-ScheduledTask
- Start-ScheduledTask
- Stop-ScheduledTask
- Get-ScheduledTask

---

# 免责声明

本项目仅用于：

- 自有设备
- 已授权设备
- 合法远程维护

请勿用于：

- 未授权控制
- 非法持久化
- 绕过用户知情

使用者需自行承担风险。