@echo off
echo ==========================================
echo       Automated Deployment to GitHub Pages
echo ==========================================

:: 1. 回到脚本所在目录 (即项目根目录)
cd /d "%~dp0"

echo [1/5] Building Flutter Web App...
call flutter build web --release --base-href "/personal_profile/"
if %errorlevel% neq 0 (
    echo Build failed! Please check errors above.
    pause
    exit /b %errorlevel%
)

:: 2. 进入构建输出目录
cd build\web

echo [2/5] Initializing temporary git repository...
git init
git add .
git commit -m "Auto Deploy: %date% %time%"

echo [3/5] configuring remote repository...
:: 先尝试移除可能存在的 origin，防止报错
git remote remove origin 2>nul
:: 替换为你的仓库地址
git remote add origin https://github.com/GAARAHK/personal_profile.git

echo [4/5] Pushing to gh-pages branch...
:: 使用 -f 强制覆盖
git push -u -f origin HEAD:gh-pages

if %errorlevel% neq 0 (
    echo.
    echo [ERROR] Push failed! 
    echo If this is a network issue, please check your proxy settings.
    pause
    exit /b %errorlevel%
)

echo.
echo [5/5] Deployment Successful!
echo Visit: https://GAARAHK.github.io/personal_profile/
pause