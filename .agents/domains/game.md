# 게임 Domain

- 기술 스택과 버전, 대상 환경을 먼저 확인한다.
- 공통 분석 관점: 핵심 플레이 루프·조작감·난이도·밸런스·물리·프레임 타임·에셋/씬 직렬화.
- 검증: 엔진 버전 확인, 빌드, 재현 가능한 플레이 테스트 및 밸런스 시뮬레이션; 재미를 직접 검증하지 못하면 명시.
- 기존 프로젝트 규약과 git.md를 준수한다. 실행하지 못한 검증은 명시한다.
- 추천 역할: game-designer, gameplay-programmer, engine-programmer, level-designer, balance-designer, technical-artist. 필요시 core 역할과 혼합한다.

## 아트 확장

- 에셋 제작/디자인 작업에는 domains/art.md를 함께 적용하고 catalog.md에서 아트 역할, Workflow, Tools를 선택한다.
- 아트 가이드 및 에셋 규격은 .agents/art/를 참조한다.
