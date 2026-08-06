@echo off
setlocal
chcp 65001 >nul

rem ============================================================
rem  Hermes Large Project Skill Pack - uninstall.bat
rem  이 저장소가 설치한 8개 스킬만 제거. 다른 스킬/설정은 유지.
rem  사용법: uninstall.bat [/Y | /quiet]
rem ============================================================

if defined HERMES_HOME (
    set "SKILLS_DIR=%HERMES_HOME%\skills"
) else (
    set "SKILLS_DIR=%LOCALAPPDATA%\hermes\skills"
)

set "SKILL_LIST=large-project-orchestrator project-indexer communication-discovery communication-tracer architecture-report-assembler phase-validator checkpoint-recovery context-budget-manager"
set "QUIET=0"
if /I "%~1"=="/Y" set "QUIET=1"
if /I "%~1"=="/quiet" set "QUIET=1"

echo [제거] 대상 폴더: "%SKILLS_DIR%"
echo [제거] 다음 8개 스킬만 삭제합니다. 다른 스킬과 Hermes 설정은 유지됩니다.
for %%S in (%SKILL_LIST%) do echo         - %%S

if "%QUIET%"=="0" (
    set /p "ANSWER=정말 제거하시겠습니까? [Y/N]: "
)
if "%QUIET%"=="0" (
    if /I not "%ANSWER%"=="Y" (
        echo [취소] 제거를 취소했습니다.
        exit /b 0
    )
)

set "REMOVED=0"
for %%S in (%SKILL_LIST%) do (
    if exist "%SKILLS_DIR%\%%S" (
        rmdir /S /Q "%SKILLS_DIR%\%%S"
        if exist "%SKILLS_DIR%\%%S" (
            echo [오류] %%S 삭제 실패 - 파일이 사용 중인지 확인하세요.
        ) else (
            echo [삭제] %%S
            set /a REMOVED+=1
        )
    ) else (
        echo [건너뜀] %%S - 설치되어 있지 않음
    )
)

echo.
echo [완료] %REMOVED%개 스킬을 제거했습니다.
endlocal
exit /b 0
