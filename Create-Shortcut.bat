@echo off
:: Creates a desktop shortcut for the Auto-Cleaner

set "TARGET=%~dp0Run-Cleaner.bat"
set "SHORTCUT=%USERPROFILE%\Desktop\Auto-Cleaner.lnk"

powershell -Command "$ws = New-Object -ComObject WScript.Shell; $s = $ws.CreateShortcut('%SHORTCUT%'); $s.TargetPath = '%TARGET%'; $s.Description = 'Windows Auto-Cleaner'; $s.Save()"

echo Desktop shortcut created: Auto-Cleaner.lnk
pause
