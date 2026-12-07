# co_tool.ps1：测评机本体，由 测评.bat（P3）/ run.bat（P4）调用，不用手动运行。
#   p3 <参数> <CPU.circ> <Logisim> <MARS> <MARS_CL> <NEW_INSTR>   P3 一条龙：规格检查 + 出题 + Logisim 仿真 + 对比
#   prepare <参数> <MARS> <MARS_CL> <NEW_INSTR>                  P4：生成/选程序 -> code.txt + 正确答案
#   compare                                                      左右对比 out.txt 和正确答案
#   gen <种子> <输出.asm> [NEW_INSTR] [P3|P4]                     只生成随机程序
#   sim <code.txt> <输出.txt>                                     内置参考模拟器
param([string]$Cmd, [string]$A1, [string]$A2, [string]$A3, [string]$A4, [string]$A5, [string]$A6)

$ErrorActionPreference = 'Continue'   # java 往 stderr 打警告时不要中断
$script:BatName = 'run.bat'
$M32 = 4294967295L

$Work = Join-Path (Get-Location).Path '_co'
function Build-CoLog($J) {
    $javac = Get-Command javac -ErrorAction SilentlyContinue
    if (-not $javac) { $J.Why = '找不到 javac，请使用带 javac 的 JDK 9 或更新版本'; return }
    $logDir = Join-Path $Work ('colog-' + [Guid]::NewGuid().ToString('N'))
    [void](New-Item -ItemType Directory -Path $logDir -Force)
    $messages = & $javac.Source --release 8 -encoding UTF-8 -cp $J.Path -d $logDir (Join-Path $PSScriptRoot 'CoLog.java') 2>&1
    if ($LASTEXITCODE -ne 0) {
        $J.Why = ('CoLog.java 编译失败：' + ($messages -join ' '))
        return
    }
    $J.LogDir = $logDir
}

# ================================================================
# 随机程序生成
# ================================================================
# 保留寄存器：$26 $27 循环计数，$28 访存基址，$29 常数 1，$31 jal。
# 随机写入只用 $0..$25 和 $30。
# Isa = P3（add sub ori lw sw beq lui nop）或 P4（再加 addu subu jal jr）；NoCall = 不出 jal（大程序模式）
function New-RandomAsm([int]$Seed, [string]$Path, [string]$NewInstr, [string]$Isa = 'P4', [switch]$NoCall) {
    $rng = New-Object System.Random $Seed
    $out = New-Object System.Collections.Generic.List[string]
    $script:lab = 0
    $free = @(0..25) + @(30)
    function RandW { $free[$rng.Next($free.Count)] }
    function RandR { $rng.Next(1, 26) }                       # 读：非零更有意思
    function Hex16 { '0x{0:x4}' -f $rng.Next(65536) }
    function Word { ($rng.Next(65536) * 65536L + $rng.Next(65536)) }
    function Label($p) { $script:lab++; return "$p$($script:lab)" }
    function Add-Li([int]$r, [int64]$v) {
        $out.Add(('lui ${0}, 0x{1:x4}' -f $r, ($v -shr 16)))
        $out.Add(('ori ${0}, ${0}, 0x{1:x4}' -f $r, ($v -band 0xffff)))
    }
    # 新指令：NEW_INSTR="slo:R bezal:B lwx:M"
    $news = @()
    foreach ($t in ($NewInstr -split '\s+' | Where-Object { $_ })) {
        $p = $t -split ':'
        $news += , @($p[0], $p[1].ToUpper())
    }
    $special = @(0, 1, 2, 0xffff, 0x7fff, 0x8000)
    function Pick-Data {
        switch ($rng.Next(4)) {
            0 { return [int64]$special[$rng.Next($special.Count)] }
            1 { return [int64]($rng.Next(65536) * 65536L) }
            default { return (Word) }
        }
    }
    # add/sub 的数据要保证不溢出（MARS 的 add/sub 溢出会报异常）：
    #   add 只做"负数 + 正数"，sub 只做"同号相减"，这两种数学上不可能溢出
    function Two-Regs {
        $a = $free[$rng.Next(1, $free.Count)]
        do { $b = $free[$rng.Next(1, $free.Count)] } while ($b -eq $a)
        return @($a, $b)
    }
    function Add-Calc {
        $k = $rng.Next(8)
        if ($Isa -eq 'P3' -and $k -le 1) { $k = 4 + $rng.Next(2) }          # P3 没有 addu/subu
        switch ($k) {
            0 { $out.Add(('addu ${0}, ${1}, ${2}' -f (RandW), (RandR), (RandR))) }
            1 { $out.Add(('subu ${0}, ${1}, ${2}' -f (RandW), (RandR), (RandR))) }
            2 { $out.Add(('ori ${0}, ${1}, {2}' -f (RandW), (RandR), (Hex16))) }
            3 { $out.Add(('lui ${0}, {1}' -f (RandW), (Hex16))) }
            4 {
                $r = Two-Regs; $a = $r[0]; $b = $r[1]
                $out.Add(('lui ${0}, 0x{1:x4}' -f $a, $rng.Next(0x8000, 0x10000)))      # 负数
                $out.Add(('ori ${0}, ${0}, {1}' -f $a, (Hex16)))
                $out.Add(('lui ${0}, 0x{1:x4}' -f $b, $rng.Next(0, 0x8000)))            # 正数
                $out.Add(('ori ${0}, ${0}, {1}' -f $b, (Hex16)))
                if ($rng.Next(2) -eq 0) { $out.Add(('add ${0}, ${1}, ${2}' -f (RandW), $a, $b)) }
                else { $out.Add(('add ${0}, ${1}, ${2}' -f (RandW), $b, $a)) }
            }
            5 {
                $r = Two-Regs; $a = $r[0]; $b = $r[1]
                $lo = if ($rng.Next(2) -eq 0) { 0 } else { 0x8000 }                     # 同为正或同为负
                $out.Add(('lui ${0}, 0x{1:x4}' -f $a, ($lo + $rng.Next(0x8000))))
                $out.Add(('ori ${0}, ${0}, {1}' -f $a, (Hex16)))
                $out.Add(('lui ${0}, 0x{1:x4}' -f $b, ($lo + $rng.Next(0x8000))))
                $out.Add(('ori ${0}, ${0}, {1}' -f $b, (Hex16)))
                $out.Add(('sub ${0}, ${1}, ${2}' -f (RandW), $a, $b))
            }
            6 { $out.Add(('{0} ${1}, ${2}, $0' -f @('add', 'sub')[$rng.Next(2)], (RandW), (RandR))) }   # 加/减 0 不会溢出
            7 { $out.Add('nop') }
        }
    }
    function Add-Mem {
        $addr = 4 * $rng.Next(3072)
        if ($rng.Next(2) -eq 0) {
            $base = 0; $reg = '$0'
        } else {
            $base = 4 * $rng.Next(3072); $reg = '$28'
            $out.Add(('ori $28, $0, 0x{0:x4}' -f $base))
        }
        $off = $addr - $base
        if ($rng.Next(2) -eq 0) { $out.Add(('sw ${0}, {1}({2})' -f (RandR), $off, $reg)) }
        else { $out.Add(('lw ${0}, {1}({2})' -f (RandW), $off, $reg)) }
    }
    function Add-Branch {
        $l = Label 'B'
        $a = RandR
        $b = if ($rng.Next(2) -eq 0) { $a } else { RandR }       # 一半跳、一半大概率不跳
        $out.Add(('beq ${0}, ${1}, {2}' -f $a, $b, $l))
        for ($k = $rng.Next(1, 4); $k -gt 0; $k--) { Add-Calc }
        $out.Add("${l}:")
    }
    function Add-Loop {
        $l = Label 'L'; $e = Label 'E'
        $out.Add('ori $26, $0, 0')
        $out.Add(('ori $27, $0, {0}' -f $rng.Next(1, 5)))
        $out.Add('ori $29, $0, 1')
        $out.Add("${l}:")
        for ($k = $rng.Next(1, 4); $k -gt 0; $k--) { if ($rng.Next(3) -eq 0) { Add-Mem } else { Add-Calc } }
        $out.Add('add $26, $26, $29')
        $out.Add(('beq $26, $27, {0}' -f $e))
        $out.Add(('beq $0, $0, {0}' -f $l))                   # 往回跳
        $out.Add("${e}:")
    }
    function Add-New {
        $n = $news[$rng.Next($news.Count)]
        switch ($n[1]) {
            'R'  { $out.Add(('{0} ${1}, ${2}, ${3}' -f $n[0], (RandW), (RandR), (RandR))) }
            'I'   { $out.Add(('{0} ${1}, ${2}, {3}' -f $n[0], (RandW), (RandR), (Hex16))) }
            'IS'  { $out.Add(('{0} ${1}, ${2}, {3}' -f $n[0], (RandW), (RandR), ($rng.Next(65536) - 32768))) }
            'I1'  { $out.Add(('{0} ${1}, {2}' -f $n[0], (RandW), (Hex16))) }
            'I1S' { $out.Add(('{0} ${1}, {2}' -f $n[0], (RandW), ($rng.Next(65536) - 32768))) }
            'M'   { $out.Add(('{0} ${1}, {2}($0)' -f $n[0], (RandR), (4 * $rng.Next(3072)))) }
            'B'  {
                $l = Label 'N'; $a = RandR; $b = if ($rng.Next(2) -eq 0) { $a } else { RandR }
                $out.Add(('{0} ${1}, ${2}, {3}' -f $n[0], $a, $b, $l))
                for ($k = $rng.Next(1, 4); $k -gt 0; $k--) { Add-Calc }
                $out.Add("${l}:")
            }
            'B1' {
                $l = Label 'N'
                $out.Add(('{0} ${1}, {2}' -f $n[0], (RandR), $l))
                for ($k = $rng.Next(1, 4); $k -gt 0; $k--) { Add-Calc }
                $out.Add("${l}:")
            }
            'J'  {
                $l = Label 'N'
                $out.Add(('{0} {1}' -f $n[0], $l))
                for ($k = $rng.Next(1, 4); $k -gt 0; $k--) { Add-Calc }
                $out.Add("${l}:")
            }
            default { throw "新指令 $($n[0]) 的格式 $($n[1]) 不认识，只能是 R I IS I1 I1S M B B1 J" }
        }
    }

    $out.Add('.text')
    foreach ($r in $free) { if ($r -ne 0) { Add-Li $r (Pick-Data) } }   # 先给所有寄存器非零值
    $funcs = @()
    for ($blk = 0; $blk -lt 120; $blk++) {
        $x = $rng.Next(100)
        if ($news.Count -and $x -lt 15) { Add-New }
        elseif ($x -lt 45) { Add-Calc }
        elseif ($x -lt 65) { Add-Mem }
        elseif ($x -lt 80) { Add-Branch }
        elseif ($x -lt 88) { Add-Loop }
        elseif ($x -lt 94 -and $Isa -ne 'P3' -and -not $NoCall) {
            $f = Label 'F'; $funcs += $f
            $out.Add("jal $f")
            $out.Add(('addu ${0}, $31, $0' -f (RandW)))
        }
        else { Add-Li (RandW) (Pick-Data) }
    }
    $out.Add('END:')
    $out.Add('beq $0, $0, END')
    foreach ($f in $funcs) {                                   # 函数：不写 $31，jr 返回
        $out.Add("${f}:")
        for ($k = $rng.Next(1, 4); $k -gt 0; $k--) { if ($rng.Next(3) -eq 0) { Add-Mem } else { Add-Calc } }
        $out.Add('jr $31')
    }
    [IO.File]::WriteAllLines($Path, $out)
}

