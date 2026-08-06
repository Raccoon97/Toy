# Hermes Large Project Skill Pack (v2)

수백만 줄 규모의 멀티 프로젝트(C/C++, Android Java/Kotlin, Qt, JNI 연동 등)를
**약 64K 컨텍스트의 로컬 LLM으로도** 분석하기 위한 Hermes 스킬 모음입니다.
분석을 작은 Stage 단위로 쪼개고, 상태를 Markdown 체크포인트로 저장하며,
중간에 끊겨도 정확한 지점에서 재개합니다.

> **중요**: 설치/업데이트는 **Windows CMD 배치 파일(.bat)** 만 사용합니다.
> PowerShell은 어떤 단계에서도 필요하지 않으며 사용하지 않습니다.
>
> **산출물 언어**: 코드(발췌·식별자·명령)를 제외한 모든 분석 산출물과 보고는
> **한국어**로 작성됩니다.

## v2 개선사항 (v1과의 차이)

v1을 실제 대규모 분석에 사용하며 발생한 문제를 해결했습니다.

| v1 문제 | v2 해결 |
|---------|---------|
| 중간 파일 하나 생성 후 멈춤 ("Empty response after tool calls") | Task를 `in-progress`로 먼저 기록 → 산출물 검증 후에만 `complete`. 끊겨도 흔적이 남아 checkpoint-recovery가 정확히 재개 |
| Todo가 남았는데 "완료" 보고 | Todo 잔여 시 완료 응답 금지. 중단은 반드시 **Paused**로 보고 |
| Phase 하나가 너무 큼 (Phase 2에서 5개 파일 일괄 생성) | Phase를 Stage로 세분화 (예: Phase 2 → Stage 2.1~2.5). Stage당 산출물 하나 |
| 분석 중 Self-improvement로 새 스킬 생성 | 공통 규칙 R2로 명시적 차단 (스킬 생성·수정·Self-improvement 금지) |
| 컨텍스트 압축 후 경로·줄번호·식별자 소실 | 상태 파일 v2 구조에 원문 그대로 강제 기록 + Search Ledger/Negative Searches |
| 완료 판정이 모델 감에 의존 | **phase-validator**가 Manifest 기준으로 기계적 판정 (5개 상태) |

## 포함 스킬 (8종)

| 스킬 | 역할 |
|------|------|
| `large-project-orchestrator` | Phase/Stage 관리, 공통 규칙 R1~R7, Todo·완료 판정, 상태 4종 보고 |
| `project-indexer` | 프로젝트당 3 Stage 색인 (structure/symbols/interfaces) |
| `communication-discovery` | 5 Stage 연결 탐색 (후보→역검증→미매칭→대기열→검증) |
| `communication-tracer` | FLOW-ID 하나를 7 Stage로 추적 + Mermaid |
| `architecture-report-assembler` | 검증된 체크포인트만 병합해 최종 문서 생성 |
| `phase-validator` | Stage/Phase 완료 조건 기계 판정, 미통과 시 이동 차단 |
| `checkpoint-recovery` | 중단·빈 응답 후 재개 지점 판정, 압축 후 파일 기준 복구 |
| `context-budget-manager` **(v2.1 신규)** | 세션 컨텍스트 예산 추적, 압축 전 조기 Paused 판정 |

## 설치

### 방법 1 — Git + CMD (권장)

```cmd
git clone https://github.com/raccoon97/Toy.git
cd Toy\hermes-large-project-skill-pack
scripts\install.bat
```

### 방법 2 — ZIP 다운로드 (Git 없이)

1. GitHub에서 **Code → Download ZIP** 다운로드 후 압축 해제
2. CMD 실행 (Win+R → `cmd`)
3. `cd /d "<압축 해제 경로>\hermes-large-project-skill-pack"`
4. `scripts\install.bat`

### 방법 3 — 수동 설치

```cmd
xcopy /E /I /Y "skills\large-project-orchestrator" "%LOCALAPPDATA%\hermes\skills\large-project-orchestrator"
xcopy /E /I /Y "skills\project-indexer" "%LOCALAPPDATA%\hermes\skills\project-indexer"
xcopy /E /I /Y "skills\communication-discovery" "%LOCALAPPDATA%\hermes\skills\communication-discovery"
xcopy /E /I /Y "skills\communication-tracer" "%LOCALAPPDATA%\hermes\skills\communication-tracer"
xcopy /E /I /Y "skills\architecture-report-assembler" "%LOCALAPPDATA%\hermes\skills\architecture-report-assembler"
xcopy /E /I /Y "skills\phase-validator" "%LOCALAPPDATA%\hermes\skills\phase-validator"
xcopy /E /I /Y "skills\checkpoint-recovery" "%LOCALAPPDATA%\hermes\skills\checkpoint-recovery"
xcopy /E /I /Y "skills\context-budget-manager" "%LOCALAPPDATA%\hermes\skills\context-budget-manager"
```

