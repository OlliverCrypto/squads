#!/usr/bin/env pwsh
<#
.SYNOPSIS
    Setup interativo do Bando — prepara uma máquina nova com OpenClaw + MultiCA
.DESCRIPTION
    Verifica dependências, copia templates, cria estrutura, executa healthcheck.
    Uso: .\setup.ps1 [flags]
    
    Flags:
      -CreateAgents   Cria agentes no MultiCA via API
      -Quick          Apenas verifica deps, não copia arquivos
      -Force          Sobrescreve configurações existentes
#>

param(
    [switch]$CreateAgents,
    [switch]$Quick,
    [switch]$Force
)

$ErrorActionPreference = "Stop"
$ROOT = Split-Path -Parent $PSScriptRoot
$HOSTNAME = hostname
$GREEN = "Green"
$YELLOW = "Yellow"
$RED = "Red"
$GRAY = "Gray"
$CYAN = "Cyan"

Write-Host "🏴‍☠️ Bando Setup — $HOSTNAME" -ForegroundColor $CYAN
Write-Host "========================================" -ForegroundColor $CYAN

$passed = 0
$failed = 0
$warnings = 0

function Check-Step {
    param([string]$Name, [scriptblock]$Block, [string]$FailMsg = "✗ Falhou")
    try {
        $result = & $Block
        if ($result -or ($result -eq $null)) {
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

function Check-Warn {
    param([string]$Name, [string]$Msg)
    Write-Host "  ⚠️  $Name — $Msg" -ForegroundColor $YELLOW
    $script:warnings++
}

# ============================================================
# 1. VERIFICAR DEPENDÊNCIAS
# ============================================================
Write-Host "`n[1/7] Verificando dependências..." -ForegroundColor $YELLOW

Check-Step -Name "Node.js ≥ 18" -Block { 
    $v = node --version 2>$null; 
    if ($v -match "v(\d+)") { [int]$Matches[1] -ge 18 } else { $false }
}

Check-Step -Name "npm ≥ 10" -Block { 
    $v = npm --version 2>$null; 
    if ($v -match "(\d+)") { [int]$Matches[1] -ge 10 } else { $false }
}

Check-Step -Name "PowerShell ≥ 7" -Block { 
    $PSVersionTable.PSVersion.Major -ge 7
}

Check-Step -Name "Git ≥ 2.30" -Block { 
    $v = git --version 2>$null; 
    if ($v -match "(\d+)\.(\d+)") { 
        [int]$Matches[1] -ge 2 -and [int]$Matches[2] -ge 30
    } else { $false }
}

$hasOpenClaw = $null -ne (Get-Command "openclaw" -ErrorAction SilentlyContinue)
Check-Step -Name "OpenClaw instalado" -Block { $hasOpenClaw }

$hasMultiCA = $null -ne (Get-Command "multica" -ErrorAction SilentlyContinue)
if (-not $hasMultiCA) {
    Check-Warn -Name "MultiCA CLI" -Msg "multica não encontrado no PATH. Instale com: npm install -g multica"
}

if ($Quick) {
    Write-Host "`n✅ Quick check: $passed OK, $failed falhas, $warnings avisos" -ForegroundColor $CYAN
    exit ($failed -gt 0 ? 1 : 0)
}

# ============================================================
# 2. VERIFICAR SERVIÇOS
# ============================================================
Write-Host "`n[2/7] Verificando serviços..." -ForegroundColor $YELLOW

Check-Step -Name "MultiCA API (porta 8080)" -Block {
    try { 
        $r = Invoke-WebRequest -Uri "http://localhost:8080/api/health" -TimeoutSec 3 -UseBasicParsing
        $r.StatusCode -eq 200
    } catch { $false }
}

Check-Step -Name "OpenClaw Gateway (porta 18789)" -Block {
    try {
        $r = Invoke-WebRequest -Uri "http://localhost:18789/health" -TimeoutSec 3 -UseBasicParsing
        $r.StatusCode -eq 200
    } catch { $false }
}

# ============================================================
# 3. CRIAR ESTRUTURA
# ============================================================
Write-Host "`n[3/7] Criando estrutura de pastas..." -ForegroundColor $YELLOW

$dirs = @(
    "workflows\output",
    "workflows\multica",
    "workflows\examples",
    "infra",
    "tutorials",
    "docs",
    "crew\agents\souls",
    "crew\agents\health-squad",
    "crew\agents\quant-team",
    "crew\agents\software-team",
    "crew\agents\marketing-team",
    "crew\agents\biohacking-team",
    "crew\skills\local",
    "crew\findings",
    "crew\knowledge",
    "crew\scripts\political_trades",
    "crew\tasks",
    "crew\data\political_trades"
)

foreach ($dir in $dirs) {
    $path = Join-Path $ROOT $dir
    if (-not (Test-Path $path)) {
        New-Item -ItemType Directory -Path $path -Force | Out-Null
        Write-Host "  📁 $dir" -ForegroundColor $GRAY
    } else {
        Write-Host "  📁 $dir (já existe)" -ForegroundColor $GRAY
    }
}

# ============================================================
# 4. COPIAR TEMPLATES
# ============================================================
Write-Host "`n[4/7] Configurando templates..." -ForegroundColor $YELLOW

$templatePath = Join-Path $ROOT "infra\openclaw.json.template"
$targetPath = Join-Path $ROOT "openclaw.json"
$envPath = Join-Path $ROOT ".env"

# openclaw.json template
if (-not (Test-Path $templatePath)) {
    @"
{
  "meta": {
    "lastTouchedVersion": "2026.6.1"
  },
  "agents": {
    "defaults": {
      "model": {
        "primary": "opencode/deepseek-v4-flash-free",
        "fallbacks": [
          "openrouter/qwen/qwen3-coder:free",
          "openrouter/deepseek/deepseek-chat:free"
        ]
      },
      "workspace": "<WORKSPACE_PATH>"
    }
  },
  "channels": {
    "telegram": {
      "enabled": true,
      "dmPolicy": "allowlist",
      "botToken": "<TELEGRAM_BOT_TOKEN>",
      "allowFrom": ["<SEU_TELEGRAM_ID>"],
      "groupPolicy": "open"
    }
  },
  "gateway": {
    "port": 18789,
    "mode": "local",
    "bind": "loopback"
  },
  "tools": {
    "web": {
      "search": {
        "enabled": true,
        "provider": "tavily"
      }
    }
  }
}
"@ | Set-Content $templatePath -Encoding UTF8
    Write-Host "  📝 Template openclaw.json criado" -ForegroundColor $GRAY
}

if (-not (Test-Path $targetPath) -or $Force) {
    Copy-Item $templatePath $targetPath -Force
    Write-Host "  📄 openclaw.json configurado (EDITAR CHAVES!)" -ForegroundColor $YELLOW
} else {
    Write-Host "  📄 openclaw.json já existe (use -Force para sobrescrever)" -ForegroundColor $GRAY
}

# .env template
if (-not (Test-Path $envPath) -or $Force) {
    @"
# ===== BANDO ENV =====
# Preencha com suas chaves — NUNCA commitar este arquivo
OPENCODE_API_KEY=coloque_sua_chave_aqui
TAVILY_API_KEY=coloque_sua_chave_aqui
TELEGRAM_BOT_TOKEN=coloque_SUA_CHAVE_AQUI
TELEGRAM_ALLOW_FROM=SEU_ID
MULTICA_TOKEN=SUA_CHAVE_AQUI
MULTICA_WS=SEU_WS_ID
"@ | Set-Content $envPath -Encoding UTF8
    Write-Host "  📄 .env criado (EDITAR CHAVES!)" -ForegroundColor $YELLOW
} else {
    Write-Host "  📄 .env já existe" -ForegroundColor $GRAY
}

# ============================================================
# 5. CONFIGURAR GIT
# ============================================================
Write-Host "`n[5/7] Configurando segurança Git..." -ForegroundColor $YELLOW

if (-not (Test-Path (Join-Path $ROOT ".git"))) {
    try {
        git init | Out-Null
        Write-Host "  ✅ Repositório Git iniciado" -ForegroundColor $GREEN
    } catch {
        Check-Warn -Name "Git init" "Não foi possível iniciar git: $_"
    }
}

# .gitignore verification
$gitignorePath = Join-Path $ROOT ".gitignore"
if (-not (Test-Path $gitignorePath)) {
    @"
.env
openclaw.json
*.log
node_modules/
data/
workflows/output/
.DS_Store
"@ | Set-Content $gitignorePath -Encoding UTF8
    Write-Host "  📝 .gitignore criado" -ForegroundColor $GRAY
} else {
    Write-Host "  📝 .gitignore já existe" -ForegroundColor $GRAY
}

# Pre-commit hook para prevenir vazamento de credenciais
$hookDir = Join-Path $ROOT ".git\hooks"
$hookPath = Join-Path $hookDir "pre-commit"
if (Test-Path $hookDir) {
    @'
#!/usr/bin/env pwsh
# Pre-commit hook: bloqueia commit de arquivos com credenciais
$patterns = @(
    'api[_-]?key\s*[:=]+\s*["\x27]?[A-Za-z0-9_\-]{20,}',
    'bot[_-]?token\s*[:=]+\s*["\x27]?[0-9]{5,}:[A-Za-z0-9_\-]{20,}',
    'sk-[A-Za-z0-9]{20,}',
    'nvapi-[A-Za-z0-9\-]{20,}',
    'mul_[A-Za-z0-9]{20,}'
)

$issues = @()
git diff --cached --name-only | ForEach-Object {
    $content = git show ":$_" 2>$null
    if ($content) {
        foreach ($pattern in $patterns) {
            if ($content -match $pattern) {
                $issues += "$_ contém possível credencial"
                break
            }
        }
    }
}

if ($issues.Count -gt 0) {
    Write-Host "❌ BLOQUEADO: Credenciais encontradas no staged:" -ForegroundColor Red
    $issues | ForEach-Object { Write-Host "  - $_" -ForegroundColor Red }
    Write-Host "`nRemova as credenciais ou adicione ao .gitignore antes de commitar." -ForegroundColor Yellow
    exit 1
}
'@ | Set-Content $hookPath -Encoding UTF8
    Write-Host "  🔒 Pre-commit hook configurado (previne vazamento de credenciais)" -ForegroundColor $GREEN
}

# ============================================================
# 6. AGENTES (opcional)
# ============================================================
if ($CreateAgents) {
    Write-Host "`n[6/7] Criando agentes no MultiCA..." -ForegroundColor $YELLOW
    
    $token = $env:MULTICA_TOKEN
    $ws = $env:MULTICA_WS
    $baseUrl = "http://localhost:8080"
    
    if (-not $token -or -not $ws) {
        Check-Warn -Name "Agentes MultiCA" "MULTICA_TOKEN ou MULTICA_WS não configurados. Configure no .env"
    } else {
        $headers = @{ "Authorization" = "Bearer $token" }
        
        $agents = @(
            @{ name = "Robin"; description = "CEO / Orquestradora do Bando" }
            @{ name = "Dr. Chopper"; description = "Health Squad Supervisor" }
            @{ name = "Stormer"; description = "Finance Agent + QuantMind Team" }
            @{ name = "Cronos"; description = "Scheduler / Agenda Manager" }
            @{ name = "Meta Agent"; description = "Auto-improvement Agent" }
        )
        
        foreach ($agent in $agents) {
            try {
                $body = $agent | ConvertTo-Json
                $r = Invoke-RestMethod -Uri "$baseUrl/api/agents" -Method Post `
                    -Headers $headers -Body $body -ContentType "application/json"
                Write-Host "  ✅ $($agent.name) criado (ID: $($r.id))" -ForegroundColor $GREEN
            } catch {
                Check-Warn -Name "$($agent.name)" "Erro ao criar: $_"
            }
        }
    }
} else {
    Write-Host "`n[6/7] Agentes — SKIP (use -CreateAgents para criar)" -ForegroundColor $GRAY
}

# ============================================================
# 7. RESUMO FINAL
# ============================================================
Write-Host "`n[7/7] Resumo Final" -ForegroundColor $YELLOW
Write-Host "========================================" -ForegroundColor $CYAN
Write-Host "  ✅ Passou: $passed" -ForegroundColor $GREEN
if ($failed -gt 0) { Write-Host "  ❌ Falhou: $failed" -ForegroundColor $RED } else { Write-Host "  ✅ Falhou: 0" -ForegroundColor $GREEN }
if ($warnings -gt 0) { Write-Host "  ⚠️  Avisos: $warnings" -ForegroundColor $YELLOW }
Write-Host "========================================" -ForegroundColor $CYAN

if ($failed -gt 0) {
    Write-Host "`n⚠️  Algumas verificações falharam. Resolva os problemas acima e execute novamente." -ForegroundColor $YELLOW
    Write-Host "  Tutorial completo: tutorials\REPLICATION.md" -ForegroundColor $GRAY
    Write-Host "  Solução de problemas: Secção 9 do tutorial" -ForegroundColor $GRAY
    exit 1
} else {
    Write-Host "`n🎉 Setup concluído! Próximos passos:" -ForegroundColor $GREEN
    Write-Host "  1. Edite .env com suas chaves" -ForegroundColor $GRAY
    Write-Host "  2. Edite openclaw.json com suas configurações" -ForegroundColor $GRAY
    Write-Host "  3. Execute .\infra\healthcheck.ps1 para validar tudo" -ForegroundColor $GRAY
    Write-Host "  4. git add . && git commit -m 'feat: initial setup'" -ForegroundColor $GRAY
}
