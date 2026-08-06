# 예제: C++ 데몬 ↔ Android 앱 (가상 프로젝트)

> 이 예제의 프로젝트·경로·식별자는 모두 가상이다.

## 시나리오

- `DeviceCore` (C++ 데몬): 하드웨어 제어, Unix 소켓 서버 + JNI 라이브러리 제공
- `AppShell` (Android 앱): UI, `libdevicecore.so`를 JNI로 로드

## 이 조합에서 자주 나오는 연결 지점

| 채널 | 송신 예 | 수신 예 |
|------|---------|---------|
| JNI | `AppShell` → `nativeStartSync()` | `DeviceCore/jni_bridge.cpp` `Java_com_example_appshell_...` |
| Unix Socket | `DeviceCore/ipc/server.cpp` (`/tmp/devicecore.sock`) | `AppShell` NDK 클라이언트 |
| Callback | `DeviceCore` → `onSyncDone()` | `AppShell/SyncListener.java` |

## 진행 예 (요약)

1. Index: 두 프로젝트 각각 `structure.md`/`interfaces.md`/`symbols.md`
2. Discovery: `nativeStartSync` 를 DeviceCore에서 역검색 → confirmed
3. FLOW-001 "동기화 시작" 추적 → `flow_FLOW-001.md` + 시퀀스 다이어그램
4. 체크포인트 저장 후 다음 세션에서 FLOW-002

첫 프롬프트는 `templates/first_prompt.txt` 를 이 시나리오에 맞게 채워 쓴다.