### 설치 위치 규칙

| 조건 | 설치 경로 |
|------|-----------|
| `HERMES_HOME` 설정됨 | `%HERMES_HOME%\skills` |
| 기본 | `%LOCALAPPDATA%\hermes\skills` |

관리자 권한 불필요. 기존 동일 이름 스킬은 자동 백업됩니다.

```cmd
scripts\update.bat      :: 스킬만 갱신 (체크포인트·분석 파일 보존)
scripts\uninstall.bat   :: 이 팩의 8개 스킬만 제거 (/Y 로 무확인)
scripts\verify.bat      :: 설치 상태 진단
```

## 사용 방법 (v2 Stage 방식)

**세션 하나 = Stage 하나.** 전체를 한 세션에 분석하지 않습니다.

```
Phase 0 초기화 → Phase 1 색인(1.1~1.7) → Phase 2 연결 탐색(2.1~2.5)
→ Phase 3 Flow 추적(FLOW당 3.x.1~3.x.7) → Phase 4 교차 검증 → Phase 5 병합
```

- 첫 세션: [templates/first_prompt.txt](templates/first_prompt.txt) (Phase 0만 수행)
- 단계별 상세와 예제 프롬프트: [docs/workflow.md](docs/workflow.md)
- Phase 완료 조건: 소속 Stage 전부 complete + phase-validator 검증 통과.
  **중간 파일 하나 생성은 완료가 아닙니다.**

### 중단·재개 / Empty Response 복구

작업이 도중에 멈췄거나(빈 응답, Todo 잔여) 새 세션을 시작할 때:

```
checkpoint-recovery 스킬을 사용해줘.
<분석 작업 폴더>의 상태와 산출물을 검증하고
마지막 완료 Task와 중단된 Task를 찾아줘.
이번에는 복구와 상태 갱신만 하고 실제 분석은 시작하지 마.
```

자세한 절차: [docs/recovery.md](docs/recovery.md)

### Self-improvement 차단

분석 중 Hermes가 새 스킬을 만들거나 기존 스킬을 수정하는 것은
공통 규칙 R2로 금지되어 있습니다. 발생 시 대응: [docs/troubleshooting.md](docs/troubleshooting.md)

### Context 관리 기준

50% 이상: 새 대형 작업 시작 금지 / 65% 이상: 체크포인트 저장 후 Paused.
비율을 읽을 수 없으면 도구 호출 수·읽은 파일 수 등 대체 지표 사용.
상세: [docs/context-management.md](docs/context-management.md)

### 보고 상태 의미

| 상태 | 의미 |
|------|------|
| **Complete** | 현재 Stage의 완료 조건 전부 충족 |
| **Paused** | 체크포인트 저장 후 정상 중단 (재개 지점 기록됨) |
| **Blocked** | 외부 요인으로 진행 불가 |
| **Failed** | 도구 실행 또는 파일 생성 실패 |

## 문서

- [docs/architecture.md](docs/architecture.md) — v2 구조와 원리
- [docs/workflow.md](docs/workflow.md) — Stage 기반 진행과 예제 프롬프트
- [docs/checkpoint-design.md](docs/checkpoint-design.md) — 상태·큐·매니페스트 설계
- [docs/recovery.md](docs/recovery.md) — 중단·빈 응답 복구
- [docs/context-management.md](docs/context-management.md) — 64K 기준 컨텍스트 규칙
- [docs/troubleshooting.md](docs/troubleshooting.md) — 증상별 대응 + 시나리오 검증
- [docs/migration-v1-to-v2.md](docs/migration-v1-to-v2.md) — v1 산출물 이어쓰기
- [docs/best-practices.md](docs/best-practices.md) — 모범 사례
- [docs/examples.md](docs/examples.md) — 시나리오별 예제

## 문제 해결 (FAQ)

| 증상 | 해결 |
|------|------|
| 파일 하나 만들고 멈춤 | [docs/recovery.md](docs/recovery.md) — in-progress Task 기반 복구 |
| Todo가 남았는데 멈춤 | "00_state.md와 task_queue.md 기준으로 이어서 진행해줘" 입력 |
| `install.bat` 오류 | 저장소 폴더에서 실행했는지 확인 후 `scripts\verify.bat` |
| 한글 깨짐 | 스크립트가 `chcp 65001` 자동 설정. CMD 글꼴을 TrueType으로 |
| 스킬이 목록에 안 보임 | `scripts\verify.bat` 진단 |

## 라이선스

[MIT](LICENSE)
