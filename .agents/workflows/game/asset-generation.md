# Workflow: asset-generation

1. 총괄이 에셋 ID, 사양, 출력 경로, 도구, 비용/횟수 상한 및 승인 범위를 확정한다.
2. 제작 작업별 Worktree를 할당하고 공유 에셋/메타데이터 충돌을 방지한다.
3. 콘셉트와 프롬프트를 작성하고 승인된 도구로 후보를 생성한다. 도구가 없으면 BLOCKED 처리한다.
4. Technical Artist가 원본을 보존하고 가공하며 manifest를 작성한다.
5. asset-review를 수행하고 엔진 임포트 및 필요한 테스트를 완료한다.
6. 총괄만 git.md에 따라 통합, 병합 및 정리한다.
