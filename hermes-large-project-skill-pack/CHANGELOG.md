# Changelog

## 2.1.0 (2026-08-06)

Context Compression이 세션당 5회 이상 발생하는 문제 대응.
압축 자체를 막는 것이 아니라 "압축 전 저장 → 대화 최소화 → 파일 기반
복구 → 조기 정상 중단 → 정확한 재개" 구조를 도입.

- **신규 스킬**: `context-budget-manager` — 세션 지표 8종 추적
  (files_read, source_lines_read, search_calls, search_hits, tool_calls,
  functions_analyzed, large_outputs_received, compression_events),
  기본 Budget 상한(파일 5/소스 800줄/검색 8회/도구 20회/함수 10개 등),
  green/yellow/red/unknown 판정, 상한 도달 시 paused 종료 절차
- **압축 대응 규칙**: 감지 신호 7종, 1회 발생 시 현재 Batch만 마무리 후
  paused, 2회 이상 시 즉시 중단·checkpoint-recovery 지정
- **공통 규칙 추가**: R8 대화 컨텍스트 최소화 (재출력·반복 요약 금지,
  검색 원문 Evidence 저장, 00_state 200줄 제한),
  R9 Context Budget과 파일 우선 원칙 (영문 source-of-truth 문구 포함)
- **상태 구조**: 00_state에 Context Budget 섹션, 작업 폴더 분리 구조
  (search_ledger/negative_searches/function_inventory/function_queue/
  evidence/handoff/archive)
- **최소 재개**: 초기 로드 최대 4파일, checkpoint-recovery가
  Files to read first 생성 + 압축 후 5항목 대조 검증
- **함수 인벤토리 2단계**: 인벤토리(본문 미로드) → Queue 기준 5~10개 Batch
  상세 분석. `templates/function_queue.template.md` 추가
- **대량 검색 결과**: `evidence/searches/SEARCH-xxx_results.md` 저장,
  10~20개 분할 검토, Reviewed/Next result 기록
- **문서**: context-management.md 전면 개정 (Hermes 압축 설정 가이드 —
  키 실존 확인 경고 포함, threshold 90% 비권장), troubleshooting에
  시나리오 I~L 추가, workflow에 권장 운용 리듬(세션당 함수 5~10개)
- 설치 스크립트 8개 스킬 반영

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
