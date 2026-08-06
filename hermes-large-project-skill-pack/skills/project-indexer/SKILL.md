---
name: project-indexer
description: 프로젝트 하나를 structure/symbols/interfaces 세 Stage로 나눠 색인한다. Stage당 산출물 하나만 생성하고 검증한다. Phase 1에서 사용.
---

# Project Indexer (v2)

공통 규칙은 `large-project-orchestrator` SKILL.md의 R1~R7을 따른다.

## v2 변경점

- 프로젝트 하나를 **세 Stage로 분리**한다. Stage당 최종 산출물 **하나만** 생성한다.
- 산출물 하나를 만들 때마다 검증(phase-validator)하고 `task_queue.md`를 갱신한다.
- 색인 중 새 연결 지점을 발견해도 **상세 추적하지 않고** 후보로만 기록한다.

## Stage 구성 (프로젝트당)

| Stage | 산출물 | 내용 |
|-------|--------|------|
| x.1 Structure | `structure.md` | 디렉터리 구조, 언어, 빌드 시스템, 모듈, 라이브러리, 실행 진입점 |
| x.2 Symbols | `symbols.md` | Message ID, Command ID, Protocol ID, 상수·enum 정의 위치 |
| x.3 Interfaces | `interfaces.md` | JNI, IPC, Service, Intent, Binder/AIDL, Callback, Listener 선언 위치 |

프로젝트 A는 Stage 1.1~1.3, 프로젝트 B는 1.4~1.6, 마지막 1.7이 Index Validation.

## 규칙

1. **얕은 스캔**: 선언·정의부만 훑는다. 함수 본문 분석은 communication-tracer의 몫.
2. **근거 필수**: 모든 항목에 `프로젝트/상대경로:줄번호`.
3. **분석 범위·제외 범위 명시**: 각 산출물 상단에 이번 색인에서 검색한 범위와
   제외한 범위를 기록한다 (압축 후에도 어디까지 봤는지 파일로 남도록).
4. **작업 단위 준수 (R6)**: 디렉터리 하나 또는 파일 5개 단위로 진행하고,
   단위마다 산출물에 append 후 상태 갱신.
5. 이미 색인된 모듈은 건너뛴다 (재분석 금지, R7).
6. 서술부는 한국어로 작성한다 (R5).
7. **함수 인벤토리 2단계 (R9)**: 함수가 많은 파일(예: 수십~수백 개)은
   1단계에서 함수명·시작줄·종료줄·signature·제외 여부**만** 수집해
   `function_queue/` 아래에 저장한다 (`templates/function_queue.template.md`).
   **인벤토리 단계에서 함수 본문을 컨텍스트에 넣지 않는다.**
   상세 분석은 Queue 기준 한 세션 5~10개씩 별도 Batch로 진행한다.

## Stage 완료 조건 (각 Stage 공통)

- 해당 산출물 파일 존재, 비어 있지 않음
- 분석 범위/제외 범위 섹션 존재
- 역검색 대상 식별자 목록 존재 (Phase 2 입력)
- `task_queue.md`에서 해당 Task `complete`
- `00_state.md` 갱신
