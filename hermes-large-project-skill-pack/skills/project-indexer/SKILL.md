---
name: project-indexer
description: 대규모 프로젝트의 구조·인터페이스·심볼 색인을 생성한다. 상세 호출 흐름은 분석하지 않고 색인만 만든다. large-project-orchestrator의 1단계에서 사용.
---

# Project Indexer

프로젝트당 한 번 실행하여 이후 단계가 참조할 **색인**을 만든다.
이 단계에서는 상세 호출 흐름까지 분석하지 않는다. 색인만 생성한다.

## 산출물

분석 폴더에 프로젝트별로 생성한다 (예: `analysis/<project>/`).

| 파일 | 내용 |
|------|------|
| `structure.md` | 디렉터리 구조, 언어, 빌드 시스템, 모듈, 라이브러리, 실행 진입점 |
| `interfaces.md` | JNI, IPC, Service, Intent, Binder/AIDL, Callback, Listener 선언 위치 |
| `symbols.md` | Message ID, Command ID, Protocol ID, 주요 상수·enum 정의 위치 |

## 분석 대상

- 프로젝트 구조 (최상위 → 모듈 단위, 깊이 제한)
- 언어, 빌드 시스템 (CMake/Gradle/qmake 등), 모듈 간 의존
- 외부/내부 라이브러리
- 실행 진입점 (main, Application, Activity, Service, JNI_OnLoad 등)
- 통신 표면: JNI 함수, IPC 채널, Service 선언, Intent action 문자열,
  Binder/AIDL 인터페이스, Callback/Listener 등록 지점,
  Message ID / Protocol ID 정의부

## 규칙

1. **깊이 제한**: 파일 전체를 읽지 말고 선언·정의부 중심으로 훑는다.
   함수 본문 상세 분석은 communication-tracer의 몫이다.
2. **근거 필수**: 모든 항목에 `상대경로:줄번호`를 붙인다.
3. **제외 경로 준수**: `00_state.md`의 제외 경로(빌드 산출물, third_party 등)는
   검색하지 않는다. 새로 제외할 경로를 발견하면 `00_state.md`에 추가한다.
4. **배치 처리**: 모듈 단위로 나눠 진행하고, 모듈 하나를 끝낼 때마다
   산출물 파일에 append 후 `00_state.md`를 갱신한다.
5. 색인이 이미 존재하는 모듈은 건너뛴다 (재분석 금지).

## 완료 조건

- 대상 프로젝트 각각에 `structure.md`, `interfaces.md`, `symbols.md` 존재
- `00_state.md`의 완료 목록에 "Index: <project>" 기록
- 다음 단계(communication-discovery)로 넘어갈 준비 완료
