@echo off
echo === anuOS 简易提交脚本 ===
echo.

REM 1. 检查是否有未提交的更改
git status --porcelain >nul 2>&1
if %errorlevel% neq 0 (
    echo 错误：当前目录不是Git仓库或git命令未就绪。
    pause
    exit /b 1
)

REM 2. 获取提交信息
set /p commit_message=请输入本次提交的标题：
if "%commit_message%"=="" (
    echo 错误：提交标题不能为空。
    pause
    exit /b 1
)

REM 3. 添加并提交（使用双引号包裹信息）
git add .
git commit -m "%commit_message%"
if %errorlevel% neq 0 (
    echo 错误：提交失败，请检查以上信息。
    pause
    exit /b 1
)

REM 4. 推送（这里以远程仓库名为 origin，分支为 main 为例）
echo 正在推送到远程仓库...
git push anuOS master
if %errorlevel% neq 0 (
    echo 警告：推送失败，请检查网络或权限。你可以稍后手动执行 'git push'。
    pause
    exit /b 1
)

echo.
echo 提交并推送成功！
pause