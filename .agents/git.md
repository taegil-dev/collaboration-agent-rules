# Git 및 Worktree 규칙

## 권한

총괄만 협업 작업의 브랜치/Worktree 생성, 할당, 통합, main 병합 및 정리를 담당한다. Worker는 할당된 Worktree에서 수정·테스트·commit만 한다. 단독 개발에서는 현재 에이전트가 총괄 책임을 겸한다. 분석에는 Worktree를 만들지 않는다.

## 준비

- git status --short, git worktree list, git branch --list 및 main의 존재와 HEAD를 확인한다. 원격 최신 여부는 확인 가능한 범위에서 기록하며 자동 pull/push하지 않는다.
- main 또는 통합 대상에 미커밋 변경이 있으면 덮어쓰거나 stash하지 말고 사용자에게 확인한다. Git 저장소나 main이 없으면 임의 초기화하지 않는다.
- 작업 단위로 고유한 feature/<session>-<task> 브랜치와 저장소 외부 Worktree를 만든다. 기존 경로/브랜치를 재사용하거나 강제 삭제하지 않는다.
- 예: `git worktree add -b feature/s01-t01 ../worktrees/s01-t01 main` (실제 경로와 이름 확인 후 실행).
- 같은 기능의 복수 작업은 feature/<session>-integration 브랜치와 Worktree를 먼저 만들고 이를 기준으로 작업 브랜치를 생성한다. 의존 작업은 선행 결과가 통합된 뒤 생성 또는 갱신한다.
- Worker에게 원본 규칙 경로, Worktree 절대 경로, 브랜치, 기준 commit, 허용 파일 범위, 테스트, 공유 결과 경로를 전달한다. CLI의 작업 디렉토리와 권한을 확인한다. 규칙이 Worktree에 없으면 원본의 읽기 전용 경로를 사용한다.

## Worker

- 수정 전 `git rev-parse --show-toplevel`, `git branch --show-current`, `git status --short`로 할당과 일치하는지 확인한다. 불일치 시 중단한다.
- 모든 수정/빌드/테스트는 할당 경로에서 실행한다. 다른 Worktree, main, 공용 Git 설정을 수정하지 않는다. 파일 범위 충돌이나 추가 변경 필요 시 총괄에 보고한다.
- 관련 테스트/빌드/린트 및 diff를 검토하고 성공 시 자신의 변경만 stage/commit한다. 실패·미실행은 명시하고 작업을 보존한다. commit hash와 테스트 증거를 보고한다.

## 통합 및 병합

- 총괄은 보고서와 실제 commit/diff/status를 대조하고 Worker가 종료 또는 대기 중인지 확인한다.
- 통합 Worktree에서 의존성 순서대로 병합한다. 충돌은 근거를 확인하고 해결하며 불명확하면 중단한다. 강제 덮어쓰기 금지.
- 최신 로컬 main을 통합 브랜치에 반영하고 전체 테스트를 수행한다. 단일 작업도 동일하게 최신 main 반영 후 검증한다.
- main이 체크아웃된 Worktree가 깨끗하고 HEAD가 검증 기준과 일치하는지 재확인한다. `git merge --ff-only <검증된 브랜치>`로 병합한다. 실패하면 통합 단계로 돌아간다. 동시 총괄 간 병합은 직렬화하며 안전하게 조율할 수 없으면 중단한다.
- 필수 테스트 실패/미실행 시 main 병합 금지. 예외는 사용자 명시 승인 및 미검증 범위 기록이 필요하다.
- main 최종 검증 실패 시 정리를 중단하고 보고한다. 자동 reset/revert하지 않는다.

## 정리

- 최종 검증 후 깨끗하고 main에 포함된 작업만 `git worktree remove <path>` 및 `git branch -d <branch>`로 정리한다. 사용자 기존 Worktree는 삭제하지 않는다.
- 실패/미병합/미커밋 작업은 보존한다. 강제 삭제, reset --hard, force push 금지. 원격 push/배포는 별도 승인 필요.
