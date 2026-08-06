# Migration — v1에서 v2로

기존 v1 사용자가 만든 분석 산출물은 **그대로 활용**한다.
기존 파일을 삭제하거나 덮어쓰지 않는다.

## 활용 가능한 기존 파일

```
00_state.md
01_project_index/
02_communication_index/
03_flows/
04_evidence/
05_final/
```

## v2 최초 실행 시 절차

1. **기존 구조 탐지** — 분석 폴더에서 위 파일·폴더 존재 확인
2. **백업** — `analysis_workspace/migration/backup_v1/` 로 복사
3. **상태 파일 변환/보완** — 기존 `00_state.md` 내용을 v2 템플릿 구조로
   옮기고, 없던 섹션(Task Queue 연동, Negative Searches, Last Handoff 등)을
   추가한다. 기존 기록은 삭제하지 않는다
4. **기존 완료 산출물 검증** — phase-validator로 색인·연결 문서·flow 문서를
   검사해 Artifacts 표에 Validated 여부 기록
5. **누락 Task만 Queue 등록** — 검증을 통과한 산출물의 Task는 complete로,
   누락·불완전한 것만 queued로 등록
6. **완료된 분석은 반복하지 않는다**

## 마이그레이션 결과 저장

`analysis_workspace/migration/v1_to_v2_report.md` (한국어):

```
## v1 → v2 Migration Report
- 탐지된 v1 산출물:
- 백업 위치:
- 검증 통과 (재분석 불필요):
- 불완전/누락 (Queue 등록됨):
- 변환된 상태 파일 섹션:
- 다음 Task:
```

## 마이그레이션 프롬프트 예

```
large-project-orchestrator 스킬을 사용해줘.
C:\Work\analysis_workspace 에 v1 분석 산출물이 있다.
docs/migration-v1-to-v2.md 절차대로:
기존 구조를 탐지·백업하고, v2 상태 파일로 보완하고,
기존 산출물을 검증해서 누락된 Task만 Queue에 등록해.
완료된 분석은 반복하지 마. 이번 세션에서는 마이그레이션만 수행해.
```
