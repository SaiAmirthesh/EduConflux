<#
.SYNOPSIS
    EduConflux Periodic Keep-Alive Ping Script for Windows PowerShell
.DESCRIPTION
    Pings the Render backend health endpoint every 10 minutes to prevent the service from sleeping.
.EXAMPLE
    .\scripts\keep-alive.ps1 -ServerUrl "https://educonflux-backend.onrender.com"
#>

param (
    [string]$ServerUrl = "https://educonflux-backend.onrender.com",
    [int]$IntervalMinutes = 10
)

$HealthUrl = if ($ServerUrl.EndsWith("/health") -or $ServerUrl.EndsWith("/api/health")) {
    $ServerUrl
} else {
    "$($ServerUrl.TrimEnd('/'))/api/health"
}

Write-Host "====================================================" -ForegroundColor Cyan
Write-Host "       EduConflux Render Keep-Alive (PowerShell)    " -ForegroundColor Cyan
Write-Host "====================================================" -ForegroundColor Cyan
Write-Host "Target:   $HealthUrl"
Write-Host "Interval: Every $IntervalMinutes minutes"
Write-Host "Press Ctrl+C to stop.`n"

$count = 0

while ($true) {
    $count++
    $timestamp = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
    Write-Host "[$timestamp] [PING #$count] Pinging $HealthUrl ..." -NoNewline

    try {
        $sw = [System.Diagnostics.Stopwatch]::StartNew()
        $response = Invoke-RestMethod -Uri $HealthUrl -Method Get -TimeoutSec 65
        $sw.Stop()

        Write-Host " [200 OK] ($($sw.ElapsedMilliseconds)ms)" -ForegroundColor Green
        Write-Host "  Response: $($response | ConvertTo-Json -Compress)" -ForegroundColor Gray
    }
    catch {
        Write-Host " [FAILED]" -ForegroundColor Red
        Write-Host "  Error: $_" -ForegroundColor DarkYellow
    }

    $nextRun = (Get-Date).AddMinutes($IntervalMinutes).ToString("HH:mm:ss")
    Write-Host "  Next ping scheduled at: $nextRun`n"
    Start-Sleep -Seconds ($IntervalMinutes * 60)
}

