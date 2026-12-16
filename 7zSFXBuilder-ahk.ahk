#NoEnv
#SingleInstance Force
SetWorkingDir %A_ScriptDir%
SetBatchLines -1

; ========== 1. 弹输入框，预填剪贴板 ==========
ClipboardText := Clipboard

InputBox, APP_NAME, 自解压打包, 请输入应用程序文件名：, , 420, 140, , , , , %ClipboardText%
If ErrorLevel
{
    ; MsgBox, 48, 已取消, 用户取消操作。
    ExitApp
}

; 简单清洗（去掉首尾空格）
APP_NAME := Trim(APP_NAME)
If (APP_NAME = "")
{
    MsgBox, 16, 错误, 文件名不能为空！
    ExitApp
}

; ========== 2. 路径定义 ==========
BaseDir      := "C:\APP"
AppDir       := BaseDir "\" APP_NAME
ConfigFile   := AppDir "\SFXConfig.txt"
BuilderExe   := "C:\APP\7zSFXBuilder\7zSFXBuilder.exe"

; ========== 3. 创建目录 ==========
IfNotExist, %AppDir%
    FileCreateDir, %AppDir%

	Run,%A_ScriptDir%\Quick_Any2Ico.exe  %AppDir%\%APP_NAME%.exe
	Sleep,500
	;点击控件
	; ControlClick, Button3, Quick Any2Ico
	; ControlClick, Button3,ahk_class QUICK_ANY2ICO
	; ControlSend, Button3,{space}, Quick Any2Ico
	ControlSend, Button3,{Space},ahk_class QUICK_ANY2ICO
	Sleep,2000
	WinClose,Quick Any2Ico ahk_class QUICK_ANY2ICO


; ========== 4. 生成配置文件 ==========
; 注意：AHK 里反斜杠不用再转义
FileDelete, %ConfigFile%
FileAppend,
(
;!@Install@!UTF-8!
InstallPath="C:\APP\"
GUIMode="1"
OverwriteMode="1+8"
RunProgram="C:\APP\%APP_NAME%\%APP_NAME%.exe"
;!@InstallEnd@!
7zSFXBuilder_SFXName=C:\APP\%APP_NAME%.exe
7zSFXBuilder_SFXIcon=%AppDir%\%APP_NAME%.ico
7zSFXBuilder_UseDefMod=7zsd_All
7zSFXBuilder_SFXFile_1=%AppDir%\
7zSFXBuilder_7Zip_Level=Normal
7zSFXBuilder_7Zip_Method=LZMA
7zSFXBuilder_7Zip_Dictionary=32 MB
7zSFXBuilder_7Zip_BlockSize=Solid
), %ConfigFile%

; ========== 5. 调用 7zSFXBuilder ==========
IfNotExist, %BuilderExe%
{
    MsgBox, 16, 错误, 找不到 7zSFXBuilder：`n%BuilderExe%
    ExitApp
}

; 方式A：打开 GUI（你原来逻辑）
RunWait, "%BuilderExe%" "%ConfigFile%", %BaseDir%

/*
; 方式B：如果你以后想静默打包（假设支持 /build 参数）
; RunWait, "%BuilderExe%" /build "%ConfigFile%", %BaseDir%, Hide
*/

If ErrorLevel
    MsgBox, 16, 失败, 7zSFXBuilder 返回错误码：%ErrorLevel%
Else
    ; MsgBox, 64, 完成, 配置已生成并启动打包：`n%ConfigFile%

ExitApp