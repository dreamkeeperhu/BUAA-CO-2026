# P7 测评机

需自备北航版 MARS jar 放到 `mars/`。运行 32 个定向用例的 `suite` 无需 MARS。

测 P7 MIPS 微系统：CPU、CP0、异常、外部中断和两个 Timer。被测 CPU 只要求顶层模块是 `mips`，端口与官方 P7 一致。仿真用的是课程下发的官方 testbench。

| 命令 | 做什么 | 要 MARS 吗 |
|---|---|---|
| `suite` | 跑 32 个定向测试，答案随包附带 | 不要 |
| `fuzz` | 生成随机程序，程序里带异常、外部中断和 CP0 读写，逐条和 MARS 对拍，最后打印覆盖统计 | Mars_CO_ext |
| `run` | 单个程序，正确答案和 CPU 输出左右两列对比 | Mars_CO_ext |
| `cross` | 同一个随机程序交给课程 P7 版 MARS、Mars_CO_ext 和 CPU，三方逐行比 | 两个都要 |
| `reset` | 程序运行到每一拍时各复位一次，复位后的输出要和从头跑完全一样 | 不要 |

## 运行环境

- Python 3.8 及以上，只用标准库。
- Icarus Verilog 11 及以上，需要 `iverilog` 和 `vvp` 在 PATH 里。
- Java。
- MARS。包里不附带，按下表自己放进 `mars/` 目录，也可以用环境变量指定。

