@echo off
setlocal
chcp 65001 >nul

rem ============================================================
rem  Hermes Large Project Skill Pack - verify.bat
rem  설치 상태 진단. 아무것도 변경하지 않음.
rem ============================================================

if defined HERMES_HOME (
    set "HERMES_DIR=%HERMES_HOME%"
    set "SKILLS_DIR=%HERMES_HOME%\skills"
    echo [정보] HERMES_HOME 환경변수 사용: "%HERMES_HOME%"
) else (
    set "HERMES_DIR=%LOCALAPPDATA%\hermes"
    set "SKILLS_DIR=%LOCALAPPDATA%\hermes\skills"
    echo [정보] 기본 경로 사용: "%LOCALAPPDATA%\hermes"
)

set "SKILL_LIST=large-project-orchestrator project-indexer communication-discovery communication-tracer architecture-report-assembler phase-validator checkpoint-recovery context-budget-manager"
set "FAIL=0"

rem --- 1. Hermes 설치 폴더 ---
if exist "%HERMES_DIR%" (
    echo [OK ] Hermes 폴더 존재: "%HERMES_DIR%"
) else (
    echo [실패] Hermes 폴더 없음: "%HERMES_DIR%"
    echo [해결] Hermes 를 먼저 설치하거나 HERMES_HOME 환경변수를 확인하세요.
    set "FAIL=1"
)

rem --- 2. skills 폴더 ---
if exist "%SKILLS_DIR%" (
    echo [OK ] skills 폴더 존재: "%SKILLS_DIR%"
) else (
    echo [실패] skills 폴더 없음: "%SKILLS_DIR%"
    echo [해결] scripts\install.bat 를 실행하세요.
    set "FAIL=1"
)

rem --- 3~4. 스킬 디렉터리와 SKILL.md ---
for %%S in (%SKILL_LIST%) do (
    if exist "%SKILLS_DIR%\%%S\SKILL.md" (
        echo [OK ] %%S
    ) else (
        if exist "%SKILLS_DIR%\%%S" (
            echo [실패] %%S - 폴더는 있으나 SKILL.md 가 없습니다.
        ) else (
            echo [실패] %%S - 설치되어 있지 않습니다.
        )
        echo [해결] scripts\install.bat 를 다시 실행하세요.
        set "FAIL=1"
    )
)

rem --- 5. hermes CLI 확인 ---
where hermes >nul 2>nul
if errorlevel 1 (
    echo [주의] hermes 명령을 PATH 에서 찾을 수 없습니다.
    echo [해결] Hermes CLI 설치 여부와 PATH 설정을 확인하세요. 스킬 파일 자체는 위 결과를 따릅니다.
) else (
    echo [OK ] hermes 명령 사용 가능 - 스킬 목록을 확인합니다:
    hermes skills list
    if errorlevel 1 (
        echo [주의] hermes skills list 실행이 실패했습니다. Hermes 버전을 확인하세요.
    )
)

echo.
if "%FAIL%"=="1" (
    echo [결과] 문제가 발견되었습니다. 위의 [해결] 안내를 따라주세요.
    exit /b 1
)
echo [결과] 모든 검사를 통과했습니다.
endlocal
exit /b 0
