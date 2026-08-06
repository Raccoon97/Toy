# Context Management — 압축 대응과 세션 Budget (v2.1)

약 64K 컨텍스트의 로컬 LLM을 기준으로 한다.
압축은 Hermes 런타임 기능이므로 스킬이 끌 수 있다고 가정하지 않는다.
목표는 다섯 가지다.

1. 압축 전에 중요한 상태를 파일에 저장
2. 대화에 불필요한 대용량 내용을 쌓지 않음
3. 압축 후에도 파일을 통해 정확히 복구
4. 한 세션 안에서 압축이 반복되기 전에 일찍 정상 중단
5. 새 세션에서 정확한 다음 작업부터 재개

## 세션 Budget (context-budget-manager)

토큰 사용률을 읽을 수 있으면 그 값을, 없으면 대체 지표를 사용한다.

| 지표 | 세션 상한 | 비고 |
|------|----------|------|
| 파일 읽기 | 5개 | 존재 확인·짧은 상태 파일은 경량 작업으로 제외 가능 |
| 소스 상세 읽기 | 800줄 | |
| 검색 호출 | 8회 | |
| 한 검색 결과 | 30건 | 초과 시 범위 세분화 |
| 도구 호출 | 20회 | |
| 함수 상세 분석 | 10개 | 권장 Batch 5~10개 |
| 대형 문서 생성 | 1개 | |

상한 도달(red) 시: 진행 중 Batch 마무리 → Queue·Coverage·`00_state.md` 갱신
→ 다음 Function/Task ID 저장 → **paused 종료**. 새 대형 작업 금지.

**세션 완료 ≠ 파일 완료, Batch 완료 ≠ 파일 완료.** 남은 함수는 다음
세션이 이어서 분석한다. 상한은 완전성 포기가 아니라 정상적인 끊김이다.

## 압축 감지와 즉시 행동

감지 신호: 압축 시작/완료 메시지, 이전 내용 요약 출현, 수행한 작업 재질문,
경로·Function ID 망각, Todo 진행률 불일치, 동일 검색 반복, 기생성 파일 재생성 시도.

| 발생 횟수 | 행동 |
|----------|------|
| 1회 | 작업 확장 금지 → 상태·Queue 검증 → 현재 Batch만 완료 → 다음 작업 기록 → paused |
| 2회+ | 즉시 체크포인트 저장 → 분석 중단 → 다음 작업 = checkpoint-recovery → 완료 보고 금지 |

압축 후 복구 검증(대화 기억 vs 5개 파일 항목 대조)은
`checkpoint-recovery` SKILL.md 참조. 불일치 시 파일이 이긴다.

## 대화 컨텍스트 최소화 (공통 규칙 R8)

- 파일 전체를 대화에 재출력 금지, 긴 코드 블록 복사 금지
- Tool 결과 반복 요약 금지
- 분석 완료 함수는 함수 분석 파일에 저장 (대화에 유지 금지)
- 이전 Batch 결과를 다음 Batch 대화로 불러오지 않음 — Queue와 최소 인덱스만
- 최종 보고 전까지 전체 문서 병합 금지, Mermaid는 Flow 완료 시 1회
- 검색 결과 원문은 Evidence 파일로, 대화에는 식별자·건수만

## 작업 폴더 분리 구조

`00_state.md`가 커지면 그 자체가 컨텍스트를 소비한다. 다음처럼 분리한다.

```
analysis_workspace/
├─ 00_state.md            ← 현재 상태 + 최근 Handoff만 (200줄 이내)
├─ task_queue.md
├─ search_ledger.md       ← 상세 검색 기록
├─ negative_searches.md   ← 결과 없던 검색
├─ function_inventory/    ← 파일별 함수 분석 결과
├─ function_queue/        ← 파일별 함수 큐 (templates/function_queue.template.md)
├─ evidence/
│  └─ searches/           ← 검색 결과 원문 (SEARCH-xxx_results.md)
├─ handoff/               ← 세션 인계 기록
└─ archive/               ← 오래된 완료 항목
```

00_state.md가 200줄을 초과하면: 오래된 완료 항목 → archive,
현재 Phase·다음 작업 요약만 유지, 확정 사실 전체 목록 → 별도 문서.
완료된 사실은 어디로 옮기든 **손실하지 않는다**.

## 최소 재개 Context

새 세션에서 **최대 4개 파일만** 초기 로드한다:
`00_state.md`, `task_queue.md`, 현재 파일 function_queue, 현재 Flow/Batch 문서.
전체 인덱스·전체 Flow·전체 Ledger·전체 Evidence·최종 보고서 초안은
매 세션 읽지 않는다. checkpoint-recovery가 Files to read first를 생성한다.

## 대량 검색 결과 처리

1. 검색 결과 원문을 `evidence/searches/SEARCH-001_results.md`에 저장
2. 활성 대화에는 결과 수와 파일 경로만 유지
3. 10~20개 단위로 분할 검토, 검토 완료 위치 기록
4. 다음 세션은 미검토 결과부터 재개

```
Total hits: 146
Reviewed: 30
Remaining: 116
Next result: 31
```

## 함수 인벤토리 / 상세 분석 분리

함수 120개짜리 파일을 처음부터 전부 상세 읽지 않는다.

- 1단계 (인벤토리): 함수명·시작줄·종료줄·signature·제외 여부만 수집.
  **본문은 컨텍스트에 넣지 않는다**
- 2단계 (상세): function_queue 기준 세션당 5~10개씩 Batch 분석

## Hermes 압축 설정 조정 가이드

> **주의**: 아래 키 이름과 값 형식은 예시다. 적용 전에 **설치된 Hermes
> 버전의 설정 스키마 또는 실제 config 출력**에서 해당 키가 실제로
> 존재하는지 확인하라. 존재하지 않는 키를 임의로 추가하지 마라.

자주 압축되는 설정의 전형적인 예:

```
Context Compression
  Enabled: yes
  Threshold: 50%        ← 너무 낮음 (절반만 차도 압축)
  Target ratio: 20%     ← 압축 후 남는 정보가 너무 적음
  Protect last: 20      ← 최근 메시지 보호가 과도해 압축 효율 저하
```

권장 **시작점** (확정값 아님 — 환경에서 조정):

```
threshold: 70%
target ratio: 30~40%
protect last: 8~12 messages
protect first: 3 messages
```

- threshold를 90%까지 올리는 것은 권장하지 않는다 — 컨텍스트가 거의 찬
  상태에서는 압축 전에 모델 정확도가 먼저 떨어진다.
  **70% 부근에서 압축이 오기 전에 스킬이 체크포인트를 저장하고 세션을
  정상 종료하는 구조가 더 안전하다** (이 팩의 Budget 상한이 그 역할).

## 권장 운용 리듬 (설정 변경 없이 즉시 효과)

한 세션당 함수 5~10개만 분석하고 종료하는 리듬을 기본으로 한다.

```
checkpoint-recovery 스킬을 사용해 상태를 복구해.
이번 세션에서는 현재 Function Queue에서 queued 상태인 함수 5개만 분석해.
5개 분석 후 Coverage와 00_state.md를 갱신하고 Paused로 종료해.
다음 파일이나 다음 Batch는 시작하지 마.
새 스킬 생성과 Self-improvement는 금지해.
```

압축이 시작되기 전에 정상적으로 끊고 다음 세션으로 넘어가는 것이
반복 압축보다 항상 낫다.
