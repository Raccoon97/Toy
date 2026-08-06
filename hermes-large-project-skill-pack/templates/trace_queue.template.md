# Trace Queue

> communication-discovery가 생성하고, communication-tracer가 하나씩 소비한다.
> 한 세션에서 FLOW 하나만 분석한다.

## 대기열

| FLOW-ID | 기능 요약 | 채널 종류 | 송신 (프로젝트/경로:줄) | 수신 (프로젝트/경로:줄) | 상태 |
|---------|----------|-----------|------------------------|------------------------|------|
| FLOW-001 | <예: 기기 동기화 시작> | Intent | AppShell/src/.../SyncTrigger.java:42 | DeviceCore/svc/.../SyncReceiver.cpp:118 | 대기 |
| FLOW-002 | | | | | 대기 |

<!-- 상태: 대기 / 진행중 / 완료(flow_FLOW-xxx.md) / 보류(사유) -->

## 우선순위 메모
<!-- 사용자 지정 기능 > 고빈도 경로 > 나머지 -->
