# 淼淼光标 一键还原
$ErrorActionPreference = 'Stop'
$dst = Join-Path $env:LOCALAPPDATA 'MiaomiaoCursor'
$backup = Join-Path $dst 'backup-cursors.reg'
if (Test-Path $backup) {
    reg import $backup | Out-Null
} else {
    $key = 'HKCU:\Control Panel\Cursors'
    $defaults = @{
        Arrow = '%SystemRoot%\cursors\aero_arrow.cur'
        Help = '%SystemRoot%\cursors\aero_helpsel.cur'
        AppStarting = '%SystemRoot%\cursors\aero_working.ani'
        Wait = '%SystemRoot%\cursors\aero_busy.ani'
        Crosshair = ''
        IBeam = ''
        NWPen = '%SystemRoot%\cursors\aero_pen.cur'
        No = '%SystemRoot%\cursors\aero_unavail.cur'
        SizeNS = '%SystemRoot%\cursors\aero_ns.cur'
        SizeWE = '%SystemRoot%\cursors\aero_ew.cur'
        SizeNWSE = '%SystemRoot%\cursors\aero_nwse.cur'
        SizeNESW = '%SystemRoot%\cursors\aero_nesw.cur'
        SizeAll = '%SystemRoot%\cursors\aero_move.cur'
        UpArrow = '%SystemRoot%\cursors\aero_up.cur'
        Hand = '%SystemRoot%\cursors\aero_link.cur'
    }
    foreach ($name in $defaults.Keys) {
        Set-ItemProperty -Path $key -Name $name -Value $defaults[$name]
    }
    Set-ItemProperty -Path $key -Name '(default)' -Value 'Windows 默认'
}
Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public class MiaomiaoCursorRefresh {
    [DllImport("user32.dll", SetLastError = true)]
    public static extern bool SystemParametersInfo(int action, int param, IntPtr vparam, int flags);
}
'@
[MiaomiaoCursorRefresh]::SystemParametersInfo(0x0057, 0, [IntPtr]::Zero, 0x01 -bor 0x02) | Out-Null
Write-Host '已经还原成原来的光标了。' -ForegroundColor Green
