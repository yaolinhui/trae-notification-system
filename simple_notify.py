#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
简化版跨平台通知脚本
模拟 plyer.notification.notify 的功能
"""

import platform
import subprocess

def notify(title="通知", message="消息", timeout=10):
    """
    发送桌面通知 - 模拟 plyer.notification.notify
    
    Args:
        title (str): 通知标题
        message (str): 通知内容  
        timeout (int): 超时时间（秒）
    """
    system = platform.system().lower()
    
    try:
        if system == "windows":
            # 使用 BurntToast PowerShell 模块
            cmd = f'powershell.exe -Command "New-BurntToastNotification -Text \'{message}\' -Header (New-BTHeader -Title \'{title}\')"'
            subprocess.run(cmd, shell=True, check=True, capture_output=True)
            
        elif system == "darwin":  # macOS
            script = f'display notification "{message}" with title "{title}"'
            subprocess.run(["osascript", "-e", script], check=True)
            
        elif system == "linux":
            subprocess.run(["notify-send", "-t", str(timeout*1000), title, message], check=True)
            
        return True
        
    except Exception:
        return False

# 兼容 plyer 接口
class notification:
    @staticmethod
    def notify(title="通知", message="消息", timeout=10):
        return notify(title, message, timeout)

if __name__ == "__main__":
    # 测试用法
    notify(title='Trae通知', message='任务完成')