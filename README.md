# dotfiles — Claude Code 공통 설정

어느 기계에서든 Claude Code를 같은 규칙·권한·도구로 쓰기 위한 저장소.

## 구성
```
claude/
  CLAUDE.md       → ~/.claude/CLAUDE.md      전역 행동 규칙
  settings.json   → ~/.claude/settings.json  권한·훅·환경 (비밀값 금지)
  commands/       → ~/.claude/commands/      내 슬래시 커맨드
  agents/         → ~/.claude/agents/        내 서브에이전트
  skills/         → ~/.claude/skills/        내 스킬
  plugins.txt     설치할 플러그인 목록 (setup이 읽음)
setup.sh          macOS / Linux / Git Bash
setup.ps1         Windows PowerShell
```
MCP 서버(serena, context7)는 스크립트가 **user 범위**로 등록한다 (모든 프로젝트에서 사용).

## 플러그인
`claude/plugins.txt`에 적힌 것을 setup이 설치한다. 지금 들어 있는 것:

| 플러그인 | 하는 일 | 업데이트 |
|---|---|---|
| [mattpocock/skills](https://github.com/mattpocock/skills) | 엔지니어링 스킬 모음 (`/grill-me`, `/tdd`, `/handoff` 등). 부를 때만 동작 | 공식 마켓, 자동 |
| [ponytail](https://github.com/DietrichGebert/ponytail) | "필요한 코드만" 상시 규칙 + `/ponytail-review`·`/ponytail-audit`. 끄기: `/ponytail off` | `settings.json`의 `autoUpdate`로 자동 |

검토했지만 넣지 않은 것과 이유는 `plugins.txt` 아래쪽 주석에 있다.
- 플러그인을 설치하면 Claude Code가 `settings.json`의 `enabledPlugins`·`extraKnownMarketplaces`를 고친다. 이 저장소에 함께 커밋한다
- 남의 스킬을 이 저장소로 복사해 고쳐 쓰고 싶으면 `claude/skills/`에 넣고, 원본 `LICENSE`(저작권 표시)를 같이 둔다 (전부 MIT)

## 설치
```bash
git clone https://github.com/JiSeungRyul/dotfiles.git   # 위치는 자유
cd dotfiles

./setup.sh                                              # mac / linux
powershell -ExecutionPolicy Bypass -File .\setup.ps1    # windows
```
- 다시 실행해도 안전 (이미 된 건 건너뜀)
- 기존 `~/.claude`의 같은 이름 파일은 `~/.claude/backup-날짜/`로 옮긴 뒤 연결
- 일부가 실패해도 나머지는 계속 진행하고 마지막에 요약

### Context7 API 키 (선택)
키는 저장소에 넣지 않는다. 환경변수로 넣고 setup 실행:
```bash
export CONTEXT7_API_KEY=...          # mac/linux (~/.zshrc 등)
setx CONTEXT7_API_KEY "..."          # windows (새 터미널부터 적용)
```
이미 키 없이 등록됐다면 `claude mcp remove context7 -s user` 후 다시 실행.

## 연결 방식
| OS | 방식 | 저장소 수정 시 |
|---|---|---|
| mac / linux | 심볼릭 링크 | 바로 반영 |
| windows (개발자 모드 ON) | 심볼릭 링크 | 바로 반영 |
| windows (개발자 모드 OFF) | 폴더=정션, 파일=복사 | 파일(CLAUDE.md, settings.json)은 setup 다시 실행 |

## 다른 기계와 맞추기
Claude Code를 시작할 때마다 `SessionStart` 훅이 이 저장소를 `git pull --ff-only`로 조용히 당겨온다 (`settings.json`의 `hooks`).
- 링크된 것(`CLAUDE.md`, `settings.json`, `skills/` 등)은 pull만으로 반영된다
- 네트워크가 없거나, 커밋 안 한 변경과 충돌하면 아무것도 하지 않고 넘어간다 → 그때는 직접 `git pull`
- `CLAUDE.md`가 링크가 아니라 복사된 기계(윈도우 개발자 모드 OFF)에서는 저장소 위치를 못 찾아 동작하지 않는다 → 직접 `git pull` 후 setup
- `plugins.txt`에 새 플러그인이 생겼으면 setup을 한 번 다시 실행:
```bash
cd dotfiles && git pull && ./setup.sh
```
한 기계에서 설정을 바꿨으면 이 저장소에서 커밋·푸시.

## 주의
- `~/.claude.json`은 올리지 않는다 (로그인·기계별 정보 포함 가능)
- `settings.json`에 토큰·키·개인 경로 넣지 않기. 기계별 설정은 `~/.claude/settings.local.json`
- 링크된 상태에서 Claude Code가 권한 "항상 허용" 등을 저장하면 이 저장소의 `settings.json`이 바뀐다 → `git diff`로 확인 후 커밋할지 결정
- 웹/클라우드 세션에는 홈 폴더 설정이 적용되지 않는다. 그쪽은 각 프로젝트 저장소의 `CLAUDE.md`, `.claude/settings.json`이 담당
