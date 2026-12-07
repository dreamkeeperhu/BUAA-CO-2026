@echo off
setlocal
rem ============================================================
rem  P6 testbench generator (5-stage pipeline, delay slot, external IM/DM, MDU) (tutorial: README.md)
rem  Put into this folder: the problem's .class files and a MARS .jar
rem    gen.bat              random program, 400 instructions
rem    gen.bat 300          random program, about 300 instructions
rem    gen.bat 300 1234     same with seed 1234 (the same program again)
rem    gen.bat my.asm       your own program
rem  Output: test.asm  code.txt  expected.txt  co_tb.v (testbench, module co_tb)
rem ============================================================
rem  Optional: full path of a MARS jar, only if auto-detect fails
set "MY_MARS="
rem  Optional: formats, only if it says it cannot tell, e.g. "slo:rrr bltal:rrl"
rem    rrr rr r rri ri rm rrl rl l  (r=register i=immediate m=offset(reg) l=label)
set "NEW_INSTR="

cd /d "%~dp0"
where java >nul 2>nul
if errorlevel 1 (
    echo [java] java not found
    goto done
)
rem  co_tool.ps1 next to this file, or unpacked from tool_ps1.v (the .v version)
if not exist _co mkdir _co
set "TOOL=%~dp0co_tool.ps1"
if not exist "%TOOL%" if exist "%~dp0tool_ps1.v" (
    powershell -NoProfile -Command "$l=[IO.File]::ReadAllLines('%~dp0tool_ps1.v',[Text.Encoding]::UTF8); [IO.File]::WriteAllLines('%~dp0_co\co_tool.ps1',[string[]]$l[1..($l.Length-2)],(New-Object Text.UTF8Encoding $true))"
    set "TOOL=%~dp0_co\co_tool.ps1"
)
if not exist "%TOOL%" (
    echo [gen] co_tool.ps1 / tool_ps1.v not found next to this file
    goto done
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%TOOL%" gen "%~1" "%~2" "%MY_MARS%" "%NEW_INSTR%"

:done
if not defined NOPAUSE pause
exit /b
