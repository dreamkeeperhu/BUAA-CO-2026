# 第 1 步用：只有 P5 指令。换了官方 testbench、把 IM/DM 拿出去之后，先让它全部一致。
    ori  $1, $0, 0x1234
    lui  $2, 0x8000
    ori  $2, $2, 0x0010
    addu $3, $1, $2
    subu $4, $3, $1
    sw   $3, 0($0)
    sw   $4, 4($0)
    lw   $5, 0($0)
    addu $6, $5, $5          # lw 后马上用
    lw   $7, 4($0)
    sw   $7, 8($0)           # lw 后马上存（W→M 转发）
    beq  $4, $2, skip        # 相等，跳
    ori  $8, $0, 8           # 延迟槽
    ori  $9, $0, 9           # 被跳过
skip:
    jal  func
    ori  $10, $0, 10         # 延迟槽
    addu $11, $31, $0
    beq  $0, $0, end
    nop
func:
    addu $12, $31, $10
    jr   $31
    ori  $13, $0, 13
end:
    ori  $14, $0, 14