# ================================================================
# 内置参考模拟器（P4 指令集）：输出和评测同格式的写入日志
# 返回 $true；遇到不认识的指令返回 $false
# ================================================================
function Invoke-Sim([string]$CodePath, [string]$OutPath) {
    $code = @(Get-Content $CodePath | Where-Object { $_ -match '\S' } | ForEach-Object { [Convert]::ToInt64($_.Trim(), 16) })
    $R = New-Object 'int64[]' 32
    $D = New-Object 'int64[]' 3072
    $pc = 0x3000L
    $log = New-Object System.Collections.Generic.List[string]
    for ($step = 0; $step -lt 200000; $step++) {
        if (($pc % 4) -ne 0 -or $pc -lt 0x3000L -or $pc -gt 0x6ffcL) { $script:SimWhy = ('PC 越界：0x{0:x8}' -f $pc); return $false }
        $idx = [int](($pc - 0x3000L) / 4)
        $w = if ($idx -lt $code.Count) { $code[$idx] } else { 0L }
        if ($w -eq 0x1000ffffL) { break }                      # beq $0,$0,自己：程序结束
        $op = $w -shr 26; $rs = ($w -shr 21) -band 31; $rt = ($w -shr 16) -band 31
        $rd = ($w -shr 11) -band 31; $fn = $w -band 63
        $imm = $w -band 0xffff; $simm = if ($imm -ge 0x8000) { $imm - 0x10000 } else { $imm }
        $npc = $pc + 4; $dest = -1; $val = 0L
        switch ($op) {
            0 {
                if ($w -eq 0) { }                                   # nop
                elseif ($fn -eq 0x20 -or $fn -eq 0x21) { $dest = $rd; $val = ($R[$rs] + $R[$rt]) -band $M32 }
                elseif ($fn -eq 0x22 -or $fn -eq 0x23) { $dest = $rd; $val = ($R[$rs] - $R[$rt]) -band $M32 }
                elseif ($fn -eq 0x08) { $npc = $R[$rs] }
                else { $script:SimWhy = ('不认识的指令 0x{0:x8}' -f $w); return $false }
            }
            0x0d { $dest = $rt; $val = $R[$rs] -bor $imm }
            0x0f { $dest = $rt; $val = ($imm -shl 16) -band $M32 }
            0x23 {
                $a = ($R[$rs] + $simm) -band $M32
                if (($a % 4) -ne 0 -or $a -ge 0x3000) { $script:SimWhy = ('lw 地址非法 0x{0:x8}' -f $a); return $false }
                $dest = $rt; $val = $D[[int]($a / 4)]
            }
            0x2b {
                $a = ($R[$rs] + $simm) -band $M32
                if (($a % 4) -ne 0 -or $a -ge 0x3000) { $script:SimWhy = ('sw 地址非法 0x{0:x8}' -f $a); return $false }
                $D[[int]($a / 4)] = $R[$rt]
                $log.Add(('@{0:x8}: *{1:x8} <= {2:x8}' -f $pc, $a, $R[$rt]))
            }
            0x04 { if ($R[$rs] -eq $R[$rt]) { $npc = ($pc + 4 + $simm * 4) -band $M32 } }
            0x03 { $dest = 31; $val = $pc + 4; $npc = (($pc + 4) -band 0xf0000000L) -bor (($w -band 0x3ffffff) -shl 2) }
            default { $script:SimWhy = ('不认识的指令 0x{0:x8}' -f $w); return $false }
        }
        if ($dest -gt 0) {
            $R[$dest] = $val
            $log.Add(('@{0:x8}: ${1,2} <= {2:x8}' -f $pc, $dest, $val))
        }
        $pc = $npc
    }
    $script:SimSteps = $step
    [IO.File]::WriteAllLines($OutPath, $log)
    return $true
}

