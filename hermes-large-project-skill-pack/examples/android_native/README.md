# 예제: Android 앱 ↔ Android 시스템 서비스 (가상 프로젝트)

> 이 예제의 프로젝트·경로·식별자는 모두 가상이다.

## 시나리오

- `MediaApp` (Android 앱): 재생 UI
- `MediaCoreService` (Android 네이티브/시스템 서비스): AIDL + Binder 제공

## 이 조합에서 자주 나오는 연결 지점

| 채널 | 단서 |
|------|------|
| AIDL | `IMediaCore.aidl` — 인터페이스 정의는 서비스 쪽, stub/proxy는 양쪽 생성 |
| Binder | `ServiceManager.getService("mediacore")` 문자열 양쪽 검색 |
| Intent/Broadcast | `com.example.media.ACTION_TRACK_CHANGED` |
| Callback | `IMediaCoreCallback.aidl` (서비스 → 앱 역방향) |

## 포인트

- AIDL 메서드 하나가 FLOW-ID 하나가 되는 경우가 많다. 대기열을 메서드 단위로 쪼갠다.
- oneway 메서드는 비동기 — flow 표의 동기/비동기 칸을 정확히 기록한다.
- Binder 스레드풀 진입은 "프로세스/스레드 전환" 칸에 반드시 표기한다.
