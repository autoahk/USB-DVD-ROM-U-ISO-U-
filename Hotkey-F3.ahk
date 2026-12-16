; 此文件的路径和文件名：C:\APP\MasterSeeker\Hotkey-F3.ahk

;======== 设置显示或者隐藏MasterSeeker主窗口的快捷键为F11的AutoHotkey脚本2026年7月 =========
; 这一行是纯注释。说明 MasterSeeker 搜索工具的显示/隐藏快捷键是 F3 键。

#NoEnv
; 指令：禁止脚本访问未初始化的环境变量。这样可以提高脚本安全性，避免意外读取系统环境变量导致错误。AutoHotkey 官方推荐在所有脚本开头使用。

#NoTrayIcon
; 指令：不显示系统托盘（右下角通知区域）中的 AutoHotkey 图标。脚本运行时用户看不到托盘图标，适合做后台静默工具。

#SingleInstance force
; 指令：如果当前脚本已经在运行，强制用新启动的脚本实例替换旧的实例。force 参数表示不询问用户直接替换。防止同一个脚本重复运行多个副本。

#MaxThreads 255
; 指令：设置 AutoHotkey 允许的最大线程数为 255。线程数越多，能同时处理的任务越多。这里设成最大值，确保热键响应不会因线程不足而排队等待。

DetectHiddenWindows,On
; 命令：打开"检测隐藏窗口"功能。默认情况下 AutoHotkey 找不到被隐藏的窗口。设为 On 后，WinExist、WinActivate 等命令可以操作被隐藏的窗口（比如最小到托盘的程序）。

SetTitleMatchMode,2
; 命令：设置窗口标题匹配模式为 2。模式 2 表示只要窗口标题"包含"你指定的文字就算匹配，不需要标题从头到尾完全一样。例如"Total Commander"能匹配"Total Commander - C:\"。

;-----------------------------------
; 多进程热键——快速响应随时中止 v2.1  By FeiYue
; 这是一段说明性注释，介绍下面这个类的功能。
;
; 1、一般的多进程热键，每次按热键都会重新启动一个进程
;    这会造成热键响应延迟，和频繁启动、退出进程。
;    这个库利用线程叠加和双进程交替重启的设计解决了上述问题
;
; 2、Go.Go("标签名或函数名", 序号可省略)  启动子进程
;    Go.Go("清理标签或为空", 序号可省略)  停止子进程
;-----------------------------------

class Go {  ;// 类开始
; 关键字 class：定义一个名为 Go 的类（面向对象编程）。类是一种把数据和功能打包在一起的方式。这里用来管理"子进程热键"系统。分号后面是注释。

