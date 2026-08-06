# Hermes Large Project Skill Pack

수백만 줄 규모의 멀티 프로젝트(C++/Android/Qt 등)를 **컨텍스트 오버플로 없이** 분석하기 위한
Hermes 스킬 모음입니다. 분석 상태를 Markdown 체크포인트로 저장하며, 세션이 끊겨도
이어서 작업하고, 프로젝트 간 통신(JNI·Binder·Intent·IPC)을 추적해 최종 아키텍처 문서를
생성합니다.

> **중요**: 이 스킬팩의 설치/업데이트는 **Windows CMD 배치 파일(.bat)** 만 사용합니다.
> PowerShell은 어떤 단계에서도 필요하지 않으며 사용하지 않습니다.

## 포함 스킬

| 스킬 | 역할 |
|------|------|
| `large-project-orchestrator` | 전체 단계 관리, 체크포인트, 중단 후 재개, 재분석 방지 |
| `project-indexer` | 구조·인터페이스·심볼 색인 생성 (`structure.md`, `interfaces.md`, `symbols.md`) |
| `communication-discovery` | 두 프로젝트 간 통신 연결 지점 탐색 + 역검색 |
| `communication-tracer` | FLOW-ID 단위 end-to-end 흐름 추적 + Mermaid 시퀀스 다이어그램 |
| `architecture-report-assembler` | 체크포인트를 병합해 최종 아키텍처 문서 생성 |

## 설치

### 방법 1 — Git + CMD (권장)

```cmd
git clone https://github.com/raccoon97/Toy.git
cd Toy\hermes-large-project-skill-pack
scripts\install.bat
```

### 방법 2 — ZIP 다운로드 (Git 없이)

1. GitHub에서 **Code → Download ZIP** 으로 ZIP 파일 다운로드
2. 압축 해제
3. **CMD** 실행 (Win+R → `cmd`)
4. 압축 해제한 폴더의 `hermes-large-project-skill-pack` 폴더로 이동

   ```cmd
   cd /d "C:\Users\내이름\Downloads\Toy-main\hermes-large-project-skill-pack"
   ```

5. 설치 실행

   ```cmd
   scripts\install.bat
   ```

### 방법 3 — 수동 설치

스킬 5개 디렉터리만 Hermes 스킬 폴더로 복사하면 됩니다.

```cmd
xcopy /E /I /Y "skills\large-project-orchestrator" "%LOCALAPPDATA%\hermes\skills\large-project-orchestrator"
xcopy /E /I /Y "skills\project-indexer" "%LOCALAPPDATA%\hermes\skills\project-indexer"
xcopy /E /I /Y "skills\communication-discovery" "%LOCALAPPDATA%\hermes\skills\communication-discovery"
xcopy /E /I /Y "skills\communication-tracer" "%LOCALAPPDATA%\hermes\skills\communication-tracer"
xcopy /E /I /Y "skills\architecture-report-assembler" "%LOCALAPPDATA%\hermes\skills\architecture-report-assembler"
```

### 설치 위치 규칙

| 조건 | 설치 경로 |
|------|-----------|
| `HERMES_HOME` 환경변수가 설정됨 | `%HERMES_HOME%\skills` |
| 설정되지 않음 (기본) | `%LOCALAPPDATA%\hermes\skills` |

- 관리자 권한이 필요 없습니다 (현재 사용자 계정 영역에만 설치).
- 기존 동일 이름 스킬은 설치 전에 자동 백업됩니다.

## 업데이트 / 제거 / 검증

```cmd
scripts\update.bat      :: 스킬 파일만 갱신 (체크포인트·분석 파일은 보존)
scripts\uninstall.bat   :: 이 팩의 5개 스킬만 제거 (확인 후 진행, /Y 로 무확인)
scripts\verify.bat      :: 설치 상태 진단
```

## 사용 방법 (요약)

항상 아래 순서로 진행합니다. **전체를 한 세션에 분석하지 않습니다.**

```
Project Index
  → Communication Discovery
  → Flow 하나 분석 → Checkpoint 저장
  → 다음 Flow 분석 → Checkpoint 저장
  → Cross Validation
  → 최종 문서 병합
```

첫 프롬프트 예시는 [templates/first_prompt.txt](templates/first_prompt.txt)를,
자세한 단계별 안내는 [docs/usage.md](docs/usage.md)를 참고하세요.

### Context Overflow 방지 원리

- 대화 기억이 아니라 **파일(`00_state.md`)이 유일한 상태 저장소**입니다.
- 매 작업 시작 시 `00_state.md`를 먼저 읽고, 컨텍스트 압축 전에 반드시 상태를 저장합니다.
- 완료된 작업은 다시 수행하지 않으며, 검색 결과가 없던 식별자도 Search Ledger에 기록해
  같은 검색을 반복하지 않습니다.
- 원리 설명: [docs/architecture.md](docs/architecture.md)

### Checkpoint & Resume

세션이 끊긴 뒤 새 세션에서:

```
00_state.md 를 읽고 "다음 작업" 항목부터 이어서 진행해줘.
완료된 작업은 다시 분석하지 마.
```

## 문서

- [docs/architecture.md](docs/architecture.md) — 스킬 구조와 Context 관리 원리
- [docs/usage.md](docs/usage.md) — 단계별 사용법과 예제 프롬프트
- [docs/best-practices.md](docs/best-practices.md) — 대규모 분석 모범 사례
- [docs/examples.md](docs/examples.md) — 시나리오별 예제 (`examples/` 연동)

## 문제 해결 (FAQ)

| 증상 | 해결 |
|------|------|
| `install.bat` 실행 시 "skills 폴더를 찾을 수 없습니다" | 저장소 루트가 아닌 곳에서 실행했는지 확인. `cd` 로 `hermes-large-project-skill-pack` 폴더로 이동 후 `scripts\install.bat` 실행 |
| 한글이 깨져 보임 | 스크립트가 자동으로 `chcp 65001`(UTF-8)을 설정합니다. 그래도 깨지면 CMD 속성에서 글꼴을 TrueType(예: Consolas + 맑은 고딕)으로 변경 |
| `hermes skills list` 에 스킬이 안 보임 | `scripts\verify.bat` 실행 → 경로/파일 진단 결과와 해결 방법 출력 |
| `HERMES_HOME` 을 쓰는데 다른 곳에 설치됨 | CMD 를 새로 열어 환경변수 반영 후 재설치 |
| 분석 중 이전 결과를 다시 분석함 | 새 세션 첫 메시지에서 반드시 `00_state.md` 읽기를 지시했는지 확인 |

## 라이선스

[MIT](LICENSE)
