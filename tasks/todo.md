# dotfiles 할 일

목표: AI 코딩 에이전트를 안전하게 도입·운영한 기록으로 키운다 (규칙 · 보안 · 검증 · 효과 측정).

## 다음에 할 것
- [ ] `/stage`·`/done` 실제 프로젝트에서 첫 사용 → 어긋난 점은 각 스킬 폴더 `notes.md`에 기록 (날짜 · 문제 · 고친 것)
- [ ] 스킬 후보: 작업 마무리 시 docs 반영(기록 13회) + 세션 시작 시 상태 파악·다음 할 일(8회) → 짝으로 하나 또는 둘
- [ ] 스킬 후보(보류): 새 프로젝트 셋업(CLAUDE.md · docs/ · .gitignore). 한 번 더 반복되면 만든다

## 로드맵
- [x] 1. 내 것 만들기: 첫 스킬 `/stage`·`/done` (2026-12-11)
- [ ] 2. 효과 측정: 세션 기록 집계(세션 수, 교훈→규칙 수, 스킬 사용 횟수)를 README에 실측값으로
- [ ] 3. 안전 운영: serena 버전 고정 여부 결정, 외부 도구 업데이트 검토 절차, 권한 정책 이유 문서화, CI 확대
- [ ] 4. 결정 기록: `docs/decisions/`에 넣고 뺀 이유
- [ ] 5. 팀 확장: 팀 프로젝트용 `.claude/` 묶음 + 도입 가이드
- [ ] 6. 알리기: 단계마다 짧은 글

## 정리할 것 (dotfiles 밖)
- [ ] 예전 이력이 남은 dotfiles 복사본 3곳: WSL `~/dotfiles`, Windows `audit\dotfiles`, `Documents\Project\dotfiles` → 삭제 또는 `git fetch && git reset --hard origin/main`
- [ ] 옛 dev 브랜치(unkxoxxy, knotty, kxoxxy-dex): stage → main 방식으로 넘어가면서 정리할지 결정

## 기록
- 2026-12-11: 세션 기록 2,247건 분석 → 최다 반복은 "커밋 → 머지 → 푸시" 지시(37회, 3개 프로젝트). 브랜치 규칙을 `stage/N → main`으로 고정
