@echo off
REM Claude Code Git-Bash Setup Verification Script (Batch version)
REM This script verifies that git-bash is properly configured for Claude Code on Windows

setlocal enabledelayedexpansion

echo ================================================
echo Claude Code Git-Bash Configuration Validator
echo ================================================
echo.

set ISSUES=0
set WARNINGS=0

REM Test 1: Check if bash is in PATH
echo Test 1: Checking if bash is in system PATH...
where bash >nul 2>&1
if %errorlevel% equ 0 (
    echo [32m[PASS][0m Bash found in PATH
    for /f "delims=" %%i in ('where bash') do (
        echo       Location: %%i
    )
) else (
    echo [33m[WARN][0m Bash not found in system PATH ^(this is OK if environment variable is set^)
    set /a WARNINGS+=1
)
echo.

REM Test 2: Check for CLAUDE_CODE_GIT_BASH_PATH environment variable
echo Test 2: Checking CLAUDE_CODE_GIT_BASH_PATH environment variable...
if defined CLAUDE_CODE_GIT_BASH_PATH (
    echo [32m[PASS][0m Environment variable is set
    echo       Value: %CLAUDE_CODE_GIT_BASH_PATH%
) else (
    echo [31m[FAIL][0m CLAUDE_CODE_GIT_BASH_PATH environment variable is not set
    set /a ISSUES+=1
)
echo.

REM Test 3: Search for git-bash installations
echo Test 3: Searching for git-bash installations...
set FOUND=0

if exist "C:\Program Files\Git\bin\bash.exe" (
    echo [32m[PASS][0m Found git-bash at: C:\Program Files\Git\bin\bash.exe
    set FOUND=1
    set "BASH_PATH=C:\Program Files\Git\bin\bash.exe"
)

if exist "C:\Program Files (x86)\Git\bin\bash.exe" (
    echo [32m[PASS][0m Found git-bash at: C:\Program Files ^(x86^)\Git\bin\bash.exe
    set FOUND=1
    if not defined BASH_PATH set "BASH_PATH=C:\Program Files (x86)\Git\bin\bash.exe"
)

if exist "%LOCALAPPDATA%\Programs\Git\bin\bash.exe" (
    echo [32m[PASS][0m Found git-bash at: %LOCALAPPDATA%\Programs\Git\bin\bash.exe
    set FOUND=1
    if not defined BASH_PATH set "BASH_PATH=%LOCALAPPDATA%\Programs\Git\bin\bash.exe"
)

if !FOUND! equ 0 (
    echo [33m[WARN][0m No git-bash installations found in common locations
    set /a WARNINGS+=1
)
echo.

REM Test 4: Verify bash executable works
echo Test 4: Testing bash executable...
if defined CLAUDE_CODE_GIT_BASH_PATH (
    set "TEST_PATH=%CLAUDE_CODE_GIT_BASH_PATH%"
) else if defined BASH_PATH (
    set "TEST_PATH=!BASH_PATH!"
) else (
    set "TEST_PATH=bash"
)

if defined TEST_PATH (
    if exist "!TEST_PATH!" (
        echo [32m[PASS][0m Bash executable exists at: !TEST_PATH!
        
        REM Try to execute bash
        "!TEST_PATH!" --version >nul 2>&1
        if !errorlevel! equ 0 (
            echo [32m[PASS][0m Bash executes successfully
            for /f "delims=" %%i in ('"!TEST_PATH!" --version 2^>^&1 ^| findstr /i "bash"') do (
                echo       Version: %%i
            )
        ) else (
            echo [31m[FAIL][0m Bash exists but failed to execute
            set /a ISSUES+=1
        )
    ) else (
        echo [31m[FAIL][0m Configured bash path does not exist: !TEST_PATH!
        set /a ISSUES+=1
    )
) else (
    echo [31m[FAIL][0m No bash executable found to test
    set /a ISSUES+=1
)
echo.

REM Test 5: Check for WSL bash (common mistake)
echo Test 5: Checking for WSL bash ^(potential conflict^)...
if exist "C:\Windows\System32\bash.exe" (
    echo [33m[WARN][0m WSL bash found at C:\Windows\System32\bash.exe
    echo       Make sure Claude Code uses git-bash, not WSL bash
    set /a WARNINGS+=1
    
    if "%CLAUDE_CODE_GIT_BASH_PATH%"=="C:\Windows\System32\bash.exe" (
        echo [31m[FAIL][0m CLAUDE_CODE_GIT_BASH_PATH is pointing to WSL bash instead of git-bash!
        echo       You need to change it to point to git-bash from Git for Windows
        set /a ISSUES+=1
    )
) else (
    echo [32m[PASS][0m No WSL bash conflict detected
)
echo.

REM Summary
echo ================================================
echo Summary
echo ================================================
echo.

if !ISSUES! equ 0 if !WARNINGS! equ 0 (
    echo [32m[SUCCESS][0m All checks passed! Your git-bash setup appears to be correct.
    echo.
    echo You should be able to use Claude Code without issues.
    echo.
) else if !ISSUES! equ 0 (
    echo [33m[WARNING][0m Setup is functional but has !WARNINGS! warning^(s^).
    echo.
    echo Claude Code should work, but review the warnings above.
    echo.
) else (
    echo [31m[ERROR][0m Found !ISSUES! critical issue^(s^) and !WARNINGS! warning^(s^).
    echo.
    echo Recommendations:
    echo.
    
    if not defined CLAUDE_CODE_GIT_BASH_PATH (
        if defined BASH_PATH (
            echo 1. Set the CLAUDE_CODE_GIT_BASH_PATH environment variable:
            echo    Run this command in an Administrator Command Prompt:
            echo.
            echo    setx CLAUDE_CODE_GIT_BASH_PATH "!BASH_PATH!" /M
            echo.
            echo    Or for current user only:
            echo    setx CLAUDE_CODE_GIT_BASH_PATH "!BASH_PATH!"
            echo.
            echo 2. Then restart your terminal/application
            echo.
        ) else (
            echo 1. Install Git for Windows from: https://git-scm.com/downloads/win
            echo.
            echo 2. After installation, run this script again
            echo.
        )
    )
    
    echo For more help, see the troubleshooting guide:
    echo docs\TROUBLESHOOTING.md
    echo.
)

REM Quick fix suggestion
if defined BASH_PATH if not defined CLAUDE_CODE_GIT_BASH_PATH (
    echo ================================================
    echo Quick Fix
    echo ================================================
    echo.
    echo Copy and run one of these commands to set up the environment variable:
    echo.
    echo For current user only:
    echo setx CLAUDE_CODE_GIT_BASH_PATH "!BASH_PATH!"
    echo.
    echo For all users ^(requires Administrator Command Prompt^):
    echo setx CLAUDE_CODE_GIT_BASH_PATH "!BASH_PATH!" /M
    echo.
)

echo ================================================
echo.

REM Exit with appropriate code
if !ISSUES! gtr 0 (
    exit /b 1
) else (
    exit /b 0
)
