# Tetris — iOS 26 Edition

SwiftUI로 제작된 테트리스 게임 앱입니다. iOS HIG와 모던 디자인 원칙을 준수합니다.

## 스크린샷

| 메인 메뉴 | 게임 화면 |
|---|---|
| 글래스모피즘 디자인의 시작 화면 | 10×20 보드 + HUD |

## 기능

- 완전한 테트리스 게임 로직 (7종 테트로미노, 회전, 벽킥)
- 고스트 피스 (낙하 위치 미리보기)
- 레벨 시스템 — 10줄마다 레벨업, 낙하 속도 증가
- 점수 계산 (1줄=100, 2줄=300, 3줄=500, 4줄=800 × 레벨)
- 하드드롭 / 소프트드롭
- 게임 일시정지 / 재시작
- 햅틱 피드백

## 디자인

- SwiftUI + `.ultraThinMaterial` 글래스 효과
- SF Symbols 아이콘
- 다크 모드 전용 딥 퍼플 그라디언트 배경
- `contentTransition(.numericText())` 점수 애니메이션
- Safe Area 완전 지원 (Dynamic Island, 홈 인디케이터)
- 세로 방향 고정 (Portrait only)

## 조작 방법

| 조작 | 설명 |
|---|---|
| 보드 탭 | 회전 |
| 보드 좌우 스와이프 | 좌우 이동 |
| 보드 아래 스와이프 | 소프트 드롭 |
| `↓` 버튼 | 소프트 드롭 |
| `↡` 버튼 | 하드 드롭 |
| `↺` 버튼 | 회전 |
| `⏸` 버튼 | 일시정지 |

## 개발 환경

- Swift 5.0+
- SwiftUI
- iOS 17.0+
- Xcode 16+

## 빌드 방법

```bash
open Tetris/Tetris.xcodeproj
# Xcode에서 시뮬레이터 또는 실기기 선택 후 ⌘R
```

## 파일 구조

```
Tetris/
├── TetrisApp.swift       # @main 앱 진입점
├── ContentView.swift     # 메뉴 ↔ 게임 전환
├── Tetromino.swift       # 7종 테트로미노 정의 + 회전 행렬
├── TetrisGame.swift      # 게임 로직 (ObservableObject)
├── GameView.swift        # 게임 화면 + 컨트롤 패드
├── BoardView.swift       # 보드 렌더링 + 셀 뷰
└── HUDView.swift         # 점수판 + 다음 블록 미리보기
```
