# 第 5c 步（精确异常里乘除单元的规定）：受害者在 M 级时 mthi 在 E 级，还没改 HI，就不能改。
# 处理程序读 HI 必须是旧值 0x22；回来后 mthi 再执行，mfhi 读到 0x33。
# 中断: 0x3014
    ori  $1, $0, 0x1001
    mtc0 $1, $12           # 0x3004
    ori  $2, $0, 0x22      # 0x3008
    mthi $2                 # 0x300c
    ori  $3, $0, 0x33      # 0x3010
    ori  $4, $0, 4         # 0x3014  受害者
    mthi $3                 # 0x3018  这时在 E 级
    mfhi $5
end:
    beq  $0, $0, end
    nop
.ktext 0x4180
    mfc0 $26, $13
    mfc0 $27, $14
    mfhi $24
    sb   $0, 0x7f20($0)
    eret
