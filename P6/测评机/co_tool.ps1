# co_tool.ps1：P6 测评机本体（五级流水线、有延迟槽、存储器外置、乘除单元），由 gen.bat / run.bat 调用，不用手动运行。
#   gen <条数> <种子|my.asm>   生成 testbench：test.asm code.txt expected.txt co_tb.v
#   compare                    寄存器写、内存写分开左右对比 out.txt 和 expected.txt，再查周期数
#                              （0 = 一致，2 = 不一致，1 = 出错）
#   simtime                    输出这套程序要仿真多少 ns
# 需要：本文件夹里的 .class（新指令）+ 一个 MARS 的 .jar（本文件夹优先，也会去桌面等处找）
param([string]$Cmd, [string]$A1, [string]$A2, [string]$A3, [string]$A4)

$ErrorActionPreference = 'Continue'   # java 往 stderr 打警告时不要中断
$M32 = 4294967295L
$Here = (Get-Location).Path
$Work = Join-Path $Here '_co'          # 中间文件都放这里
if (-not (Test-Path $Work)) { New-Item -ItemType Directory $Work | Out-Null }
$DefaultN = 400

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

function Say($s, $c) { if ($c) { Write-Host $s -ForegroundColor $c } else { Write-Host $s } }
function Pad($s, $w) {
    $n = 0; foreach ($ch in "$s".ToCharArray()) { if ([int]$ch -gt 0x7f) { $n += 2 } else { $n++ } }
    if ($n -ge $w) { return "$s" } else { return "$s" + (' ' * ($w - $n)) }
}
function Hex8($v) { '{0:x8}' -f ([int64]$v -band $M32) }
function SExt16([int64]$v) { $v = $v -band 0xffff; if ($v -ge 0x8000) { $v - 0x10000 } else { $v } }

