@echo off
setlocal
chcp 65001 >nul

rem ============================================================
rem  Hermes Large Project Skill Pack - update.bat
rem  스킬 파일만 갱신. 사용자 체크포인트/분석 파일은 건드리지 않음.
rem  PowerShell 미사용 / 관리자 권한 불필요
rem ============================================================

if defined HERMES_HOME (
    set "SKILLS_DIR=%HERMES_HOME%\skills"
) else (
    set "SKILLS_DIR=%LOCALAPPDATA%\hermes\skills"
)

set "SCRIPT_DIR=%~dp0"
set "SRC_DIR=%SCRIPT_DIR%..\skills"
set "BACKUP_DIR=%SKILLS_DIR%\_backup_%RANDOM%%RANDOM%"
set "SKILL_LIST=large-project-orchestrator project-indexer communication-discovery communication-tracer architecture-report-assembler phase-validator checkpoint-recovery context-budget-manager"

echo [업데이트] 대상 폴더: "%SKILLS_DIR%"

if not exist "%SRC_DIR%" (
    echo [오류] skills 원본 폴더를 찾을 수 없습니다: "%SRC_DIR%"
    exit /b 1
)
if not exist "%SKILLS_DIR%" (
    echo [오류] 설치된 스킬 폴더가 없습니다: "%SKILLS_DIR%"
    echo [해결] 먼저 scripts\install.bat 를 실행하세요.
    exit /b 1
)

rem --- 변경 전 백업 (스킬 5종만) ---
for %%S in (%SKILL_LIST%) do (
    if exist "%SKILLS_DIR%\%%S" (
        if not exist "%BACKUP_DIR%" mkdir "%BACKUP_DIR%"
        xcopy /E /I /Q /Y "%SKILLS_DIR%\%%S" "%BACKUP_DIR%\%%S" >nul
        if errorlevel 1 (
            echo [오류] %%S 백업 실패. 업데이트를 중단합니다.
            exit /b 1
        )
    )
)

rem --- 변경된 파일 복사 (스킬 5종만, 다른 폴더는 접근하지 않음) ---
for %%S in (%SKILL_LIST%) do (
    echo [갱신] %%S
    xcopy /E /I /Q /Y "%SRC_DIR%\%%S" "%SKILLS_DIR%\%%S" >nul
    if errorlevel 1 (
        echo [오류] %%S 갱신 실패
        exit /b 1
    )
)

rem --- 검증 ---
set "FAIL=0"
for %%S in (%SKILL_LIST%) do (
    if not exist "%SKILLS_DIR%\%%S\SKILL.md" (
        echo [오류] 검증 실패: "%SKILLS_DIR%\%%S\SKILL.md" 가 없습니다.
        set "FAIL=1"
    )
)
if "%FAIL%"=="1" exit /b 1

echo.
echo [완료] 스킬 업데이트 성공. 체크포인트/분석 파일은 변경되지 않았습니다.
if exist "%BACKUP_DIR%" echo [참고] 이전 버전 백업: "%BACKUP_DIR%"
endlocal
exit /b 0
