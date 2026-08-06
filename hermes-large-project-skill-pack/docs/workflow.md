# Workflow — v2 Stage 기반 작업 방식

## 원칙

**세션 하나 = Stage 하나(또는 그보다 작은 Task 하나).**
Phase는 여러 Stage로 구성되며, 모든 Stage가 검증을 통과해야 Phase가 끝난다.

## Phase / Stage 전체 구조

```
Phase 0  Initialization
  0.1 Path Validation → 0.2 Rule Registration → 0.3 Workspace Init
Phase 1  Project Index
  1.1~1.3 프로젝트A structure/symbols/interfaces
  1.4~1.6 프로젝트B structure/symbols/interfaces
  1.7 Index Validation
Phase 2  Communication Discovery
  2.1 Candidate → 2.2 Bidirectional Verification → 2.3 Unmatched
  → 2.4 Trace Queue → 2.5 Phase Validation
Phase 3  Communication Trace (FLOW-ID당)
  3.x.1 Trigger/Sender → 3.x.2 Transport → 3.x.3 Receiver
  → 3.x.4 Response/Callback → 3.x.5 Error/Thread
  → 3.x.6 Evidence Validation → 3.x.7 Finalization
Phase 4  Cross Validation
Phase 5  Final Assembly
```

## 예제 프롬프트

### v2 최초 시작 (Phase 0)

```
large-project-orchestrator 스킬을 사용해줘.
대상 프로젝트:
- C:\Work\ProjectA
- C:\Work\ProjectB
분석 작업 폴더:
C:\Work\analysis_workspace
Phase 0만 수행해.
작업 상태와 Task Queue를 생성하고,
완료 조건을 검증한 뒤 종료해.
새로운 스킬을 생성하거나 Self-improvement를 수행하지 마.
```

### 중단 후 복구

```
checkpoint-recovery 스킬을 사용해줘.
C:\Work\analysis_workspace의 기존 상태와 산출물을 검증하고,
마지막 완료 Task와 중단된 Task를 찾아줘.
완료된 작업은 반복하지 말고,
다음에 실행할 정확한 Task 하나를 결정해.
이번에는 복구와 상태 갱신만 하고 실제 분석은 시작하지 마.
```

### Phase 2 Stage 하나 실행

```
large-project-orchestrator 스킬을 사용해줘.
00_state.md와 task_queue.md를 먼저 읽어.
이번 세션에서는 Stage 2.2 Bidirectional Verification만 수행해.
candidate_connections.md의 후보를 양쪽 프로젝트에서 역검색하고,
확인된 연결만 confirmed_connections.md에 기록해.
다른 Stage는 수행하지 마.
완료 후 phase-validator로 검증하고 상태를 갱신해.
새로운 스킬 생성과 Self-improvement는 금지한다.
```

## 완료 조건 요약

| 단위 | 완료 판정 주체 | 조건 |
|------|---------------|------|
| Task | 수행 스킬 | 산출물 존재 + 내용 확인 + task_queue `complete` |
| Stage | phase-validator | 필수 산출물·섹션 + 상태 파일 일치 |
| Phase | phase-validator | 소속 Stage 전부 complete + Manifest Completion Rule |

**중간 파일 하나 생성 ≠ 완료.** Todo가 남았으면 완료 보고 금지.
중단 시 상태는 Complete가 아니라 Paused/Blocked/Failed 중 하나다.

## 권장 운용 리듬 (압축 예방)

압축이 자주 발생하는 환경에서는 **한 세션당 함수 5~10개만 분석하고
Paused로 종료**하는 리듬을 기본으로 한다.

```
checkpoint-recovery 스킬을 사용해 상태를 복구해.
이번 세션에서는 현재 Function Queue에서 queued 상태인 함수 5개만 분석해.
5개 분석 후 Coverage와 00_state.md를 갱신하고 Paused로 종료해.
다음 파일이나 다음 Batch는 시작하지 마.
새 스킬 생성과 Self-improvement는 금지해.
```

세션 Budget 상한과 압축 감지 시 행동은
[context-management.md](context-management.md) 참고.
