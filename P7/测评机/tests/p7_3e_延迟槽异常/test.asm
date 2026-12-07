# 第 3e 步：延迟槽里的指令出事 → Cause.BD = 1，EPC = 跳转指令的 PC（= 出事指令的 PC - 4）。
# 不管跳没跳，只要前一条是 beq / bne / jal / jr，它就在延迟槽里。
# 处理程序：BD = 0 就 EPC + 4；BD = 1 时回到跳转指令会再出一次事，所以回到 $30。
    lui  $5, 0x7fff
    ori  $5, $5, 0xffff        # 注意：la 是伪指令，会用 $1，所以别把要留着的数放 $1
    ori  $3, $0, 1
    # --- 1. beq 跳，槽里 add 溢出 ---
    la   $30, r1
    beq  $0, $0, t1
    add  $10, $5, $3          # Ov，BD = 1
t1:
    ori  $11, $0, 11          # 不执行（处理程序直接去 r1）
r1:
    ori  $12, $0, 12
    # --- 2. beq 不跳，槽里 syscall ---
    la   $30, r2
    beq  $0, $3, r2
    syscall                   # BD = 1
    ori  $13, $0, 13          # 不执行
r2:
    ori  $14, $0, 14
    # --- 3. jal，槽里 lw 不对齐：jal 比它老，$31 照常写 ---
    la   $30, r3
    jal  f3
    lw   $15, 1($0)           # AdEL，BD = 1
r3:
    ori  $16, $0, 16
    beq  $0, $0, n4
    nop
f3:
    ori  $17, $0, 17          # 不执行
n4:
    # --- 4. jr，槽里 sw 写 COUNT：AdES，不写 ---
    la   $30, r4
    la   $1, f4
    ori  $2, $0, 0x7f08
    jr   $1
    sw   $3, 0($2)            # AdES，BD = 1
f4:
    ori  $18, $0, 18          # 不执行
r4:
    ori  $19, $0, 19
    # --- 5. bne 跳，槽里认不出的指令 ---
    la   $30, r5
    bne  $0, $3, r5
    ri                        # RI，BD = 1
r5:
    ori  $20, $0, 20
    # --- 6. 延迟槽正常，跳过去之后那条出事：BD = 0 ---
    ori  $30, $0, 0            # 别写 la $30, 0：MARS 会把它汇编成 addiu，课程指令集里没有，硬件报 RI
    beq  $0, $0, t6
    ori  $21, $0, 21
t6:
    syscall                   # BD = 0，EPC + 4 回来
    ori  $22, $0, 22
    # --- 7. jr 到坏地址，槽里又出事：槽比取指异常老，先报槽的 ---
    la   $30, r7
    ori  $4, $0, 0x3001
    jr   $4
    syscall                   # Syscall，BD = 1
r7:
    ori  $23, $0, 23
    # --- 8. 槽里 mult，前面的跳转后面紧跟出事的指令不影响它 ---
    mult $3, $3
    beq  $0, $0, t8
    mthi $3
t8:
    mfhi $24                  # 1
end:
    beq  $0, $0, end
    nop

.ktext 0x4180
    mfc0 $26, $13
    mfc0 $27, $14
    lui  $25, 0x8000
    and  $25, $26, $25
    bne  $25, $0, bd
    nop
    addi $27, $27, 4
    mtc0 $27, $14
    eret
bd:
    mtc0 $30, $14
    eret
