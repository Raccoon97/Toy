# Function Queue — <프로젝트/상대경로/파일명>

> 인벤토리 단계에서는 함수 본문을 컨텍스트에 넣지 않는다.
> 상세 분석은 Queue 기준 한 세션 5~10개씩만 진행한다.
> 저장 위치: analysis_workspace/function_queue/<파일별>.md

## Coverage
- Total functions:
- Analyzed:
- Remaining:
- Next function ID:

## Inventory (1단계 — 이름/줄/signature만)
| Function ID | 이름 | 시작줄 | 종료줄 | Signature | 제외 여부 | 상태 |
|---|---|---:|---:|---|---|---|
| FUNC-001 | nativeStartSync | 120 | 158 | (JNIEnv*, jobject) -> jint | - | queued |
| FUNC-002 | onSyncDone | 160 | 190 | (int result) -> void | - | queued |

<!-- 상태: queued / in-progress / complete / skipped(사유) -->

## Batch 기록
| Batch | Function IDs | 세션 | 결과 저장 위치 |
|---|---|---|---|
| B1 | FUNC-001 ~ FUNC-005 | YYYY-MM-DD | function_inventory/<파일>_analysis.md |
