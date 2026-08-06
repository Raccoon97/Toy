# Recovery — 중단·빈 응답·재개 절차

## 언제 복구가 필요한가

| 증상 | 원인 |
|------|------|
| "Empty response after tool calls" 후 멈춤 | 도구 호출 뒤 모델이 빈 응답 생성 |
| Todo 2/7 상태에서 응답 종료 | 완료 판정 오류 |
| 파일 하나만 만들고 "완료" 보고 | 중간 write를 완료로 오판 |
| 새 세션 시작 | 컨텍스트 소실 |

## 복구 절차 (checkpoint-recovery 스킬)

```
checkpoint-recovery 스킬을 사용해줘.
<분석 작업 폴더>의 기존 상태와 산출물을 검증하고,
마지막 완료 Task와 중단된 Task를 찾아줘.
완료된 작업은 반복하지 말고,
다음에 실행할 정확한 Task 하나를 결정해.
이번에는 복구와 상태 갱신만 하고 실제 분석은 시작하지 마.
```

스킬이 하는 일: 상태 3파일 읽기 → `in-progress` Task 확인 → 실제 산출물
대조 → 마지막 검증 통과 Task 판정 → 재개 지점 결정 →
`recovery/latest_recovery.md` 저장 + 상태 정정. **분석은 시작하지 않는다.**

## 빈 응답이 발생했을 때 사용자가 할 일

1. 같은 세션이면: "이어서 진행해줘. 00_state.md와 task_queue.md 기준으로
   in-progress Task부터 확인해." 라고 입력
2. 새 세션이면: 위의 checkpoint-recovery 프롬프트 실행
3. 복구 결과의 "Resume from"을 확인한 뒤 해당 Task 하나만 지시

## 왜 복구가 가능한가

- Task 시작 전에 `in-progress`가 파일에 남는다 (끊겨도 흔적이 있다)
- `complete`는 산출물 검증 후에만 기록된다 (거짓 완료가 없다)
- 산출물 파일 자체가 존재 증명이다 (대화 기억이 필요 없다)

## 복구 후 재개 예

`recovery/latest_recovery.md`의 Resume from이
"Stage 2.2 — call_java_* 역검증부터"라면:

```
00_state.md와 recovery/latest_recovery.md를 읽고
Stage 2.2만 이어서 수행해. 다른 Stage는 수행하지 마.
```
