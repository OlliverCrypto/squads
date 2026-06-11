#!/usr/bin/env pwsh
<#
.SYNOPSIS
    Healthcheck do Bando — verifica todos os serviços.
.DESCRIPTION
    Verifica OpenClaw, MultiCA, Telegram, providers e estrutura.
    Uso: .\infra\healthcheck.ps1
#>

$GREEN = "Green"
$YELLOW = "Yellow"
$RED = "Red"
$GRAY = "Gray"
$CYAN = "Cyan"

Write-Host "🏴‍☠️ Bando Healthcheck" -ForegroundColor $CYAN
Write-Host "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')" -ForegroundColor $GRAY
Write-Host "========================================" -ForegroundColor $CYAN

$passed = 0
$failed = 0

function Check {
    param([string]$Name, [scriptblock]$Block, [string]$FailMsg = "Falhou")
    try {
        $result = & $Block
        if ($result) {
            Write-Host "  ✅ $Name" -ForegroundColor $GREEN
            $script:passed++
        } else {
            Write-Host "  ❌ $Name — $FailMsg" -ForegroundColor $RED
            $script:failed++
        }
    } catch {
        Write-Host "  ❌ $Name — $($_.Exception.Message)" -ForegroundColor $RED
        $script:failed++
    }
}

# ============================================================
# SERVICES
# ============================================================
Write-Host "`n📡 Serviços:" -ForegroundColor $YELLOW

Check -Name "OpenClaw Gateway (18789)" -Block {
    try { (Invoke-WebRequest -Uri "http://localhost:18789/health" -TimeoutSec 3 -UseBasicParsing).StatusCode -eq 200 } catch { $false }
}

Check -Name "MultiCA API (8080)" -Block {
    try { (Invoke-WebRequest -Uri "http://localhost:8080/api/health" -TimeoutSec 3 -UseBasicParsing).StatusCode -eq 200 } catch { $false }
}

Check -Name "Antigravity Proxy (8081)" -Block {
    try { (Invoke-WebRequest -Uri "http://localhost:8081/health" -TimeoutSec 3 -UseBasicParsing).StatusCode -eq 200 } catch { $false }
}

Check -Name "Telegram Bot" -Block {
    $cfg = Get-Content "..\openclaw.json" -ErrorAction SilentlyContinue | ConvertFrom-Json -ErrorAction SilentlyContinue
    if ($cfg.channels.telegram.botToken -and $cfg.channels.telegram.botToken -ne "<TELEGRAM_BOT_TOKEN>") { $true } else { $false }
}

# ============================================================
# CHECKS ADICIONAIS
# ============================================================
Write-Host "`n🔧 Ambiente:" -ForegroundColor $YELLOW

Check -Name "Node.js" -Block { 
    $v = node --version 2>$null; [bool]$v 
}

Check -Name "Git repo" -Block { 
    Test-Path "..\.git" 
}

Check -Name "Agentes no MultiCA" -Block {
    try {
        $r = Invoke-RestMethod -Uri "http://localhost:8080/api/agents" -TimeoutSec 3
        ($r | Measure-Object).Count -ge 5
    } catch { $false }
}

Check -Name "Cron jobs ativos" -Block {
    $cronDir = "$env:USERPROFILE\.openclaw"
    Test-Path $cronDir
}

# ============================================================
# SUMMARY
# ============================================================
Write-Host ""
Write-Host "========================================" -ForegroundColor $CYAN
Write-Host "  ✅ OK: $passed" -ForegroundColor $GREEN
if ($failed -gt 0) { Write-Host "  ❌ Falhas: $failed" -ForegroundColor $RED } else { Write-Host "  ✅ OK: 0 falhas" -ForegroundColor $GREEN }
Write-Host "========================================" -ForegroundColor $CYAN

if ($failed -gt 0) { exit 1 } else { exit 0 }
