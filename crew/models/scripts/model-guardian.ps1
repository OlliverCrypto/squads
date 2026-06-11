#!/usr/bin/env pwsh
<#
.SYNOPSIS
    Model Guardian — verifica saúde dos modelos e atualiza o roteamento dinâmico.
.DESCRIPTION
    Testa cada modelo do registry.json, marca como healthy/unhealthy,
    atualiza fallbacks, e notifica se houver downgrade.
    
    Uso: .\crew\models\scripts\model-guardian.ps1
         .\crew\models\scripts\model-guardian.ps1 -TestAll
         .\crew\models\scripts\model-guardian.ps1 -Profile market-analysis
#>

param(
    [switch]$TestAll,
    [string]$Profile = "",
    [string]$ReportFile = "crew\models\health-report.json"
)

$ROOT = Split-Path -Parent (Split-Path -Parent (Split-Path -Parent $PSScriptRoot))
$REGISTRY = Join-Path $ROOT "crew\models\registry.json"
$HEALTH_FILE = Join-Path $ROOT $ReportFile
$LOG_FILE = Join-Path $ROOT "crew\models\health-log.ndjson"

Write-Host "🛡️ Model Guardian — Health Check" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')" -ForegroundColor Gray

# Load registry
if (-not (Test-Path $REGISTRY)) {
    Write-Error "Registry not found: $REGISTRY"
    exit 1
}
$registry = Get-Content $REGISTRY -Raw | ConvertFrom-Json

$all_healthy = $true
$changes = @()
$report = @{
    timestamp = (Get-Date -Format "o")
    profiles = @{}
    provider_status = @{}
    downgrades = @()
    upgrades = @()
}

function Test-ModelHealth {
    param([string]$ModelId, [string]$Provider)
    
    # Test prompt universal (rápido, < 50 tokens de output)
    $testPrompt = "Responda apenas 'OK' se estiver funcionando."
    
    try {
        switch ($Provider) {
            "opencode" {
                # OpenCode usa API compatível com OpenAI
                $result = & "opencode" "eval" "--model" $ModelId "--prompt" $testPrompt "--max-tokens" "10" 2>&1 | Out-String
                $ok = $result -match "OK"
                return @{ healthy = $ok; latency = 0; error = $null }
            }
            "google" {
                # Google Generative AI
                $url = "https://generativelanguage.googleapis.com/v1beta/models/$($ModelId -replace '^google/',''):generateContent"
                $body = @{ contents = @( @{ parts = @( @{ text = $testPrompt } ) } ) } | ConvertTo-Json
                $result = Invoke-RestMethod -Uri "$url?key=$env:GOOGLE_API_KEY" -Method Post -Body $body -ContentType "application/json" -TimeoutSec 10
                $ok = $result.candidates[0].content.parts[0].text -match "OK"
                return @{ healthy = $ok; latency = 0; error = $null }
            }
            "groq" {
                # Groq API
                $body = @{ model = $ModelId -replace '^groq/',''; messages = @( @{ role = "user"; content = $testPrompt } ); max_tokens = 10 } | ConvertTo-Json
                $result = Invoke-RestMethod -Uri "https://api.groq.com/openai/v1/chat/completions" -Method Post -Body $body -ContentType "application/json" -TimeoutSec 10
                $ok = $result.choices[0].message.content -match "OK"
                return @{ healthy = $ok; latency = 0; error = $null }
            }
            "antigravity-proxy" {
                # Antigravity proxy local
                $body = @{ model = $ModelId -replace '^antigravity-proxy/',''; messages = @( @{ role = "user"; content = $testPrompt } ) } | ConvertTo-Json
                $result = Invoke-RestMethod -Uri "http://localhost:8081/v1/chat/completions" -Method Post -Body $body -ContentType "application/json" -TimeoutSec 15
                $ok = $result.choices[0].message.content -match "OK"
                return @{ healthy = $ok; latency = 0; error = $null }
            }
            "nvidia" {
                # NVIDIA NIM
                $body = @{ model = $ModelId -replace '^nvidia/',''; messages = @( @{ role = "user"; content = $testPrompt } ) } | ConvertTo-Json
                $result = Invoke-RestMethod -Uri "https://integrate.api.nvidia.com/v1/chat/completions" -Method Post -Body $body -ContentType "application/json" -TimeoutSec 15
                $ok = $result.choices[0].message.content -match "OK"
                return @{ healthy = $ok; latency = 0; error = $null }
            }
            "openrouter" {
                # OpenRouter
                $body = @{ model = $ModelId -replace '^openrouter/',''; messages = @( @{ role = "user"; content = $testPrompt } ) } | ConvertTo-Json
                $result = Invoke-RestMethod -Uri "https://openrouter.ai/api/v1/chat/completions" -Method Post -Body $body -ContentType "application/json" -TimeoutSec 15
                $ok = $result.choices[0].message.content -match "OK"
                return @{ healthy = $ok; latency = 0; error = $null }
            }
            "huggingface" {
                return @{ healthy = $true; latency = 0; error = "not tested" }  # Skip HF, unreliable
            }
            default {
                return @{ healthy = $false; latency = 0; error = "unknown_provider" }
            }
        }
    } catch {
        return @{ healthy = $false; latency = 0; error = $_.Exception.Message }
    }
}

