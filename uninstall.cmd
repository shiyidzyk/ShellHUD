@echo off
setlocal enabledelayedexpansion
chcp 936 >nul 2>&1
set "MODDIR=%~dp0"
set "MODDIR=%MODDIR:~0,-1%"
cd /d "%~dp0"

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
  echo [i] 没有找到 Buckshot Roulette.exe，跳过 override.cfg 清理
) else (
  for %%D in ("%EXE%") do set "EXEDIR=%%~dpD"
  if exist "!EXEDIR!override.cfg" (
    del /f /q "!EXEDIR!override.cfg"
    if exist "!EXEDIR!override.cfg" (
      echo [X] 删除 override.cfg 失败，可能游戏正在运行，请关闭游戏后重试
    ) else (
      echo [OK] 已删除 !EXEDIR!override.cfg
    )
  ) else (
    echo [i] override.cfg 不存在，跳过
  )
)

rem 顺手清掉旧版可能残留在用户目录里的副本
rd /s /q "%APPDATA%\Godot\app_userdata\Buckshot Roulette\shell_hud" 2>nul
del /f /q "%APPDATA%\Godot\app_userdata\Buckshot Roulette\shell_hud_config.cfg" 2>nul
del /f /q "%APPDATA%\Godot\app_userdata\Buckshot Roulette\shell_hud_debug.log" 2>nul

echo.
echo [OK] 2 秒后自动删除本文件夹：
echo      %MODDIR%
echo 如果出现“拒绝访问”，说明有程序正在占用该文件夹，关掉后重跑本脚本。

set "KILL=%TEMP%\shellhud_cleanup.cmd"
> "%KILL%" echo @echo off
>> "%KILL%" echo ping -n 3 127.0.0.1 ^>nul
>> "%KILL%" echo rd /s /q "%MODDIR%"
>> "%KILL%" echo del /f /q "%KILL%"

cd /d "%TEMP%"
start "" /b cmd /c "%KILL%"
exit /b 0
