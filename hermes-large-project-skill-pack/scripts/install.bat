@echo off
setlocal
chcp 65001 >nul

rem ============================================================
rem  Hermes Large Project Skill Pack - install.bat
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

echo [설치] Hermes Large Project Skill Pack
echo [설치] 대상 폴더: "%SKILLS_DIR%"

if not exist "%SRC_DIR%" (
    echo [오류] skills 원본 폴더를 찾을 수 없습니다: "%SRC_DIR%"
    echo [해결] 저장소의 hermes-large-project-skill-pack 폴더에서 scripts\install.bat 로 실행하세요.
    exit /b 1
)

if not exist "%SKILLS_DIR%" (
    mkdir "%SKILLS_DIR%"
    if errorlevel 1 (
        echo [오류] 스킬 폴더를 만들 수 없습니다: "%SKILLS_DIR%"
        exit /b 1
    )
)

rem --- 기존 동일 이름 스킬 백업 ---
for %%S in (%SKILL_LIST%) do (
    if exist "%SKILLS_DIR%\%%S" (
        if not exist "%BACKUP_DIR%" mkdir "%BACKUP_DIR%"
        echo [백업] %%S  →  "%BACKUP_DIR%\%%S"
        xcopy /E /I /Q /Y "%SKILLS_DIR%\%%S" "%BACKUP_DIR%\%%S" >nul
        if errorlevel 1 (
            echo [오류] %%S 백업 실패. 설치를 중단합니다.
            exit /b 1
        )
    )
)

rem --- 스킬 복사 ---
for %%S in (%SKILL_LIST%) do (
    echo [복사] %%S
    xcopy /E /I /Q /Y "%SRC_DIR%\%%S" "%SKILLS_DIR%\%%S" >nul
    if errorlevel 1 (
        echo [오류] %%S 복사 실패
        exit /b 1
    )
)

rem --- 설치 검증 ---
set "FAIL=0"
for %%S in (%SKILL_LIST%) do (
    if not exist "%SKILLS_DIR%\%%S\SKILL.md" (
        echo [오류] 검증 실패: "%SKILLS_DIR%\%%S\SKILL.md" 가 없습니다.
        set "FAIL=1"
    )
)

if "%FAIL%"=="1" (
    echo [실패] 일부 스킬이 설치되지 않았습니다. scripts\verify.bat 로 진단하세요.
    exit /b 1
)

echo.
echo [완료] 8개 스킬 설치 성공: "%SKILLS_DIR%"
if exist "%BACKUP_DIR%" echo [참고] 이전 버전 백업: "%BACKUP_DIR%"
endlocal
exit /b 0
