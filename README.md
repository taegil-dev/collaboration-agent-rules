# Collaboration Agent Rules

**Herdr CLI를 사용하여 AI Collaboration 및 Orchestration 역할을 수행하게 하는 규칙파일 모음**

## 설치

프로젝트 루트에 설치 전 기존 AGENTS.md, CLAUDE.md, .agents를 백업하고 규칙을 병합한다. CLAUDE.md는 AGENTS.md를 import한다. Codex/Copilot은 AGENTS.md를 사용하도록 설치 버전의 규칙 로딩을 확인한다.

**WINDOWS**

``` powershell
powershell -c "irm https://raw.githubusercontent.com/taegil-dev/collaboration-agent-rules/main/install.ps1 | iex"
```

**LINUX / WSL / macOS**

``` Bash
curl -fsSL https://raw.githubusercontent.com/taegil-dev/collaboration-agent-rules/main/install.sh | bash
```

## 실행

Herdr에서 총괄 1개와 Worker 2개를 시작하거나 총괄에게 생성하도록 요청한다. Codex, Claude, Copilot의 설치 및 Herdr 지원 여부는 로컬 help로 확인한다. 실제 CLI 문법은 버전마다 다를 수 있다.
총괄 프롬프트 예시:

- `AGENTS.md와 .agents/roles/core/orchestrator.md를 읽고 Herdr로 협업하여 현재 프로젝트의 개선 방향을 브레인스토밍해. 소스 수정 금지.`
- `총괄로 행동해. 로그인 기능을 구현해. 개발 workflow와 git.md에 따라 작업별 Worktree를 생성하고 통합 테스트 성공 후 로컬 main에 병합해. Push 금지.`
- `총괄로 행동해. 게임의 핵심 루프와 밸런스를 분석하고 필요한 전문가를 선택해. 기획 보고서만 작성해.`

## 운영

기본 Worker 2명, 토론 최대 3회, 작업 대기 5분, 전체 목표 20분. 세션 결과는 원본 프로젝트 .agents/sessions에 저장한다. Worktree 외부 접근 권한이 없으면 우회하지 말고 사용자에게 요청한다. 규칙은 프롬프트 기반이며 권한/시간/동시성의 강제 제어는 별도 컨트롤러가 필요하다.