# ================================================================
# 工具函数
# ================================================================
# ---- MARS：用 java -cp "jar;本文件夹;mars_ext" 主类 启动，.class 放哪都能被找到 ----
function Run-Mars($J, [string[]]$ArgList, [string]$MainClass) {
    $cp = @($J.Path, $J.LogDir, (Get-Location).Path, (Join-Path (Get-Location) 'mars_ext')) -join [IO.Path]::PathSeparator
    $m = if ($MainClass) { $MainClass } else { $J.Main }
    $o = & java -cp $cp $m @ArgList 2>&1 | ForEach-Object { "$_" }
    return , @($o)
}
# 看一个 jar 能做什么：能不能加载 .class（有 InstructionLoad 接口）、能不能输出逐条写入日志
function Get-MarsInfo([string]$Path) {
    $info = [pscustomobject]@{ Path = $Path; Name = (Split-Path $Path -Leaf); Main = 'Mars'; Cl = $false; Lg = $false; LogBy = ''; Ok = $false; IsMars = $false; Why = ''; LogDir = '' }
    try {
        Add-Type -AssemblyName System.IO.Compression.FileSystem
        $z = [IO.Compression.ZipFile]::OpenRead($Path)
        try {
            if (-not ($z.Entries | Where-Object { $_.FullName -eq 'mars/MarsLaunch.class' -or $_.FullName -eq 'Mars.class' })) { return $info }   # 不是 MARS
            $info.IsMars = $true
            $info.Cl = [bool]($z.Entries | Where-Object { $_.FullName -eq 'mars/mips/instructions/InstructionLoad.class' })
            $mf = $z.Entries | Where-Object { $_.FullName -eq 'META-INF/MANIFEST.MF' } | Select-Object -First 1
            if ($mf) {
                $sr = New-Object IO.StreamReader($mf.Open())
                $txt = $sr.ReadToEnd(); $sr.Close()
                if ($txt -match '(?m)^Main-Class:\s*(\S+)') { $info.Main = $Matches[1] }
            }
        } finally { $z.Dispose() }
    } catch { return $info }
    $probe = Join-Path $env:TEMP 'co_probe.asm'
    [IO.File]::WriteAllLines($probe, [string[]]@('ori $1, $0, 0x10'))
    $o = Run-Mars $info @('nc', 'mc', 'CompactDataAtZero', '10', $probe)
    if (($o -join "`n") -match 'UnsupportedClassVersionError') { $info.Why = '这台电脑的 Java 版本太旧，跑不了它'; return $info }
    $info.Ok = $true
    if ($env:CO_NO_LG) { return $info }                       # CO_NO_LG：假装拿不到逐条日志（测试用）
    # 先试外挂 CoLog（任何 MARS 都行），不行再试 MARS 自带的 lg
    Build-CoLog $info
    if ($info.LogDir) {
        $o = Run-Mars $info @('nc', 'mc', 'CompactDataAtZero', '10', $probe) 'CoLog'
        if ($o | Where-Object { $_ -like '@00003000:*' }) { $info.Lg = $true; $info.LogBy = 'CoLog'; return $info }
    }
    $o = Run-Mars $info @('nc', 'lg', 'mc', 'CompactDataAtZero', '10', $probe)
    if ($o | Where-Object { $_ -like '@00003000:*' }) { $info.Lg = $true; $info.LogBy = 'lg' }
    return $info
}
# 从 .class 文件里读出指令模板（getTemplate 返回的那串，如 "slo $t0, $t1, $t2"）
function Get-ClassTemplate([string]$Path) {
    $b = [IO.File]::ReadAllBytes($Path)
    if ($b.Length -lt 10 -or $b[0] -ne 0xCA -or $b[1] -ne 0xFE) { return $null }
    $n = $b[8] * 256 + $b[9]; $i = 10; $strs = @()
    for ($k = 1; $k -lt $n; $k++) {
        $tag = $b[$i]; $i++
        if ($tag -eq 1) { $len = $b[$i] * 256 + $b[$i + 1]; $i += 2; $strs += [Text.Encoding]::UTF8.GetString($b, $i, $len); $i += $len }
        elseif ($tag -eq 3 -or $tag -eq 4) { $i += 4 }
        elseif ($tag -eq 5 -or $tag -eq 6) { $i += 8; $k++ }
        elseif (@(7, 8, 16, 19, 20) -contains $tag) { $i += 2 }
        elseif (@(9, 10, 11, 12, 17, 18) -contains $tag) { $i += 4 }
        elseif ($tag -eq 15) { $i += 3 }
        else { return $null }
    }
    $name = [IO.Path]::GetFileNameWithoutExtension($Path)
    $t = $strs | Where-Object { $_ -match ('^' + [regex]::Escape($name) + '(\s|$)') } | Select-Object -First 1
    if (-not $t) { $t = $strs | Where-Object { $_ -match '^[a-z][\w\.]*\s+\S' -and $_ -match '\$[a-z]' -and $_ -notmatch '[;/<>]' } | Select-Object -First 1 }
    return $t
}
# 模板 -> 随机程序用的格式
function Get-TemplateFormat([string]$Tpl) {
    $p = $Tpl.Trim() -split '\s+', 2
    $ops = if ($p.Count -gt 1) { @($p[1] -split '\s*,\s*' | Where-Object { $_ }) } else { @() }
    $sig = ($ops | ForEach-Object {
            if ($_ -match '\(\$') { 'm' }
            elseif ($_ -match '^\$') { 'r' }
            elseif ($_ -match '^-\d') { 's' }
            elseif ($_ -match '^(0x[0-9a-fA-F]+|\d+)$') { 'u' }
            else { 'l' } }) -join ''
    switch ($sig) {
        'rrr' { return 'R' }
        'rru' { return 'I' }
        'rrs' { return 'IS' }
        'ru'  { return 'I1' }
        'rs'  { return 'I1S' }
        'rm'  { return 'M' }
        'rrl' { return 'B' }
        'rl'  { return 'B1' }
        'l'   { return 'J' }
    }
    return $null
}
function Read-Log($path) {
    # 去掉行首仿真时间；去掉写 $0 的行（评测不看）
    , @(Get-Content $path | ForEach-Object { ($_ -replace '^\s*\d*\s*(?=@)', '').Trim() } |
        Where-Object { $_ -like '@*' -and $_ -notmatch '\$\s*0 <=' })
}
function Pad($s, $w) {
    $n = 0; foreach ($ch in "$s".ToCharArray()) { if ([int]$ch -gt 0x7f) { $n += 2 } else { $n++ } }
    if ($n -ge $w) { return "$s" } else { return "$s" + (' ' * ($w - $n)) }
}
function Say($s, $c) { if ($c) { Write-Host $s -ForegroundColor $c } else { Write-Host $s } }

# asm 源码里第 i 条指令（去掉注释、标签、伪指令行）
function Get-AsmLines($asm) {
    if (-not $asm -or -not (Test-Path $asm)) { return , @() }
    $r = @()
    foreach ($line in (Get-Content $asm)) {
        $s = ($line -replace '#.*$', '').Trim()
        while ($s -match '^[A-Za-z_][\w\.]*:\s*(.*)$') { $s = $Matches[1].Trim() }
        if ($s -eq '' -or $s.StartsWith('.')) { continue }
        $r += $s
    }
    return , $r
}
function Describe-Pc($pcHex, $code, $asmLines) {
    $pc = [Convert]::ToInt64($pcHex, 16); $i = [int][Math]::Floor(($pc - 0x3000) / 4)
    $mc = if ($i -ge 0 -and $i -lt $code.Count) { '0x' + $code[$i] } else { '(不在程序里)' }
    $src = if ($i -ge 0 -and $i -lt $asmLines.Count) { $asmLines[$i] } else { '' }
    return ('PC 0x{0}   机器码 {1}   {2}' -f $pcHex, $mc, $src)
}

