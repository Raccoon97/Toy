# Examples — 시나리오별 예제

`examples/` 폴더의 세 가지 가상 시나리오를 통해 적용 방법을 보여준다.
**모든 프로젝트·경로·식별자는 가상이며, 실제 회사 코드가 아니다.**

| 시나리오 | 조합 | 핵심 채널 | 문서 |
|----------|------|-----------|------|
| C++ 데몬 ↔ Android 앱 | NDK/JNI | JNI, Unix Socket, Callback | [examples/cpp_android/README.md](../examples/cpp_android/README.md) |
| Qt HMI ↔ C++ 서비스 | 데스크톱/임베디드 | QLocalSocket, Message ID, 공유 메모리 | [examples/qt_cpp/README.md](../examples/qt_cpp/README.md) |
| Android 앱 ↔ 시스템 서비스 | AIDL/Binder | AIDL, Binder, Broadcast | [examples/android_native/README.md](../examples/android_native/README.md) |

## 공통 흐름 (어떤 시나리오든 동일)

1. `templates/first_prompt.txt` 를 시나리오에 맞게 채워 첫 세션 시작
2. Index → Discovery → FLOW 반복 → 병합 순서 유지
3. 시나리오별 README의 "자주 나오는 연결 지점" 표를 Discovery 단계의
   출발 키워드로 활용

## 예제 FLOW 문서 미리보기 (가상)

`flow_FLOW-001.md` 가 어떤 모습이 되는지의 축약 예:

```mermaid
sequenceDiagram
    participant UI as AppShell.MainActivity (앱 프로세스)
    participant SVC as AppShell.SyncService (앱 프로세스)
    participant NATIVE as DeviceCore libdevicecore.so (데몬 프로세스)
    UI->>SVC: startService(ACTION_DEVICE_SYNC)
    SVC->>NATIVE: nativeStartSync() [JNI, 동기]
    NATIVE-->>SVC: onSyncDone(result) [callback, 비동기]
    SVC-->>UI: sendBroadcast(SYNC_RESULT)
```

각 화살표는 flow 문서의 단계별 표에서 `프로젝트/경로:줄` 근거와 1:1로 대응한다.
