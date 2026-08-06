# Usage — 단계별 사용법

## 준비

1. 스킬 설치: `scripts\install.bat` (README 참고)
2. 분석 산출물 폴더 결정 (예: `D:\work\analysis`) — 소스 저장소 밖 권장
3. 첫 프롬프트 작성: `templates\first_prompt.txt` 를 복사해 경로를 채운다

## 단계별 진행

### 1) Project Index

```
templates\first_prompt.txt 내용 붙여넣기
+ "이번 세션에서는 프로젝트 A의 인덱스만 생성해줘."
```

산출물: `structure.md`, `interfaces.md`, `symbols.md` (프로젝트별)

### 2) Communication Discovery

```
00_state.md 를 읽고 이어서 진행해줘.
이번 세션에서는 Communication Discovery 단계만 수행하고
trace_queue.md 까지 만든 뒤 체크포인트를 저장해줘.
```

산출물: `candidate_connections.md`, `confirmed_connections.md`,
`unmatched_endpoints.md`, `trace_queue.md`

### 3) Flow 추적 (반복)

```
00_state.md 를 읽고 trace_queue.md 의 다음 FLOW-ID 하나만 추적해줘.
끝나면 flow 문서와 체크포인트를 저장하고 멈춰줘.
```

산출물: `flow_FLOW-001.md`, `flow_FLOW-002.md`, …

### 4) Cross Validation + 최종 병합

```
00_state.md 를 읽고 Cross Validation 을 수행한 뒤,
architecture-report-assembler 로 최종 문서를 생성해줘.
원본 프로젝트를 처음부터 다시 분석하지 마.
```

산출물: `cross_project_communication_architecture.md`

## 세션이 끊겼을 때 (Resume)

새 세션에서 딱 이것만 보내면 된다.

```
<분석 폴더>/00_state.md 를 읽고 "다음 작업"부터 이어서 진행해줘.
완료된 작업은 다시 분석하지 마.
```

## 자주 쓰는 지시어

| 상황 | 프롬프트 |
|------|----------|
| 특정 기능 우선 | "trace_queue 에서 <기능> 관련 FLOW를 우선순위 최상단으로 올려줘" |
| 컨텍스트가 길어짐 | "지금 즉시 00_state.md 에 체크포인트 저장해줘" |
| 검색 낭비 의심 | "Search Ledger 를 보여주고 중복 검색이 있는지 확인해줘" |
| 특정 경로 제외 | "<경로> 를 제외 경로에 추가하고 이후 검색에서 빼줘" |
