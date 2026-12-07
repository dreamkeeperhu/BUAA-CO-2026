# co_tool.ps1：P4 测评机本体，由 gen.bat / run.bat 调用，不用手动运行。
#   gen <条数> <种子|my.asm>   生成 testbench：test.asm code.txt expected.txt mips_tb.v
#   compare                    左右对比 out.txt 和 expected.txt（0 = 一致，2 = 不一致，1 = 出错）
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
# MARS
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
    [IO.File]::WriteAllLines($probe, [string[]]@('ori $1, $0, 0x10', 'E: beq $0, $0, E'))
    $o = Run-Mars $info @('nc', 'mc', 'CompactDataAtZero', '50', $probe) 'CoLog'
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
# 模板 "labn $t0, -100($t1)" -> 格式签名和每个立即数的取值范围
#   r = 寄存器  m = 偏移(寄存器)  l = 标签  i = 立即数
#   立即数范围按 MARS 的规矩：模板里写 0..31 -> 5 位(u5)，其他非负数 -> 16 位无符号(u16)，负数 -> 16 位有符号(s16)
function Get-LitKind([string]$s) {
    if ($s -match '^-') { return 's16' }
    $v = if ($s -match '^0x') { [Convert]::ToInt64($s.Substring(2), 16) } else { [int64]$s }
    if ($v -le 31) { return 'u5' }
    return 'u16'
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
    return [pscustomobject]@{ Name = $p[0]; Sig = $sig; Kind = $kind; Tpl = $Tpl; Mask = 0L; Val = 0L; Rule = 'none'; RuleArg = 0; Class = '' }
}
# 编码串 "110011 ttttt fffff ssss..." -> 固定位的 mask/val（0/1 是固定位）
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
}
# 手写格式（NEW_INSTR="slo:rrr bltal:rrl"），也认旧写法 R I IS I1 I1S M B B1 J RR R1 SH
function Parse-Manual([string]$tok) {
    $p = $tok -split ':'
    $map = @{ 'R' = 'rrr:'; 'I' = 'rri:u16'; 'IS' = 'rri:s16'; 'SH' = 'rri:u5'; 'I1' = 'ri:u16'; 'I1S' = 'ri:s16'; 'M' = 'rm:s16'; 'B' = 'rrl:'; 'B1' = 'rl:'; 'J' = 'l:'; 'RR' = 'rr:'; 'R1' = 'r:' }
    $f = $p[1]
    if ($map.ContainsKey($f.ToUpper())) { $f = $map[$f.ToUpper()] }
    $q = $f -split ':'
    $sig = $q[0].ToLower(); $kind = if ($q.Count -gt 1 -and $q[1]) { $q[1] } elseif ($sig -match 'i|m') { 's16' } else { '' }
    return [pscustomobject]@{ Name = $p[0]; Sig = $sig; Kind = $kind; Tpl = "(手写 $tok)"; Mask = 0L; Val = 0L; Rule = 'none'; RuleArg = 0; Class = '' }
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
# 随机程序生成：围绕新指令出专项块
# ================================================================
# 寄存器：$1..$25 随便用；$26 $27 循环计数，$28 访存基址，$29 常数 1，$30 标记/临时，$31 链接
# 每条输出行都是一条真实指令（不用伪指令），所以第 k 条指令的地址 = 0x3000 + 4k；
# 需要标签地址当数据时写成 %HI(标签) / %LO(标签)，最后一起换成数。
function New-TestAsm([int]$Seed, [int]$Total, $News) {
    $rng = New-Object System.Random $Seed
    $script:G = [pscustomobject]@{ Out = (New-Object System.Collections.Generic.List[string]); Lab = 0; Count = 0; NewAt = @{}; Mark = 0 }
    function Emit([string]$s) { $script:G.Out.Add($s); $script:G.Count++ }
    function EmitNew([string]$s) { $script:G.NewAt[$script:G.Count] = ($s -split '\s')[0]; Emit $s }
    function PutLabel([string]$l) { $script:G.Out.Add("${l}:") }
    function NewLabel([string]$p) { $script:G.Lab++; return "$p$($script:G.Lab)" }
    function R1 { $rng.Next(1, 26) }
    function Pick($arr) { $arr[$rng.Next($arr.Count)] }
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

    # ---- 计算类 / 立即数类（不跳转）----
    function Block-Calc($n) {
        $regs = Regs (RegCount $n)
        foreach ($r in ($regs | Select-Object -Unique)) { Li $r (Val32) }
        $imm = ImmFor $n
        EmitNew (Text $n $regs $imm '')
        if ($rng.Next(4) -eq 0) {                               # 紧接着再来一条，读上一条的结果
            $r2 = @($regs); if ($r2.Count -ge 2) { $r2[1] = $regs[0] }
            EmitNew (Text $n $r2 (ImmFor $n) '')
        }
    }
    # ---- 访存类：先把目标地址和"算错时会读到的地址"写成互不相同的非 0 值 ----
    function Block-Mem($n) {
        $k = if ($n.Kind) { $n.Kind } else { 's16' }
        $offs = switch ($k) { 'u5' { @(0, 4, 8, 16, 28) } 'u16' { @(0, 4, 16, 0x100, 0x7ffc, 0x1000) } default { @(0, 4, -4, 16, -16, 0x100, -0x100, 0x7ffc, -0x8000, 0x1000, -0x1000) } }
        $off = [int64](Pick $offs)
        $A = switch ($rng.Next(6)) { 0 { 0L } 1 { 0x2ff8L } 2 { 4L } default { 4L * $rng.Next(8, 3060) } }
        $base = ($A - $off) -band $M32
        $regs = Regs 2
        if ($regs[1] -eq 0 -or $rng.Next(5) -eq 0) {                    # 基址用 $0：偏移就是地址
            $regs[1] = 0; $off = $A
            if ($k -eq 'u5' -and $off -gt 31) { $off = 4L * $rng.Next(8); $A = $off }
            $base = 0L
        }
        # 预先写入：目标、目标±4、忽略偏移(base)、偏移取反、零扩展别名
        $cands = @($A, ($A - 4), ($A + 4), $base, (($A - 2 * $off) -band $M32), (($base + ($off -band 0xffff)) -band $M32)) |
            Where-Object { $_ -ge 0 -and $_ -le 0x2ffc -and ($_ % 4) -eq 0 } | Select-Object -Unique
        foreach ($c in $cands) {
            Li 30 ((([int64]$rng.Next(1, 0x8000) -shl 16) -bor $rng.Next(1, 65536)) -bor 0x00010001)
            Emit ('sw $30, {0}($0)' -f $c)
        }
        if ($regs[1] -ne 0) { Li $regs[1] $base }
        if ($regs[0] -ne $regs[1]) { Li $regs[0] (Val32) }
        EmitNew (Text $n $regs $off '')
        if ($regs[0] -ne 0 -and $rng.Next(2) -eq 0) { Emit ('sw ${0}, {1}($0)' -f $regs[0], (4 * $rng.Next(16, 3060))) }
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
        if ($regs.Count -ge 2) {
            $pv = Pair-Vals; if ($rng.Next(2) -eq 0) { $pv = @($pv[1], $pv[0]) }
            if ($regs[0] -ne 0) { Li $regs[0] $pv[0] }
            if ($regs[1] -ne $regs[0] -and $regs[1] -ne 0) { Li $regs[1] $pv[1] }
        } elseif ($regs.Count -eq 1) {
            Li $regs[0] ([int64](Pick @(0L, 1L, 0xffffffffL, 0x80000000L, 0x7fffffffL, (Val32), (Val32))))
        }
        if ($rng.Next(3) -eq 0) { Li 31 (Val32) }                          # 链接类：看 $31 有没有被改
        return , $regs
    }
    function Block-Branch($n) {
        if ($rng.Next(4) -eq 0) {
            # 向后跳：第一次可能跳回 Lb，第二次经过时由计数器直接出去
            $lb = NewLabel 'Lb'; $lx = NewLabel 'Lx'
            Emit 'ori $26, $0, 0'; Emit 'ori $27, $0, 2'; Emit 'ori $29, $0, 1'
            PutLabel $lb
            Emit 'addu $26, $26, $29'
            Marker
            Emit ('beq $26, $27, {0}' -f $lx)
            $regs = Branch-Setup $n
            EmitNew (Text $n $regs 0 $lb)
            PutLabel $lx
        } else {
            $regs = Branch-Setup $n
            $lx = NewLabel 'F'
            EmitNew (Text $n $regs 0 $lx)
            $skip = Pick @(0, 1, 1, 2, 3, 6)
            for ($i = 0; $i -lt $skip; $i++) { if ($rng.Next(3) -eq 0) { Emit ('sw $30, {0}($0)' -f (4 * $rng.Next(16, 3060))) } else { Marker } }
            PutLabel $lx
        }
        if ($rng.Next(3) -eq 0) { Emit 'addu $30, $31, $0' }                  # 读一下 $31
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
            Emit 'addu $26, $26, $29'
            Marker
            Emit ('beq $26, $27, {0}' -f $lx)
            foreach ($r in ($regs | Select-Object -Unique)) { if ($r -ne 0) { Li $r (Val32) } }
            $dist = $script:G.Count - $start + 1                       # 新指令到 Lb 隔几条（含自己）
            $imm = if ($n.Rule -eq 'pcrel4') { [int64](-$dist) } else { [int64](-4 * $dist) }
            if ($n.Kind -eq 'u16') { $imm = $imm -band 0xffff }
            EmitNew (Text $n $regs $imm '')
            PutLabel $lx
            return
        }
        $pad = Pick @(0, 1, 2, 3)
        $lx = NewLabel 'D'
        $imm = ImmFor $n
        $xl = $null
        switch ($n.Rule) {
            'pcrel4' { $imm = [int64]$pad }
            'pcrel1' { $imm = [int64](4 * $pad) }
            'reg'    { }
            'regimm' { $j = $rng.Next(0, $pad + 1); $imm = [int64](4 * $j); $xl = @($lx, $j) }
        }
        foreach ($r in ($regs | Select-Object -Unique)) { if ($r -ne 0) { Li $r (Val32) } }
        if ($n.Rule -eq 'reg') { LiLabel $regs[$n.RuleArg] $lx }
        if ($n.Rule -eq 'regimm') { LiLabel $regs[$n.RuleArg] ("{0}_{1}" -f $lx, $xl[1]) }
        EmitNew (Text $n $regs $imm '')
        for ($i = 0; $i -lt $pad; $i++) {
            if ($n.Rule -eq 'regimm' -and ($pad - $i) -eq $xl[1]) { PutLabel ("{0}_{1}" -f $lx, $xl[1]) }
            Marker
        }
        if ($n.Rule -eq 'regimm' -and $xl[1] -eq 0) { PutLabel ("{0}_0" -f $lx) }
        PutLabel $lx
    }
    function Block-New($n) {
        if ($n.Rule -ne 'none' -and $n.Rule -ne 'unknown') { Block-DataJump $n; return }
        switch ($n.Sig) {
            'rm' { Block-Mem $n }
            { $_ -in 'rrl', 'rl', 'l' } { Block-Branch $n }
            default { Block-Calc $n }
        }
    }
    # ---- 课下指令（少量，打底）----
    function Block-Old {
        switch ($rng.Next(6)) {
            0 { Emit ('addu ${0}, ${1}, ${2}' -f (R1), (R1), (R1)) }
            1 { Emit ('subu ${0}, ${1}, ${2}' -f (R1), (R1), (R1)) }
            2 { Emit ('ori ${0}, ${1}, 0x{2:x4}' -f (R1), (R1), $rng.Next(65536)) }
            3 { Emit ('sw ${0}, {1}($0)' -f (R1), (4 * $rng.Next(3072))) }
            4 { Emit ('lw ${0}, {1}($0)' -f (R1), (4 * $rng.Next(3072))) }
            5 { $l = NewLabel 'Q'; Emit ('beq ${0}, ${1}, {2}' -f (R1), (R1), $l); Marker; PutLabel $l }
        }
    }

    Emit 'ori $29, $0, 1'
    $quota = [Math]::Max(10, $Total - 1)
    while ($script:G.Count -lt $quota) {
        if ($News.Count -gt 0 -and $rng.Next(100) -lt 85) { Block-New (Pick $News) } else { Block-Old }
    }
    PutLabel 'END'
    Emit 'beq $0, $0, END'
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
# 探测：不带标签的新指令会不会按数据跳转？跳到哪？
# ================================================================
function Get-Trace($o) {
    $t = [pscustomobject]@{ Fetch = (New-Object System.Collections.Generic.List[int64]); Log = (New-Object System.Collections.Generic.List[string]); Halt = $false; Err = @() }
    foreach ($line in $o) {
        if ($line -match '^#([0-9a-f]{8})$') { $t.Fetch.Add([Convert]::ToInt64($Matches[1], 16)) }
        elseif ($line -like '#halt*') { $t.Halt = $true }
        elseif ($line -like '@*') { $t.Log.Add($line) }
        elseif ($line -match 'rror|xception|invalid') { $t.Err += $line.Trim() }
    }
    return $t
}
function Probe-Instr($J, $n, [string[]]$ClArgs) {
    if (@('rrl', 'rl', 'l') -contains $n.Sig) { return }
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
            $lines += $txt; $lines += 'nop'; $pc += 8
        }
        $lines += 'E: beq $0, $0, E'
        $asm = Join-Path $Work 'probe.asm'
        [IO.File]::WriteAllLines($asm, [string[]]$lines)
        $t = Get-Trace (Run-Mars $J (@('nc', 'mc', 'CompactDataAtZero', '5000') + $ClArgs + @($asm)) 'CoLog')
        $runs++
        $f = @($t.Fetch)
        # 跳到非法地址时 MARS 不会再取指，直接报 "invalid program counter value: 0x…"：把这个地址补成"下一次取指"
        $bad = $t.Err | Where-Object { $_ -match 'invalid program counter value:\s*0x([0-9a-fA-F]+)' } | Select-Object -First 1
        if ($bad -and -not $t.Halt) { [void]($bad -match '0x([0-9a-fA-F]+)\s*$'); $f += [Convert]::ToInt64($Matches[1], 16) }
        for ($i = 0; $i -lt $f.Count - 1; $i++) {
            $cs = $cases | Where-Object { $_.Pc -eq $f[$i] } | Select-Object -First 1
            if (-not $cs) { continue }
            $q = $f[$i + 1]; $p = $f[$i]
            if ($q -eq $p + 4) { continue }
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
    }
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
    Say '[MARS] 找到：' Cyan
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
        $o = Run-Mars $J (@('nc', 'a', 'mc', 'CompactDataAtZero') + $clArgs + @('dump', '.text', 'HexText', 'code.txt', $asm))
        if (-not (Test-Path code.txt)) {
            Say '[MARS] 汇编失败：' Red
            $o | Where-Object { $_ -match '\S' } | Select-Object -First 6 | ForEach-Object { Say "  $_" Yellow }
            return 1
        }
        $tr = Get-Trace (Run-Mars $J (@('nc', 'mc', 'CompactDataAtZero', '100000') + $clArgs + @($asm)) 'CoLog')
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
    # ---- 统计新指令测到了多少 ----
    # 第 k 条指令是哪条新指令：随机程序按生成时的记录；自己的 .asm 按 .class 里的编码匹配
    $nameAt = @{}
    for ($k = 0; $k -lt $code.Count; $k++) {
        if ($prog) { if ($prog.NewAt.ContainsKey($k)) { $nameAt[$k] = $prog.NewAt[$k] } }
        else { foreach ($n in $news) { if ($n.Mask -ne 0 -and ($code[$k] -band $n.Mask) -eq $n.Val) { $nameAt[$k] = $n.Name; break } } }
    }
    $stat = @()
    $exec = @{}; $jump = @{}
    for ($i = 0; $i -lt $tr.Fetch.Count; $i++) {
        $p = $tr.Fetch[$i]; $k = [int](($p - 0x3000) / 4)
        if (-not $nameAt.ContainsKey($k)) { continue }
        $nm = $nameAt[$k]
        $exec[$nm] = 1 + [int]$exec[$nm]
        if ($i + 1 -lt $tr.Fetch.Count -and $tr.Fetch[$i + 1] -ne $p + 4) { $jump[$nm] = 1 + [int]$jump[$nm] }
    }
    $wr = @{}; $nz = @{}
    foreach ($line in $tr.Log) {
        if ($line -notmatch '^@([0-9a-f]{8}): (.*) <= ([0-9a-f]{8})$') { continue }
        $k = [int](([Convert]::ToInt64($Matches[1], 16) - 0x3000) / 4); $v = $Matches[3]
        if (-not $nameAt.ContainsKey($k)) { continue }
        $nm = $nameAt[$k]
        $wr[$nm] = 1 + [int]$wr[$nm]; if ($v -ne '00000000') { $nz[$nm] = 1 + [int]$nz[$nm] }
    }
    foreach ($n in $news) {
        $e = [int]$exec[$n.Name]; $jp = [int]$jump[$n.Name]
        $s = '{0}：执行 {1} 次' -f $n.Name, $e
        $canJump = (@('rrl', 'rl', 'l') -contains $n.Sig) -or ($n.Rule -ne 'none')
        if ($canJump) { $s += '，跳 {0} 次 / 不跳 {1} 次' -f $jp, ($e - $jp) }
        if (-not $canJump -or [int]$wr[$n.Name] -gt 0) { $s += '，写寄存器/内存 {0} 次（写的值非 0 {1} 次）' -f [int]$wr[$n.Name], [int]$nz[$n.Name] }
        $warn = ($e -lt 5) -or ($canJump -and $n.Sig -ne 'l' -and ($jp -eq 0 -or $jp -eq $e))
        $stat += , @($s, $warn)
    }
    # ---- 写 testbench 和信息 ----
    $simNs = 10 * ($steps + 20) + 40
    @("seed=$seed0", "n=$Total", "steps=$steps", "simns=$simNs") | Set-Content (Join-Path $Work 'info.txt')
    $stat | ForEach-Object { 'stat=' + $_[0] + '|' + $_[1] } | Add-Content (Join-Path $Work 'info.txt')
    $tbPath = Join-Path $Here 'mips_tb.v'
    $ours = (-not (Test-Path $tbPath)) -or ((Get-Content $tbPath -TotalCount 1) -match 'gen\.bat')
    if ($ours) {
        $tb = @(
            '// 由 gen.bat 生成（这一行别删：有它 gen.bat 才会覆盖这个文件）',
            ('// 测试程序 test.asm -> code.txt：{0} 条指令，执行 {1} 条；正确答案 expected.txt' -f $code.Count, $steps),
            '`timescale 1ns/1ps',
            'module mips_tb;',
            '    reg clk = 0;',
            '    reg reset = 1;',
            '',
            '    mips uut (',
            '        .clk(clk),',
            '        .reset(reset)',
            '    );',
            '',
            '    always #5 clk = ~clk;          // 周期 10ns',
            '',
            '    initial begin',
            '        #20 reset = 0;             // 同步复位：复位期间有 5ns、15ns 两个上升沿',
            ('        #{0} $finish;          // 程序执行 {1} 条，多留 20 拍' -f (10 * ($steps + 20)), $steps),
            '    end',
            'endmodule')
        [IO.File]::WriteAllLines($tbPath, [string[]]$tb, (New-Object Text.UTF8Encoding $false))
    }
    Say ''
    $what = if ($userAsm) { "你的程序 $userAsm" } else { "随机程序 test.asm   种子 $seed0   （再生成同一套：gen.bat $Total $seed0）" }
    Say ("[gen] {0}" -f $what) Cyan
    Say ("[gen] {0} 条指令，执行 {1} 条，正确答案 {2} 行（{3} 的逐条写入日志）" -f $code.Count, $steps, @($tr.Log).Count, $J.Name) Cyan
    if ($ours) { Say '[gen] testbench：mips_tb.v（仿真到程序结束自动 $finish）' Cyan }
    else { Say ('[gen] 文件夹里已经有你自己的 mips_tb.v，没覆盖；run.bat 会仿真 {0}ns' -f $simNs) Yellow }
    if (-not $env:CO_QUIET) { foreach ($s in $stat) { Say ('   ' + $s[0] + $(if ($s[1]) { '   <- 偏少/没覆盖到两种情况' } else { '' })) $(if ($s[1]) { 'Yellow' } else { 'Green' }) } }
    return 0
}

