---
name: communication-tracer
description: FLOW-ID 하나를 7개 내부 Stage로 나눠 end-to-end 추적한다. 중간 상태를 저장하며, 근거 없는 연결은 미확인으로 표시한다. Phase 3에서 사용.
---

# Communication Tracer (v2)

공통 규칙은 `large-project-orchestrator` SKILL.md의 R1~R7을 따른다.

## v2 변경점

- 한 세션에서 기본적으로 **FLOW-ID 하나만** 분석한다 (v1과 동일).
- **Flow 내부도 Stage로 분리**하고, Stage 사이마다 `flow_<FLOW-ID>.md`에
  중간 상태를 저장한다. 중간에 끊겨도 Stage 단위로 재개 가능해야 한다.
- forward trace(송신→수신), reverse trace(수신→송신 교차확인),
  callback trace(역방향 알림)를 구분해 수행한다.

## Flow 내부 Stage

| Stage | 내용 |
|-------|------|
| 3.x.1 Trigger and Sender | 트리거, 송신부, 요청 생성 |
| 3.x.2 Transport Boundary | 직렬화/변환, 전송 채널 (JNI/Binder/Intent/Socket…) |
| 3.x.3 Receiver and Processing | 수신부, 처리 로직 |
| 3.x.4 Response and Callback | 응답 또는 응답 없음, callback 경로 |
| 3.x.5 Error and Thread Analysis | 오류 경로, 프로세스·스레드 전환 |
| 3.x.6 Evidence Validation | 모든 단계의 근거(경로:줄) 재확인 |
| 3.x.7 Flow Finalization | Mermaid 생성, 미확인 정리, 상태 갱신 |

## 규칙

1. 각 단계 근거: 프로젝트명, 상대경로:줄, 클래스.함수,
   Action/Message ID/Command ID, 동기/비동기, 프로세스·스레드 전환.
   형식은 `templates/evidence.template.md`.
2. **근거가 없는 연결은 Mermaid에서 점선(`-.->` 또는 `-->>`+`[미확인]`)으로
   표시**하고 미확인 사항에 기록한다. 실선으로 그리지 않는다.
3. 긴 코드 복사 금지 — 발췌는 3줄 이내 (컨텍스트 관리).
4. **모든 Stage(3.x.1~3.x.7)가 끝나기 전에 Flow를 complete 처리하지 않는다.**
5. 서술부는 한국어로 작성한다 (R5).
6. **검색 결과 파일 저장 (R8)**: 결과가 많은 검색은 원문 목록을
   `evidence/searches/SEARCH-xxx_results.md`에 저장하고, 대화에는
   건수와 파일 경로만 유지한다. 10~20개 단위로 분할 검토하며
   `Total hits / Reviewed / Remaining / Next result`를 기록한다.
   다음 세션은 미검토 결과 번호부터 재개한다.
7. **함수 상세 분석은 세션당 5~10개 (R9)**: function_queue의 queued
   항목에서 Batch를 꺼내 분석하고, Batch 종료 시 Coverage를 갱신한다.

## Flow 완료 조건 (전부 충족)

요청 경로 확인 / 수신 처리 확인 / 응답 또는 응답 없음 확인 / callback 확인 /
thread·process 전환 기록 / 오류 경로 기록 / 근거 경로·줄 번호 기록 /
Mermaid diagram 생성 / 미확인 사항 기록 / `00_state.md`·`trace_queue.md` 갱신

완료 후 phase-validator로 `FLOW-xxx_validation.md`를 생성한 뒤에만
다음 FLOW-ID로 넘어간다 (새 세션 권장).
