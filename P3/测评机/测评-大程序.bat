@echo off
setlocal
rem ============================================================
rem  P3 one-click test, BIG program (longer than 1024 instructions)
rem  Put into this folder: your CPU .circ, a MARS .jar, the problem's
rem  .class files (and Logisim's .jar/.exe if it cannot be found).
rem  Then double-click this file, or drag the .circ onto it.
rem    (this file)            new random program
rem    (this file) 1234       the same random program again (seed 1234)
rem    (this file) big        program longer than 1024 instructions (IM size)
rem    (this file) my.asm     your own program
rem ============================================================
rem  Optional: full paths, only if auto-detect fails
set "CPU_CIRC="
set "MY_LOGISIM="
set "MY_MARS="
set "MY_MARS_CL="
rem  Optional: new-instruction formats, only if it says it cannot tell
set "NEW_INSTR="

cd /d "%~dp0"
set "ARG=big"
if /i "%~x1"==".circ" set "CPU_CIRC=%~f1"
where java >nul 2>nul
if errorlevel 1 (
    echo [java] java not found
    goto done
)
if not exist "%~dp0co_tool.ps1" (
    echo [run] co_tool.ps1 not found next to this file
    goto done
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0co_tool.ps1" p3 "%ARG%" "%CPU_CIRC%" "%MY_LOGISIM%" "%MY_MARS%" "%MY_MARS_CL%" "%NEW_INSTR%"

:done
if not defined NOPAUSE pause