# ================================================================
# MARS（一律打开延迟分支 db）
# ================================================================
function Run-Mars($J, [string[]]$ArgList, [string]$MainClass) {
    $cp = @($J.Path, $J.LogDir, $Work, $Here) -join [IO.Path]::PathSeparator
    $m = if ($MainClass) { $MainClass } else { $J.Main }
    $o = & java -cp $cp $m @ArgList 2>&1 | ForEach-Object { "$_" }
    return , @($o)
}
# 看一个 jar 是不是 MARS、能不能加载 .class、能不能用 CoLog 出日志
function Get-MarsInfo([string]$Path) {
    $info = [pscustomobject]@{ Path = $Path; Name = (Split-Path $Path -Leaf); Main = 'Mars'; Cl = $false; Lg = $false; Ok = $false; IsMars = $false; Why = ''; LogDir = '' }
    try {
        Add-Type -AssemblyName System.IO.Compression.FileSystem
        $z = [IO.Compression.ZipFile]::OpenRead($Path)
        try {
            if (-not ($z.Entries | Where-Object { $_.FullName -eq 'mars/MarsLaunch.class' })) { return $info }
            $info.IsMars = $true
            $info.Cl = [bool]($z.Entries | Where-Object { $_.FullName -eq 'mars/mips/instructions/InstructionLoad.class' })
            $mf = $z.Entries | Where-Object { $_.FullName -eq 'META-INF/MANIFEST.MF' } | Select-Object -First 1
            if ($mf) {
                $sr = New-Object IO.StreamReader($mf.Open()); $txt = $sr.ReadToEnd(); $sr.Close()
                if ($txt -match '(?m)^Main-Class:\s*(\S+)') { $info.Main = $Matches[1] }
            }
        } finally { $z.Dispose() }
    } catch { return $info }
    Build-CoLog $info
    if (-not $info.LogDir) { return $info }
    $probe = Join-Path $Work 'probe_mars.asm'
    [IO.File]::WriteAllLines($probe, [string[]]@('ori $1, $0, 0x10', 'E: beq $0, $0, E', 'nop'))
    $o = Run-Mars $info @('nc', 'db', 'mc', 'CompactDataAtZero', '50', $probe) 'CoLog'
    $t = $o -join "`n"
    if ($t -match 'UnsupportedClassVersionError') { $info.Why = '这台电脑的 Java 版本太旧，跑不了它'; return $info }
    if ($o | Where-Object { $_ -like '@00003000:*' }) { $info.Lg = $true; $info.Ok = $true }
    else { $info.Why = '用 CoLog 跑不出日志' }
    return $info
}
function Select-Mars([bool]$NeedCl, [string]$My) {
    $cands = @()
    if ($My -and (Test-Path $My)) { $cands += (Resolve-Path $My).Path }
    if ($env:MARS_JAR -and (Test-Path $env:MARS_JAR)) { $cands += (Resolve-Path $env:MARS_JAR).Path }
    $cands += @(Get-ChildItem -File -ErrorAction SilentlyContinue (Join-Path $Here '*.jar') | ForEach-Object { $_.FullName })
    foreach ($d in @("$env:USERPROFILE\Desktop\MARS", "$env:USERPROFILE\Desktop", 'D:\MARS', 'C:\MARS', 'D:\')) {
        $cands += @(Get-ChildItem -File -ErrorAction SilentlyContinue "$d\*.jar" | Where-Object { $_.Name -match 'mars' } | ForEach-Object { $_.FullName })
    }
    $cands = @($cands | Select-Object -Unique)
    $all = @(@(foreach ($p in $cands) { Get-MarsInfo $p }) | Where-Object { $_.IsMars })
    if ($all.Count -eq 0) { Say '[MARS] 找不到 MARS：把 Mars.jar 放进这个文件夹' Red; return $null }
    $J = @($all | Where-Object { $_.Ok -and ($_.Cl -or -not $NeedCl) }) | Select-Object -First 1
    foreach ($i in $all) {
        $where = if ((Split-Path $i.Path -Parent) -eq $Here) { '本文件夹' } else { Split-Path $i.Path -Parent }
        if (-not $i.Ok) { Say ('   {0}（{1}）  用不了：{2}' -f $i.Name, $where, $i.Why) DarkYellow; continue }
        $mark = if ($J -and $i.Path -eq $J.Path) { '  <- 用这个' } else { '' }
        Say ('   {0}（{1}）  能加载 .class {2}{3}' -f $i.Name, $where, $(if ($i.Cl) { '√' } else { '×' }), $mark) Gray
    }
    if (-not $J) {
        if ($NeedCl) { Say '[MARS] 有 .class，但没有一个 MARS 能加载 .class：换一个能加载 .class 的 MARS 放进来' Red }
        else { Say '[MARS] 上面的 MARS 都用不了' Red }
    }
    return $J
}

# ================================================================
# .class：读模板和编码
# ================================================================
function Get-ClassStrings([string]$Path) {
    $b = [IO.File]::ReadAllBytes($Path)
    if ($b.Length -lt 10 -or $b[0] -ne 0xCA -or $b[1] -ne 0xFE) { return , @() }
    $n = $b[8] * 256 + $b[9]; $i = 10; $strs = @()
    for ($k = 1; $k -lt $n; $k++) {
        $tag = $b[$i]; $i++
        if ($tag -eq 1) { $len = $b[$i] * 256 + $b[$i + 1]; $i += 2; $strs += [Text.Encoding]::UTF8.GetString($b, $i, $len); $i += $len }
        elseif ($tag -eq 3 -or $tag -eq 4) { $i += 4 }
        elseif ($tag -eq 5 -or $tag -eq 6) { $i += 8; $k++ }
        elseif (@(7, 8, 16, 19, 20) -contains $tag) { $i += 2 }
        elseif (@(9, 10, 11, 12, 17, 18) -contains $tag) { $i += 4 }
        elseif ($tag -eq 15) { $i += 3 }
        else { return , $strs }
    }
    return , $strs
}
# 模板 "lwodd $t0, -100($t1)" -> 格式签名和每个立即数的取值范围
#   r = 寄存器  m = 偏移(寄存器)  l = 标签  i = 立即数
#   立即数范围按 MARS 的规矩：模板里写 0..31 -> 5 位(u5)，其他非负数 -> 16 位无符号(u16)，负数 -> 16 位有符号(s16)
function Get-LitKind([string]$s) {
    if ($s -match '^-') { return 's16' }
    $v = if ($s -match '^0x') { [Convert]::ToInt64($s.Substring(2), 16) } else { [int64]$s }
    if ($v -le 31) { return 'u5' }
    return 'u16'
}
function New-Instr([string]$Name, [string]$Sig, [string]$Kind, [string]$Tpl) {
    # Fld：第 k 个操作数（0 起）在机器码的哪个寄存器字段（'rs' / 'rt' / 'rd'），从 .class 的编码串里读出来
    return [pscustomobject]@{ Name = $Name; Sig = $Sig; Kind = $Kind; Tpl = $Tpl; Mask = 0L; Val = 0L; Rule = 'none'; RuleArg = 0; Class = ''; Fld = @{}; Link = -1; Align = 4; HL = $false }
}
function Parse-Template([string]$Tpl) {
    $p = $Tpl.Trim() -split '\s+', 2
    $ops = if ($p.Count -gt 1) { @($p[1] -split '\s*,\s*' | Where-Object { $_ }) } else { @() }
    $sig = ''; $kind = ''
    foreach ($o in $ops) {
        if ($o -match '^(-?(0x[0-9a-fA-F]+|\d+))?\(\$\w+\)$') { $sig += 'm'; $kind = if ($Matches[1]) { Get-LitKind $Matches[1] } else { 's16' } }
        elseif ($o -match '^\$') { $sig += 'r' }
        elseif ($o -match '^-?(0x[0-9a-fA-F]+|\d+)$') { $sig += 'i'; $kind = Get-LitKind $o }
        else { $sig += 'l' }
    }
    if (@('rrr', 'rr', 'r', 'rri', 'ri', 'rm', 'rrl', 'rl', 'l') -notcontains $sig) { return $null }
    return (New-Instr $p[0] $sig $kind $Tpl)
}
# 编码串 "110011 ttttt fffff ssss..." -> 固定位的 mask/val（0/1 是固定位）；f/s/t = 第 1/2/3 个操作数
function Set-Encoding($n, [string[]]$strs) {
    $e = $strs | Where-Object { ($_ -replace '\s', '') -match '^[01a-z]{32}$' -and $_ -match '[01]' } | Select-Object -First 1
    if (-not $e) { return }
    $e = $e -replace '\s', ''
    $m = 0L; $v = 0L
    for ($i = 0; $i -lt 32; $i++) {
        $c = $e[$i]; $bit = [int64]1 -shl (31 - $i)
        if ($c -eq '0') { $m = $m -bor $bit } elseif ($c -eq '1') { $m = $m -bor $bit; $v = $v -bor $bit }
    }
    $n.Mask = $m; $n.Val = $v
    # 寄存器操作数在模板里是第几个 token，就对应 f/s/t 里的第几个字母（rm 的偏移和基址：偏移在前）
    $letters = @()
    switch ($n.Sig) {
        'rm' { $letters = @('f', 't') }                      # op $t0, off($t1)：f = 第一个寄存器，s = 偏移，t = 基址
        default { $all = 'fst'; for ($k = 0; $k -lt $n.Sig.Length; $k++) { if ($n.Sig[$k] -eq 'r') { $letters += [string]$all[$k] } } }
    }
    $pos = @{ 'rs' = 6; 'rt' = 11; 'rd' = 16 }
    for ($k = 0; $k -lt $letters.Count; $k++) {
        foreach ($f in $pos.Keys) { if ($e.Substring($pos[$f], 5) -eq ($letters[$k] * 5)) { $n.Fld[$k] = $f } }
    }
}
# 手写格式（NEW_INSTR="slo:rrr bltal:rrl"），也认旧写法 R I IS I1 I1S M B B1 J RR R1 SH
function Parse-Manual([string]$tok) {
    $p = $tok -split ':'
    $map = @{ 'R' = 'rrr:'; 'I' = 'rri:u16'; 'IS' = 'rri:s16'; 'SH' = 'rri:u5'; 'I1' = 'ri:u16'; 'I1S' = 'ri:s16'; 'M' = 'rm:s16'; 'B' = 'rrl:'; 'B1' = 'rl:'; 'J' = 'l:'; 'RR' = 'rr:'; 'R1' = 'r:' }
    $f = $p[1]
    if ($map.ContainsKey($f.ToUpper())) { $f = $map[$f.ToUpper()] }
    $q = $f -split ':'
    $sig = $q[0].ToLower(); $kind = if ($q.Count -gt 1 -and $q[1]) { $q[1] } elseif ($sig -match 'i|m') { 's16' } else { '' }
    return (New-Instr $p[0] $sig $kind "(手写 $tok)")
}

# ================================================================
# 数据
# ================================================================
$Special32 = @(0L, 1L, 0xffffffffL, 0x7fffffffL, 0x80000000L, 0xffffL, 0xffff0000L, 0x8000L, 0x7fffL, 31L, 32L, 33L, 2L, 0xfffffffeL, 0x55555555L, 0xaaaaaaaaL)
$ImmSets = @{
    'u5'  = @(0, 1, 2, 15, 16, 30, 31)
    'u16' = @(0, 1, 0x7fff, 0x8000, 0xffff, 0xfffe, 0x00ff, 0xff00)
    's16' = @(0, 1, -1, 2, -2, 0x7fff, -32768, 0x7ffe, -32767)
}
function Fmt-Imm([int64]$v, [string]$kind) { if ($kind -eq 'u16') { '0x{0:x}' -f $v } else { "$v" } }

# ================================================================
# 随机程序生成：围绕新指令出专项块，并且专门制造冒险
# ================================================================
# 课下指令用官方 P6 的 28 条：add sub and or slt sltu lui addi andi ori lb lh lw sb sh sw
#   mult multu div divu mfhi mflo mthi mtlo beq bne jal jr（外加 nop）；add / sub / addi 保证不溢出，除数不为 0。
# 寄存器：$1..$25 随便用；$26 $27 循环计数，$29 常数 1，$30 标记/临时，$31 链接
# 每条输出行都是一条真实指令（不用伪指令），所以第 k 条指令的地址 = 0x3000 + 4k；
# 需要标签地址当数据时写成 %HI(标签) / %LO(标签)，最后一起换成数。
# 每条跳转后面都跟一条延迟槽指令（不是跳转），多数是"看得见"的写入：延迟槽该不该执行，日志里看得出来。
function New-TestAsm([int]$Seed, [int]$Total, $News) {
    $rng = New-Object System.Random $Seed
    $script:G = [pscustomobject]@{ Out = (New-Object System.Collections.Generic.List[string]); Lab = 0; Count = 0; NewAt = @{}; Mark = 0 }
    function Emit([string]$s) { $script:G.Out.Add($s); $script:G.Count++ }
    function EmitNew([string]$s) { $script:G.NewAt[$script:G.Count] = ($s -split '\s')[0]; Emit $s }
    function PutLabel([string]$l) { $script:G.Out.Add("${l}:") }
    function NewLabel([string]$p) { $script:G.Lab++; return "$p$($script:G.Lab)" }
    function R1 { $rng.Next(1, 26) }
    function Pick($arr) { $arr[$rng.Next($arr.Count)] }
    function MemAddr { 4 * $rng.Next(16, 3060) }
    function Val32 {
        switch ($rng.Next(10)) {
            { $_ -lt 5 } { return [int64](Pick $Special32) }
            5 { return [int64]$rng.Next(1, 64) }
            6 { return ([int64]$rng.Next(0x8000, 0x10000) -shl 16) -bor $rng.Next(65536) }   # 负数
            default { return (([int64]$rng.Next(65536) -shl 16) -bor $rng.Next(65536)) }
        }
    }
    function Li([int]$r, [int64]$v) {
        if ($r -eq 0) { return }
        $v = $v -band $M32
        Emit ('lui ${0}, 0x{1:x4}' -f $r, ($v -shr 16))
        Emit ('ori ${0}, ${0}, 0x{1:x4}' -f $r, ($v -band 0xffff))
    }
    function LiLabel([int]$r, [string]$l) {
        Emit ('lui ${0}, %HI({1})' -f $r, $l)
        Emit ('ori ${0}, ${0}, %LO({1})' -f $r, $l)
    }
    function Marker { $script:G.Mark++; Emit ('ori $30, $0, {0}' -f (0x100 + $script:G.Mark % 0xfe00)) }
    # 延迟槽：看得见的写入（写 $30 / 写内存），偶尔 nop；从不放跳转
    function Slot {
        switch ($rng.Next(6)) { 0 { Emit 'nop' } 1 { Emit ('sw $30, {0}($0)' -f (MemAddr)) } default { Marker } }
    }
    # 链接类跳转的延迟槽：有时在延迟槽里就读它可能写的寄存器（$31，或者链接到 rt / rd 时的那个）
    # 链接写到哪：gen 前在 MARS 里探测出来（$n.Link），多数时候就读它，偶尔读别的
    function LinkReg($n, $regs) {
        $cand = @(31) + @($regs | Where-Object { $_ -ne 0 })
        if ($n -and $n.Link -ge 0 -and $rng.Next(5) -ne 0) {
            $r = if ($n.Link -ge 100) { $n.Link - 100 } elseif ($n.Link -lt $regs.Count) { $regs[$n.Link] } else { 31 }
            if ($r -ne 0) { return $r }
        }
        return (Pick $cand)
    }
    function LinkSlot($regs, $n) {
        if ($rng.Next(3) -eq 0) { Emit ('ori $30, ${0}, 0' -f (LinkReg $n $regs)) } else { Slot }
    }
    # 跳转类新指令之后读"它写的寄存器"（链接目的不一定是 $31）
    function AfterLink($regs, $n) { After (LinkReg $n $regs) }
    # 给寄存器装数：多数用 lui+ori（前一条是计算类），也用 lw（前一条是 load，结果出得晚）
    function SetReg([int]$r, [int64]$v, $avoid) {
        if ($r -eq 0) { return }
        if ($rng.Next(3) -eq 0) {
            do { $a = MemAddr } while ($avoid -contains $a)
            Li 30 $v
            Emit ('sw $30, {0}($0)' -f $a)
            Emit ('lw ${0}, {1}($0)' -f $r, $a)
        } else { Li $r $v }
    }
    # 新指令和"刚写它操作数的那条"之间隔 0/1/2 条无关指令：距离不同，该转发还是该暂停就不同
    function Gap { $g = Pick @(0, 0, 0, 1, 1, 2); for ($i = 0; $i -lt $g; $i++) { Marker } }
    # 新指令后面隔 0/1/2 条，放一条读它结果的指令：D 级就用（beq）、E 级用（add / ori）、M 级才用（sw 存的数）
    # 读的寄存器多数是新指令的第一个操作数，也读它的"邻居"（编号最低位取反）和 $31：目的寄存器不固定的指令写错了地方时能看出来
    function After([int]$d) {
        if ($rng.Next(4) -eq 0) { return }
        $r = $d
        switch ($rng.Next(10)) { 0 { $r = $d -bxor 1 } 1 { $r = 31 } }
        if ($r -eq 0) { return }
        $g = Pick @(0, 0, 1, 2); for ($i = 0; $i -lt $g; $i++) { Marker }
        switch ($rng.Next(7)) {
            5 { $l = NewLabel 'U'; Emit ('bne ${0}, $29, {1}' -f $r, $l); Slot; Marker; PutLabel $l }
            6 { Emit ('mthi ${0}' -f $r); Emit 'mfhi $30' }
            0 { $l = NewLabel 'U'; Emit ('beq ${0}, $0, {1}' -f $r, $l); Slot; Marker; PutLabel $l }
            1 { $l = NewLabel 'U'; Emit ('beq $0, ${0}, {1}' -f $r, $l); Slot; Marker; PutLabel $l }
            2 { Emit ('sw ${0}, {1}($0)' -f $r, (MemAddr)) }
            3 { Emit ('ori $30, ${0}, 0x{1:x4}' -f $r, $rng.Next(65536)) }
            4 { Emit ('add $30, ${0}, $0' -f $r) }
        }
    }
    function ImmFor($n) {
        $k = if ($n.Kind) { $n.Kind } else { 's16' }
        if ($rng.Next(3) -eq 0) {
            switch ($k) { 'u5' { return [int64]$rng.Next(32) } 'u16' { return [int64]$rng.Next(65536) } default { return [int64]($rng.Next(65536) - 32768) } }
        }
        return [int64](Pick $ImmSets[$k])
    }
    # 寄存器关系：多数互不相同，也专门出 相同 / 写$0 / 读$0
    function Regs([int]$cnt) {
        $r = @(); for ($i = 0; $i -lt $cnt; $i++) { do { $x = R1 } while ($r -contains $x); $r += $x }
        $c = $rng.Next(12)
        if ($cnt -ge 2) {
            if ($c -eq 0) { $r[1] = $r[0] }                              # 目的 = 源1
            elseif ($c -eq 1 -and $cnt -ge 3) { $r[2] = $r[0] }          # 目的 = 源2
            elseif ($c -eq 2 -and $cnt -ge 3) { $r[2] = $r[1] }          # 源1 = 源2
            elseif ($c -eq 3) { $r[0] = 0 }                              # 写 $0
            elseif ($c -eq 4) { $r[$cnt - 1] = 0 }                       # 读 $0
            elseif ($c -eq 5 -and $cnt -ge 3) { $r[1] = $r[0]; $r[2] = $r[0] }
        } elseif ($cnt -eq 1 -and $c -eq 3) { $r[0] = 0 }
        return , $r
    }
    function Text($n, $regs, $imm, [string]$lab) {
        $k = $n.Kind
        switch ($n.Sig) {
            'rrr' { return ('{0} ${1}, ${2}, ${3}' -f $n.Name, $regs[0], $regs[1], $regs[2]) }
            'rr'  { return ('{0} ${1}, ${2}' -f $n.Name, $regs[0], $regs[1]) }
            'r'   { return ('{0} ${1}' -f $n.Name, $regs[0]) }
            'rri' { return ('{0} ${1}, ${2}, {3}' -f $n.Name, $regs[0], $regs[1], (Fmt-Imm $imm $k)) }
            'ri'  { return ('{0} ${1}, {2}' -f $n.Name, $regs[0], (Fmt-Imm $imm $k)) }
            'rm'  { return ('{0} ${1}, {2}(${3})' -f $n.Name, $regs[0], (Fmt-Imm $imm $k), $regs[1]) }
            'rrl' { return ('{0} ${1}, ${2}, {3}' -f $n.Name, $regs[0], $regs[1], $lab) }
            'rl'  { return ('{0} ${1}, {2}' -f $n.Name, $regs[0], $lab) }
            'l'   { return ('{0} {1}' -f $n.Name, $lab) }
        }
    }
    function RegCount($n) { switch ($n.Sig) { 'rrr' { 3 } 'rr' { 2 } 'r' { 1 } 'rri' { 2 } 'ri' { 1 } 'rm' { 2 } 'rrl' { 2 } 'rl' { 1 } default { 0 } } }
    # 把一条不跳转的新指令放出来：多数直接放，有时放进 beq 的延迟槽（跳 / 不跳都出）
    function Place($n, [string]$text) {
        if ($rng.Next(7) -eq 0) {
            $l = NewLabel 'S'
            if ($rng.Next(2) -eq 0) { Emit ('beq $0, $0, {0}' -f $l) } else { Emit ('beq $29, $0, {0}' -f $l) }
            EmitNew $text
            Marker
            PutLabel $l
        } else { EmitNew $text }
    }

    # ---- 计算类 / 立即数类（不跳转）----
    function Block-Calc($n) {
        $regs = Regs (RegCount $n)
        foreach ($r in ($regs | Select-Object -Unique)) { SetReg $r (Val32) @() }
        Gap
        $imm = ImmFor $n
        Place $n (Text $n $regs $imm '')
        if ($n.HL) {                                            # 写 HI/LO 的新指令：隔 0~3 条读 HI、LO，不然结果看不见
            $g = Pick @(0, 0, 1, 2, 3); for ($i = 0; $i -lt $g; $i++) { Marker }
            $r = R1; Emit ('mfhi ${0}' -f $r); $r2 = R1; Emit ('mflo ${0}' -f $r2); After $r2
            return
        }
        if ($rng.Next(4) -eq 0) {                               # 紧接着再来一条，读上一条的结果
            $r2 = @($regs); if ($r2.Count -ge 2) { $r2[1] = $regs[0] }
            EmitNew (Text $n $r2 (ImmFor $n) '')
        }
        if ($regs.Count) { After $regs[0] }
    }
    # ---- 访存类：先把目标地址和"算错时会读到的地址"写成互不相同的值 ----
    # 目标地址里的字专门挑：0、1、-1、最大正数、最小负数、奇数/偶数…（读出的数决定写谁 / 写不写的指令靠它覆盖各种情况）
    function Block-Mem($n) {
        $k = if ($n.Kind) { $n.Kind } else { 's16' }
        $offs = switch ($k) { 'u5' { @(0, 4, 8, 16, 28) } 'u16' { @(0, 4, 16, 0x100, 0x7ffc, 0x1000) } default { @(0, 4, -4, 16, -16, 0x100, -0x100, 0x7ffc, -0x8000, 0x1000, -0x1000) } }
        $off = [int64](Pick $offs)
        $A = switch ($rng.Next(6)) { 0 { 0L } 1 { 0x2ff8L } 2 { 4L } default { 4L * $rng.Next(8, 3060) } }
        # 字节 / 半字类新指令（gen 时在 MARS 里探测过能接受的对齐）：地址低两位也随机
        $j = 0L; if ($n.Align -lt 4 -and $rng.Next(3) -ne 0) { $j = [int64]($n.Align * $rng.Next([int](4 / $n.Align))) }
        $base = ($A + $j - $off) -band $M32
        $regs = Regs 2
        if ($regs[1] -eq 0 -or $rng.Next(5) -eq 0) {                    # 基址用 $0：偏移就是地址
            $regs[1] = 0; $off = $A + $j
            if ($k -eq 'u5' -and $off -gt 31) { $A = 4L * $rng.Next(7); $off = $A + $j }
            $base = 0L
        }
        # 预先写入：目标、目标±4、忽略偏移(base)、偏移取反、零扩展别名
        $cands = @(@($A, ($A - 4), ($A + 4), $base, (($A - 2 * $off) -band $M32), (($base + ($off -band 0xffff)) -band $M32)) |
            Where-Object { $_ -ge 0 -and $_ -le 0x2ffc -and ($_ % 4) -eq 0 } | Select-Object -Unique)
        if ($cands.Count -gt 3) { $cands = @($A) + @($cands | Where-Object { $_ -ne $A } | Sort-Object { $rng.Next() } | Select-Object -First 2) }   # 每次只写目标和另外两个，程序别太长
        foreach ($c in $cands) {
            if ($c -eq $A) { Li 30 (Val32) }
            else { Li 30 ((([int64]$rng.Next(1, 0x8000) -shl 16) -bor $rng.Next(1, 65536)) -bor 0x00010001) }
            Emit ('sw $30, {0}($0)' -f $c)
        }
        if ($regs[0] -ne $regs[1]) { Li $regs[0] (Val32) }
        if ($regs[1] -ne 0) { SetReg $regs[1] $base $cands }
        Gap
        Place $n (Text $n $regs $off '')
        After $regs[0]
    }
    # ---- 分支类：跳 / 不跳成对出，向前跳 0/1/多条，也向后跳（计数器保证只回跳一次）----
    function Pair-Vals {
        $a = Val32
        switch ($rng.Next(13)) {
            { $_ -le 2 } { return @($a, $a) }                                # 相等（不同寄存器）
            3 { return @(0L, 0L) }
            4 { return @($a, ($a -bxor 1)) }                                 # 只差最低位
            5 { return @($a, ($a -bxor 0x80000000L)) }                       # 只差符号位
            6 { return @($a, ($a -bxor 0x8000)) }
            7 { return @($a, ($a -bxor 0x10000)) }
            8 { return @(0x7fffffffL, 0x80000000L) }                         # 有符号 / 无符号大小相反
            9 { return @(0x80000000L, 0x7fffffffL) }
            10 { return @($a, (($a + 1) -band $M32)) }
            default { return @($a, (Val32)) }
        }
    }
    function Branch-Setup($n) {
        $regs = Regs (RegCount $n)
        if ($rng.Next(3) -eq 0) { Li 31 (Val32) }                          # 链接类：看 $31 有没有被改
        if ($regs.Count -ge 2) {
            $pv = Pair-Vals; if ($rng.Next(2) -eq 0) { $pv = @($pv[1], $pv[0]) }
            if ($regs[0] -ne 0) { SetReg $regs[0] $pv[0] @() }
            if ($regs[1] -ne $regs[0] -and $regs[1] -ne 0) { SetReg $regs[1] $pv[1] @() }
        } elseif ($regs.Count -eq 1) {
            SetReg $regs[0] ([int64](Pick @(0L, 1L, 0xffffffffL, 0x80000000L, 0x7fffffffL, (Val32), (Val32)))) @()
        }
        Gap
        return , $regs
    }
    function Block-Branch($n) {
        if ($rng.Next(4) -eq 0) {
            # 向后跳：第一次可能跳回 Lb，第二次经过时由计数器直接出去
            $lb = NewLabel 'Lb'; $lx = NewLabel 'Lx'
            Emit 'ori $26, $0, 0'; Emit 'ori $27, $0, 2'; Emit 'ori $29, $0, 1'
            PutLabel $lb
            Emit 'add $26, $26, $29'
            Marker
            Emit ('beq $26, $27, {0}' -f $lx)
            Slot
            $regs = Branch-Setup $n
            EmitNew (Text $n $regs 0 $lb)
            LinkSlot $regs $n
            PutLabel $lx
        } else {
            $regs = Branch-Setup $n
            $lx = NewLabel 'F'
            EmitNew (Text $n $regs 0 $lx)
            LinkSlot $regs $n
            $skip = Pick @(0, 1, 1, 2, 3, 6)
            for ($i = 0; $i -lt $skip; $i++) { if ($rng.Next(3) -eq 0) { Emit ('sw $30, {0}($0)' -f (MemAddr)) } else { Marker } }
            PutLabel $lx
        }
        if ($rng.Next(4) -ne 0) { AfterLink $regs $n }                          # 跳转之后读它可能写的寄存器
    }
    # ---- 会按数据跳转的非标签指令（探测出了跳转规则）：让目标一定落在后面的标签上 ----
    function Block-DataJump($n) {
        $cnt = RegCount $n
        $regs = Regs $cnt
        for ($i = 0; $i -lt $regs.Count; $i++) { if ($regs[$i] -eq 0 -and $n.Rule -like 'reg*' -and $i -eq $n.RuleArg) { $regs[$i] = R1 } }
        if ($n.Rule -like 'pcrel*' -and $n.Kind -ne 'u5' -and $rng.Next(5) -lt 2) {
            # 向后跳：立即数是负数（测符号扩展）；第二次经过时计数器直接出去，不会死循环
            $lb = NewLabel 'Lb'; $lx = NewLabel 'Lx'
            Emit 'ori $26, $0, 0'; Emit 'ori $27, $0, 2'; Emit 'ori $29, $0, 1'
            PutLabel $lb
            $start = $script:G.Count
            Emit 'add $26, $26, $29'
            Marker
            Emit ('beq $26, $27, {0}' -f $lx)
            Slot
            foreach ($r in ($regs | Select-Object -Unique)) { if ($r -ne 0) { Li $r (Val32) } }
            $dist = $script:G.Count - $start + 1                       # 新指令到 Lb 隔几条（含自己）
            $imm = if ($n.Rule -eq 'pcrel4') { [int64](-$dist) } else { [int64](-4 * $dist) }
            if ($n.Kind -eq 'u16') { $imm = $imm -band 0xffff }
            EmitNew (Text $n $regs $imm '')
            LinkSlot $regs $n
            PutLabel $lx
            if ($rng.Next(4) -ne 0) { AfterLink $regs $n }
            return
        }
        $pad = Pick @(0, 1, 2, 3)
        $lx = NewLabel 'D'
        $imm = ImmFor $n
        $xl = $null
        switch ($n.Rule) {                                             # 目标从延迟槽的地址（PC+4）算起，中间还隔着延迟槽这一条
            'pcrel4' { $imm = [int64]($pad + 1) }
            'pcrel1' { $imm = [int64](4 * ($pad + 1)) }
            'reg'    { }
            'regimm' { $j = $rng.Next(0, $pad + 1); $imm = [int64](4 * $j); $xl = @($lx, $j) }
        }
        foreach ($r in ($regs | Select-Object -Unique)) { if ($r -ne 0) { Li $r (Val32) } }
        if ($n.Rule -eq 'reg') { LiLabel $regs[$n.RuleArg] $lx }
        if ($n.Rule -eq 'regimm') { LiLabel $regs[$n.RuleArg] ("{0}_{1}" -f $lx, $xl[1]) }
        EmitNew (Text $n $regs $imm '')
        Slot
        for ($i = 0; $i -lt $pad; $i++) {
            if ($n.Rule -eq 'regimm' -and ($pad - $i) -eq $xl[1]) { PutLabel ("{0}_{1}" -f $lx, $xl[1]) }
            Marker
        }
        if ($n.Rule -eq 'regimm' -and $xl[1] -eq 0) { PutLabel ("{0}_0" -f $lx) }
        PutLabel $lx
        if ($rng.Next(4) -ne 0) { AfterLink $regs $n }
    }
    function Block-New($n) {
        if ($n.Rule -ne 'none' -and $n.Rule -ne 'unknown') { Block-DataJump $n; return }
        switch ($n.Sig) {
            'rm' { Block-Mem $n }
            { $_ -in 'rrl', 'rl', 'l' } { Block-Branch $n }
            default { Block-Calc $n }
        }
    }
    # ---- 课下指令（少量，打底；jal / jr 也带上延迟槽和冒险；P6 的字节访存、乘除、bne 也在这里）----
    function SmallVal { return [int64]$rng.Next(0x40000000) }
    function Block-Old {
        switch ($rng.Next(15)) {
            0 { $a = R1; $b = R1; Li $a (SmallVal); Li $b (SmallVal); Emit ('add ${0}, ${1}, ${2}' -f (R1), $a, $b) }
            1 { $a = R1; $b = R1; Li $a (SmallVal); Li $b (SmallVal); Emit ('sub ${0}, ${1}, ${2}' -f (R1), $a, $b) }
            2 { Emit ('{0} ${1}, ${2}, ${3}' -f (Pick @('and', 'or', 'slt', 'sltu')), (R1), (R1), (R1)) }
            3 { $a = R1; Li $a (SmallVal); $r = R1; Emit ('addi ${0}, ${1}, {2}' -f $r, $a, ($rng.Next(65536) - 32768)); After $r }
            4 { $r = R1; Emit ('{0} ${1}, ${2}, 0x{3:x4}' -f (Pick @('ori', 'andi')), $r, (R1), $rng.Next(65536)); After $r }
            5 { Emit ('sw ${0}, {1}($0)' -f (R1), (4 * $rng.Next(3072))) }
            6 { $r = R1; Emit ('lw ${0}, {1}($0)' -f $r, (4 * $rng.Next(3072))); After $r }
            7 {                                                       # 字节 / 半字：写一个字的某几个字节，再用别的宽度读回来
                $A = 4 * $rng.Next(3071); $op = Pick @('sb', 'sh')      # 不碰 0x2ffc 那个字：MARS 认为字节地址 0x2fff 越界
                $j = if ($op -eq 'sb') { $rng.Next(4) } else { 2 * $rng.Next(2) }
                $v = R1; Li $v (Val32); Emit ('{0} ${1}, {2}($0)' -f $op, $v, ($A + $j))
                $r = R1; $lop = Pick @('lb', 'lh', 'lw')
                $k = switch ($lop) { 'lb' { $rng.Next(4) } 'lh' { 2 * $rng.Next(2) } default { 0 } }
                Emit ('{0} ${1}, {2}($0)' -f $lop, $r, ($A + $k)); After $r
            }
            8 {                                                       # 基址来自寄存器的字节访存（基址刚被写）
                $b = R1; $A = 4 * $rng.Next(16, 3060); $j = $rng.Next(4)
                Li $b ($A - 8); Gap
                if ($rng.Next(2) -eq 0) { Emit ('sb ${0}, {1}(${2})' -f (R1), (8 + $j), $b) }
                else { $r = R1; Emit ('lb ${0}, {1}(${2})' -f $r, (8 + $j), $b); After $r }
            }
            9 {                                                       # 乘除：隔 0~3 条再读 HI / LO（测 busy / start 两种暂停）
                $a = R1; $b = R1; while ($b -eq $a) { $b = R1 }
                Li $a (Val32); $vb = Val32; if ($vb -eq 0) { $vb = 7 }; Li $b $vb
                Emit ('{0} ${1}, ${2}' -f (Pick @('mult', 'multu', 'div', 'divu')), $a, $b)
                $g = Pick @(0, 0, 1, 2, 3); for ($i = 0; $i -lt $g; $i++) { Marker }
                $r = R1; Emit ('mfhi ${0}' -f $r); $r2 = R1; Emit ('mflo ${0}' -f $r2); After $r2
            }
            10 { $a = R1; Emit ('{0} ${1}' -f (Pick @('mthi', 'mtlo')), $a); $r = R1; Emit ('{0} ${1}' -f (Pick @('mfhi', 'mflo')), $r); After $r }
            11 { $l = NewLabel 'Q'; Emit ('{0} ${1}, ${2}, {3}' -f (Pick @('beq', 'bne')), (R1), (R1), $l); Slot; Marker; PutLabel $l }
            12 { $l = NewLabel 'J'; Emit ('jal {0}' -f $l); LinkSlot @() $null; Marker; PutLabel $l; After 31 }
            13 { $l = NewLabel 'K'; $r = R1; LiLabel $r $l; Gap; Emit ('jr ${0}' -f $r); Slot; Marker; PutLabel $l }
            14 { $r = R1; Emit ('lui ${0}, 0x{1:x4}' -f $r, $rng.Next(65536)); After $r }
        }
    }

    Emit 'ori $29, $0, 1'
    $quota = [Math]::Max(10, $Total - 2)
    while ($script:G.Count -lt $quota) {
        if ($News.Count -gt 0 -and $rng.Next(100) -lt 85) { Block-New (Pick $News) } else { Block-Old }
    }
    PutLabel 'END'
    Emit 'beq $0, $0, END'
    Emit 'nop'
    # 解析 %HI/%LO
    $addr = @{}; $pc = 0x3000
    foreach ($s in $script:G.Out) { if ($s -match '^(\w+):$') { $addr[$Matches[1]] = $pc } else { $pc += 4 } }
    $lines = foreach ($s in $script:G.Out) {
        if ($s -match '%HI\((\w+)\)') { $s -replace '%HI\(\w+\)', ('0x{0:x4}' -f ($addr[$Matches[1]] -shr 16)) }
        elseif ($s -match '%LO\((\w+)\)') { $s -replace '%LO\(\w+\)', ('0x{0:x4}' -f ($addr[$Matches[1]] -band 0xffff)) }
        else { $s }
    }
    return [pscustomobject]@{ Lines = @('.text') + @($lines); NewAt = $script:G.NewAt; Count = $script:G.Count }
}

# ================================================================
# 执行轨迹：每条执行过的指令 = 一步（取指地址、写了哪个寄存器、有没有写内存）
# ================================================================
function Get-Trace($o) {
    $t = [pscustomobject]@{ Fetch = (New-Object System.Collections.Generic.List[int64]); Log = (New-Object System.Collections.Generic.List[string])
        WReg = (New-Object System.Collections.Generic.List[int]); WMem = (New-Object System.Collections.Generic.List[bool])
        WHL = (New-Object System.Collections.Generic.List[bool]); Halt = $false; Err = @() }
    foreach ($line in $o) {
        if ($line -match '^#([0-9a-f]{8})$') { $t.Fetch.Add([Convert]::ToInt64($Matches[1], 16)); $t.WReg.Add(0); $t.WMem.Add($false); $t.WHL.Add($false) }
        elseif ($line -eq '#hl') { if ($t.WHL.Count) { $t.WHL[$t.WHL.Count - 1] = $true } }
        elseif ($line -like '#halt*') { $t.Halt = $true }
        elseif ($line -like '@*') {
            $t.Log.Add($line)
            $k = $t.WReg.Count - 1
            if ($k -ge 0) {
                if ($line -match ': \$\s*(\d+) <=') { $t.WReg[$k] = [int]$Matches[1] }
                elseif ($line -match ': \*') { $t.WMem[$k] = $true }
            }
        }
        elseif ($line -match 'rror|xception|invalid') { $t.Err += $line.Trim() }
    }
    return $t
}

# ================================================================
# 探测：带标签的新指令会不会写寄存器、写的是第几个操作数（$n.Link = 操作数下标 0/1，或 31 等固定编号；-1 = 不写）
# 生成程序时就重点读它，链接到 rt / rd 的题才测得到"链接值马上被读"
# ================================================================
function Probe-Link($J, $n, [string[]]$ClArgs) {
    $rng = New-Object System.Random 4321
    $cnt = if ($n.Sig -eq 'rrl') { 2 } else { 1 }
    $lines = @('.text'); $pcs = @{}; $pc = 0x3000
    for ($c = 0; $c -lt 24; $c++) {
        $vals = @(); for ($i = 0; $i -lt $cnt; $i++) {
            $v = switch ($rng.Next(4)) { 0 { [int64]$Special32[$rng.Next($Special32.Count)] } 1 { 0L } default { ([int64]$rng.Next(65536) -shl 16) -bor $rng.Next(65536) } }
            if ($i -eq 1 -and $rng.Next(3) -eq 0) { $v = $vals[0] }
            $vals += $v
        }
        for ($i = 0; $i -lt $cnt; $i++) {
            $lines += ('lui ${0}, 0x{1:x4}' -f ($i + 1), ($vals[$i] -shr 16)); $lines += ('ori ${0}, ${0}, 0x{1:x4}' -f ($i + 1), ($vals[$i] -band 0xffff)); $pc += 8
        }
        $pcs[[int64]$pc] = 1
        $lines += $(if ($cnt -eq 2) { '{0} $1, $2, P{1}' -f $n.Name, $c } else { '{0} $1, P{1}' -f $n.Name, $c })
        $lines += 'nop'; $lines += ('P{0}:' -f $c); $lines += 'nop'; $pc += 12
    }
    $lines += 'E: beq $0, $0, E'; $lines += 'nop'
    $asm = Join-Path $Work 'probe_link.asm'
    [IO.File]::WriteAllLines($asm, [string[]]$lines)
    $t = Get-Trace (Run-Mars $J (@('nc', 'db', 'mc', 'CompactDataAtZero', '5000') + $ClArgs + @($asm)) 'CoLog')
    foreach ($line in $t.Log) {
        if ($line -match '^@([0-9a-f]{8}): \$\s*(\d+) <=' -and $pcs.ContainsKey([Convert]::ToInt64($Matches[1], 16))) {
            $r = [int]$Matches[2]
            $n.Link = if ($r -ge 1 -and $r -le $cnt) { $r - 1 } else { 100 + $r }      # 100+编号 = 固定寄存器
            return
        }
    }
}

# ================================================================
# 探测：不带标签的新指令会不会按数据跳转？跳到哪？（有延迟槽：跳转发生在下一条之后）
# ================================================================
function Probe-Instr($J, $n, [string[]]$ClArgs) {
    if (@('rrl', 'rl') -contains $n.Sig) { Probe-Link $J $n $ClArgs; return }
    if ($n.Sig -eq 'l') { return }
    $cnt = switch ($n.Sig) { 'rrr' { 3 } 'rr' { 2 } 'r' { 1 } 'rri' { 2 } 'ri' { 1 } 'rm' { 2 } }
    $runs = 0; $full = 0
    for ($s = 1; $s -le 5 -and $full -lt 2; $s++) {
        $rng = New-Object System.Random (777 * $s)
        $lines = @('.text'); $cases = @(); $pc = 0x3000
        for ($c = 0; $c -lt 12; $c++) {
            $vals = @(); $regs = @(1, 2, 3)[0..($cnt - 1)]
            foreach ($r in $regs) {
                $v = if ($rng.Next(2) -eq 0) { [int64]$Special32[$rng.Next($Special32.Count)] } else { ([int64]$rng.Next(65536) -shl 16) -bor $rng.Next(65536) }
                $vals += $v
            }
            $k = if ($n.Kind) { $n.Kind } else { 's16' }
            $imm = [int64]$ImmSets[$k][$rng.Next($ImmSets[$k].Count)]
            if ($n.Sig -eq 'rm') { $imm = [int64](@(0, 4, 8, 16)[$rng.Next(4)]); $vals[1] = 4L * $rng.Next(16, 2000) }
            for ($i = 0; $i -lt $cnt; $i++) {
                $lines += ('lui ${0}, 0x{1:x4}' -f $regs[$i], ($vals[$i] -shr 16)); $lines += ('ori ${0}, ${0}, 0x{1:x4}' -f $regs[$i], ($vals[$i] -band 0xffff)); $pc += 8
            }
            $txt = switch ($n.Sig) {
                'rrr' { '{0} $1, $2, $3' -f $n.Name } 'rr' { '{0} $1, $2' -f $n.Name } 'r' { '{0} $1' -f $n.Name }
                'rri' { '{0} $1, $2, {1}' -f $n.Name, (Fmt-Imm $imm $k) } 'ri' { '{0} $1, {1}' -f $n.Name, (Fmt-Imm $imm $k) }
                'rm' { '{0} $1, {1}($2)' -f $n.Name, (Fmt-Imm $imm $k) }
            }
            $cases += [pscustomobject]@{ Pc = $pc; Vals = $vals; Imm = $imm }
            $lines += $txt; $lines += 'nop'; $lines += 'nop'; $pc += 12
        }
        $lines += 'E: beq $0, $0, E'; $lines += 'nop'
        $asm = Join-Path $Work 'probe.asm'
        [IO.File]::WriteAllLines($asm, [string[]]$lines)
        $t = Get-Trace (Run-Mars $J (@('nc', 'db', 'mc', 'CompactDataAtZero', '5000') + $ClArgs + @($asm)) 'CoLog')
        $runs++
        $f = @($t.Fetch)
        # 跳到非法地址时 MARS 不会再取指，直接报 "invalid program counter value: 0x…"：把这个地址补成"下一次取指"
        $bad = $t.Err | Where-Object { $_ -match 'invalid program counter value:\s*0x([0-9a-fA-F]+)' } | Select-Object -First 1
        if ($bad -and -not $t.Halt) { [void]($bad -match '0x([0-9a-fA-F]+)\s*$'); $f += [Convert]::ToInt64($Matches[1], 16) }
        for ($i = 0; $i -lt $f.Count - 1; $i++) {
            $cs = $cases | Where-Object { $_.Pc -eq $f[$i] } | Select-Object -First 1
            if (-not $cs) { continue }
            $p = $f[$i]; $n1 = $f[$i + 1]
            if ($n1 -eq $p + 4) {                                   # 先执行了延迟槽
                if ($i + 2 -ge $f.Count -or $f[$i + 2] -eq $p + 8) { continue }
                $q = $f[$i + 2]
            } elseif ($n1 -eq $p + 8) { continue }                  # 作废了延迟槽，没跳
            else { $q = $n1 }
            $si = SExt16 $cs.Imm
            if ($q -eq (($p + 4 + 4 * $si) -band $M32)) { $n.Rule = 'pcrel4'; return }
            if ($q -eq (($p + 4 + $si) -band $M32)) { $n.Rule = 'pcrel1'; return }
            for ($r = 0; $r -lt $cnt; $r++) {
                if ($q -eq ($cs.Vals[$r] -band $M32)) { $n.Rule = 'reg'; $n.RuleArg = $r; return }
                if ($q -eq (($cs.Vals[$r] + $si) -band $M32)) { $n.Rule = 'regimm'; $n.RuleArg = $r; return }
            }
            $n.Rule = 'unknown'; return
        }
        if ($t.Halt) { $full++ }
        for ($i = 0; $i -lt $f.Count -and $i -lt $t.WHL.Count; $i++) { if ($t.WHL[$i] -and ($cases | Where-Object { $_.Pc -eq $f[$i] })) { $n.HL = $true } }
    }
    if ($n.Sig -eq 'rm' -and $n.Rule -eq 'none') { Probe-Align $J $n $ClArgs }
}
# 访存类新指令：基址 + 偏移不是 4 的倍数时 MARS 报不报错（报错 = 要按字对齐）
function Probe-Align($J, $n, [string[]]$ClArgs) {
    foreach ($a in @(1, 2)) {
        $lines = @('.text', 'lui $1, 0x1234', 'ori $1, $1, 0x5678', 'sw $1, 0x100($0)', 'sw $1, 0x104($0)', ('ori $2, $0, 0x{0:x}' -f (0x100 + $a)),
                   ('{0} $3, 0($2)' -f $n.Name), 'nop', 'E: beq $0, $0, E', 'nop')
        $asm = Join-Path $Work 'probe_align.asm'
        [IO.File]::WriteAllLines($asm, [string[]]$lines)
        $t = Get-Trace (Run-Mars $J (@('nc', 'db', 'mc', 'CompactDataAtZero', '200') + $ClArgs + @($asm)) 'CoLog')
        if ($t.Halt -and -not $t.Err) { $n.Align = $a; return }
    }
}

# ================================================================
# AT 法：每条指令读哪些寄存器（各自的 Tuse）、结果几拍后出来（在 E 级时的 Tnew）
# ================================================================
# 返回 @{ Reads = @(@(寄存器号, Tuse), ...); Tnew = n; Load = 是否 load 类; Branch = 是否可能作废延迟槽的新分支;
#          Mdu = 要用乘除单元（乘除、mf、mt）; Lat = 启动乘除时忙几拍（乘 5、除 10，mt 为 0） }
# 课下指令按统一模板 P6 的 ctrl（lui、jal、mfhi、mflo 的 Tnew 都是 1）；新指令按格式估：分支类 D 级就用（Tuse 0），
# 计算类 E 级用（Tuse 1）、E 级出结果（Tnew 1），访存类基址 E 级用、写寄存器的按 load（Tnew 2）、写内存的按 store（存的数 Tuse 2）；
# 写 HI/LO 的新指令按"乘法"估（读全部寄存器操作数、忙 5 拍）。
function Get-Use([int64]$w, $n, [bool]$wroteMem, [bool]$wroteHL) {
    $rs = [int](($w -shr 21) -band 31); $rt = [int](($w -shr 16) -band 31); $rd = [int](($w -shr 11) -band 31)
    $u = @{ Reads = @(); Tnew = 1; Load = $false; Branch = $false; Mdu = $false; Lat = 0 }
    if ($n) {
        $fv = @{ 'rs' = $rs; 'rt' = $rt; 'rd' = $rd }
        $std = @(switch ($n.Sig) { 'rrr' { @('rd', 'rs', 'rt') } 'rri' { @('rt', 'rs') } 'rm' { @('rt', 'rs') } 'rrl' { @('rs', 'rt') } 'rl' { @('rs') } 'r' { @('rs') } 'rr' { @('rd', 'rs') } 'ri' { @('rt') } default { @() } })
        $reg = @(); for ($k = 0; $k -lt $std.Count; $k++) { $f = if ($n.Fld.ContainsKey($k)) { $n.Fld[$k] } else { $std[$k] }; $reg += $fv[$f] }
        if ($wroteHL -or $n.HL) {
            foreach ($r in $reg) { $u.Reads += , @($r, 1) }
            $u.Mdu = $true; $u.Lat = 5; $u.Tnew = 0
            return $u
        }
        switch ($n.Sig) {
            { $_ -in 'rrl', 'rl' } { foreach ($r in $reg) { $u.Reads += , @($r, 0) }; $u.Branch = $true }
            'l' { $u.Branch = $true }
            'r' { $t = if ($n.Rule -eq 'reg') { 0 } else { 1 }; $u.Reads += , @($reg[0], $t) }
            'rm' {
                $u.Reads += , @($reg[1], 1)
                if ($wroteMem) { $u.Reads += , @($reg[0], 2) } else { $u.Tnew = 2; $u.Load = $true }
            }
            default { for ($k = 1; $k -lt $reg.Count; $k++) { $u.Reads += , @($reg[$k], 1) } }
        }
        return $u
    }
    $op = [int](($w -shr 26) -band 63); $fn = [int]($w -band 63)
    if ($op -eq 0) {
        if ($w -eq 0) { $u.Tnew = 0 }                                                    # nop
        elseif ($fn -eq 8) { $u.Reads += , @($rs, 0); $u.Tnew = 0 }                      # jr
        elseif (@(0x18, 0x19, 0x1a, 0x1b) -contains $fn) {                               # mult multu div divu
            $u.Reads += , @($rs, 1); $u.Reads += , @($rt, 1); $u.Tnew = 0; $u.Mdu = $true
            $u.Lat = if ($fn -ge 0x1a) { 10 } else { 5 }
        }
        elseif ($fn -eq 0x11 -or $fn -eq 0x13) { $u.Reads += , @($rs, 1); $u.Tnew = 0; $u.Mdu = $true }   # mthi mtlo
        elseif ($fn -eq 0x10 -or $fn -eq 0x12) { $u.Mdu = $true }                         # mfhi mflo：E 级读出，Tnew 1
        else { $u.Reads += , @($rs, 1); $u.Reads += , @($rt, 1) }                         # add sub and or slt sltu（addu subu 同）
    }
    elseif (@(0x08, 0x0c, 0x0d) -contains $op) { $u.Reads += , @($rs, 1) }               # addi andi ori
    elseif ($op -eq 0x0f) { }                                                             # lui：Tnew 1
    elseif (@(0x20, 0x21, 0x23) -contains $op) { $u.Reads += , @($rs, 1); $u.Tnew = 2; $u.Load = $true }   # lb lh lw
    elseif (@(0x28, 0x29, 0x2b) -contains $op) { $u.Reads += , @($rs, 1); $u.Reads += , @($rt, 2); $u.Tnew = 0 }   # sb sh sw
    elseif ($op -eq 0x04 -or $op -eq 0x05) { $u.Reads += , @($rs, 0); $u.Reads += , @($rt, 0); $u.Tnew = 0 }  # beq bne
    elseif ($op -eq 0x03) { }                                                             # jal：Tnew 1
    return $u
}

# ================================================================
# 生成 testbench
# ================================================================
function Invoke-Gen([string]$NArg, [string]$SeedArg, [string]$MyMars, [string]$NewInstr) {
    foreach ($f in @('code.txt', 'expected.txt', 'out.txt', 'test.asm')) { Remove-Item -ErrorAction SilentlyContinue $f }
    Remove-Item -ErrorAction SilentlyContinue (Join-Path $Work 'info.txt')
    $Total = $DefaultN; $userAsm = $null; $seed0 = $null
    if ($NArg -like '*.asm') { $userAsm = $NArg } elseif ($NArg -match '^\d+$') { $Total = [int]$NArg }
    if ($SeedArg -like '*.asm') { $userAsm = $SeedArg } elseif ($SeedArg -match '^\d+$') { $seed0 = [int]$SeedArg }
    if ($null -eq $seed0) { $seed0 = Get-Random -Maximum 1000000 }
    if ($Total -lt 20) { $Total = 20 }
    # ---- .class ----
    $cls = @(Get-ChildItem -File -ErrorAction SilentlyContinue (Join-Path $Here '*.class') | Where-Object { $_.Name -ne 'CoLog.class' })
    $clArgs = @(); $news = @()
    foreach ($c in $cls) {
        $clArgs += 'cl'; $clArgs += $c.Name
        $strs = Get-ClassStrings $c.FullName
        $name = [IO.Path]::GetFileNameWithoutExtension($c.Name)
        $tpl = $strs | Where-Object { $_ -match ('^' + [regex]::Escape($name) + '(\s|$)') } | Select-Object -First 1
        $n = if ($tpl) { Parse-Template $tpl } else { $null }
        if ($n) { $n.Class = $c.Name; Set-Encoding $n $strs; $news += $n }
        else { Say ('[.class] {0}   模板 "{1}"   认不出格式，随机程序不会出这条！（可以在 gen.bat 的 NEW_INSTR 里手写格式）' -f $c.Name, $tpl) Red }
    }
    if ($NewInstr) {
        foreach ($tok in ($NewInstr -split '\s+' | Where-Object { $_ })) {
            $m = Parse-Manual $tok
            $old = $news | Where-Object { $_.Name -eq $m.Name } | Select-Object -First 1
            if ($old) { $old.Sig = $m.Sig; $old.Kind = $m.Kind } else { $news += $m }
        }
    }
    # ---- MARS ----
    Say '[MARS] 找到（都按"打开延迟分支"运行）：' Cyan
    $J = Select-Mars ([bool]$cls) $MyMars
    if (-not $J) { return 1 }
    # ---- 探测会不会按数据跳转 ----
    if ($news.Count) { Say '[新指令]' Cyan }
    foreach ($n in $news) {
        Probe-Instr $J $n $clArgs
        $rule = switch ($n.Rule) {
            'none' { if (@('rrl', 'rl', 'l') -contains $n.Sig) { '分支/跳转（标签）' } else { '不跳转' } }
            'pcrel4' { '会跳：PC+4+立即数×4' } 'pcrel1' { '会跳：PC+4+立即数' }
            'reg' { "会跳：跳到第 $($n.RuleArg + 1) 个寄存器的值" } 'regimm' { "会跳：跳到第 $($n.RuleArg + 1) 个寄存器 + 立即数" }
            'unknown' { '会按数据跳，但看不出跳到哪（随机程序可能跳飞，会自动换程序）' }
        }
        $kind = if ($n.Kind) { "，立即数 $($n.Kind)" } else { '' }
        if ($n.Link -ge 100) { $rule += "，会写 `$$($n.Link - 100)" } elseif ($n.Link -ge 0) { $rule += "，会写第 $($n.Link + 1) 个寄存器操作数" }
        if ($n.HL) { $rule += '，会写 HI/LO（后面会跟 mfhi/mflo 读出来；周期按乘法 5 拍估）' }
        if ($n.Sig -eq 'rm' -and $n.Rule -eq 'none') { $rule += $(switch ($n.Align) { 1 { '，地址可以不对齐（按字节）' } 2 { '，地址按半字对齐' } default { '，地址按字对齐' } }) }
        Say ('   {0,-10} {1}   格式 {2}{3}   {4}' -f $n.Name, $n.Tpl, $n.Sig, $kind, $rule) $(if ($n.Rule -eq 'unknown') { 'Yellow' } else { 'Gray' })
    }
    if ($news.Count -eq 0 -and -not $userAsm) { Say '[注意] 这次没有新指令（文件夹里没有能认出的 .class）：随机程序只测课下指令。' Red }
    # ---- 生成 + 在 MARS 里跑，跑不完（跳飞/越界/死循环）就换种子 ----
    $tries = if ($userAsm) { 1 } else { 10 }
    $asm = Join-Path $Here 'test.asm'
    $last = ''; $prog = $null
    for ($t = 0; $t -lt $tries; $t++) {
        Remove-Item -ErrorAction SilentlyContinue code.txt
        if ($userAsm) {
            if (-not (Test-Path $userAsm)) { Say "[run] 找不到 $userAsm" Red; return 1 }
            Copy-Item $userAsm $asm -Force
        } else {
            $prog = New-TestAsm ($seed0 + 1000 * $t) $Total $news
            [IO.File]::WriteAllLines($asm, [string[]]$prog.Lines)
        }
        $o = Run-Mars $J (@('nc', 'a', 'db', 'mc', 'CompactDataAtZero') + $clArgs + @('dump', '.text', 'HexText', 'code.txt', $asm))
        if (-not (Test-Path code.txt)) {
            Say '[MARS] 汇编失败：' Red
            $o | Where-Object { $_ -match '\S' } | Select-Object -First 6 | ForEach-Object { Say "  $_" Yellow }
            return 1
        }
        $tr = Get-Trace (Run-Mars $J (@('nc', 'db', 'mc', 'CompactDataAtZero', '100000') + $clArgs + @($asm)) 'CoLog')
        # 自己的程序：跑完最后一条自然结束也算（没报错、没跑满 10 万条）
        if ($userAsm -and -not $tr.Err -and $tr.Fetch.Count -lt 100000) { $tr.Halt = $true }
        if ($tr.Halt) { break }
        $last = if ($tr.Err) { $tr.Err[0] } elseif ($tr.Fetch.Count -ge 100000) { '10 万条还没跑完（死循环）' } else { ('跑到 PC 0x{0} 就停了：跳出了程序' -f (Hex8 $tr.Fetch[$tr.Fetch.Count - 1])) }
        if ($userAsm) { Say "[MARS] 你的程序在 MARS 里没有正常跑完：$last" Red; return 1 }
        Say ("   第 {0} 个程序没跑完（{1}），换一个" -f ($t + 1), $last) DarkYellow
    }
    if (-not $tr.Halt) { Say "[run] 连续 $tries 个程序都跑不完，最近一次：$last" Red; Say '  自己写一个 .asm 测：gen.bat 你的.asm' Yellow; return 1 }
    [IO.File]::WriteAllLines((Join-Path $Here 'expected.txt'), [string[]]@($tr.Log | Where-Object { $_ -notmatch '\$\s*0 <=' }))
    $code = @(Get-Content code.txt | Where-Object { $_ -match '\S' } | ForEach-Object { [Convert]::ToInt64($_.Trim(), 16) })
    $steps = $tr.Fetch.Count
    # ---- 第 k 条指令是哪条新指令：随机程序按生成时的记录；自己的 .asm 按 .class 里的编码匹配 ----
    $nameAt = @{}; $byName = @{}
    foreach ($n in $news) { $byName[$n.Name] = $n }
    for ($k = 0; $k -lt $code.Count; $k++) {
        if ($prog) { if ($prog.NewAt.ContainsKey($k)) { $nameAt[$k] = $prog.NewAt[$k] } }
        else { foreach ($n in $news) { if ($n.Mask -ne 0 -and ($code[$k] -band $n.Mask) -eq $n.Val) { $nameAt[$k] = $n.Name; break } } }
    }
    # ---- 沿着执行轨迹走一遍：统计新指令、冒险覆盖，并按 AT 法算出"尽力转发"时的标准周期数 ----
    #   D[i] = 第 i 步的指令离开 D 级的周期。读者要等到：离开 D 的周期 + Tuse >= 写者进 E 的周期 + Tnew
    $exec = @{}; $jump = @{}; $wr = @{}; $nz = @{}; $hlw = @{}
    $cons = @{}; $prod = @{}                     # 冒险覆盖：新指令当读者 / 当写者
    foreach ($n in $news) { $cons[$n.Name] = @(0, 0, 0, 0, 0); $prod[$n.Name] = @(0, 0, 0, 0, 0, 0, 0) }
    $lastW = @{}                                 # 寄存器号 -> @(哪一步写的, 数可以被转发的周期, 写者是不是 load, 写者的新指令名)
    $dPrev = 0; $stalls = 0; $firstD = -1; $lastD = -1; $prevBranch = $false
    $mduFree = 0; $mduWho = -1; $nMd = 0           # 乘除单元：要用它的指令最早在哪个周期离开 D；是谁占着
    $dAt = New-Object 'int[]' $steps; $whyAt = New-Object 'string[]' $steps
    for ($i = 0; $i -lt $steps; $i++) {
        $p = $tr.Fetch[$i]; $k = [int](($p - 0x3000) / 4)
        $w = if ($k -ge 0 -and $k -lt $code.Count) { $code[$k] } else { 0L }
        $nm = if ($nameAt.ContainsKey($k)) { $nameAt[$k] } else { $null }
        $n = if ($nm -and $byName.ContainsKey($nm)) { $byName[$nm] } else { $null }
        $u = Get-Use $w $n $tr.WMem[$i] $tr.WHL[$i]
        $d = $dPrev + 1
        # 上一条是新分支、而且延迟槽没执行（被作废）：延迟槽变成一个空泡，也占一个周期
        if ($i -gt 0 -and $prevBranch -and $p -eq $tr.Fetch[$i - 1] + 8) { $d++ }
        $prevBranch = $u.Branch
        $base = $d
        foreach ($rd in $u.Reads) {
            $r = $rd[0]; $tuse = $rd[1]
            if ($r -eq 0 -or -not $lastW.ContainsKey($r)) { continue }
            $lw = $lastW[$r]
            if ($lw[1] - $tuse -gt $d) { $d = $lw[1] - $tuse; $whyAt[$i] = '{0}:{1}' -f $r, $lw[0] }
            $dist = $i - $lw[0]
            if ($dist -le 3) {
                if ($nm) { $cons[$nm][$dist - 1]++; if ($lw[2]) { $cons[$nm][3]++ }; $cons[$nm][4]++ }
                if ($lw[3]) { $q = $prod[$lw[3]]; $q[$dist - 1]++; $q[3 + $tuse]++; $q[6]++ }
            }
        }
        # 乘除单元：前一个乘除在 E 级启动（start）后忙 Lat 拍，这期间要用乘除单元的指令都在 D 级等
        if ($u.Mdu -and $mduFree -gt $d) { $d = $mduFree; $whyAt[$i] = 'hl:{0}' -f $mduWho }
        if ($u.Lat -gt 0) { $mduFree = $d + $u.Lat + 2; $mduWho = $i; $nMd++ }
        $stalls += $d - $base
        if ($tr.WReg[$i] -ne 0) {
            $lastW[$tr.WReg[$i]] = @($i, ($d + 1 + $u.Tnew), $u.Load, $nm)
            if ($firstD -lt 0) { $firstD = $d }; $lastD = $d
        }
        $dPrev = $d; $dAt[$i] = $d
        if ($nm) {
            $exec[$nm] = 1 + [int]$exec[$nm]
            if ($tr.WHL[$i]) { $hlw[$nm] = 1 + [int]$hlw[$nm] }
            if ($i + 2 -lt $steps -and $tr.Fetch[$i + 1] -eq $p + 4 -and $tr.Fetch[$i + 2] -ne $p + 8) { $jump[$nm] = 1 + [int]$jump[$nm] }
            elseif ($i + 1 -lt $steps -and $tr.Fetch[$i + 1] -ne $p + 4 -and $tr.Fetch[$i + 1] -ne $p + 8) { $jump[$nm] = 1 + [int]$jump[$nm] }
        }
    }
    # 执行轨迹（每步：取指地址 写了几号寄存器 写没写内存 按尽力转发离开 D 的周期 被谁卡住），compare 用它对齐你的 CPU
    $tl = for ($i = 0; $i -lt $steps; $i++) { '{0} {1} {2} {3} {4}' -f (Hex8 $tr.Fetch[$i]), $tr.WReg[$i], [int]$tr.WMem[$i], $dAt[$i], $(if ($whyAt[$i]) { $whyAt[$i] } else { '-' }) }
    [IO.File]::WriteAllLines((Join-Path $Work 'trace.txt'), [string[]]@($tl))
    foreach ($line in $tr.Log) {
        if ($line -notmatch '^@([0-9a-f]{8}): (.*) <= ([0-9a-f]{8})$') { continue }
        $k = [int](([Convert]::ToInt64($Matches[1], 16) - 0x3000) / 4); $v = $Matches[3]
        if (-not $nameAt.ContainsKey($k)) { continue }
        $nm = $nameAt[$k]
        $wr[$nm] = 1 + [int]$wr[$nm]; if ($v -ne '00000000') { $nz[$nm] = 1 + [int]$nz[$nm] }
    }
    $stat = @()
    foreach ($n in $news) {
        $e = [int]$exec[$n.Name]; $jp = [int]$jump[$n.Name]
        $s = '{0}：执行 {1} 次' -f $n.Name, $e
        $canJump = (@('rrl', 'rl', 'l') -contains $n.Sig) -or ($n.Rule -ne 'none')
        if ($canJump) { $s += '，跳 {0} 次 / 不跳 {1} 次' -f $jp, ($e - $jp) }
        if ($n.HL) { $s += '，写 HI/LO {0} 次' -f [int]$hlw[$n.Name] }
        if ((-not $canJump -and -not $n.HL) -or [int]$wr[$n.Name] -gt 0) { $s += '，写寄存器/内存 {0} 次（写的值非 0 {1} 次）' -f [int]$wr[$n.Name], [int]$nz[$n.Name] }
        $warn = ($e -lt 5) -or ($canJump -and $n.Sig -ne 'l' -and ($jp -eq 0 -or $jp -eq $e))
        $stat += , @($s, $warn)
        $c = $cons[$n.Name]; $q = $prod[$n.Name]
        if ($n.Sig -ne 'l') {
            $s = '   冒险 · 它读刚被改的寄存器：前 1 / 2 / 3 条改的 {0} / {1} / {2} 次（其中前面是 lw 类 {3} 次）' -f $c[0], $c[1], $c[2], $c[3]
            $stat += , @($s, ($c[0] -eq 0 -or $c[1] -eq 0 -or $c[3] -eq 0))
        }
        if ([int]$wr[$n.Name] -gt 0) {
            $s = '   冒险 · 它写的寄存器马上被读：后 1 / 2 / 3 条读的 {0} / {1} / {2} 次（D 级就用 {3}，E 级用 {4}，M 级才用 {5}）' -f $q[0], $q[1], $q[2], $q[3], $q[4], $q[5]
            $stat += , @($s, ($q[0] -eq 0 -or $q[1] -eq 0 -or $q[3] -eq 0 -or $q[4] -eq 0))
        }
    }
    # ---- 写 testbench 和信息 ----
    $simCyc = 3 * $steps + 12 * $nMd + 100              # 流水线有暂停（乘除最多等 12 拍），留足
    $simNs = 4 * $simCyc + 40
    $cyc = if ($firstD -ge 0) { $lastD - $firstD } else { 0 }
    @("seed=$seed0", "n=$Total", "steps=$steps", "simns=$simNs", "cyc=$cyc", "stalls=$stalls") | Set-Content (Join-Path $Work 'info.txt')
    $stat | ForEach-Object { 'stat=' + $_[0] + '|' + $_[1] } | Add-Content (Join-Path $Work 'info.txt')
    $tbPath = Join-Path $Here 'co_tb.v'
    $ours = (-not (Test-Path $tbPath)) -or ((Get-Content $tbPath -TotalCount 1) -match 'gen\.bat')
    if ($ours) {
        $template = Join-Path $PSScriptRoot 'co_tb.v'
        if ($template -ne $tbPath) { Copy-Item -LiteralPath $template -Destination $tbPath -Force }
    }
    Say ''
    $what = if ($userAsm) { "你的程序 $userAsm" } else { "随机程序 test.asm   种子 $seed0   （再生成同一套：gen.bat $Total $seed0）" }
    Say ("[gen] {0}" -f $what) Cyan
    Say ("[gen] {0} 条指令，执行 {1} 条，正确答案 {2} 行（{3} 的逐条写入日志，已打开延迟分支）" -f $code.Count, $steps, @($tr.Log).Count, $J.Name) Cyan
    Say ("[gen] 按 AT 法尽力转发：这套程序要暂停 {0} 个周期" -f $stalls) Cyan
    if ($ours) { Say '[gen] testbench：co_tb.v（模块名 co_tb，打印和官方 tb 逐字相同；跑到结尾的死循环自动 $finish）' Cyan }
    else { Say ('[gen] co_tb.v 第一行没有 gen.bat 字样（你改过），没覆盖；run.bat 会仿真 {0}ns' -f $simNs) Yellow }
    if (-not $env:CO_QUIET) { foreach ($s in $stat) { Say ('   ' + $s[0] + $(if ($s[1]) { '   <- 偏少/有情况没覆盖到' } else { '' })) $(if ($s[1]) { 'Yellow' } else { 'Green' }) } }
    return 0
}

# ================================================================
# 对比 out.txt 和 expected.txt：寄存器写、内存写各自按顺序比
# （流水线里写寄存器在 W 级、写内存在 M 级，两种输出的先后会和 MARS 的顺序错开，所以分开比）
# ================================================================
function Read-Log($path) {
    # 去掉行首仿真时间；去掉写 $0 的行
    , @(Get-Content $path -ErrorAction SilentlyContinue | ForEach-Object { ($_ -replace '^\s*\d*\s*(?=@)', '').Trim() } |
        Where-Object { $_ -like '@*' -and $_ -notmatch '\$\s*0 <=' })
}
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
# 执行轨迹（gen 时存的 _co\trace.txt）：每步 = 取指地址、写了几号寄存器、写没写内存
function Read-Trace {
    $tf = Join-Path $Work 'trace.txt'
    if (-not (Test-Path $tf)) { return , @() }
    return , @(Get-Content $tf | ForEach-Object { $f = $_ -split ' '
        [pscustomobject]@{ Pc = [Convert]::ToInt64($f[0], 16); WReg = [int]$f[1]; WMem = ($f[2] -eq '1'); D = $(if ($f.Count -gt 3) { [int]$f[3] } else { -1 }); Why = $(if ($f.Count -gt 4) { $f[4] } else { '-' }) } })
}
# 正确答案的第 k 行（寄存器写 / 内存写）是轨迹里的第几步
function Step-Of($Trace, [string]$Kind, [int]$k) {
    $c = 0
    for ($s = 0; $s -lt $Trace.Count; $s++) {
        $hit = if ($Kind -eq 'reg') { $Trace[$s].WReg -ne 0 } else { $Trace[$s].WMem }
        if ($hit) { if ($c -eq $k) { return $s }; $c++ }
    }
    return -1
}
# 第 step 步那条指令用到的值：左边"正确的"按正确答案回放到这一步之前；右边"你的 CPU"取自仿真时 testbench 记下的流水线各级实际值（_co\probe.txt，按第几次执行对齐）
function Show-Operands($full, $Trace, [int]$step, $code, $asmLines, [string]$want, [string]$title) {
    if ($step -lt 0 -or $step -ge $Trace.Count) { return }
    $pc = $Trace[$step].Pc; $i = [int][Math]::Floor(($pc - 0x3000) / 4)
    if ($i -lt 0 -or $i -ge $code.Count) { return }
    $nReg = 0; $nMem = 0; $occ = 0
    for ($s = 0; $s -lt $step; $s++) { if ($Trace[$s].WReg -ne 0) { $nReg++ }; if ($Trace[$s].WMem) { $nMem++ }; if ($Trace[$s].Pc -eq $pc) { $occ++ } }
    $occ++
    $Reg = New-Object 'int64[]' 32; $Who = New-Object 'string[]' 32; $D = @{}; $cr = 0; $cm = 0
    foreach ($line in @($full)) {
        if ($cr -ge $nReg -and $cm -ge $nMem) { break }
        if ($line -match '^@([0-9a-f]{8}): \$\s*(\d+) <= ([0-9a-f]{8})') {
            if ($cr -lt $nReg) { $cr++; $rn = [int]$Matches[2]; $Reg[$rn] = [Convert]::ToInt64($Matches[3], 16); $Who[$rn] = $Matches[1] }
        } elseif ($line -match '^@([0-9a-f]{8}): \*([0-9a-f]{8}) <= ([0-9a-f]{8})') {
            if ($cm -lt $nMem) { $cm++; $D[[Convert]::ToInt64($Matches[2], 16)] = [Convert]::ToInt64($Matches[3], 16) }
        }
    }
    $w = [Convert]::ToInt64($code[$i], 16)
    $op = [int](($w -shr 26) -band 63); $rs = [int](($w -shr 21) -band 31); $rt = [int](($w -shr 16) -band 31); $imm = $w -band 0xffff
    # ---- 你的 CPU 在各级实际用的值 ----
    $mine = @{}; $pf = Join-Path $Work 'probe.txt'
    if (Test-Path $pf) {
        $seen = @{ 'D' = 0; 'E' = 0; 'M' = 0; 'W' = 0 }
        foreach ($t in (Get-Content $pf)) {
            $f = $t.Trim() -split '\s+'
            if ($f.Count -lt 4 -or -not $seen.ContainsKey($f[0])) { continue }
            if ($f[1] -notmatch '^[0-9a-fA-F]{8}$' -or [Convert]::ToInt64($f[1], 16) -ne $pc) { continue }
            $seen[$f[0]]++
            if ($seen[$f[0]] -eq $occ) { $mine[$f[0]] = $f }
        }
    }
    $V = { param($x) if ($x -match '^[0-9a-fA-F]{8}$') { '0x' + $x.ToLower() } else { $x } }
    $W1 = 40; $W2 = 18
    $row = {
        param($name, $right, $mineV, $color, $note)
        $mark = ''
        $xz = $mineV -and (($mineV -replace '0x', '') -match '[xXzZ]')
        if ($xz) { $mark = '  ≠（x/z：没有驱动或没初始化）' }
        elseif ($right -and $mineV -and $right -ne $mineV) { $mark = '  ≠' }
        $c = if ($mark) { $color } else { 'Gray' }
        Say ('     {0}{1}{2}{3}{4}' -f (Pad $name $W1), (Pad $(if ($right) { $right } else { '—' }) $W2), (Pad $(if ($mineV) { $mineV } else { '—' }) $W2), $mark, $note) $c
    }
    Say ('  {0}：{1}（第 {2} 次执行）' -f $title, (Describe-Pc (Hex8 $pc) $code $asmLines), $occ) White
    Say ('     {0}{1}{2}' -f (Pad '' $W1), (Pad '正确的' $W2), '你的 CPU') Cyan
    $vrs = '0x' + (Hex8 $Reg[$rs]); $vrt = '0x' + (Hex8 $Reg[$rt])
    $E = $mine['E']; $Dd = $mine['D']; $Mm = $mine['M']
    $isBr = ($op -eq 4) -or ($op -eq 5) -or ($op -eq 3) -or ($op -eq 0 -and ($w -band 63) -eq 8) -or ($title -like '*跳转*')
    if ($isBr) {
        & $row ('rs = ${0}   D 级 rd1_d_fwd' -f $rs) $vrs $(if ($Dd) { & $V $Dd[2] }) 'Red' ''
        & $row ('rt = ${0}   D 级 rd2_d_fwd' -f $rt) $vrt $(if ($Dd) { & $V $Dd[3] }) 'Red' ''
        & $row ('rs = ${0}   E 级 rd1_e_fwd' -f $rs) $vrs $(if ($E) { & $V $E[2] }) 'Yellow' '（跳转类在 D 级就用完了，E 级的值仅供参考）'
        & $row ('rt = ${0}   E 级 rd2_e_fwd' -f $rt) $vrt $(if ($E) { & $V $E[3] }) 'Yellow' '（同上）'
    } else {
        & $row ('rs = ${0}   E 级 rd1_e_fwd' -f $rs) $vrs $(if ($E) { & $V $E[2] }) 'Red' ''
        & $row ('rt = ${0}   E 级 rd2_e_fwd' -f $rt) $vrt $(if ($E) { & $V $E[3] }) 'Red' ''
        $wv = if ($op -eq 0 -and $want -match ': \$\s*\d+ <= ([0-9a-f]{8})') { '0x' + $Matches[1] } else { '' }
        & $row $(if ($wv) { 'E 级结果 alu_out_e（= 应写的值）' } else { 'E 级结果 alu_out_e' }) $wv $(if ($E) { & $V $E[4] }) 'Red' ''
        & $row ('rs = ${0}   D 级 rd1_d_fwd' -f $rs) $vrs $(if ($Dd) { & $V $Dd[2] }) 'Yellow' '（D 级只有分支 / 跳转必须对）'
        & $row ('rt = ${0}   D 级 rd2_d_fwd' -f $rt) $vrt $(if ($Dd) { & $V $Dd[3] }) 'Yellow' '（同上）'
        if ($op -ne 0) {
            $si = SExt16 $imm; $addr = ($Reg[$rs] + $si) -band $M32
            if ($addr % 4 -eq 0 -and $addr -le 0x2ffc) {
                $mv = if ($D.ContainsKey($addr)) { $D[$addr] } else { 0 }
                Say '     （下面三行按"GPR[rs] + sign_ext(imm) 访存"推算，不访存的指令不用看）' DarkGray
                & $row '访存地址 M 级 dm_addr_m' ('0x' + (Hex8 $addr)) $(if ($Mm) { & $V $Mm[2] }) 'Red' ''
                & $row '读出的字 M 级 dm_rdata_m_raw' ('0x' + (Hex8 $mv)) $(if ($Mm) { & $V $Mm[3] }) 'Red' ''
                & $row '要存的数 M 级 rd2_m_fwd' $vrt $(if ($Mm) { & $V $Mm[4] }) 'Red' ''
            }
        }
    }
    $Ww = $mine['W']
    $rw = if ($want -match ': \$\s*(\d+) <= ([0-9a-f]{8})') { '${0} <- 0x{1}' -f [int]$Matches[1], $Matches[2] } else { '' }
    $mw = $null
    if ($Ww) {
        if ($Ww[2] -ne '1') { $mw = '不写' }
        elseif ($Ww[3] -match '^[0-9a-fA-F]+$') { $mw = '${0} <- {1}' -f [Convert]::ToInt32($Ww[3], 16), (& $V $Ww[4]) }
        else { $mw = '$' + $Ww[3] + ' <- ' + (& $V $Ww[4]) }
    }
    if ($rw -or $mw) { & $row '写回 W 级 grf_addr_w / grf_wdata_w' $rw $mw 'Red' '' }
    if (-not (Test-Path $pf)) { Say '     （没记到你的 CPU 内部的值：信号名和统一模板不一样，或者 testbench 不是 gen.bat 生成的）' DarkGray }
    elseif (-not $E -and -not $Dd) { Say '     （你的 CPU 没有执行到这条指令的这一次）' Yellow }
    foreach ($p in @(@('rs', $rs), @('rt', $rt))) {
        $rn = [int]$p[1]
        if ($rn -ne 0 -and $Who[$rn]) { Say ('     {0} = ${1} 最后是 {2} 写的' -f $p[0], $rn, (Describe-Pc $Who[$rn] $code $asmLines)) DarkGray }
    }
}
# 两边写的不是同一条指令：列出正确的执行顺序（最近几条），并对最近的跳转类指令给出对照
function Show-PathSplit($full, $Trace, [int]$step, $code, $asmLines) {
    if ($step -lt 0) { return }
    Say '  两边写的不是同一条指令：执行路径在这之前就不一样了（跳没跳 / 延迟槽作没作废）。正确的执行顺序（最近几条）：' Yellow
    $from = [Math]::Max(0, $step - 8); $br = -1
    for ($s = $from; $s -le $step; $s++) {
        $pc = $Trace[$s].Pc; $i = [int](($pc - 0x3000) / 4)
        $w = if ($i -ge 0 -and $i -lt $code.Count) { [Convert]::ToInt64($code[$i], 16) } else { 0L }
        $src = if ($i -ge 0 -and $i -lt $asmLines.Count) { $asmLines[$i] } else { '' }
        Say ('     PC 0x{0}   {1}' -f (Hex8 $pc), $src) $(if ($s -eq $step) { 'White' } else { 'Gray' })
        if ($s -lt $step) {
            $nx = $Trace[$s + 1].Pc
            if ($nx -eq $pc + 8) { Say ('     PC 0x{0}   （延迟槽被作废，没有执行）' -f (Hex8 ($pc + 4))) DarkYellow }
            # 跳转类：beq / jal / jr，或者不是课下指令的（新指令）
            $op = [int](($w -shr 26) -band 63); $fn = [int]($w -band 63)
            $isNew = if ($op -eq 0) { $w -ne 0 -and @(0x20, 0x21, 0x22, 0x23, 0x24, 0x25, 0x2a, 0x2b, 0x08, 0x10, 0x11, 0x12, 0x13, 0x18, 0x19, 0x1a, 0x1b) -notcontains $fn } else { @(3, 4, 5, 8, 0x0c, 0x0d, 0x0f, 0x20, 0x21, 0x23, 0x28, 0x29, 0x2b) -notcontains $op }
            if ($op -eq 4 -or $op -eq 5 -or $op -eq 3 -or ($op -eq 0 -and $fn -eq 8 -and $w -ne 0) -or $isNew) { $br = $s }
        }
    }
    $pf = Join-Path $Work 'probe.txt'
    if (Test-Path $pf) {
        $dl = @(Get-Content $pf | Where-Object { $_ -like 'D *' } | ForEach-Object { [Convert]::ToInt64(($_.Trim() -split '\s+')[1], 16) })
        Say '  你的 CPU 实际执行的顺序（同一段，按离开 D 级的先后）：' Yellow
        for ($s = $from; $s -le $step + 1 -and $s -lt $dl.Count; $s++) {
            $pc = $dl[$s]; $i = [int](($pc - 0x3000) / 4)
            $src = if ($i -ge 0 -and $i -lt $asmLines.Count) { $asmLines[$i] } else { '' }
            $bad = ($s -le $step) -and ($s -ge $Trace.Count -or $Trace[$s].Pc -ne $pc)
            Say ('     PC 0x{0}   {1}{2}' -f (Hex8 $pc), $src, $(if ($bad) { '      ≠ 正确的顺序这里不是它' } else { '' })) $(if ($bad) { 'Red' } else { 'Gray' })
        }
    }
    if ($br -ge 0) { Show-Operands $full $Trace $br $code $asmLines '' '最近的跳转类指令' }
}
# 比一种输出；一致返回 $true，否则画出左右对照并返回 $false
function Show-Diff([string]$Title, $a, $b, $code, $asmLines, $full, [string]$Kind) {
    $a = @($a); $b = @($b)
    $n = $a.Count; $m = $b.Count; $W = 34
    $k = 0; while ($k -lt $n -and $k -lt $m -and $a[$k] -eq $b[$k]) { $k++ }
    if ($k -eq $n -and $k -eq $m) { Say ("  {0}：全部一致（{1} 行）" -f $Title, $n) Green; return $true }
    Say ("  {0}：不一致" -f $Title) Red
    # 第一处不同：前 3 行相同的 + 后面一段按最长公共子序列对齐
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
        $epc = if ($e -match '^@([0-9a-f]{8}):') { $Matches[1] } else { '' }
        if ($epc) { Say ('  正确答案这一行来自  ' + (Describe-Pc $epc $code $asmLines)) White }
        Say ("     应该是：{0}" -f $e) Green
        $Trace = Read-Trace; $st = Step-Of $Trace $Kind $k
        if ($st -ge 0) { Show-Operands $full $Trace $st $code $asmLines $e '这条指令' }
    } else { Say '     正确答案到这里已经结束，你的 CPU 多写了' Yellow }
    if ($k -lt $m) {
        $g = $b[$k]
        if ($g -match '^@([0-9a-f]{8}):') { Say ('  你的 CPU 这一行来自  ' + (Describe-Pc $Matches[1] $code $asmLines)) White }
        Say ("     你写的：{0}" -f $g) Red
        if ($k -lt $n -and $epc -and $g -match '^@([0-9a-f]{8}):' -and $Matches[1] -ne $epc -and $st -ge 0) { Show-PathSplit $full $Trace $st $code $asmLines }
    } else { Say '     你的 CPU 到这里就没有再写了（少写 / 卡住 / 跑飞）' Yellow }
    Say '  ≠ 值或位置不同   < 你少写了   > 你多写了' DarkGray
    return $false
}
# 周期数和标准不一样：逐条对齐"离开 D 级的周期"，找出第一处多停 / 少停的指令，再按指令汇总
function Show-Stalls($code, $asmLines) {
    $Trace = Read-Trace; $pf = Join-Path $Work 'probe.txt'
    if ($Trace.Count -eq 0 -or -not (Test-Path $pf) -or $Trace[0].D -lt 0) { return }
    $tm = @(Get-Content $pf | Where-Object { $_ -like 'D *' } | ForEach-Object { $f = $_.Trim() -split '\s+'; if ($f.Count -ge 5) { [int64]$f[4] } })
    $n = [Math]::Min($tm.Count, $Trace.Count)
    if ($n -lt 2) { return }
    $prev = 0; $first = -1; $sum = @{}; $cnt = @{}
    for ($i = 1; $i -lt $n; $i++) {
        $dl = [int](($tm[$i] - $tm[0]) / 4) - ($Trace[$i].D - $Trace[0].D)
        $inc = $dl - $prev
        if ($inc -ne 0) {
            if ($first -lt 0) { $first = $i; $fd = $inc }
            $pc = $Trace[$i].Pc; $sum[$pc] = $inc + [int]$sum[$pc]; $cnt[$pc] = 1 + [int]$cnt[$pc]
        }
        $prev = $dl
    }
    if ($first -lt 0) { return }
    $desc = { param($pc) $i = [int](($pc - 0x3000) / 4); $src = if ($i -ge 0 -and $i -lt $asmLines.Count) { $asmLines[$i] } else { '' }; 'PC 0x{0}   {1}' -f (Hex8 $pc), $src }
    $occ = 0; for ($s = 0; $s -le $first; $s++) { if ($Trace[$s].Pc -eq $Trace[$first].Pc) { $occ++ } }
    $what = if ($fd -gt 0) { '比标准多停了 {0} 拍' -f $fd } else { '比标准早了 {0} 拍（少停了）' -f (-$fd) }
    Say ('  第一处不一样：{0}（第 {1} 次执行）离开 D 级时{2}' -f (& $desc $Trace[$first].Pc), $occ, $what) Yellow
    $why = $Trace[$first].Why
    if ($why -ne '-') {
        $r, $ws = $why -split ':'
        if ($r -eq 'hl') { Say ('     按标准算它本来就要停：它要用乘除单元，而前面 {0} 条的 {1} 还在算' -f ($first - [int]$ws), (& $desc $Trace[[int]$ws].Pc)) DarkGray }
        else { Say ('     按标准算它本来就要停：它读 ${0}，而 ${0} 是前面 {1} 条的 {2} 写的' -f $r, ($first - [int]$ws), (& $desc $Trace[[int]$ws].Pc)) DarkGray }
    } else { Say '     按标准算它不需要停（它读的寄存器都能及时转发过来）' DarkGray }
    Say '     前面几条（正确的执行顺序）：' DarkGray
    for ($s = [Math]::Max(0, $first - 3); $s -lt $first; $s++) { Say ('       ' + (& $desc $Trace[$s].Pc)) DarkGray }
    $top = @($sum.Keys | Sort-Object { - [Math]::Abs($sum[$_]) } | Select-Object -First 5)
    if ($top.Count) {
        Say '     按指令汇总（这条指令一共多停 / 少停的拍数）：' DarkGray
        foreach ($pc in $top) { Say ('       {0,4} 拍  {1} 处   {2}' -f $sum[$pc], $cnt[$pc], (& $desc $pc)) DarkGray }
    }
}
function Invoke-Compare {
    if (-not (Test-Path expected.txt)) { Say '[compare] 没有 expected.txt：先运行 gen.bat' Red; return 1 }
    $a = Read-Log 'expected.txt'; $b = Read-Log 'out.txt'
    $code = @(Get-Content code.txt -ErrorAction SilentlyContinue | Where-Object { $_ -match '\S' } | ForEach-Object { $_.Trim() })
    $asmLines = Get-AsmLines 'test.asm'
    Say ''
    if ($a.Count -eq 0 -and $b.Count -eq 0) { Say '  两边都没有输出：这个程序什么也没写，或者 testbench 没有打印（P6 的打印在 tb 里，CPU 里不要有打印语句）' Yellow; return 2 }
    $ra = @($a | Where-Object { $_ -match ': \$' }); $rb = @($b | Where-Object { $_ -match ': \$' })
    $ma = @($a | Where-Object { $_ -match ': \*' }); $mb = @($b | Where-Object { $_ -match ': \*' })
    if (-not (Show-Diff '寄存器写' $ra $rb $code $asmLines $a 'reg')) {
        $k = 0; while ($k -lt $ma.Count -and $k -lt $mb.Count -and $ma[$k] -eq $mb[$k]) { $k++ }
        if ($k -eq $ma.Count -and $k -eq $mb.Count) { Say ("  内存写：全部一致（{0} 行）" -f $k) DarkGray }
        else { Say ("  内存写：也不一致（第 {0} 行开始），先改上面这一处" -f ($k + 1)) DarkGray }
        return 2
    }
    if (-not (Show-Diff '内存写' $ma $mb $code $asmLines $a 'mem')) { return 2 }
    # ---- 周期数：第一条到最后一条寄存器写之间用了多少个周期，和 AT 法算出来的标准比 ----
    $info = Join-Path $Work 'info.txt'
    $kv = @{}
    if (Test-Path $info) { foreach ($line in (Get-Content $info)) { if ($line -match '^(cyc|stalls|steps)=(\d+)$') { $kv[$Matches[1]] = [int]$Matches[2] } } }
    $times = @(Get-Content 'out.txt' -ErrorAction SilentlyContinue | ForEach-Object { if ($_ -match '^\s*(\d+)\s*@[0-9a-fA-F]{8}: \$\s*(\d+) <=' -and [int]$Matches[2] -ne 0) { [int64]$Matches[1] } })
    if ($kv.ContainsKey('cyc') -and $kv['cyc'] -gt 0 -and $times.Count -ge 2) {
        $mine = [int](($times[$times.Count - 1] - $times[0]) / 4); $std = $kv['cyc']; $df = $mine - $std
        $head = '  周期数：你的 CPU {0} 个，按"尽力转发"算的标准 {1} 个（其中暂停 {2} 个）' -f $mine, $std, $kv['stalls']
        if ($df -eq 0) { Say ($head + '   一样') Green }
        elseif ($df -gt 0) {
            Say ($head + ('   多 {0} 个（+{1:0.0}%）' -f $df, (100.0 * $df / $std))) Yellow
            Say '     比标准多停了。目的寄存器 / 写不写要到 M 级才确定的新指令，多停几拍是正常的；其他情况查 Tuse / Tnew 是不是填大了、乘除的 busy / start 是不是多挡了。' Yellow
            Show-Stalls $code $asmLines
        } else {
            Say ($head + ('   少 {0} 个' -f (-$df))) Yellow
            Say '     比标准还少：检查有没有把 ALU / DM 的输出直接转发出去（官方要求转发的数只能来自流水寄存器），或者新指令的结果比估计的出得早。' Yellow
            Show-Stalls $code $asmLines
        }
    } elseif ($times.Count -lt 2) { Say '  周期数：你的输出行首没有 $time，没法算' DarkGray }
    if (Test-Path $info) {
        foreach ($line in (Get-Content $info | Where-Object { $_ -like 'stat=*' })) {
            $p = $line.Substring(5) -split '\|'
            Say ('   ' + $p[0]) $(if ($p[1] -eq 'True') { 'Yellow' } else { 'DarkGreen' })
        }
    }
    return 0
}

switch ($Cmd) {
    'gen'     { exit (Invoke-Gen $A1 $A2 $A3 $A4) }
    'compare' { exit (Invoke-Compare) }
    'simtime' {
        $info = Join-Path $Work 'info.txt'
        $v = if (Test-Path $info) { (Get-Content $info | Where-Object { $_ -like 'simns=*' } | Select-Object -First 1) -replace 'simns=', '' } else { '' }
        if (-not $v) { $v = '200000' }
        Write-Output $v; exit 0
    }
}
Say '用法：由 gen.bat / run.bat 调用'
exit 1
