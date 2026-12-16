@echo off
chcp 65001 >nul
title 查看电脑开机运行时间
echo ==============================
echo          电脑开机时长查询
echo ==============================
for /f "tokens=2 delims==" %%a in ('wmic os get LastBootUpTime /value ^|findstr "="') do set boot=%%a
:: 截取时间字符串
set bootY=%boot:~0,4%
set bootM=%boot:~4,2%
set bootD=%boot:~6,2%
set bootH=%boot:~8,2%
set bootMi=%boot:~10,2%
set bootS=%boot:~12,2%
echo 系统上次开机时间：%bootY%年%bootM%月%bootD%日 %bootH%:%bootMi%:%bootS%

:: 用powershell计算运行时长
for /f "delims=" %%b in ('powershell "(Get-Date) - (Get-CimInstance Win32_OperatingSystem).LastBootUpTime | Select-Object Days,Hours,Minutes,Seconds | Format-List"') do echo %%b
echo.
pause