	init() {
; 定义一个名为 init 的方法（函数），属于 Go 类。这个方法负责初始化整个多进程热键系统。花括号 { 表示函数体开始。

static h:=Go.init()
; static 关键字：声明一个静态变量 h，只在第一次执行时初始化。这里调用 Go.init() 自身来完成初始化，并把返回值赋给 h。静态变量在函数执行完后不会消失，下次调用仍然保留。

#NoEnv
; 在子进程中也禁用环境变量检查（和脚本开头的 #NoEnv 作用一样）。

#NoTrayIcon
; 子进程也不显示托盘图标。

#SingleInstance force
; 子进程也强制单实例。

#MaxThreads 255
; 子进程也允许最大线程数。

if (A_Args.Length()>0)
; if 条件判断。A_Args 是内置变量，表示启动脚本时传入的命令行参数数组。Length() 返回参数个数。>0 表示有参数传入。如果有参数，说明当前这个脚本实例是一个"子进程"（由主进程启动并传了参数）。

{
	; 花括号 { 表示 if 条件为真时执行的代码块开始。

	Suspend, On
	; 命令：挂起（禁用）所有热键和热字串。子进程中先挂起热键，防止子进程又去响应键盘按键导致无限循环。

	flag:="Ahk_Sub"
	; 给变量 flag 赋值字符串 "Ahk_Sub"。这个字符串用来作为子进程窗口的标识名，方便后续查找和关闭。

	s:=RegExReplace(A_Args[1], "\s")
	; A_Args[1] 是第一个命令行参数（传入的标签名或函数名）。RegExReplace 函数用正则表达式 "\s"（匹配所有空白字符：空格、Tab、换行）把参数中的空白全部替换为空字符串（即删除所有空白）。结果存入变量 s。

	this.WinKill(flag "[" s "]")
	; this 指当前 Go 类的实例。调用 Go 类的 WinKill 方法，传入窗口标题 "Ahk_Sub[标签名]"。作用是关闭已经存在的同名子进程窗口，避免重复。

	r:=this.Menu_Go.Bind(this)
	; this.Menu_Go 是 Go 类中的 Menu_Go 方法。.Bind(this) 创建一个绑定了 this 上下文的新函数引用，存入变量 r。这样后面菜单触发时能正确调用到类的方法。

	Menu, MyMenu, Add, Run, % r
	; Menu 命令：创建一个名为 MyMenu 的菜单，向其中添加一项，显示文字为 "Run"，点击时执行变量 r 中保存的函数。

	Gui, %flag%: Add, Text, 0x80 -Wrap
	; Gui 命令：创建/操作 GUI（图形界面）。%flag% 展开为 "Ahk_Sub"，所以是操作名为 Ahk_Sub 的 GUI。Add 表示添加控件。Text 表示添加一个文本控件。0x80 是样式（SS_NOPREFIX，防止 & 被解释为快捷键前缀）。-Wrap 表示文本不自动换行。这个文本控件用来在进程间传递数据（写入/读取文本）。

	Gui, %flag%: Menu, MyMenu
	; 把刚才创建的 MyMenu 菜单附加到 Ahk_Sub 这个 GUI 窗口上，这样窗口就有了菜单。

	Gui, %flag%: Show, Hide, % flag "[" s "]"
	; 显示 GUI 窗口。Hide 参数表示窗口创建后是隐藏的（不显示在屏幕上）。最后一个参数是窗口标题，展开后为 "Ahk_Sub[标签名]"，方便用 WinExist 等命令找到这个窗口。

	return
	; 从当前子程序/函数返回，不再执行后面的代码。

Ahk_SubGuiClose:
	; 这是一个标签（Label）。当名为 Ahk_Sub 的 GUI 窗口被关闭时（用户点 X 或脚本关闭窗口），AutoHotkey 会自动跳到这里执行。

	Critical
	; 命令：进入"关键线程"模式。在此模式下，当前线程不会被其他线程中断（包括热键），确保下面的操作能完整执行不被打断。

	WinMenuSelectItem,,, 1&
	; 命令：模拟选择窗口菜单项。三个逗号表示省略前三个参数（使用最后找到的窗口和默认菜单）。1& 表示选择第 1 个菜单项下带 & 的项（即 Run），这会触发之前绑定的 Menu_Go 函数。

return
; 从标签处返回。

}
; if 代码块的结束花括号。

else
; 如果 A_Args.Length() 不大于 0（即没有命令行参数），说明当前脚本是"主进程"（用户直接双击或通过热键启动的）。

{
	; else 代码块开始。

	flag:="Ahk_Main"
	; 给变量 flag 赋值为 "Ahk_Main"，作为主进程窗口的标识名。

	this.WinKill(flag)
	; 调用 WinKill 方法关闭之前可能存在的同名主进程窗口。

	Gui, %flag%: Show, Hide, % flag
	; 创建并显示一个名为 Ahk_Main 的隐藏 GUI 窗口，标题就是 "Ahk_Main"。

	OnExit(this.WinKill.Bind(this,"Ahk_Sub"))
	; OnExit 命令：当脚本退出时（用户退出或 ExitApp），自动执行指定的函数。这里绑定了 WinKill 方法，传入参数 "Ahk_Sub"，确保脚本退出时清理子进程。

	Menu, Tray, Icon
	; 命令：显示托盘图标。主进程需要显示托盘图标，方便用户右键退出等操作。

}
; else 代码块结束。

}
; init 方法结束的花括号。

Menu_Go() {
	; 定义 Go 类的 Menu_Go 方法。当子进程的菜单项被选中时调用此方法。

	ControlGetText, s
	; 命令：从 GUI 的默认控件（之前创建的 Text 文本控件）中读取文本内容，存入变量 s。这个文本是主进程通过 ControlSetText 写入的（比如 "aaa" 或 "bbb"）。

	s:=Trim(s)
	; 调用 Trim 函数删除变量 s 两端的空格和制表符，确保内容干净。

	if (s="Reload")
	; 如果 s 的内容是 "Reload"，说明主进程要求子进程重启自己。

	{
		; if 代码块开始。

		WinGetTitle, s
		; 命令：获取当前窗口（子进程 GUI 窗口）的标题，存入变量 s。标题格式是 "Ahk_Sub[标签名]"。

		this.RunAhk(RegExReplace(s,"Ahk_Sub\[|]"))
		; RegExReplace(s,"Ahk_Sub\[|]") 用正则把标题中的 "Ahk_Sub[" 和 "]" 去掉，只留下标签名。然后调用 RunAhk 方法用这个标签名重新启动一个新的子进程。

		ExitApp
		; 命令：退出当前脚本实例（即退出旧的子进程）。
	}
	; if 代码块结束。

	if IsLabel(s)
	; IsLabel 函数检查当前脚本中是否存在名为 s 的标签（比如 aaa、bbb、ccc 都是标签/函数）。

		gosub, %s%
	; gosub 命令：跳转到名为 s 的标签处执行代码。%s% 表示变量 s 的值作为标签名。执行完标签处的代码后会返回这里。

	else if IsFunc(s)
	; 如果 s 不是标签，再检查 s 是否是一个已定义的函数名。

		%s%()
	; 如果是函数名，就调用这个函数。%s% 展开为函数名，后面的 () 表示调用。

	loop
	; loop 命令不带参数表示无限循环。

		Sleep, 60000
	; 命令：让当前线程休眠 60000 毫秒（60 秒）。无限循环 + 长时间休眠的作用是让子进程保持运行但不占用 CPU，等待主进程通过 ControlSetText 发来新指令。

}
; Menu_Go 方法结束。

WinKill(flag) {
	; 定义 Go 类的 WinKill 方法。参数 flag 是窗口标识名（如 "Ahk_Sub" 或 "Ahk_Main"）。作用是关闭所有匹配这个标识的 AutoHotkey 进程窗口。

	DetectHiddenWindows, On
	; 打开检测隐藏窗口，这样才能找到隐藏的子进程 GUI 窗口。

	WinGet, list, List, % flag " ahk_class AutoHotkeyGUI"
	; WinGet 命令：获取所有匹配的窗口列表。List 子命令返回窗口句柄数组。过滤条件是窗口标题包含 flag 字符串，且窗口类名为 AutoHotkeyGUI（AutoHotkey 创建的 GUI 窗口的类名）。结果存入 list 变量。

	loop % list
	; loop 命令：遍历 list 数组。% list 表示循环次数为 list 的数量（找到的窗口个数）。

		IfWinExist, % "ahk_id " list%A_Index%
		; IfWinExist 命令检查窗口是否存在。ahk_id 后面跟窗口句柄。list%A_Index% 表示取数组中第 A_Index 个句柄（A_Index 是当前循环序号，从 1 开始）。

		{
			; 如果窗口存在，执行下面的代码块。

			WinGet, pid, PID
			; WinGet 命令：获取当前找到的窗口的进程 ID（PID），存入变量 pid。

			WinClose, ahk_class AutoHotkey ahk_pid %pid%,, 3
			; WinClose 命令：关闭指定窗口。这里用 ahk_pid 指定进程 ID 来定位窗口。ahk_class AutoHotkey 进一步限定是 AutoHotkey 脚本窗口。最后的 3 是超时时间（秒），如果 3 秒内窗口没关闭就继续。

			IfWinExist,,, Process, Close, %pid%
			; IfWinExist 命令的特殊用法：如果窗口仍然存在（即 WinClose 没成功关掉），则执行逗号后面的命令。Process, Close, %pid% 命令强制结束指定 PID 的进程。

		}
		; 代码块结束。

	DetectHiddenWindows, Off
	; 关闭检测隐藏窗口，恢复默认设置，避免影响脚本其他部分。

}
; WinKill 方法结束。

RunAhk(s="") {
	; 定义 Go 类的 RunAhk 方法。参数 s 是要传递给子进程的命令行参数（标签名），默认为空字符串。作用是启动一个新的 AutoHotkey 子进程。

	if (A_IsCompiled)
	; A_IsCompiled 是内置变量，如果当前脚本是编译成 exe 的版本则为 true，否则为 false。

		Run, "%A_ScriptFullPath%" /f %s%
	; 如果已编译：Run 命令启动当前 exe 文件（A_ScriptFullPath 是当前脚本完整路径）。/f 是自定义参数标记，后面跟 s（标签名）。子进程启动时 A_Args 就能收到这个参数。

	else
	; 如果当前脚本是 ahk 源码形式（未编译）。

		Run, "%A_AhkPath%" /f "%A_ScriptFullPath%" %s%
	; 用 AutoHotkey 解释器（A_AhkPath 是 AutoHotkey.exe 的路径）来运行当前脚本文件（A_ScriptFullPath），同样传入 /f 和标签名参数。

}
; RunAhk 方法结束。

Go(LabelOrFuncName="", index=0) {
	; 定义 Go 类的核心方法 Go。参数 LabelOrFuncName 是要执行的函数/标签名，默认为空（空表示停止子进程）。index 是子进程序号，默认为 0。这是整个多进程热键系统的入口。

	static arr:=[]
	; static 声明静态变量 arr，初始化为空数组。用来记录每个 index 对应的线程计数和进程切换状态。静态变量在多次调用之间保持值不变。

	DetectHiddenWindows, On
	; 打开检测隐藏窗口，以便找到子进程 GUI 窗口。

	SetFormat, IntegerFast, d
	; 命令：设置数字格式。IntegerFast 表示快速整数格式，d 表示十进制。确保后面的数值操作以十进制进行。

	index:=Floor(index), (!arr[index] && arr[index]:=[0,0])
	; 这行做了两件事，用逗号分隔成两个表达式：
	; 1. index:=Floor(index) —— Floor 函数把 index 向下取整，确保它是整数。
	; 2. (!arr[index] && arr[index]:=[0,0]) —— 如果 arr[index] 为假（未定义或为 0），则把 arr[index] 初始化为数组 [0,0]。这个数组第一个元素记录线程计数，第二个元素记录当前用的是哪个子进程（0 或 1，双进程交替）。

		, ii:=Floor(arr[index][1]), jj:=Floor(arr[index][2])
	; 继续用逗号分隔的表达式：从 arr[index] 数组中取出两个值。
	; ii 是 arr[index][1]（线程计数），Floor 取整。
	; jj 是 arr[index][2]（当前子进程编号，0 或 1），Floor 取整。

		, tt:="Ahk_Sub[" index "_" jj "]"
	; 构造子进程窗口标题。格式如 "Ahk_Sub[0_0]" 或 "Ahk_Sub[0_1]"。index 和 jj 拼在一起唯一标识一个子进程窗口。

	if (++ii>100)
	; 先把 ii 加 1（线程计数加 1），然后判断是否大于 100。如果超过 100 个线程叠加，说明当前子进程可能太"重"了，需要切换。

	{
		; 如果超过 100，进入切换逻辑。

		IfWinExist, % tt
		; 检查当前子进程窗口是否存在。

		{
			; 如果存在：

			ControlSetText,, Reload
			; ControlSetText 命令：向窗口的默认控件（Text 控件）写入文本 "Reload"。子进程读到 "Reload" 后会重启自己。

			WinClose
			; WinClose 命令：关闭当前子进程窗口（关闭后会由下面的 RunAhk 启动新的）。

		}
		; IfWinExist 为真时的代码块结束。

		else
		; 如果当前子进程窗口不存在：

			this.RunAhk(index "_" jj)
		; 直接调用 RunAhk 启动一个新的子进程，传入 "index_jj" 作为参数（如 "0_0"）。

		arr[index][2]:=jj:=!jj, ii:=1
		; 切换子进程编号：!jj 是取反（0 变 1，1 变 0）。jj 更新后存入 arr[index][2]。同时 ii 重置为 1（新进程的线程计数从 1 开始）。

			, tt:="Ahk_Sub[" index "_" jj "]"
		; 重新构造新的子进程窗口标题（因为 jj 变了）。

	}
	; if (++ii>100) 代码块结束。

	arr[index][1]:=ii
	; 把更新后的线程计数 ii 存回数组中。

	IfWinNotExist, % tt
	; 检查当前应该存在的子进程窗口（tt）是否不存在。

	{
		; 如果不存在：

		this.RunAhk(index "_" jj)
		; 调用 RunAhk 启动子进程。

		WinWait, % tt,, 3
		; WinWait 命令：等待标题为 tt 的窗口出现。第三个参数 3 表示最多等 3 秒。超时则继续往下执行。

	}
	; IfWinNotExist 代码块结束。

	IfWinExist, % tt
	; 再次检查子进程窗口是否存在（可能是刚才启动的）。

	{
		; 如果存在：

		ControlSetText,, % LabelOrFuncName
		; 向子进程窗口的 Text 控件写入要执行的函数/标签名（如 "aaa"）。子进程的 Menu_Go 方法会读到这个文本并执行对应函数。

		WinClose
		; 关闭子进程窗口。子进程在关闭时会触发 GuiClose → 选择菜单 Run → 执行 Menu_Go → 执行对应的函数。这是一种进程间通信方式。

	}
	; IfWinExist 代码块结束。

	DetectHiddenWindows, Off
	; 关闭检测隐藏窗口，恢复默认。

}
; Go 方法结束。

}  ;// 类结束
; 花括号结束 Go 类的定义。分号后面是注释。

;千问元宝豆包

;autohotkey 设置热键 VK_VOLUME_UP
;已完成分析，共参考 11 篇资料
;在 AutoHotkey 里，音量加键应写作 Volume_Up，而不是 VK_VOLUME_UP。

Volume_Up::Go.Go("aaa")
F3::Go.Go("aaa")



; 热键定义：F3 键被按下时，调用 Go.Go("bbb")，执行 bbb 函数（控制 Everything 窗口的显示/隐藏）。

;======== 设置显示或者隐藏 MasterSeeker 主窗口的快捷键为 F11 键 =========
; 注释：说明 F11 热键的功能。

; （F11键位于键盘主键区BackSpace键上方）
; 注释：F11 键的位置描述。

; http://master-seeker.com/
; 注释：MasterSeeker 官网。

; MasterSeeker依赖.NET Framework 2.0运行库，没有.NET 2.0运行库无法运行MasterSeeker
; 注释：提醒依赖 .NET Framework 2.0。

; MasterSeeker建立索引比较快，并且MasterSeeker能够在完成所有索引之前先显示部分搜索结果。能抢先显示部分搜索结果。
; 注释：MasterSeeker 的特点说明。

return

aaa()
{
	; 定义函数 ccc。被 Go.Go("ccc") 调用，控制 MasterSeeker 窗口的显示/隐藏。

#NoEnv
	; 指令：禁用环境变量检查。

#NoTrayIcon
	; 指令：不显示托盘图标。

#SingleInstance force
	; 指令：强制单实例。

#MaxThreads 255
	; 指令：最大线程数 255。

	DetectHiddenWindows,On
	; 命令：打开检测隐藏窗口。

	SetTitleMatchMode,2
	; 命令：窗口标题模糊匹配。

	; WinWait, MasterSeeker 1.5.1 by DxCK ahk_class WindowsForms10.Window.8.app.0.134c08f_r6_ad1 ahk_exe MasterSeeker.exe
	; 被注释掉的 WinWait 命令。

	WinGetPos, , ,MSOutWidth,MSOutHeight,MasterSeeker 1.5.1 by DxCK
	; WinGetPos 命令：获取 MasterSeeker 窗口的大小。
	; 前两个参数留空（不关心 X 和 Y）。
	; MSOutWidth 接收宽度，MSOutHeight 接收高度。
	; 窗口匹配：标题包含 "MasterSeeker 1.5.1 by DxCK"。

	;我不知道如何在Adventure v5.7.0或者SciTE4AutoHotkey中调试并查看变量的值，
	; 注释：作者说明为什么用 ToolTip 来调试。

	;所以在此处插入ToolTip语句用于显示变量的值，通过检查应用程序的窗口的宽度和高度从而判断窗口当前状态是否最小化。
	; 注释：解释 ToolTip 调试方法。

	;ToolTip,窗口宽度:%MSOutWidth% 窗口高度:%MSOutHeight%
	; 被注释掉的 ToolTip 调试命令。

	;电脑1默认窗口大小 左右W931,上下H449
	; 注释：参考尺寸。

	;电脑2默认窗口大小 左右W745,上下H358
	; 注释：参考尺寸。

	;电脑1调整后窗口大小 左右W950,上下H990
	; 注释：参考尺寸。

	;电脑2调整后窗口大小 左右W790,上下H810
	; 注释：参考尺寸。

	;MsgBox,%MSOutWidth%
	; 被注释掉的 MsgBox 调试。

	if (WinActive("MasterSeeker 1.5.1 by DxCK") and MSOutWidth>300)
	; if 判断：MasterSeeker 窗口当前是激活状态，且窗口宽度大于 300 像素。说明窗口正常显示，应该隐藏它。

	{
		; if 代码块开始。

		; ToolTip,"窗口宽度"%MSOutWidth%"大于500时最小化MasterSeeker窗口"
		; 被注释掉的 ToolTip。

		; WinHide,MasterSeeker 1.5.1 by DxCK
		; 被注释掉的 WinHide。

		WinMinimize,MasterSeeker 1.5.1 by DxCK
		; WinMinimize 命令：最小化 MasterSeeker 窗口。

		Go.Go()
		; 调用 Go.Go() 无参数，结束子进程任务。

	}
	; if 代码块结束。

	else
	; 如果 MasterSeeker 没有正常显示（需要显示它）：

	{
		; else 代码块开始。

		; ToolTip,"窗口宽度"%MSOutWidth%"小于500时显示MasterSeeker窗口"
		; 被注释掉的 ToolTip。

		Process, Exist, MasterSeeker.exe
		; Process 命令：检查名为 MasterSeeker.exe 的进程是否存在。结果存入 ErrorLevel 变量（非 0 表示存在，0 表示不存在）。

		if ErrorLevel {
			; if 判断：如果 ErrorLevel 非 0（即 MasterSeeker 进程正在运行）。

			WinActivate,MasterSeeker 1.5.1 by DxCK
			; WinActivate 命令：激活 MasterSeeker 窗口。

		}
		; if 代码块结束。

		else
		; 如果 MasterSeeker 进程不存在（需要启动它）：

		{
			; else 代码块开始。

			IfExist,%A_ScriptDir%\..\MasterSeeker\MasterSeeker.exe
			; IfExist 命令：检查 MasterSeeker 程序文件是否存在。

			{
				; 如果存在：

				Run,%A_ScriptDir%\..\MasterSeeker\MasterSeeker.exe
				; Run 命令：启动 MasterSeeker。

			}
			; IfExist 代码块结束。

			else
			; 如果文件不存在：

			{
				; else 代码块开始。

				MsgBox,0,,找不到文件 %A_ScriptDir%\..\MasterSeeker\MasterSeeker.exe,5
				; MsgBox 命令：弹出消息框提示找不到文件，5 秒后自动关闭。

				ExitApp
				; 退出脚本。

			}
			; else 代码块结束。

		}
		; 外层 else 代码块结束。

		WinShow,MasterSeeker 1.5.1 by DxCK
		; WinShow 命令：显示 MasterSeeker 窗口（如果它是隐藏的）。

		WinGet, WinMSID, ID,MasterSeeker 1.5.1 by DxCK
		; WinGet 命令：获取 MasterSeeker 窗口的 ID（句柄），存入 WinMSID。

		DllCall("SwitchToThisWindow", "UInt", WinMSID, "UInt", 1)
		; DllCall 调用 SwitchToThisWindow API，把 MasterSeeker 窗口强制切换到前台。

		loop,3000
		; 循环最多 3000 次，尝试激活 MasterSeeker 窗口。

		{
			; 循环体开始。

			WinActivate,MasterSeeker 1.5.1 by DxCK
			; WinActivate 命令：激活 MasterSeeker 窗口。

			IfWinActive,MasterSeeker 1.5.1 by DxCK
			; IfWinActive 命令：检查 MasterSeeker 是否已经激活。

				break
			; 如果已激活，跳出循环。

			Sleep,1
			; 休眠 1 毫秒。

		}
		; 循环体结束。

		; WinMove,ahk_class WindowsForms10.Window.8.app.0.218f99c,,0,0,A_ScreenWidth,A_ScreenHeight
		; 被注释掉的 WinMove。

		; WinMaximize,ahk_class WindowsForms10.Window.8.app.0.218f99c
		; 被注释掉的 WinMaximize。

		loop,3000
		; 循环最多 3000 次，调整 MasterSeeker 窗口大小。

		{
			; 循环体开始。

			WinMove,MasterSeeker 1.5.1 by DxCK,,A_ScreenWidth/2,20,A_ScreenWidth/2-10,A_ScreenHeight-90
			; WinMove 命令：把 MasterSeeker 窗口移到右半屏。X=屏幕一半，Y=20，宽=屏幕一半-10，高=屏幕高-90。

			; WinGetPos [, OutX, OutY, OutWidth, OutHeight, WinTitle, WinText, ExcludeTitle, ExcludeText]
			; 被注释掉的行：是 WinGetPos 命令的语法说明。

			WinGetPos,X,Y,W,H,MasterSeeker 1.5.1 by DxCK
			; WinGetPos 命令：获取移动后的窗口位置，存入 X, Y, W, H。

			;MsgBox %H%
			; 被注释掉的 MsgBox 调试。

			if ((A_ScreenHeight-90-H)<10)
			; 判断：如果屏幕高度减 90 再减窗口高度 H 小于 10，说明窗口高度已经正确。

				break
			; 跳出循环。

			Sleep,1
			; 休眠 1 毫秒。

			; 注意: MasterSeeker 的搜索框控件的名是 Filename ,很奇怪,很神奇,
			; 注释：说明 MasterSeeker 搜索框的控件名。

			; MasterSeeker 的搜索框控件不是类名 MasterSeeker 1.5.1 by DxCK7,也不是类名 Edit1
			; 注释：说明控件名不是常见的 Edit1。

			; ControlFocus,In Directory,MasterSeeker 1.5.1 by DxCK
			; 被注释掉的 ControlFocus 示例。

			; 设置输入焦点到窗口的指定控件上.
			; 注释：说明下面代码的目的。

		}
		; 循环体结束。

		; Sleep,100
		; 被注释掉的 Sleep。

		; ControlSend,Filename,{LControl Down}{LControl Down}{LControl Down}a{LControl Up},MasterSeeker 1.5.1 by DxCK
		; 被注释掉的 ControlSend（发送 Ctrl+A 全选）。

		; Send,{LControl Up}
		; 被注释掉的 Send。

		; Send,{LControl Up}
		; 被注释掉的 Send。

		loop,3000
		; 循环最多 3000 次，尝试把焦点设置到 MasterSeeker 的搜索框。

		{
			; 循环体开始。

			; 设置输入焦点到MasterSeeker窗口的Filename控件上(注意：此处编辑框的控件类名是Filename，不是Edit1)
			; 注释：说明下面代码的目的。

			; 并全选MasterSeeker的搜索关键字内容编辑框。
			; 注释：说明目的。

			ControlFocus,Filename,MasterSeeker 1.5.1 by DxCK
			; ControlFocus 命令：把焦点设置到 MasterSeeker 窗口中名为 "Filename" 的控件上（这是搜索框）。

			Sleep,100
			; 休眠 100 毫秒，等待焦点切换完成。

			ControlGetFocus, OutputVar,MasterSeeker 1.5.1 by DxCK
			; ControlGetFocus 命令：获取当前拥有焦点的控件名，存入 OutputVar。

			;MsgBox,%OutputVar%
			; 被注释掉的 MsgBox 调试。

			;类名判断太"硬编码"
			; 注释：说明之前用固定类名判断的问题。

			;WindowsForms10.Edit.app.0.xxxxx 里：
			; 注释：解释 WinForms 控件类名的结构。

			;218f99c1 / 134c08f 是 随机 AppDomain / 编译哈希
			; 注释：解释类名的随机部分。

			;_r6_ / _r8_ / _ad11 跟 .NET / Win10-11 / DPI 有关
			; 注释：解释类名中的版本/DPI 部分。

			;你每换一台机器/重装系统都可能失效。
			; 注释：说明硬编码类名的问题。

			; 只要把AutoHotkey脚本代码复制粘贴到元宝之后就能分析修复优化脚本代码
			; 注释：提到 AI 辅助。

			; 元宝 https://yuanbao.tencent.com/chat/
			; 注释：元宝链接。

			; 判断：只要是 WinForms 的 Edit 就行，不关心后面哈希
			; 注释：说明改进思路。

			;if ((OutputVar="WindowsForms10.Edit.app.0.218f99c1") or (OutputVar="WindowsForms10.Edit.app.0.134c08f_r6_ad11") or (OutputVar="WindowsForms10.Edit.app.0.134c08f_r6_ad11"))
			; 被注释掉的旧代码：硬编码判断多个类名。

			; 2026年7月 修改221行附近的代码，if ((OutputVar="WindowsForms10.Edit.app.0.218f99c1") or (OutputVar="WindowsForms10.Edit.app.0.134c08f_r6_ad11"))
			; 注释：修改记录。

			; 每种操作系统环境的MasterSeeker的搜索关键字编辑框控件的类名不同，这里只好把Windows 10 和Windows 11中不同的控件类名分别判断了
			; 注释：解释为什么之前用多个 or 判断。

			if (InStr(OutputVar, "WindowsForms10.Edit.app"))
			; if 判断：用 InStr 函数检查 OutputVar 中是否包含子字符串 "WindowsForms10.Edit.app"。InStr 返回位置（>0 为 true），如果包含则说明焦点在 WinForms 的编辑框上。这样不依赖完整的随机哈希，兼容性更好。

				break
			; 如果焦点正确，跳出循环。

			Sleep,1
			; 休眠 1 毫秒。

		}
		; 循环体结束。

		; 参数: start=0, end=-1 表示全选
		; 注释：说明下面 SendMessage 参数的含义。

		EM_SETSEL := 0xB1
		; 给变量 EM_SETSEL 赋值为 0xB1。0xB1 是 Windows 消息 EM_SETSEL（选中编辑框文本）的十六进制值。用变量名使代码更易读。

		loop,9
		; 循环 9 次，尝试全选 MasterSeeker 搜索框中的文本。

		{
			; 循环体开始。

			SendMessage, % EM_SETSEL, 0, -1, Filename,MasterSeeker 1.5.1 by DxCK
			; SendMessage 命令：向 MasterSeeker 窗口的 Filename 控件发送 EM_SETSEL 消息。
			; % EM_SETSEL 展开为 0xB1。
			; 0 是起始位置，-1 是结束位置，表示全选所有文本。

			Sleep,1
			; 休眠 1 毫秒。

		}
		; 循环体结束。

		loop,20
		; 循环 9 次，尝试全选 MasterSeeker 搜索框中的文本。

		{
			; 循环体开始。

			Send,{Up}
			; 发送向上箭头键。
		}
		; 循环体结束。

		; ControlSend,Filename,{Home}{ShiftDown}{ShiftDown}{End}{ShiftUp},MasterSeeker 1.5.1 by DxCK
		; 被注释掉的 ControlSend 全选替代方案。

		; ControlSend,Filename,{LControl Down}{LControl Down}{LControl Down}a{LControl Up},MasterSeeker 1.5.1 by DxCK
		; 被注释掉的 ControlSend Ctrl+A 方案。

		; Send,{LControl Up}
		; 被注释掉的 Send。

		Go.Go()
		; 调用 Go.Go() 无参数，结束子进程任务，回到待命状态。

	}
	; aaa() 函数结束。
}

; 我的腾讯QQ电子邮箱地址是:  595076941@qq.com
; 纯注释行：作者的联系邮箱。