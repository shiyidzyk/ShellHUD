@echo off
setlocal enabledelayedexpansion
chcp 936 >nul 2>&1
cd /d "%~dp0"

set "MODDIR=%~dp0"
set "MODDIR=%MODDIR:~0,-1%"
set "EXE="

for %%P in (
  "%~dp0..\Buckshot Roulette.exe"
  "%~dp0Buckshot Roulette.exe"
  "%~dp0..\Buckshot Roulette_windows\Buckshot Roulette.exe"
  "%~dp0Buckshot Roulette_windows\Buckshot Roulette.exe"
) do (
  if not defined EXE if exist "%%~fP" set "EXE=%%~fP"
)

if not defined EXE (
  echo.
  echo [X] 没有找到 Buckshot Roulette.exe
  echo     请把 ShellHUD 文件夹放在游戏目录内，或游戏根目录下，再运行本脚本。
  echo.
  pause
  exit /b 1
)

for %%D in ("%EXE%") do set "EXEDIR=%%~dpD"

if not exist "%MODDIR%\shell_hud.gd" (
  echo.
  echo [X] 当前文件夹里没有 shell_hud.gd
  echo.
  pause
  exit /b 1
)

set "GP=%MODDIR%\shell_hud.gd"
set "GP=!GP:\=/!"

> "%EXEDIR%override.cfg" echo [autoload]
>> "%EXEDIR%override.cfg" echo.
>> "%EXEDIR%override.cfg" echo ShellHUD="*!GP!"

echo.
echo [OK] 安装完成
echo      游戏目录：%EXEDIR%
echo      配置文件：%EXEDIR%override.cfg
echo      脚本路径：!GP!
echo.
echo 直接启动游戏即可。卸载请运行 uninstall.cmd。
echo.
pause
