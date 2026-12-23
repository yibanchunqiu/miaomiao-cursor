# 淼淼光标 一键安装
$ErrorActionPreference = 'Stop'
$src = Join-Path $PSScriptRoot 'cursors'
$dst = Join-Path $env:LOCALAPPDATA 'MiaomiaoCursor'
New-Item -ItemType Directory -Force -Path $dst | Out-Null
$backup = Join-Path $dst 'backup-cursors.reg'
if (-not (Test-Path $backup)) {
    reg export 'HKCU\Control Panel\Cursors' $backup /y | Out-Null
}
Copy-Item (Join-Path $src '*') $dst -Force
Copy-Item (Join-Path $PSScriptRoot 'restore.ps1') $dst -Force -ErrorAction SilentlyContinue
$map = @{
    Arrow = "miaomiao_arrow.cur";
    Help = "miaomiao_help.ani";
    AppStarting = "miaomiao_appstarting.ani";
    Wait = "miaomiao_wait.ani";
    Crosshair = "miaomiao_crosshair.ani";
    IBeam = "miaomiao_ibeam.cur";
    NWPen = "miaomiao_pen.cur";
    No = "miaomiao_no.cur";
    SizeNS = "miaomiao_sizens.cur";
    SizeWE = "miaomiao_sizewe.cur";
    SizeNWSE = "miaomiao_sizenwse.cur";
    SizeNESW = "miaomiao_sizenesw.cur";
    SizeAll = "miaomiao_sizeall.cur";
    UpArrow = "miaomiao_uparrow.cur";
    Hand = "miaomiao_hand.cur"
}
$key = 'HKCU:\Control Panel\Cursors'
foreach ($name in $map.Keys) {
    Set-ItemProperty -Path $key -Name $name -Value (Join-Path $dst $map[$name])
}
Set-ItemProperty -Path $key -Name '(default)' -Value '淼淼光标'
$schemesKey = 'HKCU:\Control Panel\Cursors\Schemes'
if (-not (Test-Path $schemesKey)) { New-Item -Path $schemesKey -Force | Out-Null }
$order = @('Arrow','Help','AppStarting','Wait','Crosshair','IBeam','NWPen','No','SizeNS','SizeWE','SizeNWSE','SizeNESW','SizeAll','UpArrow','Hand')
$schemeValue = ($order | ForEach-Object { Join-Path $dst $map[$_] }) -join ','
Set-ItemProperty -Path $schemesKey -Name '淼淼光标' -Value $schemeValue
Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public class MiaomiaoCursorRefresh {
    [DllImport("user32.dll", SetLastError = true)]
    public static extern bool SystemParametersInfo(int action, int param, IntPtr vparam, int flags);
}
'@
[MiaomiaoCursorRefresh]::SystemParametersInfo(0x0057, 0, [IntPtr]::Zero, 0x01 -bor 0x02) | Out-Null
Write-Host '淼淼光标装好了。想换回去，双击「一键还原.bat」。' -ForegroundColor Green
