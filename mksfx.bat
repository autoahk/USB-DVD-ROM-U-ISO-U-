REM 一键生成RAR自解压exe.bat





SET  APPTitle=MasterSeeker





cd /d %~dp0
taskkill /IM MasterSeeker.exe
REM del /f %~dp0..\Everything\Everything.db
for /l %%i in (0,1,8)  do  (
echo %RANDOM% > %~dp0c.tmp
REM 生成随机数，范围 0~32767
 "C:\Program Files\WinRAR\WinRAR.exe" a -ag -z%~dp0c.tmp -iicon%~dp0%APPTitle%.ico -m5 -r -sfx -z%~dp0SFXCMD.txt %~dp0..\..\%APPTitle%_.exe %~dp0..\*.*
REM 调用 WinRAR 命令行，创建一个自解压（SFX）压缩包，参数详细解释如下：
REM "C:\Program Files\WinRAR\WinRAR.exe" —— WinRAR 主程序路径（64位版本）
REM a —— 添加到压缩文件（Add）
REM -ag —— 自动生成压缩文件名后缀（以当前日期时间作为后缀，避免重名）
REM -zc.tmp —— 从 c.tmp 文件中读取压缩文件注释（前面写入了随机数）
REM -iiconico.ico —— 为自解压EXE指定图标文件为 ico.ico
REM -m5 —— 使用最大压缩级别（压缩率最高，速度较慢）
REM -r —— 递归压缩子目录
REM -sfx —— 创建自解压可执行文件（SFX）
REM -zSFXCMD.txt —— 指定自解压模块的配置文件（包含解压路径、运行命令等）
REM ..\..\%APPTitle%_.exe —— 生成的EXE文件路径：上两级目录，文件名由 APPTitle 变量和自动后缀构成
REM ..\*.* —— 要压缩的源文件：当前目录及其子目录下的所有文件
)
REM for 循环体结束
start ..\..
REM 使用 start 命令打开上两级目录（资源管理器窗口）
REM 方便用户查看生成的EXE文件
exit /b
exit
REM 退出当前批处理脚本（关闭CMD窗口）
REM  "C:\Program Files (x86)\WinRAR\WinRAR.exe" a -zc.tmp -iiconico.ico -m5 -r -sfx -zSFXCMD.txt ..\..\%APPTitle%_%dt%.exe .\*.*
REM 这一行是纯注释（REM开头），是备用命令或旧版本命令
REM 指向32位WinRAR路径，并且使用 %dt% 变量（脚本中未定义）作为文件名一部分
REM 实际不会被执行，仅供作者参考