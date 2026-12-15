<div align="center">

<svg width="450" height="50" viewBox="0 0 450 50" xmlns="http://w3.org">
  <style>
    .title-text {
      font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Helvetica, Arial, sans-serif;
      font-size: 30px;
      font-weight: 700;
      fill: #1f2328; /* 라이트모드 기본 텍스트 색상 */
    }
    @media (prefers-color-scheme: dark) {
      .title-text {
        fill: #f0f6fc; /* 다크모드 기본 텍스트 색상 */
      }
    }
  </style>
  <text x="50%" y="50%" dominant-baseline="middle" text-anchor="middle" class="title-text">
    Collaboration Agent Rules
  </text>
</svg>


<p>
  <a href="https://github.com/herdrdev/herdr/releases">
    <img src="https://img.shields.io/badge/herdr-repo-black?logo=github" alt="herdr">
  </a>&nbsp;
  <a href="https://claude.com/ko/product/claude-code">
    <img src="https://shields.io/badge/claude_code-ai-black?logo=claudecode" alt="claude code">
  </a>&nbsp;
  <a href="https://chatgpt.com">
    <img src="https://shields.io/badge/codex-ai-black" alt="codex">
  </a>&nbsp;
  <a href="https://github.com/features/copilot?locale=ko-kr">
    <img src="https://img.shields.io/badge/github_copilot-ai-black?logo=githubcopilot" alt="github copilot">
  </a>
</p>

</div>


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

``` bat
herdr
```

Herdr에서 총괄 1개와 Worker 2개를 시작하거나 총괄에게 생성하도록 요청한다. Codex, Claude, Copilot의 설치 및 Herdr 지원 여부는 로컬 help로 확인한다. 실제 CLI 문법은 버전마다 다를 수 있다.

총괄 프롬프트 예시:

``` text
AGENTS.md와 .agents/roles/core/orchestrator.md를 읽고 Herdr로 협업하여 현재 프로젝트의 개선 방향을 브레인스토밍해. 소스 수정 금지.
총괄로 행동해. 로그인 기능을 구현해. 개발 workflow와 git.md에 따라 작업별 Worktree를 생성하고 통합 테스트 성공 후 로컬 main에 병합해. Push 금지.
총괄로 행동해. 게임의 핵심 루프와 밸런스를 분석하고 필요한 전문가를 선택해. 기획 보고서만 작성해.
```

또는

``` text
AGENTS.md 및 .agents/ 디렉토리의 공통 규칙을 확인하고 오케스트레이터 역할을 수행해.

먼저 다음 사항을 확인해.

1. 공통 규칙, 역할, 도메인, 워크플로우 목록
2. 현재 Herdr 실행 환경 및 CLI 사용 가능 여부
3. 사용 가능한 에이전트 종류와 실행 방법
4. 다른 에이전트의 생성, 작업 지시, 상태 확인 및 결과 수집 가능 여부
5. 현재 Workspace 및 Git 환경

Herdr CLI의 실제 명령어와 옵션은 설치된 CLI의 help를 통해 확인해.

아직 Worker를 생성하거나 프로젝트 파일을 수정하지 말고, 확인 결과와 협업 준비 상태를 보고해.
```

## 운영

기본 Worker 2명, 토론 최대 3회, 작업 대기 5분, 전체 목표 20분. 세션 결과는 원본 프로젝트 .agents/sessions에 저장한다. Worktree 외부 접근 권한이 없으면 우회하지 말고 사용자에게 요청한다. 규칙은 프롬프트 기반이며 권한/시간/동시성의 강제 제어는 별도 컨트롤러가 필요하다.
