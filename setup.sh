#!/usr/bin/env bash
# Claude Code 공통 설정 설치 — macOS / Linux / Windows(Git Bash·WSL)
# 다시 실행해도 안전함 (이미 된 건 건너뜀)
set -uo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC_DIR="$DOTFILES_DIR/claude"
CLAUDE_DIR="$HOME/.claude"
BACKUP_DIR="$CLAUDE_DIR/backup-$(date +%Y%m%d%H%M%S)"
LINK_ITEMS=(CLAUDE.md settings.json commands agents skills)
FAILED=()

ok()   { echo "✅ $*"; }
skip() { echo "⏭️  $*"; }
warn() { echo "⚠️  $*" >&2; FAILED+=("$*"); }

# Git Bash(MSYS)에서는 진짜 심볼릭 링크를 시도하고, 안 되면 복사로 대체
case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*) IS_WINDOWS_BASH=1; export MSYS=winsymlinks:nativestrict ;;
  *) IS_WINDOWS_BASH=0 ;;
esac

backup() {
  mkdir -p "$BACKUP_DIR"
  mv "$1" "$BACKUP_DIR/"
  echo "📦 기존 $(basename "$1") → $BACKUP_DIR/"
}

# ---------- 1) ~/.claude 에 설정 연결 ----------
echo "== 1) 설정 파일 연결 =="
mkdir -p "$CLAUDE_DIR"
for item in "${LINK_ITEMS[@]}"; do
  src="$SRC_DIR/$item"
  dst="$CLAUDE_DIR/$item"
  [ -e "$src" ] || { skip "$item: 저장소에 없음"; continue; }

  if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
    skip "$item: 이미 연결됨"
    continue
  fi
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    backup "$dst"
  fi

  if ln -s "$src" "$dst" 2>/dev/null && [ -L "$dst" ]; then
    ok "$item → 링크"
  else
    rm -rf "$dst" 2>/dev/null
    cp -R "$src" "$dst"
    warn "$item: 링크 실패해서 복사함 (저장소 수정 후 setup 다시 실행 필요)"
  fi
done

# ---------- 2) claude CLI 필요한 단계 ----------
if ! command -v claude >/dev/null 2>&1; then
  warn "claude CLI가 없어서 MCP·플러그인 단계는 건너뜀 (설치 후 다시 실행)"
else
  echo "== 2) MCP 서버 (user 범위) =="
  add_mcp() {
    local name="$1"; shift
    if claude mcp get "$name" >/dev/null 2>&1; then
      skip "$name: 이미 등록됨"
    elif claude mcp add -s user "$@" >/dev/null 2>&1; then
      ok "$name 등록"
    else
      warn "$name 등록 실패 (claude mcp add -s user $* 로 직접 시도해봐)"
    fi
  }

  if command -v uvx >/dev/null 2>&1; then
    add_mcp serena serena -- uvx --from git+https://github.com/oraios/serena \
      serena start-mcp-server --project-from-cwd --context ide-assistant
  else
    warn "uvx 없음 → serena 건너뜀 (uv 설치: https://docs.astral.sh/uv/)"
  fi

  # Context7: 환경변수 CONTEXT7_API_KEY 가 있으면 헤더로 붙임 (키는 저장소에 넣지 않음)
  if [ -n "${CONTEXT7_API_KEY:-}" ]; then
    add_mcp context7 --transport http context7 https://mcp.context7.com/mcp \
      --header "CONTEXT7_API_KEY: $CONTEXT7_API_KEY"
  else
    add_mcp context7 --transport http context7 https://mcp.context7.com/mcp
  fi

  echo "== 3) 플러그인 (claude/plugins.txt) =="
  PLUGINS_FILE="$SRC_DIR/plugins.txt"
  if [ -f "$PLUGINS_FILE" ]; then
    count=0
    while IFS= read -r line || [ -n "$line" ]; do
      line="${line%%#*}"; line="$(echo "$line" | tr -d '\r' | xargs)"
      [ -z "$line" ] && continue
      count=$((count+1))
      if [[ "$line" == marketplace\ * ]]; then
        repo="${line#marketplace }"
        claude plugin marketplace add "$repo" >/dev/null 2>&1 \
          && ok "마켓플레이스 $repo" || skip "마켓플레이스 $repo: 이미 있거나 실패"
      else
        claude plugin install "$line" >/dev/null 2>&1 \
          && ok "플러그인 $line" || warn "플러그인 $line 설치 실패(이미 설치됐을 수도)"
      fi
    done < "$PLUGINS_FILE"
    [ "$count" -eq 0 ] && skip "plugins.txt 비어 있음"
  fi
fi

# ---------- 요약 ----------
echo
if [ "${#FAILED[@]}" -eq 0 ]; then
  echo "🎉 완료. Claude Code에서 /mcp, /plugin 으로 확인해봐."
else
  echo "🟡 완료 (확인 필요 ${#FAILED[@]}건):"
  for f in "${FAILED[@]}"; do echo "   - $f"; done
fi
[ "$IS_WINDOWS_BASH" -eq 1 ] && echo "ℹ️  윈도우면 PowerShell용 setup.ps1 도 있어."
exit 0
