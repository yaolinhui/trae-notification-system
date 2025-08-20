# 集成示例

本文档提供了将 Trae Notification System 集成到各种开发工具和工作流中的详细示例。

## 📋 目录

- [VS Code 集成](#vs-code-集成)
- [NPM Scripts 集成](#npm-scripts-集成)
- [Git Hooks 集成](#git-hooks-集成)
- [CI/CD 集成](#cicd-集成)
- [IDE 集成](#ide-集成)
- [自动化脚本集成](#自动化脚本集成)

## 🔧 VS Code 集成

### 任务配置 (.vscode/tasks.json)

```json
{
    "version": "2.0.0",
    "tasks": [
        {
            "label": "Build with Notification",
            "type": "shell",
            "command": "npm run build",
            "group": "build",
            "presentation": {
                "echo": true,
                "reveal": "always",
                "focus": false,
                "panel": "shared"
            },
            "problemMatcher": "$tsc",
            "options": {
                "shell": {
                    "executable": "powershell.exe",
                    "args": ["-Command"]
                }
            },
            "runOptions": {
                "runOn": "folderOpen"
            },
            "dependsOrder": "sequence",
            "dependsOn": [
                "pre-build-notify",
                "actual-build",
                "post-build-notify"
            ]
        },
        {
            "label": "pre-build-notify",
            "type": "shell",
            "command": "python",
            "args": [
                "../notification_script.py",
                "构建开始",
                "正在编译项目..."
            ],
            "group": "build",
            "presentation": {
                "echo": false,
                "reveal": "never"
            }
        },
        {
            "label": "actual-build",
            "type": "shell",
            "command": "npm",
            "args": ["run", "build"],
            "group": "build"
        },
        {
            "label": "post-build-notify",
            "type": "shell",
            "command": "python",
            "args": [
                "../notification_script.py",
                "构建完成",
                "项目已成功构建！"
            ],
            "group": "build",
            "presentation": {
                "echo": false,
                "reveal": "never"
            }
        },
        {
            "label": "Test with Notification",
            "type": "shell",
            "command": "npm test && python ../notification_script.py 'Tests Complete' 'All tests passed successfully'",
            "group": "test",
            "presentation": {
                "echo": true,
                "reveal": "always"
            }
        }
    ]
}
```

### 启动配置 (.vscode/launch.json)

```json
{
    "version": "0.2.0",
    "configurations": [
        {
            "name": "Launch with Notification",
            "type": "node",
            "request": "launch",
            "program": "${workspaceFolder}/src/index.js",
            "preLaunchTask": "pre-build-notify",
            "postDebugTask": "post-debug-notify",
            "console": "integratedTerminal"
        }
    ]
}
```

## 📦 NPM Scripts 集成

### package.json 配置

```json
{
  "name": "your-project",
  "version": "1.0.0",
  "scripts": {
    "build": "webpack --mode production",
    "build:notify": "npm run build && python ../notification_script.py 'Build Complete' 'Project built successfully'",
    "build:full": "npm run pre-build:notify && npm run build && npm run post-build:notify",
    
    "test": "jest",
    "test:notify": "npm test && python ../notification_script.py 'Tests Complete' 'All tests passed'",
    "test:watch": "jest --watch",
    
    "dev": "webpack serve --mode development",
    "dev:notify": "python ../notification_script.py 'Dev Server' 'Development server starting...' && npm run dev",
    
    "deploy": "npm run build && npm run upload",
    "deploy:notify": "npm run deploy && python ../notification_script.py 'Deployment Complete' 'Application deployed successfully'",
    
    "pre-build:notify": "python ../notification_script.py 'Build Started' 'Compiling project...'",
    "post-build:notify": "python ../notification_script.py 'Build Complete' 'Project compiled successfully'",
    
    "lint": "eslint src/",
    "lint:notify": "npm run lint && python ../notification_script.py 'Lint Complete' 'Code linting finished'",
    
    "clean": "rimraf dist/",
    "clean:notify": "npm run clean && python ../notification_script.py 'Clean Complete' 'Build artifacts cleaned'"
  },
  "devDependencies": {
    "webpack": "^5.0.0",
    "jest": "^27.0.0",
    "eslint": "^8.0.0"
  }
}
```

## 🔗 Git Hooks 集成

### Pre-commit Hook (.git/hooks/pre-commit)

```bash
#!/bin/sh
# Pre-commit hook with notification

echo "Running pre-commit checks..."
python notification_script.py "Git Pre-commit" "Running code quality checks..."

# Run linting
npm run lint
if [ $? -ne 0 ]; then
    python notification_script.py "Pre-commit Failed" "Linting errors found. Commit aborted."
    exit 1
fi

# Run tests
npm test
if [ $? -ne 0 ]; then
    python notification_script.py "Pre-commit Failed" "Tests failed. Commit aborted."
    exit 1
fi

python notification_script.py "Pre-commit Passed" "All checks passed. Proceeding with commit."
exit 0
```

### Post-commit Hook (.git/hooks/post-commit)

```bash
#!/bin/sh
# Post-commit hook with notification

COMMIT_MSG=$(git log -1 --pretty=%B)
COMMIT_HASH=$(git rev-parse --short HEAD)

python notification_script.py "Git Commit" "Commit $COMMIT_HASH: $COMMIT_MSG"
```

### Pre-push Hook (.git/hooks/pre-push)

```bash
#!/bin/sh
# Pre-push hook with notification

echo "Running pre-push checks..."
python notification_script.py "Git Pre-push" "Running final checks before push..."

# Run full test suite
npm run test:full
if [ $? -ne 0 ]; then
    python notification_script.py "Pre-push Failed" "Full test suite failed. Push aborted."
    exit 1
fi

# Run build
npm run build
if [ $? -ne 0 ]; then
    python notification_script.py "Pre-push Failed" "Build failed. Push aborted."
    exit 1
fi

python notification_script.py "Pre-push Passed" "All checks passed. Pushing to remote."
exit 0
```

## 🚀 CI/CD 集成

### GitHub Actions (.github/workflows/ci.yml)

```yaml
name: CI with Notifications

on:
  push:
    branches: [ main, develop ]
  pull_request:
    branches: [ main ]

jobs:
  build-and-test:
    runs-on: ubuntu-latest
    
    steps:
    - uses: actions/checkout@v3
    
    - name: Setup Node.js
      uses: actions/setup-node@v3
      with:
        node-version: '16'
        cache: 'npm'
    
    - name: Setup Python
      uses: actions/setup-python@v4
      with:
        python-version: '3.9'
    
    - name: Install dependencies
      run: |
        npm ci
        pip install -r requirements.txt
    
    - name: Notify build start
      run: |
        python notification_script.py "CI Build Started" "GitHub Actions build initiated"
    
    - name: Run linting
      run: |
        npm run lint
        python notification_script.py "Linting Complete" "Code linting passed"
    
    - name: Run tests
      run: |
        npm test
        python notification_script.py "Tests Complete" "All tests passed in CI"
    
    - name: Build application
      run: |
        npm run build
        python notification_script.py "Build Complete" "Application built successfully"
    
    - name: Deploy to staging
      if: github.ref == 'refs/heads/develop'
      run: |
        npm run deploy:staging
        python notification_script.py "Staging Deployment" "Application deployed to staging"
    
    - name: Deploy to production
      if: github.ref == 'refs/heads/main'
      run: |
        npm run deploy:production
        python notification_script.py "Production Deployment" "Application deployed to production"
    
    - name: Notify on failure
      if: failure()
      run: |
        python notification_script.py "CI Build Failed" "GitHub Actions build failed. Check logs for details."
```

### Jenkins Pipeline (Jenkinsfile)

```groovy
pipeline {
    agent any
    
    stages {
        stage('Checkout') {
            steps {
                checkout scm
                script {
                    sh 'python notification_script.py "Jenkins Build" "Build started for ${env.JOB_NAME} #${env.BUILD_NUMBER}"'
                }
            }
        }
        
        stage('Install Dependencies') {
            steps {
                sh 'npm ci'
                sh 'python notification_script.py "Dependencies" "Dependencies installed successfully"'
            }
        }
        
        stage('Lint') {
            steps {
                sh 'npm run lint'
                sh 'python notification_script.py "Linting" "Code linting completed"'
            }
        }
        
        stage('Test') {
            steps {
                sh 'npm test'
                sh 'python notification_script.py "Testing" "All tests passed"'
            }
        }
        
        stage('Build') {
            steps {
                sh 'npm run build'
                sh 'python notification_script.py "Build" "Application built successfully"'
            }
        }
        
        stage('Deploy') {
            when {
                branch 'main'
            }
            steps {
                sh 'npm run deploy'
                sh 'python notification_script.py "Deployment" "Application deployed to production"'
            }
        }
    }
    
    post {
        success {
            sh 'python notification_script.py "Jenkins Success" "Build ${env.BUILD_NUMBER} completed successfully"'
        }
        failure {
            sh 'python notification_script.py "Jenkins Failure" "Build ${env.BUILD_NUMBER} failed"'
        }
    }
}
```

## 🎯 IDE 集成

### IntelliJ IDEA / WebStorm

#### External Tools 配置

1. 打开 Settings → Tools → External Tools
2. 添加新工具：

```
Name: Notify Build Complete
Program: python
Arguments: $ProjectFileDir$/notification_script.py "Build Complete" "IntelliJ build finished"
Working Directory: $ProjectFileDir$
```

#### Run Configuration

```xml
<!-- .idea/runConfigurations/Build_with_Notification.xml -->
<component name="ProjectRunConfigurationManager">
  <configuration default="false" name="Build with Notification" type="js.build_tools.npm">
    <package-json value="$PROJECT_DIR$/package.json" />
    <command value="run" />
    <scripts>
      <script value="build:notify" />
    </scripts>
    <node-interpreter value="project" />
    <envs />
  </configuration>
</component>
```

### Sublime Text

#### Build System (Tools → Build System → New Build System)

```json
{
    "shell_cmd": "npm run build && python notification_script.py 'Sublime Build' 'Build completed from Sublime Text'",
    "working_dir": "$project_path",
    "selector": "source.js, source.ts",
    "variants": [
        {
            "name": "Test with Notification",
            "shell_cmd": "npm test && python notification_script.py 'Sublime Test' 'Tests completed from Sublime Text'"
        }
    ]
}
```

## 🤖 自动化脚本集成

### PowerShell 脚本示例

```powershell
# build-and-notify.ps1
param(
    [string]$ProjectPath = ".",
    [string]$BuildCommand = "npm run build",
    [switch]$RunTests = $false
)

Set-Location $ProjectPath

try {
    # 开始通知
    python notification_script.py "Build Started" "Starting build process..."
    
    # 运行构建
    Write-Host "Running build command: $BuildCommand"
    Invoke-Expression $BuildCommand
    
    if ($LASTEXITCODE -eq 0) {
        python notification_script.py "Build Success" "Build completed successfully"
        
        if ($RunTests) {
            Write-Host "Running tests..."
            npm test
            
            if ($LASTEXITCODE -eq 0) {
                python notification_script.py "Tests Passed" "All tests completed successfully"
            } else {
                python notification_script.py "Tests Failed" "Some tests failed"
                exit 1
            }
        }
    } else {
        python notification_script.py "Build Failed" "Build process failed"
        exit 1
    }
} catch {
    python notification_script.py "Script Error" "Build script encountered an error: $($_.Exception.Message)"
    exit 1
}
```

### Bash 脚本示例

```bash
#!/bin/bash
# build-and-notify.sh

set -e

PROJECT_PATH=${1:-.}
BUILD_COMMAND=${2:-"npm run build"}
RUN_TESTS=${3:-false}

cd "$PROJECT_PATH"

# 开始通知
python notification_script.py "Build Started" "Starting build process..."

# 运行构建
echo "Running build command: $BUILD_COMMAND"
eval "$BUILD_COMMAND"

if [ $? -eq 0 ]; then
    python notification_script.py "Build Success" "Build completed successfully"
    
    if [ "$RUN_TESTS" = "true" ]; then
        echo "Running tests..."
        npm test
        
        if [ $? -eq 0 ]; then
            python notification_script.py "Tests Passed" "All tests completed successfully"
        else
            python notification_script.py "Tests Failed" "Some tests failed"
            exit 1
        fi
    fi
else
    python notification_script.py "Build Failed" "Build process failed"
    exit 1
fi
```

### Python 自动化脚本

```python
#!/usr/bin/env python3
# automation_with_notifications.py

import subprocess
import sys
import os
from notification_script import show_notification

def run_command_with_notification(command, success_title, success_msg, error_title, error_msg):
    """运行命令并发送相应通知"""
    try:
        result = subprocess.run(command, shell=True, check=True, capture_output=True, text=True)
        show_notification(success_title, success_msg)
        return True
    except subprocess.CalledProcessError as e:
        show_notification(error_title, f"{error_msg}\n错误: {e.stderr}")
        return False

def main():
    """主自动化流程"""
    tasks = [
        {
            "command": "npm ci",
            "success_title": "依赖安装完成",
            "success_msg": "所有依赖已成功安装",
            "error_title": "依赖安装失败",
            "error_msg": "依赖安装过程中出现错误"
        },
        {
            "command": "npm run lint",
            "success_title": "代码检查完成",
            "success_msg": "代码风格检查通过",
            "error_title": "代码检查失败",
            "error_msg": "发现代码风格问题"
        },
        {
            "command": "npm test",
            "success_title": "测试完成",
            "success_msg": "所有测试用例通过",
            "error_title": "测试失败",
            "error_msg": "部分测试用例失败"
        },
        {
            "command": "npm run build",
            "success_title": "构建完成",
            "success_msg": "项目构建成功",
            "error_title": "构建失败",
            "error_msg": "项目构建过程中出现错误"
        }
    ]
    
    show_notification("自动化开始", "开始执行自动化构建流程")
    
    for i, task in enumerate(tasks, 1):
        print(f"执行任务 {i}/{len(tasks)}: {task['command']}")
        
        if not run_command_with_notification(
            task['command'],
            task['success_title'],
            task['success_msg'],
            task['error_title'],
            task['error_msg']
        ):
            show_notification("自动化中断", f"任务 {i} 失败，自动化流程已中断")
            sys.exit(1)
    
    show_notification("自动化完成", "🎉 所有任务已成功完成！")

if __name__ == "__main__":
    main()
```

## 📝 使用建议

1. **选择合适的集成方式**：根据你的开发环境和工作流选择最适合的集成方式
2. **避免通知过载**：不要在每个小步骤都发送通知，选择关键节点
3. **自定义消息**：根据具体场景自定义通知标题和内容
4. **错误处理**：确保通知失败不会影响主要工作流
5. **测试集成**：在正式使用前测试所有集成配置

## 🔧 故障排除

### 常见问题

1. **通知不显示**：检查系统通知权限设置
2. **脚本路径错误**：确保使用正确的相对或绝对路径
3. **权限问题**：确保脚本有执行权限
4. **依赖缺失**：检查 Python 环境和必要的系统工具

### 调试技巧

```bash
# 测试通知功能
python notification_script.py "测试" "这是一个测试通知"

# 检查脚本权限
ls -la notification_script.py

# 查看详细错误信息
python notification_script.py "测试" "测试消息" 2>&1
```