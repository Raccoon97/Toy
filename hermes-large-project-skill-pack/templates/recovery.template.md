# Recovery Result

> checkpoint-recovery 스킬이 생성한다.
> 저장 위치: analysis_workspace/recovery/latest_recovery.md

## Recovery Result
- Last completed task: <검증까지 통과한 마지막 Task>
- Interrupted task: <in-progress로 남아 있던 Task>
- Valid artifacts:
  - <존재하고 내용이 완전한 파일>
- Missing artifacts:
  - <상태 파일에는 있으나 실제로 없는/불완전한 파일>
- Resume from:
  - <다음에 수행할 정확한 작업 한 줄 (식별자 그대로)>
- Files to read first:
  - 00_state.md
  - <재개에 필요한 최소 파일>

## 상태 정정 내역
<!-- task_queue.md / 00_state.md에서 정정한 항목 -->

## 주의
- 이 복구 실행에서는 실제 분석을 시작하지 않았다.
- 완료된 작업은 반복하지 않는다.
