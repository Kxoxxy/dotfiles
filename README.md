# dotfiles — Claude Code 공통 설정

> **Claude Code 전용.** 어느 기계에서든 Claude Code를 같은 규칙·권한·도구로 쓰기 위한 설정 저장소.
> 수정 없이 그대로 설치해도 바로 동작하는 완성된 기본값이다.

## 왜 이렇게 만들었나
- **기계마다 설정이 달라지는 문제**: WSL과 Windows 여러 곳에서 Claude Code를 쓴다. 기계마다 손으로 맞추지 않도록 설정을 한 저장소에 두고 링크로 연결했다. 세션을 시작할 때마다 자동으로 `pull`하니 손댈 일이 없다.
- **도구는 적게, 이유는 남긴다**: 에이전트 도구 6개를 조사해 2개만 넣었다. 기존 규칙과 겹치거나 충돌하는 4개는 뺐고, 뺀 이유는 `plugins.txt`에 적어 두었다.
- **에이전트가 같은 말을 반복하는 문제**: 공개하고 나니 에이전트가 "예시니까 바꾸세요"를 계속 권했다. 저장소 `CLAUDE.md`에 "이 값은 완성된 기본값"이라고 적어 막았다.
- **같은 실수는 규칙으로 막는다**: 에이전트가 실수하면 원인이 된 단계를 짚고, `tasks/lessons.md`에 다음부터 지킬 규칙으로 남긴다.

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

## 들어 있는 것
- **전역 규칙(`CLAUDE.md`)**: 계획 먼저, 검증 증거 없이 완료 금지, 단순함 우선, 실수하면 교훈 기록, 반복 작업은 스킬로
- **권한(`settings.json`)**: 읽기 전용 git 명령 허용, `.env`·키 파일 읽기 금지
- **자동 동기화**: 세션 시작 시 이 저장소를 `git pull` ([아래](#다른-기계와-맞추기))
- **내 스킬**: `/stage`(main에서 `stage/번호-이름` 브랜치로 작업 시작), `/done`(성격별 커밋 → push → 확인 후 main 머지). "작업 시작", "커밋 푸시"라고 말해도 켜진다

### 외부 도구 (총 4개: MCP 2 + 플러그인 2)
setup이 모두 **user 범위**로 설치한다 → 모든 프로젝트에서 켜짐.

| 종류 | 이름 | 하는 일 | 필요한 것 | 업데이트 |
|---|---|---|---|---|
| MCP | [serena](https://github.com/oraios/serena) | 코드를 함수·클래스 단위로 찾고 고침 (파일 통째로 안 읽어 토큰 절약) | [uv](https://docs.astral.sh/uv/) (없으면 건너뜀) | 버전 고정 없음: 실행 때 GitHub 최신 코드를 받을 수 있음 |
| MCP | [context7](https://github.com/upstash/context7) | 라이브러리 최신 문서 조회 | 없음 (API 키는 [선택](#context7-api-키-선택)) | 원격 서비스라 항상 최신 |
| 플러그인 | [mattpocock/skills](https://github.com/mattpocock/skills) | 엔지니어링 스킬 모음 (`/grill-me`, `/tdd`, `/handoff` 등). 부를 때만 동작 | 없음 | 공식 마켓, 자동 |
| 플러그인 | [ponytail](https://github.com/DietrichGebert/ponytail) | "필요한 코드만" 상시 규칙 + `/ponytail-review`·`/ponytail-audit`. 끄기: `/ponytail off` | 없음 | 제3자 마켓, `settings.json`의 `autoUpdate`로 자동 |

모두 외부(개인·회사) 저장소의 코드라 업데이트가 검토 없이 들어온다. 검토했지만 넣지 않은 것과 이유는 `claude/plugins.txt` 아래쪽 주석에 있다.

## 설치
필요한 것: [Claude Code](https://docs.claude.com/en/docs/claude-code), git. serena를 쓰려면 [uv](https://docs.astral.sh/uv/)도.

**fork 해서 쓴다** (그냥 clone하지 말 것). 세션 시작마다 자동 pull을 하므로, 남의 저장소를 clone하면 그 사람이 push한 설정(권한·훅 포함)이 내 기계에 그대로 들어온다. fork하면 내 설정은 내가 관리한다.

```bash
gh repo fork Kxoxxy/dotfiles --clone   # 또는 GitHub에서 Fork 후 내 저장소를 clone
cd dotfiles

./setup.sh                                              # mac / linux
powershell -ExecutionPolicy Bypass -File .\setup.ps1    # windows
```
- 다시 실행해도 안전 (이미 된 건 건너뜀)
- 기존 `~/.claude`의 같은 이름 파일은 `~/.claude/backup-날짜/`로 옮긴 뒤 연결
- 일부가 실패해도 나머지는 계속 진행하고 마지막에 요약

### Context7 API 키 (선택)
없어도 동작한다. 키는 저장소에 넣지 않고 환경변수로 넣은 뒤 setup 실행:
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

## 바꿔 쓰고 싶을 때 (선택)
바꾸지 않아도 된다. 바꾸고 싶은 것만:
- 규칙: `claude/CLAUDE.md`
- 권한·훅: `claude/settings.json`
- 플러그인: `claude/plugins.txt` (한 줄에 하나, 공식 외 마켓은 `marketplace 소유자/저장소` 줄 먼저)
- 내 스킬·커맨드·에이전트: `claude/skills/`, `claude/commands/`, `claude/agents/`
- 남의 스킬을 복사해 고쳐 쓸 때는 원본 `LICENSE`(저작권 표시)를 같이 둔다

플러그인을 설치하면 Claude Code가 `settings.json`의 `enabledPlugins`·`extraKnownMarketplaces`를 고친다. 함께 커밋하면 된다.

## 주의
- `~/.claude.json`은 올리지 않는다 (로그인·기계별 정보 포함 가능)
- `settings.json`에 토큰·키·개인 경로 넣지 않기. 프로젝트별 개인 설정은 그 프로젝트의 `.claude/settings.local.json`에 둔다 (홈 폴더용 local 파일은 없다)
- auto mode를 쓰면 Claude Code가 `settings.json`에 `autoMode`(프로젝트 배포 대상·비밀값 이름 등)를 써넣을 수 있다. `autoMode`는 이 파일에서만 읽혀서 다른 곳으로 옮길 수 없으니, 커밋하지 말고 버리거나 범용 규칙만 남긴다 (CI가 막는다)
- 링크된 상태에서 Claude Code가 권한 "항상 허용" 등을 저장하면 이 저장소의 `settings.json`이 바뀐다 → `git diff`로 확인 후 커밋할지 결정
- 웹/클라우드 세션에는 홈 폴더 설정이 적용되지 않는다. 그쪽은 각 프로젝트 저장소의 `CLAUDE.md`, `.claude/settings.json`이 담당
- 공개 fork라면 커밋 이메일이 공개된다. 숨기려면 GitHub noreply 주소를 쓴다: `git config user.email "<id>+<login>@users.noreply.github.com"`

## License
[MIT](LICENSE)
