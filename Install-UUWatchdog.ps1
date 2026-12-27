#Requires -RunAsAdministrator
$ErrorActionPreference = 'Stop'
$taskName = 'UU GameViewer Watchdog'
$taskPath = '\'
$watchScript = Join-Path $PSScriptRoot 'UUWatcherLoop.ps1'
$powershellPath = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'

try {
    if (-not (Test-Path -LiteralPath $watchScript -PathType Leaf)) {
        throw "找不到守护脚本：$watchScript"
    }

    # 使用计划任务实际调用的 PowerShell 检查脚本解析。
    $env:UUWatchdogScriptToCheck = $watchScript
    try {
        & $powershellPath -NoProfile -NonInteractive -Command '
            $parseErrors = $null
            [void][System.Management.Automation.Language.Parser]::ParseFile(
                $env:UUWatchdogScriptToCheck, [ref]$null, [ref]$parseErrors)
            if ($parseErrors) {
                $parseErrors | ForEach-Object { Write-Error $_.Message }
                exit 1
            }
        '
        if ($LASTEXITCODE -ne 0) {
            throw 'Windows PowerShell 无法解析守护脚本。'
        }
    } finally {
        Remove-Item Env:\UUWatchdogScriptToCheck
    }

    $action = New-ScheduledTaskAction -Execute $powershellPath `
        -Argument "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$watchScript`"" `
        -WorkingDirectory $PSScriptRoot
    $trigger = New-ScheduledTaskTrigger -AtLogOn
    $principal = New-ScheduledTaskPrincipal -UserId "$env:USERDOMAIN\$env:USERNAME" `
        -LogonType Interactive -RunLevel Highest
    $settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries `
        -DontStopIfGoingOnBatteries -StartWhenAvailable -MultipleInstances IgnoreNew -ExecutionTimeLimit ([TimeSpan]::Zero)

    $task = Register-ScheduledTask -TaskName $taskName -TaskPath $taskPath `
        -Action $action -Trigger $trigger -Principal $principal -Settings $settings `
        -Description 'Restart UU GameViewer if closed' -Force
    if ($task.State -in 'Running', 'Queued') {
        Stop-ScheduledTask -InputObject $task
    }
    Start-ScheduledTask -InputObject $task

    # Start-ScheduledTask 发出启动请求后会立即返回。
    Start-Sleep -Seconds 3
    $task = Get-ScheduledTask -TaskName $taskName -TaskPath $taskPath
    if ($task.State -ne 'Running') {
        $info = Get-ScheduledTaskInfo -InputObject $task
        throw "任务状态为 $($task.State)，最近执行结果为 $($info.LastTaskResult)。"
    }
    Write-Host "任务已启动：$taskName" -ForegroundColor Green
} catch {
    Write-Error "安装或启动 UU 守护任务失败：$($_.Exception.Message)" -ErrorAction Continue
    exit 1
}
