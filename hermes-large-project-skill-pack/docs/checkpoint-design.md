# Checkpoint Design — 상태·큐·매니페스트 설계

v2 체크포인트는 세 파일이 축이다. 전부 분석 작업 폴더에 존재한다.

## 1. 00_state.md — 유일한 진실 원천

템플릿: `templates/00_state.template.md`

핵심 섹션과 역할:

| 섹션 | 지키는 것 |
|------|-----------|
| Run Metadata / Current Position | 지금 어디까지 왔는가 |
| Phase Progress / Completed Tasks | 무엇이 끝났는가 (재분석 방지) |
| Active Task / Next Tasks | 정확히 무엇을 하고 있고 다음이 무엇인가 |
| Artifacts | 파일 실재 여부와 검증 상태 |
| Confirmed Facts / Candidates / Open Questions | 압축돼도 사라지면 안 되는 지식 |
| Negative Searches / Search Ledger | 반복 검색 차단 |
| Context Budget | 컨텍스트 대체 지표 8종 + budget status (context-budget-manager가 갱신) |
| Errors and Interruptions | 끊긴 지점의 증거 |
| Last Handoff | 다음 세션이 읽을 최소 정보 |

컨텍스트 압축에서 소실되기 쉬운 것들(파일 경로, 줄 번호, 함수명,
JNI signature, Message ID, Action, Callback, 미검색 영역, 결과 없던 검색,
다음 확인할 식별자)은 **반드시 이 파일의 표에 원문 그대로** 남긴다.

## 2. task_queue.md — 실행 단위 추적

템플릿: `templates/task_queue.template.md`

- 상태 7종: `queued / in-progress / complete / paused / blocked / failed / skipped`
- 시작 전 `in-progress`, **산출물 검증 후에만** `complete`
- 도구 호출 후 응답이 끊기면 `in-progress`가 남는다 → 다음 실행에서
  checkpoint-recovery가 이를 단서로 복구한다. 이것이 v2의 핵심 복구 장치다.

## 3. phase_manifest.md — 기계적 완료 조건

템플릿: `templates/phase_manifest.template.md`

Phase별 필수 Stage·산출물·필수 섹션·Completion Rule을 정의한다.
phase-validator는 감으로 판정하지 않고 이 문서와 실제 파일만 대조한다.

## 저장 시점

- Task 시작 전 (`in-progress` 기록)
- 산출물 생성·검증 직후 (`complete` 기록)
- Stage/Phase 완료 직후
- 컨텍스트 임계치 접근 시 (paused 전환 전)
- 오류·중단 발생 즉시 (Errors and Interruptions)
