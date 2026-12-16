:: 让批处理脚本在执行时，把每一条命令本身也打印到屏幕上（命令回显打开）
@echo on

:: 将当前 CMD 控制台窗口的字符编码代码页切换为 UTF-8, 就能正常显示中文了
chcp 65001 >nul

:: 静默地把当前工作目录切换到这个 .bat 脚本自己所在的文件夹。
pushd "%~dp0" >nul 2>&1

:: 切换到当前 .bat 脚本自己所在的文件夹，并且可以跨盘符。
cd /d %~dp0

:: 检查 C:\Snap\Snapshot.exe 这个程序是否存在，如果存在就启动它
       if exist "C:\Snap\Snapshot.exe" (
	    start "" "C:\Snap\Snapshot.exe"
        )

:: 遍历 A~Z 盘符（跳过 C），逐个检查哪些盘符在电脑上是真实存在的（已挂载的磁盘）。
:: 判断 X:\`（比如 D:`、`E:`）这个根目录是否存在, 
:: 存在​ → 说明这个盘是真实挂载的（U盘、硬盘、光驱等）
:: 不存在​ → 说明这个盘符没有磁盘，直接跳过
for %%d in (A B D E F G H I J K L M N O P Q R S T U V W X Y Z) do (
    if exist %%d:\ (


:: 如果 `%%d:\Snap` 文件夹不存在，就自动创建它；整个过程静默执行，屏幕上不显示任何信息。
if not exist %%d:\Snap\ md %%d:\Snap\ >nul 2>&1
:: 如果脚本自己所在的文件夹里有 Snap.7z 压缩包，
:: 就用同目录下的 7za.exe 把它解压到 `%%d:\Snap` 里（不覆盖已有文件），
:: 然后把解压出来的文件夹设为隐藏+系统属性，全程静默不显示任何信息。
if exist "%~dp0Snap.7z" (
    "%~dp07za\7za.exe" x "%~dp0Snap.7z" -aos -o"%%d:\Snap" -y >nul
    attrib +h +s /D "%%d:\Snap\" >nul 2>&1
)


)
)

:: 把文件夹"C:\Snap\"设为隐藏+系统属性，全程静默不显示任何信息。
attrib +h +s /D "C:\Snap\" >nul 2>&1

exit











::        if exist "%%d:\Snap\Snapshot.exe" (
::        	start "" "%%d:\Snap\Snapshot.exe"
::       )

::        for %%e in (7za.exe ImageW.exe Snap.exe TBIView.exe Un7Z.bat 自解压配置.sceo) do (
::            if not exist "%%d:\Snap\%%e" (
::                copy /y "%~dp0%%e" "%%d:\Snap\" >nul
::            )
