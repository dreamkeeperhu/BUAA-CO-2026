# 第 4 步：受害者是一条普通指令：它先不执行，处理完回来再执行。EPC = 它的 PC。
# 中断: 0x3010
    ori  $1, $0, 0x1001       # SR：IM[12]（外部中断那根线）+ IE
    mtc0 $1, $12
    ori  $2, $0, 2
    ori  $3, $0, 3
    ori  $4, $0, 4            # 受害者
    ori  $5, $0, 5
    addu $6, $4, $5
    mfc0 $7, $12              # 回来以后 EXL 已经清 0：0x1001
    mfc0 $8, $13              # 0x7f20 已写，IP 清掉了；ExcCode 还是上次的 0
end:
    beq  $0, $0, end
    nop

.ktext 0x4180
    mfc0 $26, $13             # Cause：外部中断时是 0x1000（IP[12] = 1，ExcCode = 0）
    mfc0 $27, $14
    andi $25, $26, 0x7c
    bne  $25, $0, exc
    nop
    ori  $25, $0, 0x7f20
    sw   $0, 0($25)           # 中断：写 0x7f20 告诉 tb "处理完了"，EPC 不加 4
    eret
exc:
    addi $27, $27, 4          # 同步异常：EPC + 4
    mtc0 $27, $14
    eret