# ================================================================
# 左右对比 out.txt 和 expected.txt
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
function Invoke-Compare {
    if (-not (Test-Path expected.txt)) { Say '[compare] 没有 expected.txt：先运行 gen.bat' Red; return 1 }
    $a = Read-Log 'expected.txt'; $b = Read-Log 'out.txt'
    $code = @(Get-Content code.txt -ErrorAction SilentlyContinue | Where-Object { $_ -match '\S' } | ForEach-Object { $_.Trim() })
    $asmLines = Get-AsmLines 'test.asm'
    $n = $a.Count; $m = $b.Count; $W = 34
    $k = 0; while ($k -lt $n -and $k -lt $m -and $a[$k] -eq $b[$k]) { $k++ }
    Say ''
    if ($n -eq 0 -and $m -eq 0) { Say '  两边都没有输出：这个程序什么也没写，或者你的 CPU 没有 $display' Yellow; return 2 }
    if ($k -eq $n -and $k -eq $m) {
        Say ("  全部一致（{0} 行）" -f $n) Green
        $info = Join-Path $Work 'info.txt'
        if (Test-Path $info) {
            foreach ($line in (Get-Content $info | Where-Object { $_ -like 'stat=*' })) {
                $p = $line.Substring(5) -split '\|'
                Say ('   ' + $p[0]) $(if ($p[1] -eq 'True') { 'Yellow' } else { 'DarkGreen' })
            }
        }
        return 0
    }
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
        if ($e -match '^@([0-9a-f]{8}):') { Say ('  正确答案这一行来自  ' + (Describe-Pc $Matches[1] $code $asmLines)) White }
        Say ("     应该是：{0}" -f $e) Green
    } else { Say '     正确答案到这里已经结束，你的 CPU 多写了' Yellow }
    if ($k -lt $m) {
        $g = $b[$k]
        if ($g -match '^@([0-9a-f]{8}):') { Say ('  你的 CPU 这一行来自  ' + (Describe-Pc $Matches[1] $code $asmLines)) White }
        Say ("     你写的：{0}" -f $g) Red
    } else { Say '     你的 CPU 到这里就没有再写了（少写 / 卡住 / 跑飞）' Yellow }
    Say '  ≠ 值或位置不同   < 你少写了   > 你多写了' DarkGray
    return 2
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
