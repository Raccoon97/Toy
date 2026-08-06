# Task Queue

> 작업 시작 전에 해당 Task를 `in-progress`로 변경하고,
> **산출물 검증 후에만** `complete`로 변경한다.
> 도구 호출 후 응답이 끊긴 경우 다음 실행에서 `in-progress` Task를
> checkpoint-recovery로 자동 복구한다.

| Order | Task ID | Phase | Stage | Description | Input | Output | Status | Attempts | Last error |
|---:|---|---|---|---|---|---|---|---:|---|
| 1 | P0-S1 | 0 | 0.1 | 경로 검증 | - | 00_state.md 갱신 | queued | 0 | |
| 2 | P0-S2 | 0 | 0.2 | 규칙 등록 | - | 00_state.md 갱신 | queued | 0 | |

<!--
상태 값 (이 7개만 사용):
  queued / in-progress / complete / paused / blocked / failed / skipped
-->
