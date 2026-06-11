#!/usr/bin/env pwsh
<#
.SYNOPSIS
    Workflow Runner for OpenClaw — executa workflows definidos em JSON.
.DESCRIPTION
    Lê um workflow.json, executa as fases sequencialmente,
    gera os comandos de sessions_spawn, e salva outputs em workflows/output/.
    Uso: Robin lê este script para estruturar as chamadas de subagentes.
#>

param(
    [Parameter(Mandatory=$true)]
    [string]$WorkflowFile,

    [Parameter(Mandatory=$false)]
    [string]$OutputDir = "C:\Users\renat\.openclaw\workspace\workflows\output",

    [Parameter(Mandatory=$false)]
    [string]$Overrides = "{}"
)

$ErrorActionPreference = "Stop"
$outputDir = $OutputDir
$null = New-Item -ItemType Directory -Path $outputDir -Force
$runId = Get-Date -Format "yyyyMMdd-HHmmss"

Write-Host "🏴‍☠️ Workflow Runner — Bando Orchestrator" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# 1. Load workflow
Write-Host "`n[1/5] Load workflow..." -ForegroundColor Yellow
if (-not (Test-Path $WorkflowFile)) {
    Write-Error "Workflow file not found: $WorkflowFile"
    exit 1
}
$workflow = Get-Content $WorkflowFile -Raw | ConvertFrom-Json
Write-Host "  ✓ Workflow: $($workflow.id) - $($workflow.name)" -ForegroundColor Green
Write-Host "  ✓ Phases: $($workflow.phases.Count)" -ForegroundColor Green

# Apply overrides
if ($Overrides -ne "{}") {
    $overrideObj = $Overrides | ConvertFrom-Json
    $workflow = DeepMerge $workflow $overrideObj
    Write-Host "  ✓ Overrides applied" -ForegroundColor Green
}

# 2. Build phase plan
Write-Host "`n[2/5] Build phase plan..." -ForegroundColor Yellow
$planPath = Join-Path $outputDir "$runId-plan.json"
$workflow | ConvertTo-Json -Depth 10 | Set-Content $planPath
Write-Host "  ✓ Plan saved: $planPath" -ForegroundColor Green

# 3. Generate sessions_spawn commands for each phase
Write-Host "`n[3/5] Generate orchestration commands..." -ForegroundColor Yellow
$commandsPath = Join-Path $outputDir "$runId-commands.json"
$commands = @()

foreach ($phase in $workflow.phases) {
    switch ($phase.pattern) {
        "fan-out-and-synthesize" {
            Write-Host "  ── Phase: $($phase.name) [fan-out-and-synthesize]" -ForegroundColor Magenta
            $i = 0
            foreach ($agent in $phase.agents) {
                $i++
                $commands += @{
                    phase = $phase.name
                    step = "agent-$i"
                    action = "sessions_spawn"
                    params = @{
                        task = $agent.task
                        taskName = "$($workflow.id)-$($phase.name)-$i"
                    }
                }
            }
            if ($phase.synthesize) {
                $commands += @{
                    phase = $phase.name
                    step = "synthesize"
                    action = "synthesize"
                    params = @{
                        instruction = $phase.synthesizeInstruction
                    }
                }
            }
        }
        "adversarial-verification" {
            Write-Host "  ── Phase: $($phase.name) [adversarial-verification]" -ForegroundColor Magenta
            $commands += @{
                phase = $phase.name
                step = "producer"
                action = "sessions_spawn"
                params = @{
                    task = ($phase.producer).task
                    taskName = "$($workflow.id)-$($phase.name)-producer"
                }
            }
            $commands += @{
                phase = $phase.name
                step = "reviewer"
                action = "sessions_spawn"
                params = @{
                    task = ($phase.reviewer).task
                    taskName = "$($workflow.id)-$($phase.name)-reviewer"
                }
            }
        }
        "classify-and-act" {
            Write-Host "  ── Phase: $($phase.name) [classify-and-act]" -ForegroundColor Magenta
            $commands += @{
                phase = $phase.name
                step = "classifier"
                action = "sessions_spawn"
                params = @{
                    task = ($phase.classifier).task
                    taskName = "$($workflow.id)-$($phase.name)-classifier"
                }
            }
        }
        "tournament" {
            Write-Host "  ── Phase: $($phase.name) [tournament]" -ForegroundColor Magenta
            $i = 0
            foreach ($contestant in $phase.contestants) {
                $i++
                $commands += @{
                    phase = $phase.name
                    step = "contestant-$i"
                    action = "sessions_spawn"
                    params = @{
                        task = $contestant.task
                        taskName = "$($workflow.id)-$($phase.name)-contestant-$i"
                    }
                }
            }
        }
        "loop-until-done" {
            Write-Host "  ── Phase: $($phase.name) [loop-until-done]" -ForegroundColor Magenta
            $commands += @{
                phase = $phase.name
                step = "loop-agent"
                action = "sessions_spawn"
                params = @{
                    task = $phase.agent_task
                    taskName = "$($workflow.id)-$($phase.name)-loop"
                }
            }
        }
        "generate-and-filter" {
            Write-Host "  ── Phase: $($phase.name) [generate-and-filter]" -ForegroundColor Magenta
            for ($i = 1; $i -le $phase.agents_per_run; $i++) {
                $commands += @{
                    phase = $phase.name
                    step = "generator-$i"
                    action = "sessions_spawn"
                    params = @{
                        task = ($phase.generator).task
                        taskName = "$($workflow.id)-$($phase.name)-gen-$i"
                    }
                }
            }
        }
        default {
            Write-Warning "Unknown pattern: $($phase.pattern)"
        }
    }
}

$commands | ConvertTo-Json -Depth 10 | Set-Content $commandsPath
Write-Host "  ✓ Commands generated: $commandsPath" -ForegroundColor Green

# 4. Save execution log
Write-Host "`n[4/5] Save context for execution..." -ForegroundColor Yellow
$contextPath = Join-Path $outputDir "$runId-context.json"
$context = @{
    runId = $runId
    workflow = $workflow
    workflowFile = $WorkflowFile
    phases = $workflow.phases.Count
    commands = $commands.Count
    startedAt = (Get-Date -Format "o")
    OutputDir = $outputDir
}
$context | ConvertTo-Json -Depth 10 | Set-Content $contextPath
Write-Host "  ✓ Context saved" -ForegroundColor Green

# 5. Summary
Write-Host "`n[5/5] Workflow ready for execution!" -ForegroundColor Yellow
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Workflow : $($workflow.id)" -ForegroundColor White
Write-Host "  Name     : $($workflow.name)" -ForegroundColor White
Write-Host "  Phases   : $($workflow.phases.Count)" -ForegroundColor White
Write-Host "  Agents   : $($commands.Count)" -ForegroundColor White
Write-Host "  Run ID   : $runId" -ForegroundColor White
Write-Host "  Output   : $outputDir" -ForegroundColor White
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Next step: Robin reads $commandsPath and executes sessions_spawn for each command" -ForegroundColor Gray
Write-Host ""
Write-Host "commands:" -ForegroundColor Green
foreach ($cmd in $commands) {
    $actionEmoji = if ($cmd.action -eq "sessions_spawn") { "🚀" } else { "🔗" }
    Write-Host "  $actionEmoji [$($cmd.phase)] $($cmd.step): $($cmd.action)" -ForegroundColor Gray
}
