# 停用/取消自动守护
$taskName = "UU GameViewer Watchdog"

$task = Get-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue

if ($task) {
    Stop-ScheduledTask -TaskName $taskName -ErrorAction SilentlyContinue
    Unregister-ScheduledTask -TaskName $taskName -Confirm:$false
    Write-Host "UU 守护任务已停止并删除。" -ForegroundColor Green
} else {
    Write-Host "未找到任务：$taskName，可能已经取消过了。" -ForegroundColor Yellow
}

Write-Host "注意：此脚本只取消自动守护任务，不会删除你的脚本存档文件。"