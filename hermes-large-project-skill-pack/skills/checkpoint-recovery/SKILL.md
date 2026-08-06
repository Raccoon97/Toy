---
name: checkpoint-recovery
description: 새 세션 또는 빈 응답·중단 이후, 상태 파일과 실제 산출물을 대조해 마지막 완료 Task와 정확한 재개 지점을 결정한다. 복구만 수행하고 분석은 시작하지 않는다.
---

# Checkpoint Recovery (v2 신규)

공통 규칙은 `large-project-orchestrator` SKILL.md의 R1~R7을 따른다.
이 스킬은 **복구 판정만** 한다. 사용자가 별도로 지시하기 전에는
실제 분석 작업을 시작하지 않는다.

## 사용 시점

- 새 세션에서 이어서 작업할 때 (가장 먼저 실행)
- 도구 호출 후 빈 응답(Empty response)으로 끊긴 뒤
- Todo가 남은 채 응답이 종료된 뒤
- `00_state.md`와 산출물이 불일치(invalid)로 판정된 뒤

## 복구 절차

1. `00_state.md` 읽기
2. `phase_manifest.md` 읽기
3. `task_queue.md` 읽기 — **`in-progress`로 남아 있는 Task를 우선 확인**
   (도구 호출 후 끊긴 작업의 흔적)
4. 실제 산출물 존재 여부 확인 (상태 파일 기록과 대조)
5. 마지막으로 **검증까지 통과한** 완료 Task 확인
6. 중간까지 작성된 파일 확인 (비어 있음/절반 작성 여부)
7. 다음 실행할 **정확한 Task 하나** 결정
8. 복구 결과 저장 후 종료 (분석 시작 금지)

`in-progress` Task의 산출물이 이미 완전하면 검증 후 `complete`로 승격하고,
불완전하면 해당 Stage를 재개 지점으로 지정한다. 완료된 작업은 반복하지 않는다.

## 복구 결과 저장

`analysis_workspace/recovery/latest_recovery.md` (한국어 서술, R5):

```
## Recovery Result
- Last completed task: Stage 2.1
- Interrupted task: Stage 2.2
- Valid artifacts:
  - candidate_connections.md
- Missing artifacts:
  - confirmed_connections.md
- Resume from:
  - call_java_* 로 시작하는 JNI callback 식별자 역검증부터 재개
- Files to read first:
  - 00_state.md
  - candidate_connections.md
  - <프로젝트A>_interfaces.md
  - <프로젝트B>_interfaces.md
```

동시에 `00_state.md`의 Last Handoff 섹션과 `task_queue.md`의 상태를
실제 산출물 기준으로 정정한다.
