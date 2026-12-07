# N 皇后计数

## 任务

在 `n × n` 的棋盘上摆 `n` 个皇后，使得任意两个皇后不在同一行、同一列、同一条对角线上。求摆法总数。

按下面给出的 C 代码翻译成 MIPS 汇编，行为必须与它逐条一致。

```c
#include <stdio.h>

int n;
int col[12];
int cnt;

void dfs(int r) {
    int c, i, d, ok;
    if (r == n) {
        cnt = cnt + 1;
        return;
    }
    for (c = 0; c < n; c++) {
        ok = 1;
        for (i = 0; i < r; i++) {
            d = col[i] - c;
            if (d < 0) d = -d;
            if (col[i] == c) ok = 0;
            if (d == r - i) ok = 0;
        }
        if (ok) {
            col[r] = c;
            dfs(r + 1);
        }
    }
}

int main() {
    scanf("%d", &n);
    cnt = 0;
    dfs(0);
    printf("%d\n", cnt);
    return 0;
}
```

## 工程与运行

单个 `.asm` 文件，MARS 运行，从 `main` 开始（`java -jar Mars.jar nc sm 你的文件.asm`）。
允许伪指令。

## 输入输出

输入全部用 `syscall 5` 读取，**每个整数各占一行**，只有一个整数 `n`。

输出一个整数（`syscall 1`），后面跟一个换行（`syscall 11`，字符 10），然后 `syscall 10` 结束。
除此之外不要输出任何字符。

## 数据范围

- `1 ≤ n ≤ 9`

## 样例

| 输入 | 输出 |
|---|---|
| `1` | `1` |
| `4` | `2` |
| `6` | `4` |
| `8` | `92` |
