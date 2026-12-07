// CoLog：让任何 MARS 都输出逐条写入日志（@PC: $r <= v / @PC: *addr <= v）。
// 用法：java -cp "Mars.jar;CoLog所在目录;本文件夹" CoLog <和平时一样的 MARS 参数>
// 原理：登记成 MARS 的观察者（MARS 自带工具用的同一套机制），模拟开始后，寄存器/内存每被写一次就打印一行，
// 然后照常启动 MarsLaunch，所以 cl xxx.class 等参数都由 MARS 自己处理。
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

    public void update(Observable o, Object arg) {
        if (arg instanceof SimulatorNotice) {
            int a = ((SimulatorNotice) arg).getAction();
            if (a == SimulatorNotice.SIMULATOR_START) running = true;
            else if (a == SimulatorNotice.SIMULATOR_STOP) running = false;
            return;
        }
        if (!running || !(arg instanceof AccessNotice)) return;
        if (((AccessNotice) arg).getAccessType() != AccessNotice.WRITE) return;
        // MARS 先把 PC 加 4 再执行指令，所以正在执行的指令地址 = PC - 4
        int pc = RegisterFile.getProgramCounter() - 4;
        if (o instanceof Register) {
            Register r = (Register) o;
            int n = r.getNumber();
            if (n <= 0 || n > 31) return;
            print(String.format("@%08x: $%2d <= %08x", pc, n, r.getValueNoNotify()));
        } else if (arg instanceof MemoryAccessNotice) {
            MemoryAccessNotice m = (MemoryAccessNotice) arg;
            int addr = m.getAddress();
            if (m.getLength() == 4) {
                print(String.format("@%08x: *%08x <= %08x", pc, addr, m.getValue()));
            } else {
                // 写半字/字节：按字对齐地址 + 写完后的整个字输出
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
