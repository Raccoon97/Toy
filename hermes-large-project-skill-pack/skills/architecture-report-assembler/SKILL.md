---
name: architecture-report-assembler
description: 저장된 인덱스·통신 목록·플로우 문서를 병합해 최종 아키텍처 문서를 생성한다. 원본 소스를 재분석하지 않는다. large-project-orchestrator의 마지막 단계에서 사용.
---

# Architecture Report Assembler

기존 체크포인트 산출물만 읽어 최종 문서를 만든다.
**원본 프로젝트 전체를 다시 처음부터 분석하지 않는다.**

## 입력 (모두 기존 산출물)

- `structure.md`, `interfaces.md`, `symbols.md` (프로젝트별)
- `confirmed_connections.md`, `unmatched_endpoints.md`
- `flow_<FLOW-ID>.md` 전체
- `00_state.md` (확정 사실 / 미확인 사항)

원본 소스는 문서 간 모순이 발견된 지점을 확인할 때만 최소 범위로 연다.

## 최종 산출물

`cross_project_communication_architecture.md` 하나. 구성:

1. **개요** — 대상 프로젝트, 분석 범위, 제외 범위
2. **프로젝트 요약** — 프로젝트별 구조·역할 (인덱스 요약)
3. **통신 아키텍처 전체도** — Mermaid flowchart로 프로젝트 간 채널 총람
4. **기능별 상세 플로우** — 각 `flow_*.md`의 요약 + 시퀀스 다이어그램 인라인
5. **통신 채널 카탈로그** — 채널별 표 (종류, 송신, 수신, 식별자, 근거 경로:줄)
6. **미확인 사항** — `unmatched_endpoints.md` + 미확인으로 남긴 단계
7. **부록** — Search Ledger 요약 (검색했으나 없었던 식별자 포함)

## Cross Validation (병합 전 필수)

- 각 flow 문서의 endpoint가 `confirmed_connections.md`와 일치하는지 대조
- 같은 식별자가 문서마다 다른 의미로 쓰였는지 확인
- 불일치 발견 시: 최종 문서에 임의로 채우지 말고 해당 항목을
  "모순 — 재확인 필요"로 표시하고 `00_state.md`에 기록

## 완료 조건

- `cross_project_communication_architecture.md` 생성
- 모든 다이어그램이 Mermaid 문법 오류 없이 렌더링됨
- 문서 내 모든 주장에 근거(경로:줄) 또는 "미확인" 표시가 있음
- `00_state.md` 최종 갱신 (현재 단계 = 완료)
