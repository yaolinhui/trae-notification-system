@echo off
echo ========================================
echo    Trae Notification System
echo    GitHub Upload Script
echo ========================================
echo.

REM Check if git is available
git --version >nul 2>&1
if %errorlevel% neq 0 (
    echo Error: Git is not installed or not in PATH
    echo Please install Git first: https://git-scm.com/
    pause
    exit /b 1
)

REM Check if we're in a git repository
git status >nul 2>&1
if %errorlevel% neq 0 (
    echo Error: Not in a Git repository
    echo Please run this script from the project root directory
    pause
    exit /b 1
)

echo Current project status:
git status --short
echo.

REM Prompt for GitHub repository URL
set /p REPO_URL="Enter your GitHub repository URL (e.g., https://github.com/username/trae-notification-system.git): "

if "%REPO_URL%"=="" (
    echo Error: Repository URL cannot be empty
    pause
    exit /b 1
)

echo.
echo Adding remote repository...
git remote add origin "%REPO_URL%" 2>nul
if %errorlevel% neq 0 (
    echo Remote 'origin' already exists, updating...
    git remote set-url origin "%REPO_URL%"
)

echo.
echo Setting main branch...
git branch -M main

echo.
echo Pushing to GitHub...
git push -u origin main

if %errorlevel% equ 0 (
    echo.
    echo ========================================
    echo    SUCCESS! Project uploaded to GitHub
    echo ========================================
    echo.
    echo Your repository is now available at:
    echo %REPO_URL:~0,-4%
    echo.
    echo Next steps:
    echo 1. Visit your repository on GitHub
    echo 2. Add repository topics/tags
    echo 3. Create your first release
    echo 4. Share with the community!
    echo.
    
    REM Send notification
    python notification_script.py "GitHub Upload Complete" "Trae Notification System successfully uploaded to GitHub!" 2>nul
    if %errorlevel% neq 0 (
        python simple_notify.py "GitHub Upload Complete" "Trae Notification System successfully uploaded to GitHub!" 2>nul
    )
) else (
    echo.
    echo ========================================
    echo    Upload failed!
    echo ========================================
    echo.
    echo Common solutions:
    echo 1. Check your GitHub credentials
    echo 2. Verify repository URL is correct
    echo 3. Ensure you have push permissions
    echo 4. Try using SSH instead of HTTPS
    echo.
    echo For help, see: GITHUB_UPLOAD_GUIDE.md
)

echo.
pause