---
paper: 2025 P2
tags: MIPS, KIncreasing
---
# T2 · KIncreasing


## 题目

给定一个从 0 开始编号、含 n 个正整数的数组 arr，以及一个整数 k。

若对于每个满足 k ≤ i ≤ n−1 的下标 i，都有 `arr[i-k] ≤ arr[i]`，则称 arr 为 K 递增数组。

一次操作可以修改数组中一个元素的值。求使 arr 成为 K 递增数组所需的最少操作次数。

## 输入

- 第 1 行：n，1 ≤ n ≤ 20。
- 接下来 n 行：每行一个数组元素。
- 最后一行：k，1 ≤ k ≤ n−1。

上述联合约束下，有效输入的 n 至少为 2。原题可见文字未另列数组元素的数值上界。

## 输出

一行，一个整数，表示最少操作次数。

## 原题样例 1

输入：

```text
5
5
4
3
2
1
1
```

输出：

```text
4
```

## 原题样例 2

输入：

```text
6
5
3
4
2
6
1
2
```

输出：

```text
3
```

## C 参考代码

原题 PDF 附有 C 参考代码。[HarudogMyLand/BUAA-CO-2025](https://github.com/HarudogMyLand/BUAA-CO-2025)

## 作答要求

使用 MIPS，每题提交一个独立的 `.asm` 文件。请勿使用 `.globl main`，不考虑延迟槽。MARS 内存配置为 **Compact, Data at Address 0**。每个输入整数单独占一行，输出不要附加提示语。

本题原题步数上限为 **200,000**。
