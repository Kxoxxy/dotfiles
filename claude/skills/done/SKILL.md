---
name: done
description: 작업을 마무리한다: 성격별 커밋 → 지금 브랜치 push → (확인 후) main에 머지·push. "커밋 푸시", "마무리", "main까지 올려" 같은 요청일 때.
argument-hint: "[main까지]"
---

`stage` 스킬과 짝. 브랜치 규칙은 **지금 브랜치 → main** 하나다.

## 단계

1. **상황 파악**: `git fetch -q`, 현재 브랜치, `git status --porcelain`, 기본 브랜치(찾는 법은 `stage` 스킬 2단계).
2. **커밋 대상 고르기**: 바뀐 파일 전부가 후보다. 그중 아래는 빼고, 뺀 파일은 보고에 적는다.
   - 비밀: `.env*`(단 `.env.example`은 포함), `*.pem`, `*.key`, 인증 정보 파일
   - 기계 전용 설정: `.claude/settings.local.json`, `.serena/`의 캐시 (`.serena/project.yml`과 `.serena/memories/`는 커밋한다)
3. **성격별 커밋**: 한 가지 목적끼리 묶어 여러 커밋으로 나눈다. 메시지는 `git log -5`의 말투를 따르고 "무엇을: 왜"를 담는다. 커밋할 게 없으면 이 단계는 건너뛴다.
4. **지금 브랜치 push**: `git push` (upstream이 없으면 `-u origin <브랜치>`). 원격이 앞서서 거부되면 `git pull --ff-only` 후 다시 push. 갈라져 있으면 멈추고 보고한다.
5. **main에 올릴지 정하기**:
   - 지금 브랜치가 기본 브랜치면 여기서 끝.
   - 요청에 "main까지" / "메인까지" / 인자 `main까지`가 있으면 바로 6단계.
   - 그 밖에는 "main에 올릴까요? (main은 운영 배포일 수 있음)" 하고 묻고, 답을 기다린다.
6. **main 머지·push**: 기본 브랜치로 `git switch` → `git pull --ff-only` → `git merge --no-ff <브랜치> -m "<브랜치 요약> merge: <한 줄 내용>"` → `git push`.
   - 충돌하면 `git merge --abort`, 원래 브랜치로 돌아가 충돌 파일 목록을 보고하고 멈춘다. 대신 고치지 않는다.
7. **정리**: 작업 브랜치는 지우지 않는다. 머지했으면 기본 브랜치에 머문다 (다음 작업은 `stage`가 여기서 딴다).

## 완료 기준 (보고할 때 한 줄씩)
- push한 브랜치마다 `git rev-parse <브랜치>` = `git rev-parse origin/<브랜치>`
- `git status --porcelain`에 2단계에서 뺀 파일만 남음
- 만든 커밋 목록(해시 + 제목), 뺀 파일 목록

## 예외
- 예전 방식의 `dev`에서 부르면 dev도 "지금 브랜치"로 보고 같은 규칙(dev → main)을 따른다.
- 원격이 없는 저장소: 커밋까지만 하고 그 사실을 보고한다.
