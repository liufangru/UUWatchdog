#Requires -RunAsAdministrator
$ErrorActionPreference = 'Stop'
$taskName = 'UU GameViewer Watchdog'
$taskPath = '\'

try {
    try {
        $task = Get-ScheduledTask -TaskName $taskName -TaskPath $taskPath
    } catch {
        if ($_.FullyQualifiedErrorId -ne 'CmdletizationQuery_NotFound,Get-ScheduledTask') {
            throw
        }
        Write-Host '守护任务已不存在。' -ForegroundColor Yellow
        exit 0
    }

    if ($task.State -in 'Running', 'Queued') {
        Stop-ScheduledTask -InputObject $task
    }
    Unregister-ScheduledTask -InputObject $task -Confirm:$false

    try {
        $null = Get-ScheduledTask -TaskName $taskName -TaskPath $taskPath
        throw '计划任务仍然存在。'
    } catch {
        if ($_.FullyQualifiedErrorId -ne 'CmdletizationQuery_NotFound,Get-ScheduledTask') {
            throw
        }
    }

    Write-Host 'UU 守护任务已删除。脚本文件已保留。' -ForegroundColor Green
} catch {
    Write-Error "卸载 UU 守护任务失败：$($_.Exception.Message)" -ErrorAction Continue
    exit 1
}
