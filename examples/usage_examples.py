#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Trae Notification System - 使用示例
演示各种通知场景和集成方式
"""

import sys
import os
import time

# 添加父目录到路径，以便导入通知模块
sys.path.append(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

try:
    from notification_script import show_notification
    from simple_notify import notify
except ImportError as e:
    print(f"导入错误: {e}")
    print("请确保通知脚本在正确的路径中")
    sys.exit(1)

def example_basic_notification():
    """基础通知示例"""
    print("🔔 示例1: 基础通知")
    show_notification(
        title="基础通知",
        message="这是一个基础的桌面通知示例",
        duration=3000
    )
    time.sleep(2)

def example_build_notifications():
    """构建过程通知示例"""
    print("🔨 示例2: 构建过程通知")
    
    # 构建开始
    show_notification(
        title="构建开始",
        message="正在编译项目...",
        duration=2000
    )
    time.sleep(1)
    
    # 模拟构建过程
    print("   模拟构建过程...")
    time.sleep(2)
    
    # 构建完成
    show_notification(
        title="构建成功",
        message="项目已成功构建完成！",
        duration=4000
    )
    time.sleep(2)

def example_test_notifications():
    """测试过程通知示例"""
    print("🧪 示例3: 测试过程通知")
    
    # 测试开始
    notify(
        title="测试开始",
        message="正在运行测试套件...",
        timeout=3
    )
    time.sleep(1)
    
    # 模拟测试过程
    print("   模拟测试过程...")
    time.sleep(2)
    
    # 测试完成
    notify(
        title="测试完成",
        message="所有测试用例已通过 ✅",
        timeout=5
    )
    time.sleep(2)

def example_deployment_notifications():
    """部署过程通知示例"""
    print("🚀 示例4: 部署过程通知")
    
    stages = [
        ("准备部署", "正在准备部署环境..."),
        ("上传文件", "正在上传应用文件..."),
        ("配置服务", "正在配置服务器..."),
        ("启动服务", "正在启动应用服务..."),
        ("部署完成", "应用已成功部署到生产环境！")
    ]
    
    for i, (title, message) in enumerate(stages):
        show_notification(
            title=f"部署进度 ({i+1}/{len(stages)})",
            message=f"{title}: {message}",
            duration=2000
        )
        time.sleep(1.5)

def example_error_notifications():
    """错误通知示例"""
    print("❌ 示例5: 错误通知")
    
    error_scenarios = [
        ("编译错误", "代码编译失败，请检查语法错误"),
        ("测试失败", "3个测试用例失败，请查看详细日志"),
        ("部署失败", "服务器连接超时，部署已回滚")
    ]
    
    for title, message in error_scenarios:
        show_notification(
            title=f"错误: {title}",
            message=message,
            duration=4000
        )
        time.sleep(2)

def example_custom_scenarios():
    """自定义场景示例"""
    print("🎯 示例6: 自定义场景")
    
    scenarios = [
        ("代码审查", "Pull Request #123 已准备好审查"),
        ("数据备份", "数据库备份已完成"),
        ("监控告警", "CPU使用率超过80%"),
        ("定时任务", "每日报告已生成完成")
    ]
    
    for title, message in scenarios:
        notify(
            title=title,
            message=message,
            timeout=3
        )
        time.sleep(1.5)

def example_batch_notifications():
    """批量通知示例"""
    print("📦 示例7: 批量通知")
    
    tasks = [
        "初始化项目",
        "安装依赖",
        "运行测试",
        "构建应用",
        "生成文档",
        "打包发布"
    ]
    
    for i, task in enumerate(tasks):
        show_notification(
            title=f"任务进度 ({i+1}/{len(tasks)})",
            message=f"正在执行: {task}",
            duration=1500
        )
        time.sleep(1)
    
    # 最终完成通知
    show_notification(
        title="所有任务完成",
        message="🎉 所有任务已成功完成！",
        duration=5000
    )

def main():
    """主函数 - 运行所有示例"""
    print("🚀 Trae Notification System - 使用示例")
    print("=" * 50)
    
    examples = [
        example_basic_notification,
        example_build_notifications,
        example_test_notifications,
        example_deployment_notifications,
        example_error_notifications,
        example_custom_scenarios,
        example_batch_notifications
    ]
    
    try:
        for i, example_func in enumerate(examples):
            print(f"\n运行示例 {i+1}/{len(examples)}:")
            example_func()
            
            if i < len(examples) - 1:
                print("   等待下一个示例...")
                time.sleep(2)
        
        print("\n✅ 所有示例运行完成！")
        
    except KeyboardInterrupt:
        print("\n⏹️  示例运行被用户中断")
    except Exception as e:
        print(f"\n❌ 运行示例时出错: {e}")
        show_notification(
            title="示例运行错误",
            message=f"运行示例时出现错误: {str(e)}",
            duration=5000
        )

if __name__ == "__main__":
    main()