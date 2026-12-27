$ErrorActionPreference = "Stop"

$taskName = "UU GameViewer Watchdog"

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$watchScript = Join-Path $scriptDir "UUWatcherLoop.ps1"

Write-Host ""
Write-Host "当前脚本目录：" -ForegroundColor Cyan
Write-Host $scriptDir

if (-not (Test-Path $watchScript)) {
    Write-Host ""
    Write-Host "未找到 UUWatcherLoop.ps1" -ForegroundColor Red
    exit 1
}

# 使用完整 powershell.exe 路径
$powershellPath = "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe"

$action = New-ScheduledTaskAction `
    -Execute $powershellPath `
    -Argument "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$watchScript`""

# 登录时触发
$trigger = New-ScheduledTaskTrigger -AtLogOn

# 在当前用户的交互式会话中运行；避免与手动启动的普通权限 UU 不一致
$principal = New-ScheduledTaskPrincipal `
    -UserId "$env:USERDOMAIN\$env:USERNAME" `
    -LogonType Interactive `
    -RunLevel Limited

# 设置
$settings = New-ScheduledTaskSettingsSet `
    -AllowStartIfOnBatteries `
    -DontStopIfGoingOnBatteries `
    -StartWhenAvailable `
    -MultipleInstances IgnoreNew

# 无限运行
$settings.ExecutionTimeLimit = "PT0S"

Write-Host ""
Write-Host "正在创建任务计划..." -ForegroundColor Yellow

try {

    Register-ScheduledTask `
        -TaskName $taskName `
        -Action $action `
        -Trigger $trigger `
        -Principal $principal `
        -Settings $settings `
        -Description "Restart UU GameViewer if closed" `
        -Force

    Write-Host ""
    Write-Host "任务创建成功！" -ForegroundColor Green

    Start-ScheduledTask -TaskName $taskName

    Write-Host ""
    Write-Host "任务已启动：" -ForegroundColor Green
    Write-Host $taskName -ForegroundColor Cyan
}
catch {

    Write-Host ""
    Write-Host "任务创建失败：" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Yellow

    Write-Host ""
    Write-Host "详细错误：" -ForegroundColor Red
    $_ | Format-List * -Force
    exit 1
}