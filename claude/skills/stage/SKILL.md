---
name: stage
description: 새 작업을 기본 브랜치(main)에서 `stage/번호-이름` 브랜치로 시작한다. "작업 시작", "새 단계", "브랜치 따고 시작" 같은 요청일 때.
argument-hint: "[작업 이름]"
---

개인 프로젝트의 브랜치 규칙: **`stage/N-이름` → main**. dev 같은 중간 브랜치는 거치지 않는다 (2026-12-11 결정). 마무리는 `done` 스킬.

## 단계

1. **작업 트리 확인**: `git status --porcelain`이 비어 있어야 한다. 바뀐 파일이 있으면 목록을 보여주고 멈춘 뒤, `done`으로 먼저 마무리할지 묻는다.
2. **기본 브랜치 찾기**: `git fetch -q`, 그다음 `git symbolic-ref --short refs/remotes/origin/HEAD`로 찾는다 (`origin/` 제외). 안 나오면 `main`, 그것도 없으면 `master`.
3. **기본 브랜치 최신화**: 기본 브랜치로 `git switch` 후 `git pull --ff-only`. 실패하면 멈추고 이유를 보고한다.
4. **번호 정하기**: 로컬·원격 `stage/*` 이름에서 숫자를 뽑아 가장 큰 값 + 1. 하나도 없으면 1.
5. **이름 정하기**: 인자가 있으면 그것을, 없으면 지금 하려는 작업을 영어 kebab-case 2~4단어로 (예: `stage/18-search-filter`).
6. **만들고 올리기**: `git switch -c stage/N-이름` 후 `git push -u origin stage/N-이름`. 원격이 없는 저장소면 push는 건너뛴다.

## 완료 기준
- 현재 브랜치가 새 `stage/N-이름`이고, 원격이 있으면 upstream이 그 브랜치다 (`git rev-parse --abbrev-ref @{u}`).
- 보고는 한 줄: `stage/N-이름 (main 기준 <짧은 해시>)에서 시작`.

## 예외
- 예전 방식의 `dev` 브랜치가 남아 있어도 main에서 딴다. dev는 건드리지 않는다.
