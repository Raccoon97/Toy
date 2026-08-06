# 예제: Qt HMI ↔ C++ 서비스 (가상 프로젝트)

> 이 예제의 프로젝트·경로·식별자는 모두 가상이다.

## 시나리오

- `HmiPanel` (Qt/QML): 차량용 화면, `QLocalSocket` 클라이언트
- `VehicleService` (C++): 상태 관리 데몬, `QLocalServer` + 커스텀 바이너리 프로토콜

## 이 조합에서 자주 나오는 연결 지점

| 채널 | 단서 |
|------|------|
| QLocalSocket/Server | 소켓 이름 문자열 (예: `"vehicle.state"`) 양쪽 검색 |
| Message ID | `enum MsgId { MSG_SPEED_UPDATE = 0x21, ... }` — 정의부는 한쪽, 사용부는 양쪽 |
| Signal/Slot | 프로세스 내부 흐름 추적 시 (Transport 이후 단계) |
| Shared memory | `QSharedMemory` 키 문자열 |

## 포인트

- Message ID enum이 **양쪽에 복사**되어 있는 경우가 많다 → symbols.md에서
  두 정의의 값 일치 여부를 Cross Validation 단계에서 검증한다.
- 바이너리 프로토콜은 직렬화 단계(패킷 빌더)를 flow 문서의 4단계(변환/직렬화)에
  반드시 채운다.
