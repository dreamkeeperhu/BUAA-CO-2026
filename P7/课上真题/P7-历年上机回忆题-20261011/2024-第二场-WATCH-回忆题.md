# 2024 P7第二场：WATCH（考生回忆整理）

来源：[theUHO，2024-12-11](https://theuho.site/2024/12/11/COexamP7/)。原博客采用CC BY-NC-SA 4.0；本整理保留署名及相同许可。

增加WATCH异常，ExcCode=23。CP0新增两个32位、可由mfc0/mtc0读写的寄存器：

| 编号 | 名称 | 字段 |
|---|---|---|
|18|WatchLo|高16位是取指监视地址，低16位是数据监视地址；均零扩展到32位|
|19|WatchHi|bit0总使能；bit1监视store；bit2监视load；bit3监视PC|

IMWatch：总使能和PC使能打开，指令PC命中监视地址则异常。
DMWatch：总使能及对应load/store使能打开，访问覆盖的任一字节命中数据监视地址则异常。监视地址不保证对齐。

原回忆的`Watch[1]`按同段上下文整理为WatchHi[1]；一处将DM优先级误写为IM，参照[另一位考生Demiurge](https://demiurge-zby.github.io/p/buaa-co-%E4%B8%8A%E6%9C%BA/)核对为下面的DM规则。

优先级：取指AdEL高于IMWatch，IMWatch高于其他同步异常；访存AdEL/AdES高于DMWatch。延迟槽正常记录BD/EPC；受害乘除指令不能改变乘除状态。

回忆未明确复位值、WatchHi保留位语义及全部测试约定，不自行补成“官方要求”。
