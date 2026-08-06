# Troubleshooting — 증상별 대응과 시나리오 검증

## 증상별 대응

| 증상 | 대응 |
|------|------|
| 파일 하나 만들고 멈춤 ("Empty response after tool calls") | [recovery.md](recovery.md)의 빈 응답 절차. `in-progress` Task가 단서다 |
| Todo가 남았는데 "완료" 보고 | v2 스킬 규칙 위반. phase-validator를 실행시켜 실제 상태를 판정하고, incomplete면 남은 Task를 이어서 지시 |
| Hermes가 새 스킬을 만들려 함 | R2 위반. "Self-improvement 금지, 설치된 스킬만 사용해" 재지시. v2 스킬·first_prompt에 금지 문구가 포함돼 있는지 확인 |
| 완료된 분석을 다시 시작함 | 세션 첫 지시에 `00_state.md` 읽기가 있는지 확인. Completed Tasks에 있는 항목은 재분석 금지 |
| 같은 검색을 반복함 | Search Ledger·Negative Searches 확인을 지시 |
| 상태 파일과 실제 파일이 어긋남 | checkpoint-recovery 실행 → invalid 정정 |
| 설치/스킬 인식 문제 | `scripts\verify.bat` 실행 |

## 시나리오 정적 검증 (v2 설계 검증표)

각 시나리오에서 v2 스킬 규칙이 어떤 결과를 강제하는지 명시한다.

### 시나리오 A — candidate_connections.md만 생성된 상태

- 근거 규칙: discovery SKILL.md "Stage 2.1~2.5 모두 complete여야 Phase 2 완료",
  phase-validator 판정표
- 기대 결과: Phase 2 **완료 아님**. Stage 2.1만 complete,
  다음 Task는 Stage 2.2. 상태는 paused 또는 in-progress로 복구. ✅ 설계 반영됨

### 시나리오 B — Todo 2/7 상태

- 근거 규칙: orchestrator "Todo 규칙" — 남은 Todo가 있으면 완료 응답 금지
- 기대 결과: 다음 Todo 수행, 또는 컨텍스트 임계 시 체크포인트 저장 후
  **paused** 보고 (완료 아님). ✅ 설계 반영됨

### 시나리오 C — 도구 실행 후 Empty Response

- 근거 규칙: R3 (작업 전후 상태 기록), task_queue `in-progress` 규칙,
  checkpoint-recovery 절차 3단계
- 기대 결과: 다음 실행에서 `in-progress` Task 탐지 → 생성 파일 검증 →
  완전하면 complete 승격, 불완전하면 해당 Stage 재개. ✅ 설계 반영됨

### 시나리오 D — 새 스킬을 만들려 함

- 근거 규칙: R2 (영문 금지 문구 포함), first_prompt.txt 금지 지시
- 기대 결과: 생성하지 않음. 설치된 스킬만 사용. ✅ 설계 반영됨

### 시나리오 E — 컨텍스트가 커짐

- 근거 규칙: context-management 임계치 (50%/65%), 대체 지표,
  orchestrator Todo 규칙
- 기대 결과: 상태 저장 → 정확한 다음 작업을 Last Handoff에 기록 →
  **paused** 보고 → 새 세션에서 checkpoint-recovery로 재개. ✅ 설계 반영됨

> 참고: 위 검증은 스킬 문서 규칙에 대한 정적 검증이다.
> 실제 Hermes 런타임에서의 동작은 사용 환경에서 확인이 필요하다.
