@echo off
:: BEIKING @ 2026.11.03
:: 脚本说明：
:: ① 一键下载最新版 百度网盘客户端，解包生成绿化包
:: ② 该脚本仅供用户交流学习与研究使用，不能用作商业或非法用途
if /i "%UserName%" == "SYSTEM" (Goto GotAdmin) else (reg query "HKLM\SYSTEM\ControlSet001\Control\MiniNT" 1>nul 2>nul&&Goto GotAdmin)
cd /d "%WinDir%\System32" 2>nul&if exist fltMC.exe fltMC 1>nul 2>nul||(echo CreateObject^("Shell.Application"^).ShellExecute "cmd.exe","/c """"%~f0"" %*""",,"runas",1 >"%TEMP%\GA.vbs"&(CScript 1>nul 2>nul&&CScript //nologo "%TEMP%\GA.vbs" 1>nul 2>nul||PowerShell -Command "Start-Process -FilePath '%~f0' -ArgumentList '%* ' -Verb RunAs" 1>nul 2>nul)&del /a/f/q "%TEMP%\GA.vbs" 2>nul&Exit /b)

:GotAdmin
Pushd "%CD%"&cd /d "%~dp0"
Set "prog=Title BaiduNetdisk 在线下载，解包绿化"
%prog%&(if exist %WinDir%\System32\ureg.dll Mode 80,21 2>nul)&Color 2f
REM 参数设置
Set "A_Args=-s16 -x16 -k2M --file-allocation=none --console-log-level=warn --download-result=hide --summary-interval=0 --check-certificate=false --follow-torrent=false --http-no-cache"
Set "C_Args=-# --connect-timeout 10 --max-time 180 -k"
Set "DL=https://pan.baidu.com/disk/cmsdata?clienttype=0&do=client"
if defined CommonProgramW6432 (
    Set "DU=url_2"
    Set "DS=x64/BaiduNetdisk_"
) else (
    Set "DU=url"
    Set "DS=BaiduNetdisk_"
)
Set "UZDir=BaiduNetdisk"
Set "Down_Dir=%TEMP%"
Set "Down_File=BaiduNetdisk_Setup.exe"
REM 环境检查
%prog% ( 10%% )
Call :EchoX "9f.: ① 正在检查环境，请等待 。。。"
:: if not defined CommonProgramW6432 Call :EchoX "cf:: 该应用，仅支持 64 位操作系统！"&Call :Delay 5 +&Exit /b 1
curl --help 1>nul 2>nul||aria2c -h 1>nul 2>nul||(Call :EchoX "cf.: 当前系统不支持 curl.exe ！" "cf.: 请拷贝 aria2c.exe 到批处理路径，再执行 。。。"&Call :Delay 5 +&Exit /b 1)
:: aria2c -h 1>nul 2>nul||(Call :EchoX "cf.: 找不到文件 aria2c.exe ！" "cf.: 请拷贝 aria2c.exe 到批处理路径，再执行 。。。"&Call :Delay 5 +&Exit /b 1)
find /? 1>nul 2>nul&&Set "findstr=find /i "||Set findstr=
findstr /? 1>nul 2>nul&&Set "findstr=findstr /i /c:"
if not defined findstr Call :EchoX "cf.: 找不到 find.exe 文件。"&Call :Delay 5 +&Exit /b 1
Set _7z=&7z.exe 1>nul 2>nul&&Set _7z=7z.exe
if not defined _7z for %%i in (%SystemDrive:~0,1% C D E F G H I J K L M N O P Q R S T U V W X Y Z) do if not defined _7z if exist "%%~i:" (
    Call :Srch7z "%%~i:\Program Files\7-Zip"&if not defined _7z Call :Srch7z "%%~i:"
    if not defined _7z for /f "delims=" %%j in ('dir /b /ad "%%~i:\" 2^>nul') do if not defined _7z (
        Call :Srch7z "%%~i:\%%~j"&if not defined _7z for /f "delims=" %%k in ('dir /b /ad "%%~i:\%%~j\" 2^>nul') do if not defined _7z (
            Call :Srch7z "%%~i:\%%~j\%%~k"
        )
    )
)
if not defined _7z Call :EchoX "cf.: 找不到 7z.exe ！" "cf.: 请拷贝 7z.exe + 7z.dll 到批处理路径，再执行 。。。"&Call :Delay 10 +&Exit /b 1
Set "CertCa=if exist %WinDir%\System32\CertCa.dll"&for /f "tokens=2 delims=[]" %%a in ('ver') do for /f "tokens=2-4 delims=. " %%b in ("%%~a") do if %%~b%%~c leq 61 Set CertCa=
Set "CertUtil=if exist %WinDir%\System32\CertCli.dll %CertCa% CertUtil -? 1>nul 2>nul&&CertUtil -f -decode"
rd /s/q "%TEMP%\%UZDir%" 2>nul&del /a/f/q "%TEMP%\%~n0.7z" 2>nul&%CertUtil% "%~f0" "%TEMP%\%~n0.7z" 1>nul 2>nul
if not exist "%TEMP%\%~n0.7z" Call :EchoX "cf.: 绿化模板释放失败 ！" "cf.: 请检查操作系统是否缺少 CertUtil 支持 。。。"&Call :Delay 5&Exit /b 1
"%_7z%" x "%TEMP%\%~n0.7z" -o"%TEMP%" -y -aoa -bd -mm=ultra-fast -mx0 1>nul 2>nul&&del /a/f/q "%TEMP%\%~n0.7z" 2>nul||(Call :EchoX "cf.: 绿化包 %UZDir% 释放失败！"&Pause >nul&Exit /b 1)
echo  √&Set n=0
%prog% ( 20%% )
echo.&Call :EchoX "9f.: ② 正在获取地址，请等待 。。。"
chcp 65001 1>nul 2>nul

:GetUrl
Set /a n+=1
del /a/f/q "%Down_Dir%\%DU%.html" 2>nul
Set url=&aria2c -h 1>nul 2>nul&&aria2c %A_Args% -d "%Down_Dir%" -o "%DU%.html" "%DL%" 1>nul 2>nul||curl -s "%DL%" >"%Down_Dir%\%DU%.html"
for /f "usebackq delims=" %%i in ("%Down_Dir%\%DU%.html") do for %%j in (%%i) do for /f "usebackq tokens=2,* delims=: " %%k in ('echo,"%%~j"') do if /i "%%~k" == "%DU%" if /i "%%~xl" == ".exe" echo "%%~l"|%findstr%"%DS%" 1>nul 2>nul&&Set "url=%%~l"
del /a/f/q "%Down_Dir%\%DU%.html" 2>nul
:: Set "url=https://issuepcdn.baidupcs.com/issue/netdisk/yunguanjia/x64/BaiduNetdisk_8.9.7.101_x64.exe"
if not defined url if %n% leq 5 (Set /p="_ ."<nul&Goto GetUrl) else chcp 936 1>nul 2>nul&echo.&echo.&Call :EchoX "cf.:在线获取地址失败メ"&&Set /p url=手动输入下载地址: 
chcp 936 1>nul 2>nul&if not defined url Exit /b 0
Set "url=%url:\=%"
Set "url=%url:"=%"

:Down
if %n% leq 5 (if %n% gtr 1 echo.)&echo  %url%
%prog% ( 35%% )
echo.&Call :EchoX "9f.: ③ 正在下载 BaiduNetdisk，请等待 。。。"
if exist "%Down_Dir%\%Down_File%.aria2" del /a/f/q "%Down_Dir%\%Down_File%*" 2>nul
echo.&if not exist "%Down_Dir%\%Down_File%" (aria2c -h 1>nul 2>nul&&aria2c %A_Args% -d "%Down_Dir%" -o "%Down_File%" "%url%"&&echo.||curl -L -o "%Down_Dir%\%Down_File%" "%url%" %C_Args%)
for %%i in ("%Down_Dir%\%Down_File%") do if "%%~zi" == "0" del /a/f/q "%Down_Dir%\%Down_File%" 2>nul
echo.&if not exist "%Down_Dir%\%Down_File%" Call :EchoX "cf.: 下载出错！请检查下载链接。"&Pause >nul&Exit /b 1

:UnZip
%prog% ( 50%% )
Call :EchoX "9f.: ④ 正在解包 BaiduNetdisk，请等待 。。。"
Set "DP=%~dp0"
Set "DP=%DP:^=^^%"&Set "_7z_=%_7z:^=^^%"
Set "DP=%DP:&=^&%"&Set "_7z_=%_7z_:&=^&%"
Call :EchoX "e0:: 解包路径："&echo  → %DP%%UZDir%
Call :EchoX "e0::  7z 路径："&echo  → %_7z_%
Set /p="_ ."<nul
"%_7z%" t "%Down_Dir%\%Down_File%" 1>nul 2>nul||(echo.&Call :EchoX "cf.: 7z 校验失败！" "cf.: 请检查安装包是否损坏或内存空间不足、7z 版本过低 。。。"&Call :Delay 3&del /a/f/q "%Down_Dir%\%Down_File%" 1>nul 2>nul&Pause >nul&Exit /b 1)
Set /p="_ ."<nul
%prog% ( 60%% )
"%_7z%" x "%Down_Dir%\%Down_File%" -o"%~dp0%UZDir%" -y -aoa -bd -mm=ultra-fast -mx0 1>nul 2>nul&&del /a/f/q "%Down_Dir%\%Down_File%" 2>nul||(echo.&Call :EchoX "cf.: 7z 解压失败！请检查存储空间是否不足 。。。"&Pause >nul&Exit /b 1)
Set /p="_ ."<nul
%prog% ( 75%% )
copy /y "%TEMP%\%UZDir%" "%~dp0%UZDir%" 1>nul 2>nul&rd /s/q "%TEMP%\%UZDir%" 2>nul
Set /p="_ ."<nul&echo.

:Lite
%prog% ( 90%% )
echo.&Call :EchoX "9f.: ⑤ 正在精简 BaiduNetdisk，请等待 。。。"
cd "%UZDir%" 1>nul 2>nul
for %%i in ("$PLUGINSDIR" "AutoUpdate" "Module\ImageViewer") do rd /s/q "%%~i" 1>nul 2>nul
for %%i in ("LICENSE.electron.txt" "LICENSES.chromium.html") do del /a/f/q "Module\BrowserEngine\%%~i" 1>nul 2>nul
for %%i in ("CEF license.txt" "DuiEngine license.txt" "install.log" "libtorrent_license.txt" "uninst.exe") do del /a/f/q "%%~i" 1>nul 2>nul
iCacls "YunUtilityService.exe" /remove:d "Users" 1>nul 2>nul
ren browserres BrowserRes 1>nul 2>nul
ren module Module 1>nul 2>nul
ren skin Skin 1>nul 2>nul
ren sysres SysRes 1>nul 2>nul
mkdir Users 1>nul 2>nul
cd.>AutoUpdate

:End
%prog% ( 100%% )
echo.&Call :EchoX "9f.: ⑥ BaiduNetdisk 解包完成 。。。"
Call :Delay 2 +&@start "" explorer "%~dp0%UZDir%" 1>nul 2>nul
Exit /b 0

:Srch7z
Set "SDir=%~1"
if defined SDir Set "SDir=%SDir:^^=^%"
if exist "%SDir%\7z.exe" if exist "%SDir%\7z.dll" Set "_7z=%SDir%\7z.exe"
Goto :eof

:Delay :: 延迟操作 <%1=Sec|延迟秒数> [%2=+|显示倒计时]。
if "%~2" == "+" (Set #=2) else Set #=1
if exist %WinDir%\System32\timeout.exe (timeout /t %~1 %#%>nul) else if exist %WinDir%\System32\choice.exe (choice /t %~1 /d y /n >nul) else ping 127.1 -n %~1 >nul
Goto :eof

:EchoX
Setlocal EnableDelayedExpansion
Set echox=EchoX.exe&&!echox! 1>nul 2>nul||(Set echox=&mkdir "%TEMP%\EchoX" 2>nul&&attrib +s +h "%TEMP%\EchoX" 2>nul)
for %%a in (%*) do (
    Set "param=%%~a"&Set "color=!param:~0,2!"&(if not exist %WinDir%\System32\findstr.exe if not defined echox Set "color=xx")
    Set n=0&(if "!param:~2,2!" == "::" Set n=1)&(if "!param:~2,2!" == ".:" Set n=2)
    if !n! gtr 0 (
        if /i "!color!" == "xx" (Set /p="_!param:~4!"<nul) else (Set param=%%~nxa&if defined echox (!echox! -c !color! -n "!param:~4!") else (Pushd "%TEMP%\EchoX" 2>nul&>"!param:~4!",Set /p= <nul&findstr /a:!color! .* "!param:~4!*"&del "!param:~4!"&Popd))
        if !n! == 2 echo.
    ) else if defined param Set /p="_!param!"<nul
)
Endlocal&Goto :eof

-----BEGIN CERTIFICATE-----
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
-----END CERTIFICATE-----