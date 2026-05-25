# UU GameViewer Watchdog

用于在 Windows 11 下自动守护 UU 远程控制（GameViewer）进程。

当 `GameViewer.exe` 被意外关闭后，本脚本会自动重新启动它，避免远程连接中断。

适用于：

- 误触关闭 UU 远程控制
- 被控主机长期无人值守
- 防止远程断连后无法重新连接

---

# 功能说明

本项目包含 3 个 PowerShell 脚本：

```text
UUWatchdog\
├─ Install-UUWatchdog.ps1
├─ UUWatcherLoop.ps1
└─ Uninstall-UUWatchdog.ps1
```

---

## 1. Install-UUWatchdog.ps1

安装并启用守护任务。

功能：

- 自动创建 Windows 任务计划
- 设置为“用户登录后自动启动”
- 后台隐藏运行守护脚本
- 自动启动守护任务

执行后：

- 每次登录 Windows 后
- 会自动启动 UU 守护程序

---

## 2. UUWatcherLoop.ps1

核心守护脚本。

功能：

- 每隔 10 秒检查一次 UU 是否正在运行
- 如果发现 UU 被关闭
- 自动重新启动：

```text
C:\Program Files\Netease\GameViewer\GameViewer.exe
```

脚本本身不会自动注册到系统。

它由任务计划程序自动调用。

---

## 3. Uninstall-UUWatchdog.ps1

卸载守护任务。

功能：

- 停止正在运行的守护任务
- 删除 Windows 任务计划
- 不删除脚本文件本身

适用于：

- 临时停用
- 不再需要自动守护
- 修改脚本前先卸载

---

# 使用方法

## 一、安装守护任务

### 1. 以管理员身份打开 PowerShell

推荐：

```text
开始菜单 → 搜索 PowerShell → 右键 → 以管理员身份运行
```

---

### 2. 进入脚本目录

例如：

```powershell
cd "C:\Program Files\Netease\GameViewer\UUWatchdog"
```

---

### 3. 运行安装脚本

```powershell
powershell.exe -ExecutionPolicy Bypass -File ".\Install-UUWatchdog.ps1"
```

安装成功后：

- 会自动创建任务计划
- 会立即启动守护程序
- 以后每次登录 Windows 后自动运行

---

# 卸载方法

进入脚本目录后执行：

```powershell
powershell.exe -ExecutionPolicy Bypass -File ".\Uninstall-UUWatchdog.ps1"
```

卸载后：

- 自动守护会停止
- 任务计划会被删除
- 脚本文件仍会保留

---

# 查看是否运行成功

## 方法 1：查看任务计划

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

查看是否存在：

```text
UU GameViewer Watchdog
```

---

## 方法 2：PowerShell 查看

```powershell
Get-ScheduledTask -TaskName "UU GameViewer Watchdog"
```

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

# 注意事项

## 1. 不要移动脚本目录

任务计划程序会记录脚本的绝对路径。

如果移动了文件夹：

- 任务计划会失效
- 需要重新运行安装脚本

---

## 2. 建议保持用户自动登录

本方案默认：

- “用户登录后启动”

因为 UU 属于图形界面程序。

如果系统未登录用户：

- GUI 程序可能无法正常显示
- 远控可能不可用

---

## 3. 低资源占用

脚本：

- 默认每 10 秒检查一次
- 平时处于休眠状态
- CPU 占用极低

适合长期后台运行。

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

# 相关技术

本项目使用：

- PowerShell
- Windows Task Scheduler（任务计划程序）
- ScheduledTasks 模块

微软官方文档：

- Register-ScheduledTask
- New-ScheduledTaskTrigger
- Get-ScheduledTask
- ScheduledTasks Module

---

# 免责声明

本脚本仅用于：

- 个人设备
- 自有设备
- 已获得授权管理的设备

请勿用于：

- 未授权远程控制
- 绕过用户知情
- 非法用途

使用者需自行承担使用风险。