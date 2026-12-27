# Monitor the actual UU GameViewer application (bin\GameViewer.exe).
# The root GameViewer.exe is a launcher and should not be used for restarts.
$ErrorActionPreference = "Stop"

$exe = "C:\Program Files\Netease\GameViewer\bin\GameViewer.exe"
$workDir = Split-Path -Path $exe -Parent
$processName = "GameViewer"
$checkIntervalSeconds = 10
$startupGraceSeconds = 30

function Test-UURunning {
    # Check the exact path. A root launcher process is not sufficient.
    # A process that we cannot inspect is treated as a running instance;
    # fail closed rather than risk starting duplicate remote-control sessions.
    $processes = @(Get-CimInstance Win32_Process -Filter "Name = 'GameViewer.exe'" -ErrorAction Stop)
    foreach ($process in $processes) {
        if ([string]::IsNullOrWhiteSpace($process.ExecutablePath)) {
            return $true
        }
        if ([string]::Equals($process.ExecutablePath, $exe, [StringComparison]::OrdinalIgnoreCase)) {
            return $true
        }
    }
    return $false
}

while ($true) {
    try {
        if (-not (Test-Path -LiteralPath $exe -PathType Leaf)) {
            Write-Warning "UU executable not found: $exe"
        }
        elseif (-not (Test-UURunning)) {
            # Recheck immediately before launching to reduce duplicate starts.
            Start-Sleep -Seconds 2
            if (-not (Test-UURunning)) {
                Start-Process -FilePath $exe -WorkingDirectory $workDir -ErrorAction Stop
                # Allow time for the application to initialize.
                Start-Sleep -Seconds $startupGraceSeconds
            }
        }
    }
    catch {
        Write-Warning ("UU watchdog check failed: " + $_.Exception.Message)
    }

    Start-Sleep -Seconds $checkIntervalSeconds
}
