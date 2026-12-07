# 第 2 步：CP0 + mfc0 / mtc0 / eret。这里没有任何异常。
# 注意：这一步还没有中断源（Timer 不开、interrupt 恒 0），所以 SR 写成什么都不会进处理程序。
    # --- 1. SR 的掩码：只有 IM[15:10]、EXL[1]、IE[0] 能写进去 ---
    lui  $1, 0xffff
    ori  $1, $1, 0xffff
    mtc0 $1, $12
    mfc0 $2, $12              # fc03
    mtc0 $0, $12
    mfc0 $3, $12              # 0
    ori  $1, $0, 0x5401       # IM 里 1 0101 + IE
    mtc0 $1, $12
    mfc0 $4, $12              # 5401
    # （Cause 不能用 mtc0 写。MARS 在这点上不照课程规定，官方测试也从不写 Cause，这里不测）
    # --- 2. EPC 32 位全能写 ---
    lui  $1, 0x1234
    ori  $1, $1, 0x5678
    mtc0 $1, $14
    mfc0 $6, $14
    # --- 3. mfc0 像 lw：读出来紧跟着用，要停一拍 ---
    mfc0 $7, $14
    addu $8, $7, $7
    mfc0 $9, $12
    ori  $10, $9, 1           # 隔 0 条
    mfc0 $11, $14
    nop
    or   $12, $11, $0         # 隔 1 条
    # --- 4. mtc0 的值要从前面转发过来 ---
    ori  $13, $0, 0x0c00
    mtc0 $13, $12             # E→M 还是 M→W，都要拿到 0x0c00
    mfc0 $14, $12
    lui  $15, 0xabcd
    ori  $15, $15, 0x0100
    nop
    mtc0 $15, $14
    mfc0 $16, $14
    # --- 5. eret：跳到 EPC，没有延迟槽，后面那条不执行 ---
    la   $1, back1
    mtc0 $1, $14
    nop
    nop
    nop
    eret                      # EPC 早就写好了，不用停
    ori  $17, $0, 17          # 不执行
    ori  $18, $0, 18          # 不执行
back1:
    ori  $19, $0, 19
    # --- 6. mtc0 EPC 紧跟 eret：eret 必须等 mtc0 写完 EPC ---
    la   $1, back2
    mtc0 $1, $14
    eret
    ori  $20, $0, 20          # 不执行
back2:
    ori  $21, $0, 21
    # --- 7. EPC 的值从前面转发给 mtc0，再马上 eret ---
    la   $22, back3
    mtc0 $22, $14
    eret
    ori  $23, $0, 23          # 不执行
back3:
    mfc0 $24, $14
    # --- 8. eret 把 EXL 清 0 ---
    ori  $1, $0, 0x0002
    mtc0 $1, $12              # 只开 EXL
    la   $1, back4
    mtc0 $1, $14
    eret
    nop
back4:
    mfc0 $25, $12             # 0
    ori  $26, $0, 26