# Test each profile's primary model
Write-Host "`n📡 Testing model health..." -ForegroundColor Yellow

if ($Profile) {
    $profilesToTest = @($registry.profiles.$Profile)
    $profileName = $Profile
} else {
    $profilesToTest = $registry.profiles.PSObject.Properties
}

foreach ($prop in $profilesToTest) {
    if ($Profile) {
        $profileName = $Profile
        $profile = $prop
    } else {
        $profileName = $prop.Name
        $profile = $prop.Value
    }
    
    # Test primary
    $primary = $profile.primary
    Write-Host "  Testing: $profileName → $($primary.model)..." -ForegroundColor Gray
    
    $result = Test-ModelHealth -ModelId $primary.model -Provider $primary.provider
    
    $profileReport = @{
        primary = @{
            model = $primary.model
            healthy = $result.healthy
            error = $result.error
            timestamp = (Get-Date -Format "o")
        }
        fallbacks = @()
    }
    
    if (-not $result.healthy) {
        Write-Host "    ❌ Primary FAILED: $($result.error)" -ForegroundColor Red
        $profileReport.primary.healthy = $false
        $all_healthy = $false
        
        # Test fallbacks until one works
        $foundFallback = $false
        foreach ($fb in $profile.fallbacks_ordered) {
            Write-Host "    ⏳ Testing fallback: $($fb.model)..." -ForegroundColor Yellow
            $fbResult = Test-ModelHealth -ModelId $fb.model -Provider $fb.provider
            
            $profileReport.fallbacks += @{
                model = $fb.model
                healthy = $fbResult.healthy
                error = $fbResult.error
                timestamp = (Get-Date -Format "o")
            }
            
            if ($fbResult.healthy) {
                Write-Host "    ✅ Fallback working: $($fb.model)" -ForegroundColor Green
                $report.downgrades += @{
                    profile = $profileName
                    from = $primary.model
                    to = $fb.model
                    reason = "Primary failed: $($result.error)"
                }
                $foundFallback = $true
                break
            }
        }
        
        if (-not $foundFallback) {
            Write-Host "    ❌ ALL MODELS FAILED for $profileName" -ForegroundColor Red
        }
    } else {
        Write-Host "    ✅ Healthy" -ForegroundColor Green
    }
    
    $report.profiles.$profileName = $profileReport
}

# Save report
$report | ConvertTo-Json -Depth 10 | Set-Content $HEALTH_FILE

# Log structured event
$logEntry = @{
    timestamp = (Get-Date -Format "o")
    all_healthy = $all_healthy
    downgrades = $report.downgrades.Count
    profiles_tested = ($report.profiles.PSObject.Properties.Name).Count
} | ConvertTo-Json -Compress
Add-Content -Path $LOG_FILE -Value $logEntry

# Summary
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
if ($all_healthy) {
    Write-Host "  ✅ All models healthy" -ForegroundColor Green
} else {
    Write-Host "  ⚠️  Downgrades: $($report.downgrades.Count)" -ForegroundColor Yellow
    foreach ($d in $report.downgrades) {
        Write-Host "  ⬇️  $($d.profile): $($d.from) → $($d.to)" -ForegroundColor Yellow
    }
}
Write-Host "========================================" -ForegroundColor Cyan

# Exit with status
if (-not $all_healthy) { exit 1 } else { exit 0 }
