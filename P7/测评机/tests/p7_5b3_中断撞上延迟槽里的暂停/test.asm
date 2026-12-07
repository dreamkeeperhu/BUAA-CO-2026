# 第 5b 步：延迟槽里的 mflo 被乘除忙卡住，中断落在它身上：气泡带着 BD = 1，
# Cause = 0x80001000，EPC = beq 的 PC（0x3018），回去以后 beq 和延迟槽重新执行。
# 中断: 0x301c
    ori  $1, $0, 0x1001
    mtc0 $1, $12           # 0x3004
    ori  $2, $0, 7         # 0x3008
    ori  $3, $0, 6         # 0x300c
    mult $2, $3            # 0x3010
    ori  $9, $0, 9         # 0x3014
    beq  $0, $0, target    # 0x3018
    mflo $4                 # 0x301c  受害者（延迟槽）
    ori  $6, $0, 6         # 跳过
target:
    ori  $5, $0, 5
end:
    beq  $0, $0, end
    nop

.ktext 0x4180
    mfc0 $26, $13
    mfc0 $27, $14
    andi $25, $26, 0x7c
    bne  $25, $0, h_exc
    nop
    sb   $0, 0x7f20($0)      # 响应中断
    eret
    ori  $23, $0, 23         # eret 后面这两条不执行
    sw   $23, 0x100($0)
h_exc:
    addi $27, $27, 4
    mtc0 $27, $14
    eret
