---
name: communication-discovery
description: 두 프로젝트의 색인을 바탕으로 프로젝트 간 통신 연결 지점(송신부/수신부)을 찾고 역검색으로 확정한다. large-project-orchestrator의 2단계에서 사용.
---

# Communication Discovery

두 프로젝트를 **모두** 검색하여 통신 연결 지점을 찾는다.
project-indexer의 산출물(`interfaces.md`, `symbols.md`)을 출발점으로 쓴다.

## 탐색 대상

- 송신부 / 수신부 쌍
- Intent action, Service, Binder, AIDL
- JNI (네이티브 ↔ Java 경계)
- Callback / Listener
- Message ID, Command ID, Protocol
- Shared library (양쪽에서 로드하는 .so/.dll)
- Socket (포트, 주소, 프로토콜)
- Shared memory
- 파일 또는 설정 기반 공유 (공유 파일 경로, 설정 키)

## 핵심 규칙: 역검색

**한 프로젝트에서 발견한 식별자는 반드시 다른 프로젝트에서 역검색한다.**

- 예: 프로젝트 A에서 `ACTION_DEVICE_SYNC` 발견 → 프로젝트 B 전체에서
  같은 문자열/상수를 검색. 수신부가 확인되면 confirmed, 없으면 unmatched.
- 역검색 결과가 없어도 Search Ledger(`00_state.md`)에 "검색함, 결과 없음"을 기록한다.

## 산출물

| 파일 | 내용 |
|------|------|
| `candidate_connections.md` | 한쪽에서만 확인된 후보 연결 |
| `confirmed_connections.md` | 양쪽 모두 확인된 연결 (송신·수신 근거 포함) |
| `unmatched_endpoints.md` | 역검색 결과가 없는 endpoint (사각지대 목록) |
| `trace_queue.md` | 확정 연결을 FLOW-ID로 부여한 추적 대기열 (템플릿: `templates/trace_queue.template.md`) |

각 항목에는 프로젝트명, 상대 경로, 줄 번호, 식별자(action/ID/함수명)를 기록한다.

## FLOW-ID 부여

- confirmed 연결마다 `FLOW-001`, `FLOW-002`… 순번을 부여해 `trace_queue.md`에 넣는다.
- 우선순위: 사용자 지정 기능 > 실행 빈도 높은 경로 > 나머지.
- **이 단계에서는 흐름 내부를 분석하지 않는다.** 추적은 communication-tracer가 한다.

## 완료 조건

- 4개 산출물 파일 존재, `trace_queue.md`에 FLOW-ID 목록 존재
- `00_state.md` 갱신 (완료 목록 + Search Ledger + 다음 작업 = 첫 FLOW-ID)
