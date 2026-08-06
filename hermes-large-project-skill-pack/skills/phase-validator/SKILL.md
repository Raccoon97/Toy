---
name: phase-validator
description: 현재 Stage/Phase의 완료 조건을 산출물 파일 기준으로 기계적으로 판정한다. complete/incomplete/blocked/paused/invalid 상태를 결정하며, 통과 전에는 다음 Phase 이동을 막는다.
---

# Phase Validator (v2 신규)

공통 규칙은 `large-project-orchestrator` SKILL.md의 R1~R7을 따른다.
이 스킬은 **판정만** 한다. 산출물을 새로 만들거나 수정하지 않는다
(검증 결과 문서 제외).

## 검사 항목

1. 현재 Stage의 완료 조건 (`phase_manifest.md` 기준)
2. 필수 파일 존재 여부
3. 파일 크기 / 비어 있음 여부
4. 필수 Heading 존재
5. 필수 표 존재 (헤더 행 확인)
6. 중복 ID (FLOW-ID, Task ID)
7. `00_state.md`와 실제 산출물 일치 여부
   (완료 목록에 있는데 파일이 없으면 invalid)
8. confirmed/candidate 충돌 (같은 항목이 양쪽에 있으면 실패)

## 판정 상태

| 상태 | 의미 | 다음 Phase 이동 |
|------|------|----------------|
| complete | 모든 조건 충족 | 가능 |
| incomplete | 산출물/섹션 누락 | **불가** |
| blocked | 외부 요인으로 검증 불가 | **불가** |
| paused | 검증 도중 정상 중단 | **불가** |
| invalid | 상태 파일과 실제 불일치 | **불가** |

## 검증 결과 저장

`analysis_workspace/validation/` 아래에 한국어로 저장 (R5):

```
validation/
├─ phase_01_validation.md
├─ phase_02_validation.md
├─ FLOW-001_validation.md
└─ final_report_validation.md
```

각 문서에는 검사 항목별 통과/실패, 실패 사유, 누락 파일 목록,
권장 다음 Task를 기록한다.

## 판정 후 행동

- complete → `00_state.md`·`task_queue.md` 갱신, 다음 Task 기록
- incomplete → 누락 항목을 다음 Task로 등록 (완료라고 보고 금지)
- invalid → 불일치 내역을 `00_state.md`의 Errors and Interruptions에 기록하고
  checkpoint-recovery 실행을 권고