| 文件 | 从哪来 | 谁用 |
|---|---|---|
| `mars/Mars_CO_ext.jar`（或环境变量 `P7_MARS`） | 开源项目 [Toby-Shi-cloud/Mars-with-BUAA-CO-extension](https://github.com/Toby-Shi-cloud/Mars-with-BUAA-CO-extension) 的 release | `fuzz`、`run`、`cross`：用它汇编，用它的 `efc` 模式出答案，外部中断用 `p7irq=` 模拟 |
| `mars/Mars_p7.jar`（或环境变量 `P7_OFF`） | 课程下发的 P7 版 MARS（Mars_p7.zip 里的 Mars.jar，改个名） | `cross`，以及程序里写了 `# 答案: 官方MARS` 的 `run` |

在 macOS 上测过（Icarus Verilog 13、Java 25）。Linux 和 Windows 没有实测：只要以上工具都在 PATH 里，命令应该是一样的。

## 启动

下面的 `CPU目录` 是放 CPU 源码的文件夹。脚本会把里面所有 `.v` 一起编译；如果某个文件里有模块 `mips_txt`，说明它是自带的 testbench，会自动跳过。头文件也放在这个目录里。

```bash
python3 p7judge.py suite --cpu CPU目录
python3 p7judge.py fuzz  --cpu CPU目录 -n 300
python3 p7judge.py run   --cpu CPU目录 _work/fail/seed_12.asm
python3 p7judge.py run   --cpu CPU目录 tests/p7_4c_受害者在延迟槽
python3 p7judge.py cross --cpu CPU目录 -n 100
python3 p7judge.py reset --cpu CPU目录
```

- `fuzz` 的其他参数：
  - `--start 种子`：从这个种子开始编号，方便多台机器分段跑。
  - `--seed N`：只跑一个种子，用来复现失败。
  - `--size 条数`：每个程序大约多少条指令，默认 320。
- 并行数默认等于 CPU 核数，可以用环境变量 `P7_JOBS` 改。
- 中间文件都放在 `_work/`，随时可以删。`fuzz` 失败的程序存到 `_work/fail/seed_N.asm`，用 `run` 打开就能看两列对比。
- 单独生成一个随机程序：`python3 core/gen7.py 种子 > x.asm`。

### 输出示例

`suite` 每个测试一行，最后汇总：

```
一致  p7_4c_受害者在延迟槽（12 行）
不同  p7_3c_访存异常（102 行）  第 17 行  答案 @00004180: $26 <= 00000014  你的 @00003028: *00000000 <= 56780000
定向测试：29/32 一致。看两列对比：python3 p7judge.py run --cpu … tests/p7_3c_访存异常
```

`fuzz` 跑完先打印两张覆盖表，再给结论：

```
异常 / 中断覆盖（次数）
  异常       AdES:越界 89  AdEL:越界 72  Syscall 69  Ov:add 64  AdEL:算地址溢出 50 …
  延迟槽异常    AdES 77  AdEL 58  Ov 50  RI 23  Syscall 23 …
  中断受害者    exc 10  mtc0 7  bne 5  sw 4  jr 4  multu 3  延迟槽里的 mult 1 …
  中断       51 个程序有外部中断
冒险覆盖：每格 = 该组合被测到的次数（隔 1/2/3 条）
                      R            I          lui           ld   …        c0
R.rs           71/72/44     88/66/62     31/23/26    127/17/10   …    276/11/6
…
全部通过：60 个程序，共 19554 行写入全部一致
```

## 怎么比

- 输出格式就是官方 testbench 打印的两种行：`@PC: $寄存器 <= 值` 和 `@PC: *地址 <= 值`。行首的时间不参与比较，写 `$0` 的行也不比。
- 同一时刻 testbench 可能同时打印一行写寄存器和一行写内存，先后顺序因仿真器而异。写寄存器的那条指令在 W 级，比在 M 级写内存的那条更老，所以一律把写寄存器的行排在前面。
- 外部中断用官方中断版 testbench：宏观 PC 第一次等于 `target_pc` 时拉高 `interrupt`，处理程序写 `0x7f20` 后放下。脚本把 `target_pc` 改成从 `irq.txt` 读取，这样编译一次就能跑所有程序；`irq.txt` 写 `ffffffff` 表示不给外部中断。
- 程序里有 `.ktext 0x4180` 时，异常处理程序的机器码会接到 `code.txt` 中 0x4180 对应的那一行。

### `run` 的答案从哪来

优先级从高到低：

1. 和 `.asm` 同名的 `.expected.txt`，也就是手写的答案。
2. 程序里写了 `# 答案: 官方MARS`：用课程 P7 版 MARS 的 `ex` 模式出答案。
3. 都没有：用 Mars_CO_ext 的 `efc` 模式出答案。

程序里写一行 `# 中断: 0x3010`，就会在宏观 PC 等于 0x3010 时给外部中断。Mars_CO_ext 那边对应 `p7irq=0x300c`，即中断前一条指令的地址，脚本自动减 4。如果中断前一条不是顺序执行过来的（例如 eret 的返回点），要另写一行 `# MARS中断: 0x实际前一条的地址`。

## 随机程序怎么覆盖异常和中断（`core/gen7.py`）

底子是 P6 的生成器 `core/gen.py`：28 条指令，寄存器取值专挑边界，写者和读者之间相隔 1～3 条的组合尽量都出现。P7 在它上面加了下面这些。

- **CP0**
  - `mfc0`、`mtc0` 读写 SR 和 EPC。`mfc0` 当写者、`mtc0` 当读者参与冒险组合（表里的 `c0`、`c0.rt`）。
  - `jal` → `mtc0 $31` → `mfc0` → `jr` 这样的链条。
  - 主程序里的 `eret` 紧跟在 `mtc0 EPC` 之后，中间隔 0～2 条。
- **同步异常**，每种都按触发原因分开出：
  - Ov：add、addi、sub 各自溢出。
  - AdEL 和 AdES：
    - 地址不对齐；
    - 地址越界（DM、Timer、中断发生器之间的空洞，以及 0x7f0c、0x7f1c 这种边界）；
    - 用 `lh`、`lb`、`sh`、`sb` 访问 Timer；
    - 写 Timer 的 COUNT；
    - 算地址时加法溢出。
  - Syscall。
  - RI：MARS 不认机器码不合法的指令，所以用三条假指令触发。它们的机器码分别是 `0xfc000000`、`0x0000003f`、`0x7c000000`，在硬件上都是不认识的指令。涉及 RI 的 MARS 对拍需自备扩展 jar 放到 `mars/ri/`。
  - 取指异常：`jr` 或 `eret` 跳到不对齐的地址或 IM 范围外。
- **延迟槽里的异常**：`beq`、`bne`、`jal`、`jr` 的延迟槽里放会出异常的指令，检查 BD = 1、EPC 等于跳转指令的地址。
- **异常前后的乘除单元**：出异常的指令前面紧挨着乘除指令，或者后面紧跟着乘除指令。后一种检查受害者后面的乘除指令不会生效。
- **外部中断**：每个程序最多一个受害者，因为官方 tb 只触发一次。受害者优先挑容易出错的指令：
  - 会出异常的指令；
  - `mtc0`、`mfc0`；
  - 跳转指令和延迟槽里的指令；
  - `sw`、乘除、`mfhi`、`mflo`。
- **Timer**：读写 CTRL、PRESET、COUNT。
- **统一的处理程序**：
  - 先把 Cause 读进 `$26`，EPC 读进 `$27`，这样两者都会出现在输出里，等于直接比较了 Cause 和 EPC。
  - 中断：写 `0x7f20`，然后返回。
  - 同步异常：EPC + 4 后返回。延迟槽和取指异常没法用 EPC + 4 回去，由主程序事先把返回地址放在 `$30` 里。

为了和 MARS 对得上，有几处刻意避开了，因为这几处是 MARS 的模型和硬件本来就不一样，不是 CPU 的错：

- 中断只在 IE = 1、EXL = 0 时到来。
- 中断受害者的前一条必须是顺序执行过来的，而且不能是异常指令、`mfc0` 或 `eret`。
- Timer 不开计数。MARS 按指令条数计时，硬件按周期计时。

这几种情况改由定向测试覆盖。

## 定向测试（`tests/`）

每个测试一个目录，里面有：

- `test.asm`：源程序，开头的注释写了它测什么、为什么这么测；
- `code.txt`：机器码，ktext 已经拼在 0x4180；
- `expected.txt`：答案；
- `irq.txt`：中断 tb 的 `target_pc`。

答案大多由 Mars_CO_ext 出。有三类例外：

| 测试 | 答案来源 | 原因 |
|---|---|---|
| `p7_5b4`、`p7_5b5` | 手写 | MARS 表达不了中断落在 eret 的返回点；打开 IE 时 MARS 比流水线晚一条受理 |
| `p7_5d`、`p7_5e` | 课程 P7 版 MARS | Mars_CO_ext 收不到 Timer 模式 1 只亮一拍的 IRQ |
| `p7_5a` | Mars_CO_ext，但字节访存用 0x2ffd，不用 0x2fff | 两个 MARS 都把字节地址 0x2fff 当越界；按规格它在 DM 范围内 |

| 分组 | 测什么 |
|---|---|
| `p6_0`～`p6_4` | P5、P6 回归：运算、`bne`、字节访存、乘除 |
| `p7_1`、`p7_2` | 新接口、系统桥、两个 Timer；CP0 与 `mfc0`、`mtc0`、`eret`，不含异常 |
| `p7_3a`～`p7_3e` | syscall、RI、溢出、访存异常、取指异常、延迟槽里的异常 |
| `p7_4a`～`p7_4h` | 外部中断，受害者分别是普通指令、`sw`、延迟槽里的指令、跳转本身、syscall；IE = 0 时屏蔽，EXL = 1 时不受理；Timer 中断 |
| `p7_5a` | 中断发生器 0x7f20～0x7f23 的读写 |
| `p7_5b1`～`p7_5b5` | 中断撞上各种暂停：M 级是气泡时也要受理，气泡要带着被卡住那条指令的 PC 和 BD |
| `p7_5c1`～`p7_5c3` | 精确异常里乘除单元的规定 |
| `p7_5d` | Timer 模式 1 自动重装，主程序在暂停循环里等 |
| `p7_5e` | 4096 条指令从 0x3000 排满到 0x6ffc，中间顺序穿过 0x4180 |
| `p7_5f` | 照指导书框架写的处理程序：保存和恢复现场，外加中断 |

## 运行中复位（`reset`）

在官方普通 tb 上加了一个 `+rst=时刻` 参数，在那一刻拉高 reset 两拍。时刻从第一次复位放开开始，每一拍取一次，覆盖整个运行过程。每个复位点检查两件事：

- 复位前已经打印的内容，是完整输出的前缀；
- 复位后打印的内容，和从头跑一遍完全一样。也就是说 CP0、Timer、HI/LO 和流水线都回到了初值。

默认用所有不带外部中断的定向测试，因为官方中断 tb 只触发一次，复位后不会再来。

## 文件

```
p7judge.py          入口：suite / fuzz / run / cross / reset
core/gen.py         随机程序生成器（P6：28 条指令、冒险组合）
core/gen7.py        P7 生成器：在 gen.py 上加 CP0、异常、延迟槽异常、外部中断、Timer
core/common.py      输出规范化、覆盖统计
core/compare.py     两列对比显示
tb/mips_tb.v        课程官方 P7 普通 testbench（原样）
tb/tb_interrupt.v   课程官方 P7 中断 testbench（原样）
mars/CoLog7.java    让课程 P7 版 MARS 输出逐条写入日志（按下文用 JDK 本地编译）
mars/ri/            可选，本地自备的 RI 指令扩展 jar
tests/              32 个定向测试
```

### CoLog7 做什么

课程 P7 版 MARS 的命令行不能输出逐条写入日志，所以用 CoLog7 包一层。它在 MARS 里登记为观察者，记录每一次写寄存器和写 DM，再照常启动 MARS。

用法：`java -cp Mars_p7.jar:mars CoLog7 nc db ex mc LargeText 100000 x.asm`（Windows 上把 `:` 换成 `;`）。

另外，它按课程规格屏蔽 SR 的未实现位。SR 只有 IM、EXL、IE 三段；官方 MARS 会把 `mtc0` 写进其他位的值原样保留，`mfc0` 读回来就和硬件不一样。

## 哪些是自己写的

- **自己写的**：
  - `p7judge.py`；
  - `core/` 下全部文件；
  - `mars/CoLog7.java`；
  - `tests/` 里 32 个测试程序，以及其中手写的答案。
- **别人的，原样使用**：
  - `tb/` 下的两个 testbench：课程下发的官方文件。
  - Mars_CO_ext.jar：Toby-Shi-cloud 的开源项目，不随包附带。
  - 课程 P7 版 MARS：课程下发，不随包附带。
