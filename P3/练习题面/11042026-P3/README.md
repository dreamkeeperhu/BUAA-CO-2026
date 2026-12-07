# P3 · 2026-11-04 · 九套独立练习

3 组 × 每组 3 套 = 9 套，每套 3 道新增指令，共 27 题。九套各自使用一份 CPU 工程，套内累加实现，套间互不依赖。

原练习每题使用 10 个测试点，分别测评。

IM 已固定为 12 位地址、4096×32，覆盖 PC=0x3000～0x6ffc 的全部字地址。现有终版底板的线路保持，ROM 清空为 NOP。

| 组/套 | T1 | T2 | T3 |
|---|---|---|---|
| [G1-S1](G1-S1/题目/) | maxs | lwneg | bcarry |
| [G1-S2](G1-S2/题目/) | revbyte | swmins | bsignd |
| [G1-S3](G1-S3/题目/) | clrsb | lwror | bpareq |
| [G2-S1](G2-S1/题目/) | xorctz | swxor | blheq |
| [G2-S2](G2-S2/题目/) | zip16 | lwsats | bsum1 |
| [G2-S3](G2-S3/题目/) | addusat | swlane | bsubneg |
| [G3-S1](G3-S1/题目/) | rorv | lwhsel | bsubset |
| [G3-S2](G3-S2/题目/) | maxub4 | swbitv | bbyteeq |
| [G3-S3](G3-S3/题目/) | bextz | lwblend | bctzlt |
