# P7 · 12 月 7 日 · 第一套

打开 [题面](题目/T1-watchonce.md)，直接在 `CPU` 中的课下模板上作答。

## 本地判分

在本目录运行，需有 Python 3 和 Icarus Verilog（`iverilog`、`vvp`）。

```sh
python3 .judge/check.py CPU
```

判题比较去掉时间和 `$0` 写入后的寄存器、内存写回序列。28 个点里前三个是公开样例。

## 运行样例

需有 Java。在本目录运行：

```sh
java -jar MARS/Mars_watchonce.jar db nc mc CompactLargeText coL1 efc 20000 公开样例/T1/01/test.asm
java -jar MARS/Mars_watchonce.jar db nc mc CompactLargeText coL1 efc p7irq=0x3018 20000 公开样例/T1/03/test.asm
```

样例 03 的 `irq.txt` 指定宏观 PC `0x301c`，给 MARS 的 `p7irq` 参数取该地址减 4。
