---
name: communication-discovery
description: 프로젝트 간 통신 연결 지점을 5개 Stage(후보→역검증→미매칭→대기열→검증)로 나눠 찾는다. Stage 하나 = 산출물 하나. Phase 2에서 사용.
---

# Communication Discovery (v2)

공통 규칙은 `large-project-orchestrator` SKILL.md의 R1~R7을 따른다.

## v2 변경점 (핵심)

Phase 2를 한 번에 수행하지 않는다. **아래 5개 Stage를 각각 독립 Task로**
수행하며, Stage 하나가 끝날 때마다 검증·상태 저장을 한다.
`candidate_connections.md` 하나를 만들었다고 Phase 2가 끝난 것이 아니다.

## Stage 2.1 — Candidate Discovery

- 산출물: `candidate_connections.md`
- 연결 **후보만** 수집한다. 확정하지 않는다. 상세 Flow 추적 금지.
- 탐색 대상: Intent action, Service, Binder/AIDL, JNI, Callback/Listener,
  Message/Command ID, Shared library, Socket, Shared memory, 파일/설정 공유

## Stage 2.2 — Bidirectional Verification

- 산출물: `confirmed_connections.md`
- 프로젝트 A → B 역검색, 프로젝트 B → A 역검색을 모두 수행한다.
- 동일 식별자·signature·action·Message ID가 **양쪽 근거로** 확인된 연결만 확정.
- **금지**: Hypothesized(추정) 항목을 confirmed 문서에 넣는 것.
  Java 측을 확인하지 않은 Native callback은 candidate로 유지한다.
  양쪽 signature가 다르면 확정하지 않는다.
- 문서 내 프로젝트 이름 오타와 Source/Target 방향을 기록 시점에 검증한다.

## Stage 2.3 — Unmatched Endpoint Analysis

- 산출물: `unmatched_endpoints.md`
- 분류: 송신부만 존재 / 수신부만 존재 / 외부·생성 코드 / 제외 범위 /
  Variant 전용 / 미확인
- 역검색 결과가 없어도 Negative Searches에 기록한다 (R7).

## Stage 2.4 — Trace Queue Generation

- 산출물: `trace_queue.md`
- 하나의 논리 기능 = 하나의 FLOW-ID. 중복 Flow는 병합한다.
- 우선순위와 분석 범위를 명시한다. 흐름 내부 분석은 하지 않는다.

## Stage 2.5 — Phase Validation

- phase-validator 스킬로 수행:
  4개 산출물 존재·비어있지 않음·필수 표/섹션·중복 ID·
  confirmed/candidate 충돌 확인
- `00_state.md` 갱신 + 다음 FLOW-ID 지정

## Phase 2 완료 조건

Stage 2.1~2.5가 **모두** complete이고 검증을 통과했을 때만 완료다.
서술부는 한국어로 작성한다 (R5).