# ================================================================
# 准备：选 .class、选 MARS、生成/选程序、出正确答案。返回 0 = 成功
# ================================================================
# 程序大概要跑多少拍（给 Logisim 定停机时间）：内置模拟器能算就用它，否则给 3000
function Save-Steps {
    $t = Join-Path $env:TEMP 'co_steps_sim.txt'
    if (Invoke-Sim 'code.txt' $t) { ($script:SimSteps + 20) | Set-Content co_steps.txt } else { 3000 | Set-Content co_steps.txt }
}
function Invoke-Prepare([string]$arg, [string]$myMars, [string]$myMarsCl, [string]$newInstr, [string]$isa) {
    # 每次独立：先清掉上一次的结果
    Remove-Item -ErrorAction SilentlyContinue code.txt, expected.txt, mars_state.txt, co_mode.txt, co_asm.txt, co_steps.txt, out.txt
    # ---- 题目模式 ----
    if ($arg -match '^[Tt]\d+$') {
        $dir = @(Get-ChildItem -Directory "$($arg)_*")
        if (-not $dir) { Say "[run] 没有 $($arg)_* 文件夹" Red; return 1 }
        Copy-Item "$($dir[0].FullName)\code.txt" code.txt
        Copy-Item "$($dir[0].FullName)\expected.txt" expected.txt
        'log' | Set-Content co_mode.txt
        Save-Steps
        $asm = @(Get-ChildItem "$($dir[0].FullName)\*.asm")
        if ($asm) { $asm[0].FullName | Set-Content co_asm.txt }
        Say "[run] 题目：$($dir[0].Name)" Cyan
        return 0
    }
    # ---- .class：本文件夹 + mars_ext\ ----
    $here = (Get-Location).Path
    $cls = @(Get-ChildItem -File -ErrorAction SilentlyContinue (Join-Path $here '*.class'), (Join-Path $here 'mars_ext\*.class'))
    $cls = @($cls | Where-Object { $_ })
    $clArgs = @(); $auto = @()
    if ($cls) {
        Say '[.class] 这次加载：' Cyan
        foreach ($c in $cls) {
            $rel = if ($c.DirectoryName -eq $here) { $c.Name } else { "mars_ext\$($c.Name)" }
            $clArgs += 'cl'; $clArgs += $rel
            $tpl = Get-ClassTemplate $c.FullName
            $fmt = if ($tpl) { Get-TemplateFormat $tpl } else { $null }
            if ($fmt) {
                $mn = ($tpl.Trim() -split '\s+')[0]
                $auto += "${mn}:$fmt"
                Say ('   {0}   模板 "{1}"   随机程序会出这条（{2} 型）' -f $rel, $tpl, $fmt) Gray
            } else {
                Say ('   {0}   模板 "{1}"   认不出格式，随机程序不出这条（可在 run.bat 的 NEW_INSTR 里手写格式）' -f $rel, $tpl) Yellow
            }
        }
        if ($cls.Count -gt 1) { Say '   同时加载了多个 .class。只测一道题时，把别的题的 .class 移出这个文件夹。' DarkGray }
    }
    $spec = if ($newInstr) { $newInstr } else { $auto -join ' ' }
    # ---- MARS：run.bat 里指定的 > 本文件夹的 jar > 桌面等常见位置 ----
    $cands = @()
    foreach ($p in @($myMarsCl, $myMars, $env:MARS_JAR)) { if ($p -and (Test-Path $p)) { $cands += (Resolve-Path $p).Path } }
    $cands += @(Get-ChildItem -File -ErrorAction SilentlyContinue (Join-Path $here '*.jar') | ForEach-Object { $_.FullName })
    $dirs = if ($env:CO_ONLY_HERE) { @() } else { @("$env:USERPROFILE\Desktop\MARS", "$env:USERPROFILE\Desktop", 'D:\MARS', 'C:\MARS', 'D:\') }   # CO_ONLY_HERE：只看本文件夹（测试用）
    foreach ($d in $dirs) {
        $cands += @(Get-ChildItem -File -ErrorAction SilentlyContinue "$d\*.jar" | Where-Object { $_.Name -match 'mars' } | ForEach-Object { $_.FullName })
    }
    $cands = @($cands | Select-Object -Unique)
    $all = @(@(foreach ($p in $cands) { Get-MarsInfo $p }) | Where-Object { $_.IsMars })
    $infos = @($all | Where-Object { $_.Ok })
    if ($all.Count -eq 0) { Say '[MARS] 找不到 MARS：把 Mars.jar 放进这个文件夹就行' Red; return 1 }
    $usable = @(if ($cls) { $infos | Where-Object { $_.Cl } } else { $infos })
    $J = $null
    if ($usable.Count -gt 0) { $J = @($usable | Where-Object { $_.Lg }) | Select-Object -First 1; if (-not $J) { $J = $usable[0] } }
    Say '[MARS] 找到：' Cyan
    foreach ($i in $all) {
        $where = if ((Split-Path $i.Path -Parent) -eq $here) { '本文件夹' } else { Split-Path $i.Path -Parent }
        if (-not $i.Ok) { Say ('   {0}（{1}）  用不了：{2}' -f $i.Name, $where, $i.Why) DarkYellow; continue }
        $mark = if ($J -and $i.Path -eq $J.Path) { '  <- 用这个' } else { '' }
        $lgTxt = if ($i.LogBy -eq 'CoLog') { '√（外挂）' } elseif ($i.Lg) { '√（自带）' } else { '×' }
        Say ('   {0}（{1}）  能加载 .class {2}   逐条日志 {3}{4}' -f $i.Name, $where, $(if ($i.Cl) { '√' } else { '×' }), $lgTxt, $mark) Gray
    }
    if (-not $J -and -not $cls) { Say '[MARS] 上面的 MARS 都用不了。换一个 MARS 放进这个文件夹。' Red; return 1 }
    if (-not $J) { Say '[MARS] 有 .class，但上面没有一个 MARS 能加载 .class。下载一个能加载 .class 的 MARS 放进这个文件夹。' Red; return 1 }
    # ---- 大程序模式：开头一条 beq 跳过 1100 条 nop，主体放在 0x4134 之后，专测 IM 容量 ----
    if ($arg -eq 'big') {
        $seed = Get-Random -Maximum 1000000
        $blk = Join-Path $here 'random.asm'
        New-RandomAsm $seed $blk '' $isa -NoCall
        $o = Run-Mars $J @('nc', 'a', 'mc', 'CompactDataAtZero', 'dump', '.text', 'HexText', 'code.txt', $blk)
        if (-not (Test-Path code.txt)) { Say '[MARS] 汇编失败' Red; $o | Select-Object -First 5 | ForEach-Object { Say "  $_" Yellow }; return 1 }
        $K = 1100
        $body = @(Get-Content code.txt | Where-Object { $_ -match '\S' })
        $words = @('{0:x8}' -f (0x10000000 + $K)) + @('00000000') * $K + $body
        [IO.File]::WriteAllLines((Join-Path $here 'code.txt'), [string[]]$words)
        $lst = @('beq $0, $0, FAR') + @('nop') * $K + @('FAR:') + @(Get-AsmLines $blk)
        $bigAsm = Join-Path $here 'big.asm'
        [IO.File]::WriteAllLines($bigAsm, [string[]]$lst)
        $bigAsm | Set-Content co_asm.txt
        if (-not (Invoke-Sim 'code.txt' (Join-Path $here 'expected.txt'))) { Say "[run] 内置模拟器出错：$script:SimWhy" Red; return 1 }
        ($script:SimSteps + 20) | Set-Content co_steps.txt
        'log' | Set-Content co_mode.txt
        Say ("[run] 大程序：共 {0} 条指令，主体从 PC 0x{1:x8} 开始（超过 1024 条，专测 IM 容量）" -f $words.Count, (0x3000 + 4 * ($K + 1))) Cyan
        Say '[run] 正确答案：内置参考模拟器' DarkGray
        return 0
    }
    # ---- 程序 ----
    if ($arg -like '*.asm') {
        if (-not (Test-Path $arg)) { Say "[run] 找不到 $arg" Red; return 1 }
        $asm = (Resolve-Path $arg).Path
        Say "[run] 程序：$arg" Cyan
    } else {
        $seed = if ($arg -match '^\d+$') { [int]$arg } else { (Get-Random -Maximum 1000000) }
        $asm = Join-Path $here 'random.asm'
        New-RandomAsm $seed $asm $spec $isa
        $seed | Set-Content last_seed.txt
        Say ("[run] 随机程序 random.asm   种子 {0}   （同一个程序再跑一次：{1} {0}）" -f $seed, $script:BatName) Cyan
    }
    $asm | Set-Content co_asm.txt
    # ---- 汇编 ----
    $o = Run-Mars $J (@('nc', 'a', 'mc', 'CompactDataAtZero') + $clArgs + @('dump', '.text', 'HexText', 'code.txt', $asm))
    if (-not (Test-Path code.txt)) {
        Say '[MARS] 汇编失败：' Red
        $o | Select-Object -First 8 | ForEach-Object { Say "  $_" Yellow }
        $t = $o -join "`n"
        if ($t -match 'UnsupportedClassVersion') { Say '  某个 .class 是用更新版本的 Java 编译的，这台电脑的 Java 太旧，加载不了。' Yellow }
        elseif ($cls -and $t -match 'ClassNotFound|NoClassDefFound|failed') { Say '  .class 加载失败：它可能是给另一个版本的 MARS 编的，换一个能加载 .class 的 MARS 试试。' Yellow }
        else { Say '  看上面的错误行：多半是 .asm 里有 MARS 不认识的写法。' Yellow }
        return 1
    }
    # ---- 正确答案：MARS 逐条日志 > 内置模拟器 > MARS 最终状态 ----
    if ($J.Lg) {
        $o = if ($J.LogBy -eq 'CoLog') { Run-Mars $J (@('nc', 'mc', 'CompactDataAtZero', '200000') + $clArgs + @($asm)) 'CoLog' }
             else { Run-Mars $J (@('nc', 'lg', 'mc', 'CompactDataAtZero', '200000') + $clArgs + @($asm)) }
        if (($o -join "`n") -match 'Error|xception') {
            Say '[MARS] 运行出错（程序里有非法访存或跳飞了）：' Red
            $o | Where-Object { $_ -match 'Error|xception' } | Select-Object -First 3 | ForEach-Object { Say "  $_" Yellow }
            return 1
        }
        [IO.File]::WriteAllLines((Join-Path $here 'expected.txt'), [string[]]@($o | Where-Object { $_ -like '@*' -and $_ -notmatch '\$\s*0 <=' }))
        'log' | Set-Content co_mode.txt
        Save-Steps
        Say ('[run] 正确答案：{0} 的逐条写入日志（{1}）' -f $J.Name, $(if ($J.LogBy -eq 'CoLog') { '外挂 CoLog' } else { 'MARS 自带' })) DarkGray
        return 0
    }
    if (Invoke-Sim 'code.txt' (Join-Path $here 'expected.txt')) {
        'log' | Set-Content co_mode.txt
        ($script:SimSteps + 20) | Set-Content co_steps.txt
        Say '[run] 正确答案：内置参考模拟器（这个 MARS 不能输出逐条日志）' DarkGray
        return 0
    }
    Say ('[run] 程序里有新指令，内置模拟器不会算（{0}），这个 MARS 又不能输出逐条日志，' -f $script:SimWhy) Yellow
    Say '      只能比较最终寄存器和内存。想要逐行对比：换一个"能输出逐条日志"的 MARS 放进来。' Yellow
    $regs = 1..31 | ForEach-Object { "`$$_" }
    $o = Run-Mars $J (@('nc', 'mc', 'CompactDataAtZero', '200000') + $clArgs + $regs + @('0x00000000-0x00002ffc', $asm))
    [IO.File]::WriteAllLines((Join-Path $here 'mars_state.txt'), [string[]]$o)
    'state' | Set-Content co_mode.txt
    3000 | Set-Content co_steps.txt
    return 0
}

# ================================================================
# 左右对比 out.txt 和正确答案
# ================================================================
function Invoke-Compare {
    $mode = (Get-Content co_mode.txt -ErrorAction SilentlyContinue | Select-Object -First 1)
    $asmPath = (Get-Content co_asm.txt -ErrorAction SilentlyContinue | Select-Object -First 1)
    $W = 34
    if ($mode -eq 'log') {
        $a = Read-Log 'expected.txt'; $b = Read-Log 'out.txt'
        $code = @(Get-Content code.txt -ErrorAction SilentlyContinue | Where-Object { $_ -match '\S' } | ForEach-Object { $_.Trim() })
        $asmLines = Get-AsmLines $asmPath
        $n = $a.Count; $m = $b.Count
        $k = 0; while ($k -lt $n -and $k -lt $m -and $a[$k] -eq $b[$k]) { $k++ }
        Say ''
        if ($k -eq $n -and $k -eq $m) {
            Say ("  全部一致（{0} 行）" -f $n) Green
            return 0
        }
        # 第一处不同的前后：前 3 行相同的 + 后面一段按最长公共子序列对齐
        $from = [Math]::Max(0, $k - 3)
        $ea = [Math]::Min($n, $k + 40); $eb = [Math]::Min($m, $k + 40)
        $sa = @(if ($ea -gt $k) { $a[$k..($ea - 1)] }); $sb = @(if ($eb -gt $k) { $b[$k..($eb - 1)] })
        $p = $sa.Count; $q = $sb.Count
        $L = New-Object 'object[]' ($p + 1)
        for ($i = 0; $i -le $p; $i++) { $L[$i] = New-Object 'int[]' ($q + 1) }
        for ($i = $p - 1; $i -ge 0; $i--) {
            for ($j = $q - 1; $j -ge 0; $j--) {
                if ($sa[$i] -eq $sb[$j]) { $L[$i][$j] = $L[$i + 1][$j + 1] + 1 }
                elseif ($L[$i + 1][$j] -ge $L[$i][$j + 1]) { $L[$i][$j] = $L[$i + 1][$j] }
                else { $L[$i][$j] = $L[$i][$j + 1] }
            }
        }
        $rows = New-Object System.Collections.ArrayList
        $i = 0; $j = 0
        while ($i -lt $p -or $j -lt $q) {
            if ($i -lt $p -and $j -lt $q -and $sa[$i] -eq $sb[$j]) { [void]$rows.Add(@('=', $sa[$i], $sb[$j])); $i++; $j++ }
            elseif ($i -lt $p -and $j -lt $q -and $L[$i + 1][$j + 1] -ge $L[$i + 1][$j] -and $L[$i + 1][$j + 1] -ge $L[$i][$j + 1]) { [void]$rows.Add(@('!', $sa[$i], $sb[$j])); $i++; $j++ }
            elseif ($j -lt $q -and ($i -ge $p -or $L[$i][$j + 1] -ge $L[$i + 1][$j])) { [void]$rows.Add(@('+', '', $sb[$j])); $j++ }
            else { [void]$rows.Add(@('-', $sa[$i], '')); $i++ }
        }
        Say ('{0,6}  {1}     {2}' -f '行', (Pad '正确答案' $W), '你的 CPU') Cyan
        Say ('  ' + '-' * ($W * 2 + 10)) DarkGray
        for ($t = $from; $t -lt $k; $t++) { Say ('{0,6}  {1}     {2}' -f ($t + 1), (Pad $a[$t] $W), $b[$t]) Gray }
        $no = $k; $shown = 0
        foreach ($r in $rows) {
            $no++; $shown++
            if ($shown -gt 25) { Say '   ...（后面省略）' DarkGray; break }
            switch ($r[0]) {
                '=' { Say ('{0,6}  {1}     {2}' -f $no, (Pad $r[1] $W), $r[2]) Gray }
                '!' { Say ('{0,6}  {1}  ≠  {2}' -f $no, (Pad $r[1] $W), $r[2]) Red }
                '-' { Say ('{0,6}  {1}  <  {2}' -f $no, (Pad $r[1] $W), '(你没写这一条)') Yellow }
                '+' { Say ('{0,6}  {1}  >  {2}' -f $no, (Pad '(答案里没有)' $W), $r[2]) Magenta }
            }
        }
        Say ('  ' + '-' * ($W * 2 + 10)) DarkGray
        Say ("  第一处不同在第 {0} 行（前 {1} 行都对）" -f ($k + 1), $k) Red
        if ($k -lt $n) {
            $e = $a[$k]
            if ($e -match '^@([0-9a-f]{8}):') { Say ('  正确答案这一行来自  ' + (Describe-Pc $Matches[1] $code $asmLines)) White }
            Say ("     应该是：{0}" -f $e) Green
        } else { Say '     正确答案到这里已经结束，你的 CPU 多写了' Yellow }
        if ($k -lt $m) {
            $g = $b[$k]
            if ($g -match '^@([0-9a-f]{8}):') { Say ('  你的 CPU 这一行来自  ' + (Describe-Pc $Matches[1] $code $asmLines)) White }
            Say ("     你写的：{0}" -f $g) Red
        } else { Say '     你的 CPU 到这里就没有再写了（少写 / 卡住 / 跑飞）' Yellow }
        Say '  ≠ 值或位置不同   < 你少写了   > 你多写了' DarkGray
        return 0
    }
    if ($mode -eq 'state') {
        $marsReg = @{}; $marsMem = @{}
        foreach ($line in (Get-Content mars_state.txt)) {
            if ($line -match '^\$(\d+)\s+0x([0-9a-fA-F]{8})') { $marsReg[[int]$Matches[1]] = $Matches[2].ToLower() }
            elseif ($line -match '^Mem\[0x([0-9a-fA-F]{8})\]\s+(.*)$') {
                $base = [Convert]::ToInt64($Matches[1], 16); $t = 0
                foreach ($w in ($Matches[2] -split '\s+' | Where-Object { $_ })) { $marsMem[$base + 4 * $t] = $w.Substring(2).ToLower(); $t++ }
            }
        }
        $cpuReg = @{}; $cpuMem = @{}
        foreach ($line in (Read-Log 'out.txt')) {
            if ($line -match '\$\s*(\d+)\s*<=\s*([0-9a-fA-F]{8})') { $cpuReg[[int]$Matches[1]] = $Matches[2].ToLower() }
            elseif ($line -match '\*\s*([0-9a-fA-F]{8})\s*<=\s*([0-9a-fA-F]{8})') { $cpuMem[[Convert]::ToInt64($Matches[1], 16)] = $Matches[2].ToLower() }
        }
        $zero = '00000000'; $bad = 0
        Say ''
        Say ('{0,12}  {1}  {2}' -f '', 'MARS'.PadRight(12), '你的 CPU') Cyan
        for ($r = 1; $r -le 31; $r++) {
            $mv = if ($marsReg.ContainsKey($r)) { $marsReg[$r] } else { $zero }
            $cv = if ($cpuReg.ContainsKey($r)) { $cpuReg[$r] } else { $zero }
            if (($r -eq 28 -or $r -eq 29) -and -not $cpuReg.ContainsKey($r)) { continue }
            if ($mv -eq $zero -and $cv -eq $zero) { continue }
            if ($mv -eq $cv) { Say ('{0}  {1}  {2}' -f ('$' + $r).PadLeft(12), $mv.PadRight(12), $cv) Gray }
            else { Say ('{0}  {1}  {2}   ≠' -f ('$' + $r).PadLeft(12), $mv.PadRight(12), $cv) Red; $bad++ }
        }
        $addrs = @($marsMem.Keys | Where-Object { $marsMem[$_] -ne $zero }) + @($cpuMem.Keys) | Sort-Object -Unique
        foreach ($ad in $addrs) {
            $mv = if ($marsMem.ContainsKey($ad)) { $marsMem[$ad] } else { $zero }
            $cv = if ($cpuMem.ContainsKey($ad)) { $cpuMem[$ad] } else { $zero }
            $name = ('*' + ([int64]$ad).ToString('x8')).PadLeft(12)
            if ($mv -eq $cv) { Say ('{0}  {1}  {2}' -f $name, $mv.PadRight(12), $cv) Gray }
            else { Say ('{0}  {1}  {2}   ≠' -f $name, $mv.PadRight(12), $cv) Red; $bad++ }
        }
        if ($bad -eq 0) { Say '  最终寄存器和内存全部一致' Green } else { Say "  有 $bad 处不同" Red }
        Say '  （这次只能比最终值：中间写错又被覆盖的看不出来）' DarkGray
        return 0
    }
    Say '[compare] 没有 co_mode.txt，先完整跑一次 run.bat' Red
    return 1
}

# ================================================================
# P3：Logisim CPU
# ================================================================
$P3Ports = @('Instr', 'pc', 'RegWrite', 'RegAddr', 'RegData', 'MemWrite', 'MemAddr', 'MemData')

# 找 Logisim：本文件夹 > 正在运行的 Logisim > 快捷方式 > 常见目录。
# 认法：文件里有 com/cburch/logisim/Main.class（jar 和 Windows 版 logisim.exe 都是这样）
function Test-LogisimFile([string]$p) {
    try {
        $fi = Get-Item $p
        if ($fi.Length -lt 100KB -or $fi.Length -gt 200MB) { return $false }
        $bytes = [IO.File]::ReadAllBytes($p)
        $text = [Text.Encoding]::GetEncoding(28591).GetString($bytes)
        return $text.Contains('com/cburch/logisim/Main.class')
    } catch { return $false }
}
function Find-Logisim([string]$My) {
    # 由近到远，每一级找到就停
    function Pick($list) { foreach ($p in ($list | Select-Object -Unique)) { if ($p -and (Test-Path $p) -and (Test-LogisimFile $p)) { return $p } }; return $null }
    if ($My -and (Test-Path $My)) { return (Resolve-Path $My).Path }
    # 1. 本文件夹
    $r = Pick @(Get-ChildItem -File -ErrorAction SilentlyContinue (Join-Path (Get-Location) '*') -Include *.jar, *.exe | ForEach-Object { $_.FullName })
    if ($r) { return $r }
    # 2. 正在运行的 Logisim（exe 版看进程路径，jar 版看 java 的命令行）
    $c = @()
    try {
        Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.ProcessName -match 'logisim' } | ForEach-Object { if ($_.Path) { $c += $_.Path } }
        Get-WmiObject Win32_Process -Filter "Name='java.exe' OR Name='javaw.exe'" -ErrorAction SilentlyContinue | ForEach-Object {
            foreach ($mm in [regex]::Matches([string]$_.CommandLine, '([A-Za-z]:\\[^"]*?\.(jar|exe))', 'IgnoreCase')) { if ($mm.Groups[1].Value -match 'logisim') { $c += $mm.Groups[1].Value } }
        }
    } catch { }
    $r = Pick $c; if ($r) { return $r }
    # 3. 桌面 / 开始菜单的快捷方式
    $c = @()
    try {
        $sh = New-Object -ComObject WScript.Shell
        foreach ($d in @("$env:USERPROFILE\Desktop", "$env:PUBLIC\Desktop", "$env:APPDATA\Microsoft\Windows\Start Menu", "$env:ProgramData\Microsoft\Windows\Start Menu")) {
            Get-ChildItem -Recurse -File -ErrorAction SilentlyContinue $d -Filter '*.lnk' | Where-Object { $_.Name -match 'logisim' } | ForEach-Object {
                $l = $sh.CreateShortcut($_.FullName)
                if ($l.TargetPath -match '\.(jar|exe)$') { $c += $l.TargetPath }
                foreach ($mm in [regex]::Matches([string]$l.Arguments, '([A-Za-z]:\\[^"]*?\.jar)')) { $c += $mm.Groups[1].Value }
            }
        }
    } catch { }
    $r = Pick $c; if ($r) { return $r }
    # 4. 常见目录（文件名里带 logisim 的才看）
    foreach ($d in @("$env:USERPROFILE\Desktop", "$env:USERPROFILE\Downloads", "$env:USERPROFILE\Documents", $env:ProgramFiles, ${env:ProgramFiles(x86)}, 'D:\', 'E:\', 'C:\')) {
        if (-not $d -or -not (Test-Path $d)) { continue }
        $depth = if ($d.Length -le 3) { 2 } else { 3 }
        $c = @(Get-ChildItem -ErrorAction SilentlyContinue $d -Recurse -Depth $depth -Include '*logisim*.jar', '*logisim*.exe' |
                Where-Object { $_.FullName -notmatch '\\(Windows|\$Recycle\.Bin|System Volume Information)\\' } | ForEach-Object { $_.FullName })
        $r = Pick $c; if ($r) { return $r }
    }
    return $null
}

function Get-Attr($comp, [string]$name, [string]$default) {
    $a = $comp.SelectSingleNode("a[@name='$name']")
    if ($a) { return $a.GetAttribute('val') } else { return $default }
}
function Get-Loc($comp) {
    $m = [regex]::Match($comp.GetAttribute('loc'), '\((-?\d+),(-?\d+)\)')
    return @([int]$m.Groups[1].Value, [int]$m.Groups[2].Value)
}

# 按 P3 规格检查电路结构，返回 $true = 没有致命问题
function Test-P3Spec([xml]$x) {
    $ok = $true
    Say '[规格检查]' Cyan
    function Line($good, $text) {
        if ($good) { Say "   √ $text" Gray } else { Say "   × $text" Red }
    }
    $roms = @($x.SelectNodes("//comp[@name='ROM']"))
    if ($roms.Count -ne 1) { Line $false "整个文件里应该正好 1 个 ROM（IM），现在有 $($roms.Count) 个"; $ok = $false }
    else {
        $w = [int](Get-Attr $roms[0] 'addrWidth' '8'); $d = [int](Get-Attr $roms[0] 'dataWidth' '8')
        Line ($w -ge 12) ("IM：ROM 地址 {0} 位 = {1} 字（规格要求 4096 × 32，至少 12 位）" -f $w, [math]::Pow(2, $w))
        Line ($d -eq 32) "IM：ROM 数据 $d 位（要求 32）"
        if ($w -lt 12 -or $d -ne 32) { $ok = $false }
    }
    $rams = @($x.SelectNodes("//comp[@name='RAM']"))
    if ($rams.Count -ne 1) { Line $false "应该正好 1 个 RAM（DM），现在有 $($rams.Count) 个" }
    else {
        $w = [int](Get-Attr $rams[0] 'addrWidth' '8'); $d = [int](Get-Attr $rams[0] 'dataWidth' '8'); $b = Get-Attr $rams[0] 'bus' 'synch'
        Line ($w -ge 12) ("DM：RAM 地址 {0} 位 = {1} 字（规格 3072 字，Logisim 只能取 2 的幂，至少 12 位）" -f $w, [math]::Pow(2, $w))
        Line ($d -eq 32) "DM：RAM 数据 $d 位（要求 32）"
        Line ($b -eq 'separate') "DM：Data Interface = $b（要求 Separate load and store ports）"
    }
    $mainName = $x.project.main.name
    $m = $x.SelectSingleNode("/project/circuit[@name='$mainName']")
    $pins = @($m.SelectNodes("comp[@name='Pin']"))
    $ins = @($pins | Where-Object { (Get-Attr $_ 'output' 'false') -ne 'true' })
    $outs = @($pins | Where-Object { (Get-Attr $_ 'output' 'false') -eq 'true' } | ForEach-Object { Get-Attr $_ 'label' '' })
    $inNames = @($ins | ForEach-Object { Get-Attr $_ 'label' '' })
    $good = ($ins.Count -eq 1 -and $inNames[0] -eq 'reset')
    Line $good ("main 的输入：{0}（要求只有一个 1 位的 reset）" -f ($(if ($inNames) { $inNames -join ', ' } else { '无' })))
    if (-not $good) { $ok = $false }
    $clk = @($m.SelectNodes("comp[@name='Clock']")).Count
    Line ($clk -ge 1) "main 里的 Clock：$clk 个（要求用内置时钟）"
    if ($clk -lt 1) { $ok = $false }
    $miss = @($P3Ports | Where-Object { $p = $_; -not ($outs | Where-Object { $_ -ceq $p }) })
    Line ($miss.Count -eq 0) ("main 的输出：{0}{1}" -f ($outs -join ' '), $(if ($miss) { "（缺：$($miss -join ' ')，名字大小写要一致）" } else { '' }))
    if ($miss) { $ok = $false }
    Say '   （PC 是否异步复位：仿真时实际测，结果在最后）' DarkGray
    return $ok
}

# 复制一份 CPU 做成测试壳：装程序、reset 改由计数器驱动、到点停机。返回列名（按 Logisim 输出列的顺序）
function New-P3Harness([string]$Cpu, [string[]]$Words, [string]$OutPath, [int]$MaxCycles, [int]$ResetAt) {
    $x = New-Object Xml.XmlDocument
    $x.Load($Cpu)
    $libs = @{}; foreach ($l in $x.project.lib) { $libs[$l.desc] = $l.name }
    # 程序装进 ROM
    $rom = @($x.SelectNodes("//comp[@name='ROM']"))[0]
    $w = [int](Get-Attr $rom 'addrWidth' '8')
    if ($Words.Count -gt [math]::Pow(2, $w)) {
        Say ("[P3] 程序 {0} 条，ROM 只有 {1} 字，装不下！（规格要求 IM 4096 字）" -f $Words.Count, [math]::Pow(2, $w)) Red
        $Words = $Words[0..([math]::Pow(2, $w) - 1)]
    }
    $ct = $rom.SelectSingleNode("a[@name='contents']")
    if (-not $ct) { $ct = $x.CreateElement('a'); $ct.SetAttribute('name', 'contents'); [void]$rom.AppendChild($ct) }
    $ct.InnerText = "addr/data: $w 32`n" + (($Words | ForEach-Object { $_.ToLower() }) -join "`n") + "`n"
    # 和评测一样：门的输入悬空按错误处理
    $opt = $x.SelectSingleNode("/project/options")
    if ($opt) {
        $g = $opt.SelectSingleNode("a[@name='gateUndefined']")
        if (-not $g) { $g = $x.CreateElement('a'); $g.SetAttribute('name', 'gateUndefined'); [void]$opt.AppendChild($g) }
        $g.SetAttribute('val', 'error')
    }
    $mainName = $x.project.main.name
    $m = $x.SelectSingleNode("/project/circuit[@name='$mainName']")
    # reset 输入引脚 -> 同位置的隧道 co_reset
    foreach ($p in @($m.SelectNodes("comp[@name='Pin']"))) {
        if ((Get-Attr $p 'output' 'false') -eq 'true') { continue }
        $p.SetAttribute('name', 'Tunnel')
        foreach ($a in @($p.SelectNodes('a'))) { [void]$p.RemoveChild($a) }
        $a = $x.CreateElement('a'); $a.SetAttribute('name', 'label'); $a.SetAttribute('val', 'co_reset'); [void]$p.AppendChild($a)
    }
    # 新元件放在原电路右下角外面
    $mx = 0; $my = 0
    foreach ($c in @($m.SelectNodes('comp'))) { $l = Get-Loc $c; $mx = [math]::Max($mx, $l[0]); $my = [math]::Max($my, $l[1]) }
    foreach ($wi in @($m.SelectNodes('wire'))) {
        foreach ($k in 'from', 'to') { $mm = [regex]::Match($wi.GetAttribute($k), '\((-?\d+),(-?\d+)\)'); $mx = [math]::Max($mx, [int]$mm.Groups[1].Value); $my = [math]::Max($my, [int]$mm.Groups[2].Value) }
    }
    $ox = [int]([math]::Ceiling(($mx + 300) / 10) * 10); $oy = [int]([math]::Ceiling(($my + 300) / 10) * 10)
    function C($lib, $name, $px, $py, $attrs) {
        $e = $x.CreateElement('comp')
        if ($lib) { $e.SetAttribute('lib', $libs[$lib]) }
        $e.SetAttribute('loc', "($px,$py)"); $e.SetAttribute('name', $name)
        foreach ($k in $attrs.Keys) { $a = $x.CreateElement('a'); $a.SetAttribute('name', $k); $a.SetAttribute('val', [string]$attrs[$k]); [void]$e.AppendChild($a) }
        [void]$m.AppendChild($e)
    }
    function Wire($x1, $y1, $x2, $y2) { $e = $x.CreateElement('wire'); $e.SetAttribute('from', "($x1,$y1)"); $e.SetAttribute('to', "($x2,$y2)"); [void]$m.AppendChild($e) }
    $W_ = '#Wiring'; $G_ = '#Gates'; $A_ = '#Arithmetic'; $M_ = '#Memory'
    # 计数器：每个上升沿 +1，到 MaxCycles 时进位输出 = halt（Logisim 无界面模式见到 halt=1 就停）
    $cx = $ox + 80; $cy = $oy
    C $W_ 'Clock' $ox ($oy + 50) @{}
    Wire $ox ($oy + 50) ($ox + 60) ($oy + 50); Wire ($ox + 60) ($oy + 50) ($ox + 60) ($oy + 20)
    C $M_ 'Counter' $cx $cy @{ width = 16; max = ('0x{0:x}' -f $MaxCycles) }
    C $W_ 'Constant' ($cx - 30) $cy @{ width = 16; value = '0x0' }
    C $W_ 'Constant' ($cx - 30) ($cy - 10) @{ value = '0x0' }
    C $W_ 'Constant' ($cx - 30) ($cy + 10) @{ value = '0x1' }
    C $W_ 'Constant' ($cx - 10) ($cy + 20) @{ value = '0x0' }
    Wire $cx $cy ($cx + 30) $cy
    C $W_ 'Tunnel' ($cx + 30) $cy @{ width = 16; label = 'co_count' }
    Wire $cx ($cy + 10) ($cx + 60) ($cy + 10)
    C $W_ 'Pin' ($cx + 60) ($cy + 10) @{ facing = 'west'; output = 'true'; label = 'halt' }
    # 拍数输出，保证每拍都打印一行
    C $W_ 'Tunnel' $ox ($oy - 100) @{ facing = 'east'; width = 16; label = 'co_count' }
    Wire $ox ($oy - 100) ($ox + 60) ($oy - 100)
    C $W_ 'Pin' ($ox + 60) ($oy - 100) @{ facing = 'west'; output = 'true'; width = 16; label = 'co_cycle' }
    # reset = (拍数 < 2) 或 (拍数 == ResetAt)
    $r1x = $ox + 200; $r1y = $oy + 200
    C $W_ 'Tunnel' ($r1x - 40) ($r1y - 10) @{ facing = 'east'; width = 16; label = 'co_count' }
    C $W_ 'Constant' ($r1x - 40) ($r1y + 10) @{ width = 16; value = '0x2' }
    C $A_ 'Comparator' $r1x $r1y @{ width = 16; mode = 'unsigned' }
    C $W_ 'Tunnel' $r1x ($r1y + 10) @{ label = 'co_r1' }
    $r2x = $ox + 200; $r2y = $oy + 300
    C $W_ 'Tunnel' ($r2x - 40) ($r2y - 10) @{ facing = 'east'; width = 16; label = 'co_count' }
    C $W_ 'Constant' ($r2x - 40) ($r2y + 10) @{ width = 16; value = ('0x{0:x}' -f $ResetAt) }
    C $A_ 'Comparator' $r2x $r2y @{ width = 16; mode = 'unsigned' }
    C $W_ 'Tunnel' $r2x $r2y @{ label = 'co_r2' }
    $gx = $ox + 330; $gy = $oy + 250
    C $W_ 'Tunnel' ($gx - 30) ($gy - 10) @{ facing = 'east'; label = 'co_r1' }
    C $W_ 'Tunnel' ($gx - 30) ($gy + 10) @{ facing = 'east'; label = 'co_r2' }
    C $G_ 'OR Gate' $gx $gy @{ size = 30; inputs = 2 }
    C $W_ 'Tunnel' $gx $gy @{ label = 'co_reset' }
    # 保存：UTF-8 不带 BOM（Logisim 读带 BOM 的文件会出错）
    $st = New-Object Xml.XmlWriterSettings; $st.Encoding = New-Object Text.UTF8Encoding($false); $st.Indent = $true
    $wr = [Xml.XmlWriter]::Create($OutPath, $st); $x.Save($wr); $wr.Close()
    # Logisim 无界面输出的列顺序 = main 里输出引脚按 y、再按 x 排（halt 不占列）
    $cols = @($m.SelectNodes("comp[@name='Pin']") | Where-Object { (Get-Attr $_ 'output' 'false') -eq 'true' -and (Get-Attr $_ 'label' '') -ne 'halt' } |
            Sort-Object @{ e = { (Get-Loc $_)[1] } }, @{ e = { (Get-Loc $_)[0] } } | ForEach-Object { Get-Attr $_ 'label' '' })
    return , $cols
}

# 用 Logisim 跑测试壳，把每拍的输出转成写入日志 out.txt。返回 0 = 跑完
function Invoke-P3Run([string]$Cpu, [string]$Logisim) {
    $words = @(Get-Content code.txt | Where-Object { $_ -match '\S' } | ForEach-Object { $_.Trim() })
    $steps = [int](Get-Content co_steps.txt -ErrorAction SilentlyContinue | Select-Object -First 1)
    if ($steps -le 0) { $steps = 3000 }
    $max = $steps + 12; $resetAt = $steps + 6               # 程序跑完后再拉一次复位，测异步复位
    $harness = Join-Path $env:TEMP 'co_p3_harness.circ'
    $cols = New-P3Harness $Cpu $words $harness $max $resetAt
    $need = @('co_cycle') + $P3Ports
    foreach ($n in $need) { if (-not ($cols -ccontains $n)) { Say "[P3] main 缺少输出引脚 $n" Red; return 1 } }
    Say ("[P3] Logisim 仿真 {0} 拍……" -f $max) DarkGray
    $raw = & java -cp $Logisim com.cburch.logisim.Main $harness -tty table 2>&1 | ForEach-Object { "$_" }
    $rows = @($raw | Where-Object { $_ -match "`t" -and $_ -match '^[01xXE\s\-]+$' })
    if (-not $rows) {
        Say '[P3] Logisim 没有输出。它说：' Red
        $raw | Select-Object -First 8 | ForEach-Object { Say "  $_" Yellow }
        return 1
    }
    $idx = @{}; for ($i = 0; $i -lt $cols.Count; $i++) { $idx[$cols[$i]] = $i }
    $byCycle = @{}
    foreach ($r in $rows) {
        $f = $r -split "`t"
        if ($f.Count -ne $cols.Count) { continue }
        $cb = $f[$idx['co_cycle']] -replace '\s', ''
        if ($cb -notmatch '^[01]+$') { continue }
        $byCycle[[Convert]::ToInt32($cb, 2)] = $f                 # 同一拍有多行时取最后一行
    }
    function V($f, $name) { $b = $f[$idx[$name]] -replace '\s', ''; if ($b -match '^[01]+$') { return [Convert]::ToInt64($b, 2) } else { return $null } }
    $log = New-Object System.Collections.Generic.List[string]
    $bad = $null
    foreach ($c in ($byCycle.Keys | Sort-Object)) {
        if ($c -lt 2 -or $c -ge $resetAt) { continue }
        $f = $byCycle[$c]
        $vals = @{}; foreach ($n in $P3Ports) { $vals[$n] = V $f $n }
        $broken = @($P3Ports | Where-Object { $null -eq $vals[$_] })
        if ($broken) {
            $bad = "第 $c 拍 PC=$($f[$idx['pc']]) 时，这些输出不是确定的 0/1（x = 没接线 / E = 冲突）：$($broken -join ' ')"
            $log.Add("!第 $c 拍输出出现 x/E：$($broken -join ' ')")
            break
        }
        if ($vals['RegWrite'] -and $vals['RegAddr']) { $log.Add(('@{0:x8}: ${1,2} <= {2:x8}' -f $vals['pc'], $vals['RegAddr'], $vals['RegData'])) }
        if ($vals['MemWrite']) { $log.Add(('@{0:x8}: *{1:x8} <= {2:x8}' -f $vals['pc'], $vals['MemAddr'], $vals['MemData'])) }
    }
    [IO.File]::WriteAllLines((Join-Path (Get-Location) 'out.txt'), [string[]]$log)
    if ($bad) { Say "[P3] $bad" Red }
    # 异步复位：复位拉高的那一拍，PC 应该立刻变成 0x3000（同步复位要等下一个上升沿）
    if ($byCycle.ContainsKey($resetAt)) {
        $pcr = V $byCycle[$resetAt] 'pc'
        if ($pcr -eq 0x3000) { $script:AsyncMsg = @('√ PC 异步复位：reset 拉高的同一拍 PC 立刻回到 0x00003000', 'Gray') }
        else { $script:AsyncMsg = @(('× PC 不是异步复位：reset 拉高的那一拍 PC = 0x{0:x8}，没有立刻回到 0x00003000（规格要求异步复位）' -f $pcr), 'Red') }
    }
    return 0
}

# ================================================================
# 命令
# ================================================================
switch ($Cmd) {
    'gen' { New-RandomAsm ([int]$A1) $A2 $A3 $(if ($A4) { $A4 } else { 'P4' }); exit 0 }
    'p3' {
        $script:BatName = '测评.bat'
        $arg = $A1; $cpu = $A2
        if ($arg -like '*.circ') { $cpu = $arg; $arg = '' }
        if (-not $cpu) {
            $cs = @(Get-ChildItem -File (Join-Path (Get-Location) '*.circ') -ErrorAction SilentlyContinue)
            if ($cs.Count -eq 0) { Say '[CPU] 这个文件夹里没有 .circ：把你的 CPU 文件拖进来（或者直接拖到 测评.bat 上）' Red; exit 1 }
            if ($cs.Count -gt 1) {
                Say '[CPU] 文件夹里有好几个 .circ，只留一个，或者把要测的那个直接拖到 测评.bat 上：' Red
                $cs | ForEach-Object { Say "   $($_.Name)" Yellow }
                exit 1
            }
            $cpu = $cs[0].FullName
        }
        if (-not (Test-Path $cpu)) { Say "[CPU] 找不到 $cpu" Red; exit 1 }
        $cpu = (Resolve-Path $cpu).Path
        Say ("[CPU] {0}" -f $cpu) Cyan
        $x = New-Object Xml.XmlDocument
        try { $x.Load($cpu) } catch { Say '[CPU] 这个 .circ 读不出来（不是 Logisim 文件，或者文件损坏）' Red; exit 1 }
        $specOk = Test-P3Spec $x
        $lg = Find-Logisim $A3
        if (-not $lg) { Say '[Logisim] 找不到 Logisim：把 Logisim 的 .jar（或 logisim.exe）也拖进这个文件夹' Red; exit 1 }
        Say ("[Logisim] {0}" -f $lg) Cyan
        if ((Invoke-Prepare $arg $A4 $A5 $A6 'P3') -ne 0) { exit 1 }
        $script:AsyncMsg = $null
        if ((Invoke-P3Run $cpu $lg) -ne 0) { exit 1 }
        [void](Invoke-Compare)
        if ($script:AsyncMsg) { Say ('  ' + $script:AsyncMsg[0]) $script:AsyncMsg[1] }
        if (-not $specOk) { Say '  注意：上面的规格检查有 ×，对拍通过也可能在上机时出问题。' Red }
        exit 0
    }
    'sim' { if (Invoke-Sim $A1 $A2) { exit 0 } else { Say $script:SimWhy Yellow; exit 3 } }

    'prepare' { exit (Invoke-Prepare $A1 $A2 $A3 $A4 'P4') }
    'compare' { exit (Invoke-Compare) }

}
Say '用法：由 run.bat 调用'
exit 1
