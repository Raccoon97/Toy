---
name: communication-tracer
description: 한 번에 하나의 FLOW-ID만 end-to-end로 추적해 근거와 Mermaid 시퀀스 다이어그램을 남긴다. large-project-orchestrator의 3단계(반복)에서 사용.
---

# Communication Tracer

`trace_queue.md`에서 **FLOW-ID 하나**를 꺼내 전체 흐름을 추적한다.
**한 번에 하나의 기능(FLOW-ID)만 분석한다.** 끝나면 체크포인트를 저장하고
다음 FLOW-ID는 새로운 작업으로 시작한다.

## 추적해야 하는 전체 경로

```
Trigger
→ Sender
→ Request 생성
→ 변환/직렬화
→ Transport (Binder/Intent/JNI/Socket/...)
→ Receiver
→ 처리
→ Response 또는 Callback
→ 호출자 복귀
→ UI 또는 상태 변경
```

중간 단계가 생략된 채 "아마 이럴 것"으로 넘어가지 않는다.
연결이 끊기면 그 지점을 "미확인"으로 명시하고 `00_state.md`에 기록한다.

## 각 단계의 근거 (필수)

- 프로젝트명
- 상대 파일 경로와 줄 번호
- 클래스명, 함수명
- Action / Message ID / Command ID
- 동기/비동기 여부
- 프로세스 또는 스레드 전환 지점

형식은 `templates/evidence.template.md`를 따른다.

## 산출물

FLOW-ID당 `flow_<FLOW-ID>.md` 하나 (템플릿: `templates/flow.template.md`).

1. 요약 (한 문단)
2. 단계별 표 (근거 포함)
3. **Mermaid Sequence Diagram** — 프로세스/스레드 경계를 participant로 표현

```mermaid
sequenceDiagram
    participant UI as AppUI (Java)
    participant SVC as SyncService (Java)
    participant JNI as libsync.so (C++)
    UI->>SVC: Intent com.example.app.ACTION_SYNC
    SVC->>JNI: nativeStartSync() [JNI]
    JNI-->>SVC: onSyncDone callback [async]
    SVC-->>UI: broadcast SYNC_RESULT
```

## 완료 절차 (체크포인트)

1. `flow_<FLOW-ID>.md` 저장
2. `trace_queue.md`에서 해당 FLOW-ID를 완료 표시
3. `00_state.md` 갱신: 완료 목록·산출물·Search Ledger·다음 FLOW-ID
4. 컨텍스트에 여유가 있어도 **다음 FLOW-ID를 같은 흐름으로 이어서 분석하지 말고**
   체크포인트를 먼저 저장한 뒤 시작한다
