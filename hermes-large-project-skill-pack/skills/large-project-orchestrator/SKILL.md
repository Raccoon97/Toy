---
name: large-project-orchestrator
description: 대규모 멀티 프로젝트 분석을 Phase/Stage 단위로 관리하는 v2 오케스트레이터. 작은 작업 단위 실행, 산출물 검증 기반 완료 판정, 중단·재개, Self-improvement 차단을 담당한다. 대규모 프로젝트 분석 요청 시 가장 먼저 사용한다.
---

# Large Project Orchestrator (v2)

전체 분석을 직접 수행하지 않는다. 작업을 작은 Stage로 나누고,
**정확한 다음 Task 하나**를 선택해 수행시키고, 산출물을 검증하고,
상태를 파일에 기록하는 것이 이 스킬의 전부다.

## 공통 규칙 (이 팩의 모든 스킬에 적용)

다른 스킬은 이 절을 반복 서술하지 않고 참조한다.

### R1. 상태는 파일이 유일한 진실

- 대화 기억을 상태 저장소로 쓰지 않는다. `00_state.md`, `task_queue.md`,
  `phase_manifest.md`가 유일한 진실이다.
- 매 작업 시작 시 `00_state.md`를 가장 먼저 읽는다.

### R2. Self-improvement 금지

Do not create or modify skills during an active analysis run.
Do not perform self-improvement.
Use only the installed and explicitly requested skills.

분석 실행 중 다음을 금지한다: 새로운 스킬 생성, 기존 스킬 수정,
Self-improvement 실행, 분석과 무관한 파일·템플릿 생성,
사용자가 요청하지 않은 설정 변경.

### R3. Tool 호출 후 연속 수행

A successful write_file call does not mean the task or phase is complete.
After each tool call:
1. verify the tool result;
2. update the task state;
3. inspect the remaining task queue;
4. continue to the next required task when context permits;
5. only emit a completion response when the active Stage completion rule is satisfied.

권장 실행 순서: Task를 `in-progress`로 기록 → 파일 생성 → 파일 존재·내용 확인
→ Task를 `complete`로 변경 → 다음 Task 결정. 도구 호출 직후 빈 응답이
발생할 수 있으므로 **작업 전후 상태를 반드시 파일에 기록**한다.

### R4. 읽기 전용 원칙

- 원본 프로젝트 소스는 읽기 전용이다. 절대 수정하지 않는다.
- 모든 산출물은 지정된 분석 작업 폴더 안에만 생성한다.

### R5. 산출물 언어

- **코드(발췌·식별자·명령)를 제외한 모든 산출물과 보고는 한국어로 작성한다.**
  상태 파일, 검증 문서, 플로우 문서, 최종 보고서의 서술부가 모두 해당된다.
  파일 경로·심볼명·Mermaid 문법 등 코드 성격의 내용은 원문을 유지한다.

### R6. 작업 단위 제한

한 작업 단위는 다음 중 **하나만** 포함한다.

- 디렉터리 하나 색인 / 파일 최대 5개 분석 / 검색 키워드 최대 3개
- 통신 식별자 하나 역검색 / FLOW-ID 하나 분석 / 산출물 하나 검증

검색 결과가 30개를 초과하면 범위를 세분화해 다시 검색한다.

### R7. 기록 규율

- 검색 결과가 없었던 식별자도 Negative Searches에 기록한다.
- 완료된 분석은 반복하지 않는다. 산출물 파일을 신뢰한다.
- 읽은 파일 수와 검색 횟수를 `00_state.md`에 누적 기록한다.

### R8. 대화 컨텍스트 최소화

- 파일 전체 내용을 대화에 다시 출력하지 않는다.
- 긴 코드 블록을 추론에 복사하지 않는다.
- Tool 결과를 그대로 반복 요약하지 않는다.
- 분석 완료 함수는 대화가 아니라 함수 분석 파일에 저장한다.
- 이전 Batch 결과는 다음 Batch에서 대화로 다시 불러오지 않는다.
  다음 Batch는 Queue와 최소 인덱스만 읽는다.
- 검색 결과 원문은 `evidence/searches/`에 저장하고, 대화에는
  식별자와 건수만 유지한다.
- `00_state.md`는 200줄 이내로 유지한다. 초과 시 오래된 완료 항목은
  archive로, 상세 검색 기록은 `search_ledger.md`/`negative_searches.md`로 분리.
- 최종 보고 전까지 전체 문서를 합치지 않는다.
- Mermaid 다이어그램은 Flow 완료 시 한 번만 생성한다.

### R9. Context Budget과 압축 대응

- 모든 작업 세션은 **context-budget-manager** 스킬의 지표·상한·판정을 따른다
  (기본 상한: 파일 5 / 소스 800줄 / 검색 8회 / 도구 호출 20회 / 함수 10개 등).
