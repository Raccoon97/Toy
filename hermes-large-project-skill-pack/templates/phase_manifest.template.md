# Phase Manifest

> 각 Phase의 필수 산출물과 완료 조건을 기계적으로 확인하기 위한 문서.
> phase-validator가 이 문서를 기준으로 판정한다.

# Phase 0 Manifest
## Required Stages
| Stage | Required artifact | Required sections | Status |
|---|---|---|---|
| 0.1 Path Validation | 00_state.md (Target Projects) | 경로·접근 검증 결과 | |
| 0.2 Rule Registration | 00_state.md (Scope/Exclusion Rules) | 범위·제외 규칙 | |
| 0.3 Workspace Init | task_queue.md, phase_manifest.md | 초기 Task 목록 | |
## Completion Rule
Phase 0 is complete only when:
- 모든 대상 경로 검증 완료
- 작업 폴더 존재
- 00_state.md / task_queue.md / phase_manifest.md 존재
- 제외 규칙 저장 완료

# Phase 2 Manifest (예시)
## Required Stages
| Stage | Required artifact | Required sections | Status |
|---|---|---|---|
| 2.1 Candidate Discovery | candidate_connections.md | 후보 표 | |
| 2.2 Bidirectional Verification | confirmed_connections.md | 양방향 근거 표 | |
| 2.3 Unmatched Endpoint Analysis | unmatched_endpoints.md | 분류 표 | |
| 2.4 Trace Queue Generation | trace_queue.md | FLOW-ID 표 | |
| 2.5 Phase Validation | validation/phase_02_validation.md | 판정 결과 | |
## Completion Rule
Phase 2 is complete only when:
- Stage 2.1 complete
- Stage 2.2 complete
- Stage 2.3 complete
- Stage 2.4 complete
- Stage 2.5 complete
- all required artifacts validated
- 00_state.md updated

<!-- Phase 1/3/4/5도 같은 형식으로 작성한다.
     Phase 3은 FLOW-ID별로 Stage 3.x.1~3.x.7을 나열한다. -->
