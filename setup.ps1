# Claude Code 공통 설정 설치 — Windows PowerShell
#   실행: powershell -ExecutionPolicy Bypass -File .\setup.ps1
# 연결 방식: 심볼릭 링크 → (폴더) 정션 → 복사 순으로 시도
# 다시 실행해도 안전함

$ErrorActionPreference = "Continue"

$DotfilesDir = $PSScriptRoot
$SrcDir      = Join-Path $DotfilesDir "claude"
$ClaudeDir   = Join-Path $HOME ".claude"
$BackupDir   = Join-Path $ClaudeDir ("backup-" + (Get-Date -Format yyyyMMddHHmmss))
$LinkItems   = @("CLAUDE.md", "settings.json", "commands", "agents", "skills")
$Failed      = New-Object System.Collections.Generic.List[string]

function Ok($m)   { Write-Host "[OK]   $m" -ForegroundColor Green }
function Skip($m) { Write-Host "[SKIP] $m" -ForegroundColor DarkGray }
function Warn($m) { Write-Host "[WARN] $m" -ForegroundColor Yellow; $script:Failed.Add($m) }

function Get-LinkTarget($path) {
    $i = Get-Item $path -Force -ErrorAction SilentlyContinue
    if ($i -and $i.LinkType) { return ($i.Target | Select-Object -First 1) }
    return $null
}

# ---------- 1) ~/.claude 에 설정 연결 ----------
Write-Host "== 1) 설정 파일 연결 =="
New-Item -ItemType Directory -Force -Path $ClaudeDir | Out-Null

foreach ($item in $LinkItems) {
    $src = Join-Path $SrcDir $item
    $dst = Join-Path $ClaudeDir $item
    if (-not (Test-Path $src)) { Skip "${item}: 저장소에 없음"; continue }

    $target = Get-LinkTarget $dst
    if ($target -and ((Resolve-Path $target -ErrorAction SilentlyContinue).Path -eq (Resolve-Path $src).Path)) {
        Skip "${item}: 이미 연결됨"; continue
    }
    if (Test-Path $dst) {
        New-Item -ItemType Directory -Force -Path $BackupDir | Out-Null
        Move-Item $dst $BackupDir -Force
        Write-Host "기존 $item → $BackupDir"
    }

    $isDir = (Get-Item $src).PSIsContainer
    $linked = $false
    try {
        New-Item -ItemType SymbolicLink -Path $dst -Target $src -ErrorAction Stop | Out-Null
        Ok "$item → 심볼릭 링크"; $linked = $true
    } catch {
        if ($isDir) {
            try {
                New-Item -ItemType Junction -Path $dst -Target $src -ErrorAction Stop | Out-Null
                Ok "$item → 정션"; $linked = $true
            } catch { }
        }
    }
    if (-not $linked) {
        Copy-Item $src $dst -Recurse -Force
        Warn "${item}: 링크 권한이 없어 복사함 (개발자 모드 켜면 링크 가능 / 저장소 수정 후 다시 실행 필요)"
    }
}

# ---------- 2) claude CLI 필요한 단계 ----------
if (-not (Get-Command claude -ErrorAction SilentlyContinue)) {
    Warn "claude CLI가 없어서 MCP·플러그인 단계는 건너뜀 (설치 후 다시 실행)"
} else {
    Write-Host "== 2) MCP 서버 (user 범위) =="
    function Add-Mcp([string]$Name, [string[]]$McpArgs) {
        claude mcp get $Name *> $null
        if ($LASTEXITCODE -eq 0) { Skip "${Name}: 이미 등록됨"; return }
        claude mcp add -s user @McpArgs *> $null
        if ($LASTEXITCODE -eq 0) { Ok "$Name 등록" }
        else { Warn "$Name 등록 실패 (claude mcp add -s user $($McpArgs -join ' ') 로 직접 시도해봐)" }
    }

    if (Get-Command uvx -ErrorAction SilentlyContinue) {
        Add-Mcp "serena" @("serena", "--", "uvx", "--from", "git+https://github.com/oraios/serena",
            "serena", "start-mcp-server", "--project-from-cwd", "--context", "ide-assistant")
    } else {
        Warn "uvx 없음 → serena 건너뜀 (uv 설치: https://docs.astral.sh/uv/)"
    }

    # Context7: 환경변수 CONTEXT7_API_KEY 가 있으면 헤더로 붙임
    $c7 = @("--transport", "http", "context7", "https://mcp.context7.com/mcp")
    if ($env:CONTEXT7_API_KEY) { $c7 += @("--header", "CONTEXT7_API_KEY: $($env:CONTEXT7_API_KEY)") }
    Add-Mcp "context7" $c7

    Write-Host "== 3) 플러그인 (claude/plugins.txt) =="
    $pluginsFile = Join-Path $SrcDir "plugins.txt"
    $count = 0
    if (Test-Path $pluginsFile) {
        foreach ($raw in Get-Content $pluginsFile) {
            $line = ($raw -replace '#.*$', '').Trim()
            if (-not $line) { continue }
            $count++
            if ($line -like "marketplace *") {
                $repo = $line.Substring(12).Trim()
                claude plugin marketplace add $repo *> $null
                if ($LASTEXITCODE -eq 0) { Ok "마켓플레이스 $repo" } else { Skip "마켓플레이스 ${repo}: 이미 있거나 실패" }
            } else {
                claude plugin install $line *> $null
                if ($LASTEXITCODE -eq 0) { Ok "플러그인 $line" } else { Warn "플러그인 $line 설치 실패(이미 설치됐을 수도)" }
            }
        }
    }
    if ($count -eq 0) { Skip "plugins.txt 비어 있음" }
}

# ---------- 요약 ----------
Write-Host ""
if ($Failed.Count -eq 0) {
    Write-Host "완료. Claude Code에서 /mcp, /plugin 으로 확인해봐." -ForegroundColor Green
} else {
    Write-Host "완료 (확인 필요 $($Failed.Count)건):" -ForegroundColor Yellow
    $Failed | ForEach-Object { Write-Host "   - $_" }
}