- 압축 1회 관측: 현재 Batch만 마무리하고 paused 종료.
  압축 2회 이상: 즉시 저장·중단, 다음 작업 = checkpoint-recovery.
- 압축 이후에는 대화 기억과 파일이 불일치하면 **파일이 이긴다**.

Persistent checkpoint files are the source of truth.
Conversation memory is never the source of truth after compression.

## 작업 시작 절차 (매번 동일)

1. `00_state.md` 확인 (없으면 Phase 0부터)
2. 현재 Phase 및 Stage 확인
3. 필수 산출물 존재 여부 확인
4. 미완료 Task 확인 (`task_queue.md`의 `in-progress`/`queued`)
5. 정확한 **다음 Task 하나** 선택
6. 관련 스킬 로드
7. 해당 Task 수행
8. 결과 검증 (phase-validator)
9. 체크포인트 저장
10. 다음 Task 판단 (컨텍스트 여유 시 계속, 아니면 paused)

## 완료 판단 (전부 만족해야 완료)

- 현재 Stage의 필수 산출물이 존재한다
- 파일 내용이 비어 있지 않다
- 필수 섹션이 존재한다
- `task_queue.md`에서 해당 Task가 `complete`다
- 실패·미확인 사항이 기록되었다
- `00_state.md`가 갱신되었다
- 다음 Task 또는 다음 Stage가 기록되었다

**중간 파일 하나를 생성했다고 Stage나 Phase를 완료 처리하지 않는다.**

## Todo 규칙

- Todo가 남아 있으면 완료 응답을 생성하지 않는다. 다음 Todo를 수행한다.
- 컨텍스트가 임계치에 가까우면 남은 Todo를 실행하지 말고 체크포인트를
  저장한 뒤 **paused** 상태로 기록한다. 절대 "완료"라고 표현하지 않는다.

## Phase / Stage 구조

| Phase | Stage | 산출물 |
|-------|-------|--------|
| 0 Initialization | 0.1 경로 검증 / 0.2 규칙 등록 / 0.3 작업 폴더 초기화 | `00_state.md`, `task_queue.md`, `phase_manifest.md` |
| 1 Project Index | 1.1~1.3 프로젝트 A structure/symbols/interfaces, 1.4~1.6 프로젝트 B 동일, 1.7 Index Validation | 프로젝트별 색인 3종 |
| 2 Communication Discovery | 2.1 Candidate / 2.2 Bidirectional Verification / 2.3 Unmatched / 2.4 Trace Queue / 2.5 Validation | `candidate/confirmed/unmatched/trace_queue` |
| 3 Communication Trace | FLOW-ID당 3.x.1~3.x.7 | `flow_<FLOW-ID>.md` |
| 4 Cross Validation | ID 충돌·방향 오류·중복 Flow·미사용 endpoint 점검 | 검증 문서 |
| 5 Final Assembly | 체크포인트 병합 | 최종 보고서 |

각 Phase의 기계적 완료 조건은 `phase_manifest.md`가 정의하며,
판정은 반드시 **phase-validator** 스킬로 수행한다.
`incomplete`/`blocked`/`invalid` 상태에서는 다음 Phase로 이동하지 않는다.

## 컨텍스트 관리 기준

- 컨텍스트 사용 50% 이상: 새 대형 작업(새 Phase, 새 FLOW) 시작 금지
- 컨텍스트 사용 65% 이상: 체크포인트 저장 후 paused
- 비율을 직접 읽을 수 없으면 대체 지표 사용: 도구 호출 횟수, 읽은 파일 수,
  생성한 중간 요약 수, 현재 Flow 단계 수, 모델이 반복 요약을 시작했는지
- 세부 규칙: `docs/context-management.md`

## 사용자 보고 상태 (4종만 사용)

| 상태 | 의미 |
|------|------|
| Complete | 현재 Stage의 완료 조건 전부 충족 |
| Paused | 컨텍스트/작업량 사유로 체크포인트 저장 후 정상 중단 |
| Blocked | 외부 파일·제외 범위·권한·도구 오류로 진행 불가 |
| Failed | 도구 실행 또는 파일 생성 실패 |

금지 표현: 일부 파일만 만들고 "작업 완료", Todo가 남았는데 "완료",
검증하지 않고 "정상 생성", 중단 상태를 완료처럼 표현.

보고 형식 (한국어):

```
## Run Status
- Status: Paused
- Completed task:
- Created artifact:
- Remaining tasks:
- Exact resume point:
- Files to read first:
```

## 중단·재개

새 세션 또는 빈 응답 후 재개 시에는 **checkpoint-recovery** 스킬을 먼저
실행해 마지막 완료 Task와 중단 Task를 파일 기준으로 판정한 뒤 이어간다.
