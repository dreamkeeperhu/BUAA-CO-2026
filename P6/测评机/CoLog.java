// CoLog（P6 版，认识延迟槽结尾；另外报告 HI/LO 被写）：让任何 MARS 都输出逐条写入日志（@PC: $r <= v / @PC: *addr <= v），并输出执行轨迹。
// 用法：java -cp "Mars.jar;CoLog所在目录;本文件夹" CoLog <和平时一样的 MARS 参数>
// 原理：登记成 MARS 的观察者（MARS 自带工具用的同一套机制），然后照常启动 MarsLaunch，
//       所以 cl xxx.class 等参数都由 MARS 自己处理。
// 输出：
//   @0000300c: $ 3 <= 00000003      写寄存器（不输出 $0）
//   @00003010: *00000004 <= 00003000 写内存（半字/字节写输出整个字）
//   #00003010                       取指（执行轨迹，每条指令一行）
//   #halt 00003040                  同一条指令连着取两次 = 跳到自己（程序结束），立刻退出
//   #hl                             这一步写了 HI 或 LO（MARS 里 HI = 33、LO = 34）
// PC 取自"取指"那一次读内存，而不是 PC-4：插件先改 PC 再写 $31 时也不会错。
// 这个 MARS 不通知取指时，退回 PC-4。
import java.util.Observable;
import java.util.Observer;

import mars.MarsLaunch;
import mars.mips.hardware.AccessNotice;
import mars.mips.hardware.Memory;
import mars.mips.hardware.MemoryAccessNotice;
import mars.mips.hardware.Register;
import mars.mips.hardware.RegisterFile;
import mars.simulator.Simulator;
import mars.simulator.SimulatorNotice;

public class CoLog implements Observer {
    private boolean running = false;
    private boolean sawFetch = false;
    private int fetch = 0x3000;
    private int last = -1;
    private int last2 = -1;

    public void update(Observable o, Object arg) {
        if (arg instanceof SimulatorNotice) {
            int a = ((SimulatorNotice) arg).getAction();
            if (a == SimulatorNotice.SIMULATOR_START) running = true;
            else if (a == SimulatorNotice.SIMULATOR_STOP) { running = false; print("#stop"); }
            return;
        }
        if (!running || !(arg instanceof AccessNotice)) return;
        AccessNotice n = (AccessNotice) arg;
        if (n.getAccessType() == AccessNotice.READ) {
            if (!(arg instanceof MemoryAccessNotice)) return;
            int ra = ((MemoryAccessNotice) arg).getAddress();
            if (ra != RegisterFile.getProgramCounter()) return;     // 取指：读的地址就是当前 PC
            sawFetch = true;
            // 有延迟槽：结尾是 END: beq $0,$0,END + nop，取指序列 END, END+4, END… 两条一循环
            if (ra == last || (ra == last2 && last == ra + 4)) {
                print(String.format("#halt %08x", ra));
                System.exit(0);
            }
            last2 = last;
            last = ra;
            fetch = ra;
            print(String.format("#%08x", ra));
            return;
        }
        if (n.getAccessType() != AccessNotice.WRITE) return;
        int pc = sawFetch ? fetch : RegisterFile.getProgramCounter() - 4;
        if (o instanceof Register) {
            Register r = (Register) o;
            int k = r.getNumber();
            if (k == 33 || k == 34) { print("#hl"); return; }
            if (k <= 0 || k > 31) return;
            print(String.format("@%08x: $%2d <= %08x", pc, k, r.getValueNoNotify()));
        } else if (arg instanceof MemoryAccessNotice) {
            MemoryAccessNotice m = (MemoryAccessNotice) arg;
            int addr = m.getAddress();
            if (m.getLength() == 4) {
                print(String.format("@%08x: *%08x <= %08x", pc, addr, m.getValue()));
            } else {
                int al = addr & ~3;
                int w;
                try {
                    w = Memory.getInstance().getWordNoNotify(al);
                } catch (Exception e) {
                    w = m.getValue();
                }
                print(String.format("@%08x: *%08x <= %08x", pc, al, w));
            }
        }
    }

    private static void print(String s) {
        System.out.println(s);
        System.out.flush();
    }

    public static void main(String[] args) {
        CoLog c = new CoLog();
        Simulator.getInstance().addObserver(c);
        RegisterFile.addRegistersObserver(c);
        Memory.getInstance().addObserver(c);
        new MarsLaunch(args);
    }
}
