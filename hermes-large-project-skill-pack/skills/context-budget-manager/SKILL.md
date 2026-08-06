---
name: context-budget-manager
description: 세션의 컨텍스트 예산을 추적하고, 대형 작업 가능 여부·체크포인트·Paused 시점을 판정한다. Context Compression이 반복되기 전에 세션을 정상 종료시키는 것이 목적이다. 모든 작업 세션에서 orchestrator와 함께 사용한다.
---

# Context Budget Manager (v2.1 신규)

공통 규칙은 `large-project-orchestrator` SKILL.md의 R1~R9를 따른다.
압축은 Hermes 런타임 기능이므로 **스킬이 비활성화할 수 있다고 가정하지 않는다.**
이 스킬의 목표는 압축이 오기 전에 저장하고, 일찍 정상 중단하는 것이다.

## 추적 지표

Hermes가 실제 토큰 사용률을 제공하면 그 값을 우선 사용한다.
제공하지 않으면 아래 대체 지표를 세션 내내 누적 추적한다.

```
files_read              읽은 파일 수
source_lines_read       상세 읽은 소스 줄 수
search_calls            검색 실행 횟수
search_hits             검색 결과 건수 합
tool_calls              도구 호출 횟수
functions_analyzed      상세 분석 완료 함수 수
large_outputs_received  대형 출력(긴 도구 결과) 수신 수
compression_events      압축 발생/징후 관측 수
```

값은 `00_state.md`의 **Context Budget** 섹션에 기록한다.
단순 파일 존재 확인이나 짧은 상태 파일 읽기는 경량 작업으로 분류해
`files_read`에 세지 않아도 된다.

## 기본 실행 Budget (토큰 비율을 알 수 없을 때)

| 지표 | 세션 상한 |
|------|----------|
| 파일 읽기 | 5개 |
| 소스 상세 읽기 | 800줄 |
| 검색 호출 | 8회 |
| 한 검색 결과 | 30건 (초과 시 범위 세분화) |
| 도구 호출 | 20회 |
| 함수 상세 분석 | 10개 |
| 대형 문서 생성 | 1개 |

## Budget status 판정

| 상태 | 조건 | 행동 |
|------|------|------|
| green | 모든 지표 상한의 60% 미만 | 정상 진행 |
| yellow | 하나라도 60% 이상 | 새 대형 작업 시작 금지, 현재 Batch만 마무리 |
| red | 하나라도 상한 도달 또는 압축 1회 관측 | 아래 "상한 도달 절차" 즉시 실행 |
| unknown | 추적 실패 | yellow로 간주 |

## 상한 도달 절차 (red)

1. 진행 중 Batch를 마무리 (새 항목 추가 금지)
2. `task_queue.md` / function_queue 갱신
3. Coverage(검토 진행률) 갱신
4. `00_state.md` 갱신 (Context Budget + Last Handoff)
5. 정확한 다음 Function ID 또는 Task ID 저장
6. **paused로 종료** (Stop reason 기록)
7. 새 대형 작업을 시작하지 않음

**중요**: 세션 완료 ≠ 파일 완료, Batch 완료 ≠ 파일 완료.
상한은 분석 완전성을 포기하는 것이 아니라, 남은 함수를 다음 세션에서
이어서 분석하기 위한 정상적인 끊김이다.

## 압축(Compression Event) 감지 신호

다음이 관측되면 `compression_events`를 +1 하고 기록한다.

- Context Compression 시작/완료 메시지
- 이전 내용 요약 메시지 출현
- 모델이 이미 수행한 작업을 다시 질문
- 파일 경로나 Function ID를 잊음
- Todo 진행률이 이전 상태와 불일치
- 같은 검색을 반복
- 이미 생성된 파일을 다시 생성하려 함

## 압축 발생 시 행동

**1회 발생**: 현재 작업 확장 금지 → 상태 파일·Queue 즉시 검증 →
현재 Batch만 완료 → 다음 작업 기록 → **paused 종료**.
압축 후 같은 세션에서 여러 Batch를 계속하지 않는다.

**2회 이상 발생**: 즉시 체크포인트 저장 → 분석 중단 →
다음 작업을 `checkpoint-recovery 실행`으로 지정 → **완료라고 보고하지 않음**.

압축 후 복구 검증(대화 기억 vs 파일 대조)은 checkpoint-recovery가 수행한다.

Persistent checkpoint files are the source of truth.
Conversation memory is never the source of truth after compression.
