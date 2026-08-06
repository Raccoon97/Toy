# Changelog

## 2.0.0 (2026-08-06)

실제 대규모 분석(64K 로컬 LLM)에서 발생한 중단·완료 판정·복구 문제를 해결한
Stage 기반 재개 가능 워크플로.

- **신규 스킬 2종**: `phase-validator`(완료 조건 기계 판정),
  `checkpoint-recovery`(중단 후 재개 지점 판정)
- **기존 스킬 5종 v2 개정**: Phase를 Stage로 세분화
  (Phase 2 → 2.1~2.5, Flow 내부 → 3.x.1~3.x.7, 색인 → 프로젝트당 3 Stage)
- **완료 판정 강화**: 중간 파일 생성 ≠ 완료, Todo 잔여 시 완료 보고 금지,
  산출물 검증 후에만 complete, 보고 상태 4종(Complete/Paused/Blocked/Failed)
- **Empty response 복구**: Task를 `in-progress`로 선기록 → 끊겨도 다음
  실행에서 자동 탐지·복구
- **Self-improvement 차단 규칙(R2)** 명시 (스킬 생성·수정 금지 문구 포함)
- **산출물 언어 규칙(R5)**: 코드 제외 전부 한국어
- **상태 파일 v2**: Last Handoff, Negative Searches, Resource Counters 등
  압축 손실 방지 구조. 템플릿 4종 추가 (task_queue, phase_manifest,
  search_ledger, recovery)
- **문서 6종 추가**: workflow, checkpoint-design, recovery,
  context-management, troubleshooting(시나리오 A~E 정적 검증),
  migration-v1-to-v2. `usage.md`는 `workflow.md`로 대체
- 설치 스크립트가 7개 스킬 설치·검증하도록 갱신 (여전히 CMD 전용)

## 1.0.0 (2026-08-06)

최초 릴리스.

- 스킬 5종 추가
  - `large-project-orchestrator`
  - `project-indexer`
  - `communication-discovery`
  - `communication-tracer`
  - `architecture-report-assembler`
- 체크포인트 템플릿 5종 (`templates/`)
- 예제 시나리오 3종 (`examples/`)
- CMD 전용 설치 스크립트 (`scripts/install.bat`, `update.bat`, `uninstall.bat`, `verify.bat`)
  - PowerShell 미사용, 관리자 권한 불필요
- 문서 4종 (`docs/`)
