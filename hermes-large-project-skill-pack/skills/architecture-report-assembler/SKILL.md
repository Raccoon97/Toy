---
name: architecture-report-assembler
description: 검증 완료된 체크포인트만 병합해 최종 아키텍처 문서를 생성한다. 원본 재분석 금지. Phase 5에서 사용.
---

# Architecture Report Assembler (v2)

공통 규칙은 `large-project-orchestrator` SKILL.md의 R1~R7을 따른다.

## v2 변경점

- **완료·검증된 Flow만** 확정 섹션에 포함한다
  (`validation/FLOW-xxx_validation.md`가 complete인 것만).
- Candidate와 Unmatched는 확정 섹션에 섞지 않고 **별도 섹션**으로 분리한다.
- 중복 Flow는 병합하고 병합 사실을 기록한다.
- 생성한 모든 Mermaid 블록의 문법을 검증한다 (participant 선언, 화살표,
  괄호 짝). 렌더링 불가능한 블록을 남기지 않는다.
- 최종 문서 생성 후 phase-validator로
  `validation/final_report_validation.md`를 생성한다.

## 입력 (모두 기존 산출물 — 원본 전체 재검색 금지)

- 프로젝트별 색인 3종, `confirmed_connections.md`, `unmatched_endpoints.md`,
  `candidate_connections.md`, `flow_*.md` 전체, `00_state.md`,
  `validation/` 문서들
- 원본 소스는 문서 간 모순 확인 시에만 최소 범위로 연다.

## 최종 산출물

`cross_project_communication_architecture.md` (서술부 한국어, R5):

1. 개요 (대상, 범위, 제외 범위)
2. 프로젝트 요약
3. 통신 아키텍처 전체도 (Mermaid flowchart)
4. **확정 플로우** — 검증 통과 Flow만, 요약 + 시퀀스 다이어그램
5. 통신 채널 카탈로그 (종류/송신/수신/식별자/근거)
6. **후보 연결** (candidate — 미확정임을 명시)
7. **미매칭 endpoint** (unmatched)
8. 미확인 사항 및 모순 ("모순 — 재확인 필요" 표시)
9. 부록: Search Ledger·Negative Searches 요약

## 완료 조건

- 최종 문서 존재, Mermaid 전체 문법 검증 통과
- 모든 주장에 근거 또는 "미확인" 표시
- `final_report_validation.md` 생성
- `00_state.md` 최종 갱신 (Status: 완료)
