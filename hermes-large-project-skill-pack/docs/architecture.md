# Architecture — v2 스킬 구조와 Context 관리 원리

## 왜 이런 구조인가

수백만 줄 프로젝트를 64K급 컨텍스트로 분석하면 반드시 발생하는 문제:

1. **Context Overflow** — 읽은 코드가 컨텍스트 한도를 넘는다
2. **Context Compression** — 초반 분석 내용(경로·줄번호·식별자)이 소실된다
3. **거짓 완료** — 중간 파일 하나를 만들고 작업이 끝났다고 판단한다
4. **빈 응답 중단** — 도구 호출 뒤 응답이 비어 작업이 멈춘다
5. **Self-improvement 이탈** — 분석 중 스킬을 만들며 흐름이 끊긴다

v2의 해법: **상태를 파일에 두고(R1), 작업을 Stage로 쪼개고(R6),
완료를 산출물 검증으로만 판정하고(phase-validator),
중단 흔적을 파일에 남겨 복구한다(checkpoint-recovery).**

## 스킬 파이프라인 (7종)

```mermaid
flowchart TD
    O[large-project-orchestrator] --> I[project-indexer]
    I --> D[communication-discovery]
    D --> T[communication-tracer<br/>FLOW 1개씩]
    T --> T
    T --> A[architecture-report-assembler]
    O -. 모든 Stage 판정 .-> V[phase-validator]
    O -. 중단·재개 .-> R[checkpoint-recovery]
    O -. 상태 기록 .-> S[(00_state.md<br/>task_queue.md<br/>phase_manifest.md)]
```

| 스킬 | 역할 | v2 변경 |
|------|------|---------|
| large-project-orchestrator | 단계·상태·Todo 관리, 공통 규칙 R1~R7 | Stage 세분화, 완료 판정 강화, Self-improvement 차단 |
| project-indexer | 색인 생성 | 프로젝트당 3 Stage, 산출물 1개씩 |
| communication-discovery | 연결 탐색 | 5 Stage 분리, 추정→confirmed 금지 |
| communication-tracer | Flow 추적 | Flow 내부 7 Stage, 미확인은 점선 |
| architecture-report-assembler | 최종 병합 | 검증된 Flow만 확정 섹션에 |
| phase-validator (신규) | 완료 조건 기계 판정 | 5개 상태, 미통과 시 Phase 이동 차단 |
| checkpoint-recovery (신규) | 중단 후 재개 지점 판정 | in-progress 흔적 기반 복구 |

## 완료 판정 체계

```
Task 완료   = 산출물 존재 + 내용 확인 + task_queue complete
Stage 완료  = phase-validator 판정 complete
Phase 완료  = Manifest의 모든 Stage complete + 산출물 전부 검증
```

어느 단계에서도 "파일 하나 생성"이 완료로 승격되지 않는다.

## Checkpoint / Resume 수명주기

```
세션 1: Phase 0 (상태·큐·매니페스트 생성) → 저장
세션 2: Stage 1.1 (프로젝트A structure) → 검증 → 저장
  ...
세션 k: Stage 2.1 후보 수집 → 저장     ← 여기서 끊겨도
세션 k+1: checkpoint-recovery → Stage 2.2부터 정확히 재개
  ...
세션 N: Phase 4 Cross Validation → Phase 5 병합 → 완료
```

자세한 파일 설계는 [checkpoint-design.md](checkpoint-design.md),
복구 절차는 [recovery.md](recovery.md),
컨텍스트 기준은 [context-management.md](context-management.md) 참고.
