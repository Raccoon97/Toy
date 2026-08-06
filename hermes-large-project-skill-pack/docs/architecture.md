# Architecture — 스킬 구조와 Context 관리 원리

## 왜 이런 구조인가

수백만 줄 프로젝트를 한 세션에서 분석하면 반드시 다음이 발생한다.

1. **Context Overflow** — 모델이 읽은 코드가 컨텍스트 한도를 넘는다.
2. **Context Compression** — 대화가 압축되며 초반 분석 내용이 소실·왜곡된다.
3. **재분석 루프** — 소실된 내용을 다시 분석하며 같은 파일을 반복해 읽는다.

이 팩의 해법은 하나다: **상태를 대화가 아니라 파일에 둔다.**

```
대화(휘발) ──X──> 다음 세션
파일(00_state.md + 산출물) ──O──> 다음 세션
```

## 스킬 파이프라인

```mermaid
flowchart TD
    O[large-project-orchestrator] --> I[project-indexer]
    I --> D[communication-discovery]
    D --> T[communication-tracer<br/>FLOW 1개씩 반복]
    T --> T
    T --> V[Cross Validation]
    V --> A[architecture-report-assembler]
    O -. 모든 단계에서 .-> S[(00_state.md)]
```

| 스킬 | 컨텍스트 전략 |
|------|---------------|
| orchestrator | 상태 파일 관리, 단계 게이트, 재분석 차단 |
| project-indexer | 선언부만 훑는 얕은 스캔 → 색인 파일 |
| communication-discovery | 색인 기반 검색 + 역검색, 원본은 근거 확인만 |
| communication-tracer | FLOW 1개 = 세션 1작업. 읽는 범위를 흐름 경로로 한정 |
| report-assembler | 원본 재분석 금지, 산출물 병합만 |

## Context Overflow 방지 장치

1. **단계 분할** — 색인 → 탐색 → 흐름 1개 → 병합. 각 단계 산출물은 다음 단계의
   압축된 입력이 된다 (원본 코드 대신 색인을 읽음).
2. **FLOW 단위 작업** — 흐름 하나가 끝날 때마다 체크포인트. 컨텍스트가 오염돼도
   손실은 진행 중이던 흐름 하나로 한정된다.
3. **Search Ledger** — "검색했지만 없었다"를 기록해 무의미한 반복 검색을 차단한다.
   대규모 분석에서 가장 큰 낭비가 이 반복 검색이다.
4. **제외 경로** — 빌드 산출물·서드파티를 검색 대상에서 제거해 노이즈를 줄인다.
5. **압축 전 저장** — 대화가 길어지면 압축을 기다리지 말고 먼저 저장한다.

## Checkpoint / Resume 수명주기

```
세션 1: 00_state 생성 → Index A → 저장 → Index B → 저장
세션 2: 00_state 읽기 → Discovery → trace_queue 생성 → 저장
세션 3: 00_state 읽기 → FLOW-001 → flow_FLOW-001.md → 저장
세션 N: 00_state 읽기 → 남은 FLOW 소진 → Cross Validation → 최종 병합
```

어느 세션이 끊겨도 잃는 것은 저장하지 않은 진행분뿐이다.
