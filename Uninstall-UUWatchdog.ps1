$ErrorActionPreference = "Stop"
$taskName = "UU GameViewer Watchdog"

$identity = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = New-Object Security.Principal.WindowsPrincipal($identity)
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "请以管理员身份运行 PowerShell 后卸载。" -ForegroundColor Red
    exit 1
}

try {
    $task = Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue
    if (-not $task) {
        Write-Host "未找到任务：$taskName，可能已经卸载。" -ForegroundColor Yellow
        exit 0
    }

    if ($task.State -eq "Running") {
        Stop-ScheduledTask -TaskName $taskName -ErrorAction Stop
    }
    Unregister-ScheduledTask -TaskName $taskName -Confirm:$false -ErrorAction Stop
    $remaining = Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue
    if ($remaining) {
        throw "任务仍然存在，删除未完成。"
    }
    Write-Host "UU 守护任务已成功删除。" -ForegroundColor Green
    Write-Host "注意：仅取消计划任务，不删除脚本文件。"
} catch {
    Write-Host ("卸载失败：" + $_.Exception.Message) -ForegroundColor Red
    exit 1
}
