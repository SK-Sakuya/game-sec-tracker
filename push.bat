@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

cd /d "%~dp0"

echo ========================================
echo   GameSec Tracker 一键推送到 GitHub Pages
echo ========================================
echo.

git status -s
for /f "delims=" %%i in ('git status --porcelain') do set HAS_CHANGES=1

if not defined HAS_CHANGES (
    echo [提示] 当前没有任何未提交的改动，无需推送。
    echo       如果你刚改了文件，记得先在编辑器里按 Ctrl+S 保存哦！
    echo.
    pause
    exit /b 0
)

for /f "delims=" %%i in ('git status --porcelain -- index.html manifest.json icon.svg icon-192.png icon-512.png') do set WEB_CHANGED=1
if defined WEB_CHANGED (
    echo.
    echo [1/4] 检测到前端页面改动，自动递增 sw.js 缓存版本号...
    powershell -NoProfile -ExecutionPolicy Bypass -Command "$sw = Get-Content -Raw -Encoding UTF8 'sw.js'; if ($sw -match 'gamesec-tracker-v(\d+)') { $next = [int]$Matches[1] + 1; $sw = $sw -replace 'gamesec-tracker-v\d+', ('gamesec-tracker-v' + $next); [System.IO.File]::WriteAllText((Resolve-Path 'sw.js'), $sw, (New-Object System.Text.UTF8Encoding $false)); Write-Host ('      已更新缓存版本: gamesec-tracker-v' + $next) }"
) else (
    echo.
    echo [1/4] 前端页面未改动，保持 sw.js 缓存版本不变。
)

echo.
set /p MSG="请输入本次提交说明（直接回车使用默认时间）: "
if "!MSG!"=="" (
    for /f "delims=" %%t in ('powershell -NoProfile -Command "Get-Date -Format 'yyyy-MM-dd HH:mm'"') do set MSG=Update %%t
)

echo.
echo [2/4] 暂存所有改动 (git add -A)...
git add -A

echo [3/4] 提交到本地仓库 (git commit)...
git commit -m "!MSG!"
if errorlevel 1 (
    echo [错误] git commit 失败，请检查上方输出。
    pause
    exit /b 1
)

echo [4/4] 推送到 GitHub (git push origin main)...
git push origin main
if errorlevel 1 (
    echo [错误] git push 失败，请检查网络连接或 SSH/Git 凭据。
    pause
    exit /b 1
)

echo.
echo [成功] 已推送到 GitHub！GitHub Pages 约 30 秒内自动更新：
echo        https://sk-sakuya.github.io/game-sec-tracker/
echo.
pause
