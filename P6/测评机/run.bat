@echo off
cls
setlocal
rem ============================================================
rem  P6 one-click test (5-stage pipeline, delay slot, external IM/DM, MDU) (tutorial: README.md)
rem    run.bat           test with the current testbench (made by gen.bat);
rem                      no testbench yet -> make one first (N instructions)
rem    run.bat 20        20 rounds, a new random program every round,
rem                      stops at the first difference
rem    run.bat my.asm    your own program
rem ============================================================
rem  ---- 1. Config: leave empty = auto-detect ----
rem  ISE folder, the one that holds bin\nt64\fuse.exe
set "MY_XILINX="
rem  Optional: full path of a MARS jar, only if auto-detect fails
set "MY_MARS="
rem  Optional: formats, only if it says it cannot tell (see gen.bat)
set "NEW_INSTR="
rem  Instructions per random program
set "N=400"

cd /d "%~dp0"

rem  ---- 2. Find ISE and java ----
if defined MY_XILINX set "xilinx=%MY_XILINX%"
if not defined xilinx for %%p in ("C:\Xilinx\14.7\ISE_DS\ISE" "D:\Xilinx\14.7\ISE_DS\ISE" "E:\Xilinx\14.7\ISE_DS\ISE" "C:\Xilinx\ISE_DS\ISE" "D:\Xilinx\ISE_DS\ISE" "D:\Xlink\14.7\ISE_DS\ISE") do if not defined xilinx if exist "%%~p\bin\nt64\fuse.exe" set "xilinx=%%~p"
if not defined xilinx (
    echo [ISE] ISE not found. Put its path in MY_XILINX, section 1 of run.bat
    goto done
)
if not exist "%xilinx%\bin\nt64\fuse.exe" (
    echo [ISE] no bin\nt64\fuse.exe under %xilinx%
    goto done
)
where java >nul 2>nul
if errorlevel 1 (
    echo [java] java not found
    goto done
)
tasklist | find /i "isimgui.exe" >nul
if not errorlevel 1 (
    echo [ISim] close the ISim window first, then run again
    goto done
)
set "CO_QUIET=1"
if not exist _co mkdir _co
rem  co_tool.ps1 next to this file, or unpacked from tool_ps1.v (the .v version)
set "TOOL=%~dp0co_tool.ps1"
if not exist "%TOOL%" if exist "%~dp0tool_ps1.v" (
    powershell -NoProfile -Command "$l=[IO.File]::ReadAllLines('%~dp0tool_ps1.v',[Text.Encoding]::UTF8); [IO.File]::WriteAllLines('%~dp0_co\co_tool.ps1',[string[]]$l[1..($l.Length-2)],(New-Object Text.UTF8Encoding $true))"
    set "TOOL=%~dp0_co\co_tool.ps1"
)
if not exist "%TOOL%" (
    echo [run] co_tool.ps1 / tool_ps1.v not found next to this file
    goto done
)

rem  ---- 3. What to run ----
set "ROUNDS=1"
set "GENARG="
set "DOGEN="
if "%~1"=="" (
    if not exist expected.txt set "DOGEN=1"
    if not exist code.txt set "DOGEN=1"
    set "GENARG=%N%"
) else if /i "%~x1"==".asm" (
    set "DOGEN=1"
    set "GENARG=%~f1"
) else (
    set "DOGEN=1"
    set "ROUNDS=%~1"
    set "GENARG=%N%"
)

set /a R=0
:round
set /a R+=1
if %ROUNDS% gtr 1 echo ================= round %R% / %ROUNDS% =================
if defined DOGEN (
    powershell -NoProfile -ExecutionPolicy Bypass -File "%TOOL%" gen "%GENARG%" "" "%MY_MARS%" "%NEW_INSTR%"
    if errorlevel 1 goto done
)
if defined COMPILED goto simulate

rem  ---- 4. Compile with fuse (once) ----
if exist isim rmdir /s /q isim
del /q mips.exe fuse.log fuse.xmsgs fuseRelaunch.cmd isim.wdb 2>nul
if exist _co\mips.prj del /q _co\mips.prj
for %%f in (*.v) do echo verilog work "%%~ff">> _co\mips.prj
rem  testbench: co_tb.v (made by gen.bat, module co_tb) first; without it, the official mips_tb.v (module mips_txt)
set "TOP="
if exist co_tb.v set "TOP=co_tb"
if not defined TOP if exist mips_tb.v findstr /r /c:"^module *mips_txt" mips_tb.v >nul 2>nul && set "TOP=mips_txt"
if not defined TOP if exist mips_tb.v set "TOP=mips_tb"
if not defined TOP (
    echo [run] no testbench co_tb.v: run gen.bat first
    goto done
)
rem  first try with the probe (records the values each stage really used); if your CPU has
rem  different signal names, compile again without it
if exist _co\probe.txt del /q _co\probe.txt
"%xilinx%\bin\nt64\fuse.exe" -i . -d CO_PROBE -prj _co\mips.prj -o mips.exe work.%TOP% > fuse.log 2>&1
if not errorlevel 1 goto compiled
if exist isim rmdir /s /q isim
del /q mips.exe 2>nul
"%xilinx%\bin\nt64\fuse.exe" -i . -prj _co\mips.prj -o mips.exe work.%TOP% > fuse.log 2>&1
if errorlevel 1 goto compile_fail
:compiled
set "COMPILED=1"

:simulate
rem  ---- 5. Simulate, keep the @ lines ----
for /f %%t in ('powershell -NoProfile -ExecutionPolicy Bypass -File "%TOOL%" simtime') do set "SIMNS=%%t"
(echo run %SIMNS% ns& echo exit)> _co\mips.tcl
mips.exe -nolog -tclbatch _co\mips.tcl > _co\isim_out.txt
findstr "@" _co\isim_out.txt > out.txt

rem  ---- 6. Side-by-side compare ----
powershell -NoProfile -ExecutionPolicy Bypass -File "%TOOL%" compare
if errorlevel 1 goto done
if %R% lss %ROUNDS% goto round
if %ROUNDS% gtr 1 echo   all %ROUNDS% rounds passed
echo.
echo   program: test.asm   answer: expected.txt   your CPU: out.txt
goto done

:compile_fail
echo [fuse] compile failed:
findstr /i "ERROR" fuse.log
goto done

:done
if not defined NOPAUSE pause
exit /b
