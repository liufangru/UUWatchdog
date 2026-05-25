# 真正负责检测并重启 UU 的脚本
$exe = "C:\Program Files\Netease\GameViewer\GameViewer.exe"
$procName = [System.IO.Path]::GetFileNameWithoutExtension($exe)
$workDir = Split-Path $exe

while ($true) {
    try {
        $running = Get-Process -Name $procName -ErrorAction SilentlyContinue

        if (-not $running) {
            Start-Process -FilePath $exe -WorkingDirectory $workDir
            Start-Sleep -Seconds 15
        }
    } catch {
        # 本轮出错时忽略，下一轮继续检查
    }

    Start-Sleep -Seconds 10
}