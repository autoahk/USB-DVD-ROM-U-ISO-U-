;~ 键鼠闲置0.5分钟后关闭显示器并锁定电脑桌面.ahk
;~ 说明:由于电脑安装了USB指纹加密登录器并
;~ 设置了Windows Hello指纹登录
;~ 所以可以在1秒内方便快捷的登录Windows10
;~ 为了提高电脑系统的安全性,
;~ 防止未经授权的访问,
;~ 此处设置为键盘和鼠标闲置无操作1分钟之后立即
;~ 锁定电脑桌面并关闭显示器可以有效提高电脑的安全性,
;~ 同时也设置Windows10系统键鼠闲置1分钟后启动"屏幕保护"
;~ 开始>设置>查找"屏幕保护">屏幕保护程序选"黑白">等待1分钟>
;~ 选中"在恢复时显示登录屏幕">
;~ 更改电源设置>附加计划>卓越性能>更改计划设置>关闭显示器1分钟,
;~ 从而有效防止泄密.
;当此脚本已经运行时自动替换旧实例再次运行。
#SingleInstance,force
;不显示托盘图标。
#NoTrayIcon
;让脚本持久运行（即直到用户关闭或遇到 ExitApp）。
#Persistent
;
SetTimer,ScreenLockAndOff,500
return
;
ScreenLockAndOff()
{
	;超时毫秒数，2*60*1000=120000，1秒=1000毫秒
	if(A_TimeIdlePhysical>120000)
	{
		;~ 关闭显示器
		; SendMessage, 0x112, 0xF170, 2,, Program Manager
		;~ 锁定电脑桌面
		Run,C:\Windows\System32\Rundll32.Exe user32.dll LockWorkStation
	}
; if(A_TimeIdle>30000)
; {
; Run,C:\Windows\System32\Rundll32.Exe user32.dll LockWorkStation
; }
}