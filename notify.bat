@echo off
REM 跨平台通知批处理脚本
REM 使用方法: notify.bat "标题" "消息"

setlocal enabledelayedexpansion

if "%~1"=="" (
    set "title=Trae通知"
) else (
    set "title=%~1"
)

if "%~2"=="" (
    set "message=任务完成"
) else (
    set "message=%~2"
)

echo 🔔 发送通知: !title! - !message!

REM 尝试使用 Python 脚本
python -c "from simple_notify import notification; notification.notify(title='!title!', message='!message!')" 2>nul

if !errorlevel! neq 0 (
    REM 备用方案：直接使用 PowerShell BurntToast
    powershell.exe -Command "New-BurntToastNotification -Text '!message!' -Header (New-BTHeader -Title '!title!')"
)

echo ✅ 通知已发送