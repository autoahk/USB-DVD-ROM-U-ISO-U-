
rem 一键生成可启动可量产ISO光盘镜像文件

rem UltraISO Premium Edition 版本 9.7.6.3860
rem 命令行语句语法及参数

set /a y=%date:~,4%,mo=1%date:~5,2%%%100,d=1%date:~8,2%%%100,h=%time:~,2%,m=1%time:~3,2%%%100,s=1%time:~6,2%%%100
rem 月前添加0
if %mo%==0 set mo=00
if %mo%==1 set mo=01
if %mo%==2 set mo=02
if %mo%==3 set mo=03
if %mo%==4 set mo=04
if %mo%==5 set mo=05
if %mo%==6 set mo=06
if %mo%==7 set mo=07
if %mo%==8 set mo=08
if %mo%==9 set mo=09
rem 日前添加0
if %d%==0 set d=00
if %d%==1 set d=01
if %d%==2 set d=02
if %d%==3 set d=03
if %d%==4 set d=04
if %d%==5 set d=05
if %d%==6 set d=06
if %d%==7 set d=07
if %d%==8 set d=08
if %d%==9 set d=09
rem 小时前添加0
if %h%==0 set h=00
if %h%==1 set h=01
if %h%==2 set h=02
if %h%==3 set h=03
if %h%==4 set h=04
if %h%==5 set h=05
if %h%==6 set h=06
if %h%==7 set h=07
if %h%==8 set h=08
if %h%==9 set h=09
rem 分前添加0
if %m%==0 set m=00
if %m%==1 set m=01
if %m%==2 set m=02
if %m%==3 set m=03
if %m%==4 set m=04
if %m%==5 set m=05
if %m%==6 set m=06
if %m%==7 set m=07
if %m%==8 set m=08
if %m%==9 set m=09
rem 秒前添加0
if %s%==0 set s=00
if %s%==1 set s=01
if %s%==2 set s=02
if %s%==3 set s=03
if %s%==4 set s=04
if %s%==5 set s=05
if %s%==6 set s=06
if %s%==7 set s=07
if %s%==8 set s=08
if %s%==9 set s=09
rem echo 当前时间为：%y%年%mo%月%d%日%h%时%m%分%s%秒

set ISOName=USB_DVD
set ISODrive=D
set UltraISO=%~dp013a-C-APP\UltraISO\UltraISO.exe
set bif=%~dp013a-C-APP\UltraISO\bif.bif
set out=%ISODrive%:\%ISOName%_ISO\%ISOName%-%y%-%mo%-%d%_%h%.%m%.%s%.iso

if exist "%UltraISO%" (
    echo 文件存在：%UltraISO%
) else (
    echo 文件不存在：%UltraISO%
    pause
    exit
)

if exist "%bif%" (
    echo 文件存在：%bif%
) else (
    echo 文件不存在：%bif%
    pause
    exit
)

md %ISODrive%:\%ISOName%_ROOT
md %ISODrive%:\%ISOName%_ISO

cd /d %~dp0
%UltraISO%   -volume   %ISOName%   -sysid    %ISOName%   -appid    %ISOName%   -volset    %ISOName%   -preparer    %ISOName%   -publisher    %ISOName%   -imax   -lowercase   -udfdvd  -bootfile     %bif%   -optimize   -directory   %~dp0\.   -out   %out%

start %ISODrive%:\%ISOName%_ISO
exit