
rem 文件完整性检查 验证文件校验和值列表 EFCM.exe EF CheckSum Manager

cd /d %~dp0..\..

start /d %~dp0..\.. %~dp0EFCM.exe %~dp0..\..\EFCM.sha

exit