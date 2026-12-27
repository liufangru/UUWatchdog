# 定期检查 UU，进程退出后重新启动。
$exe = 'C:\Program Files\Netease\GameViewer\GameViewer.exe'
$procName = [IO.Path]::GetFileNameWithoutExtension($exe)
$workDir = Split-Path -Parent $exe
$logDir = Join-Path $env:LOCALAPPDATA 'UUWatchdog'
$logPath = Join-Path $logDir 'UUWatchdog.log'

function Write-WatchdogLog {
    param([string]$Message)

    try {
        [void][IO.Directory]::CreateDirectory($logDir)
        if ((Test-Path -LiteralPath $logPath) -and (Get-Item -LiteralPath $logPath -ErrorAction Stop).Length -ge 1MB) {
            Move-Item -LiteralPath $logPath -Destination "$logPath.old" -Force -ErrorAction Stop
        }
        Add-Content -LiteralPath $logPath -Value ('{0:yyyy-MM-dd HH:mm:ss} [PID {1}] {2}' -f (Get-Date), $PID, $Message) -Encoding UTF8 -ErrorAction Stop
    } catch {
        Write-Warning "写入守护日志失败：$($_.Exception.Message)"
    }
}

Write-WatchdogLog "守护脚本启动。目标：$exe"

while ($true) {
    try {
        $running = Get-Process -Name $procName -ErrorAction SilentlyContinue
        if (-not $running) {
            Start-Process -FilePath $exe -WorkingDirectory $workDir -ErrorAction Stop
            Write-WatchdogLog '检测到 GameViewer 已退出，已发出启动请求。'
            Start-Sleep -Seconds 15
        }
    } catch {
        Write-WatchdogLog "启动 GameViewer 失败：$($_.Exception.Message)"
    }

    Start-Sleep -Seconds 10
}
