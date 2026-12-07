// CoLog7：让官方 P7 版 MARS（它的命令行没有 lg）输出逐条写入日志，格式与官方 tb 相同：
//   @0000300c: $ 3 <= 00000003       写通用寄存器（不输出 $0、HI/LO、CP0）
//   @00003010: *00000004 <= 00003000  写 DM（只输出 0x0000～0x2fff；写 Timer / 0x7f20 不输出，和 tb 一致）
// 用法：java -cp Mars.jar:本目录 CoLog7 nc db ex mc LargeText 100000 test.asm
// 原理：登记成 MARS 的观察者，然后照常启动 MarsLaunch；PC 取自"取指"那一次读内存。
// 另外按课程规格修正官方 MARS 的一处差异：SR 只有 IM(15:10)、EXL(1)、IE(0) 三段，其余位恒 0
// （官方 MARS 会把 mtc0 写进 SR 的其它位原样留着，mfc0 读回来和硬件不一样）。
import java.util.Observable;
import java.util.Observer;

import mars.MarsLaunch;
import mars.mips.hardware.AccessNotice;
import mars.mips.hardware.Coprocessor0;
import mars.mips.hardware.Memory;
import mars.mips.hardware.MemoryAccessNotice;
import mars.mips.hardware.Register;
import mars.mips.hardware.RegisterFile;
import mars.simulator.Simulator;
import mars.simulator.SimulatorNotice;

public class CoLog7 implements Observer {
    private boolean running = false;
    private boolean sawFetch = false;
    private int fetch = 0x3000;
    private boolean masking = false;

    public void update(Observable o, Object arg) {
        if (arg instanceof SimulatorNotice) {
            int a = ((SimulatorNotice) arg).getAction();
            if (a == SimulatorNotice.SIMULATOR_START) running = true;
            else if (a == SimulatorNotice.SIMULATOR_STOP) running = false;
            return;
        }
        if (!running || !(arg instanceof AccessNotice)) return;
        AccessNotice n = (AccessNotice) arg;
        if (n.getAccessType() == AccessNotice.READ) {
            if (!(arg instanceof MemoryAccessNotice)) return;
            int ra = ((MemoryAccessNotice) arg).getAddress();
            if (ra != RegisterFile.getProgramCounter()) return;
            sawFetch = true;
            fetch = ra;
            return;
        }
        if (n.getAccessType() != AccessNotice.WRITE) return;
        if (o instanceof Register && Coprocessor0.getRegisterPosition((Register) o) >= 0) {
            Register r = (Register) o;
            if (r.getNumber() == 12 && !masking) {
                int v = r.getValueNoNotify();
                if ((v & ~0xfc03) != 0) {
                    masking = true;
                    Coprocessor0.updateRegister(12, v & 0xfc03);
                    masking = false;
                }
            }
            return;
        }
        int pc = sawFetch ? fetch : RegisterFile.getProgramCounter() - 4;
        if (o instanceof Register) {
            int k = ((Register) o).getNumber();
            if (k <= 0 || k > 31) return;
            print(String.format("@%08x: $%2d <= %08x", pc, k, ((Register) o).getValueNoNotify()));
        } else if (arg instanceof MemoryAccessNotice) {
            MemoryAccessNotice m = (MemoryAccessNotice) arg;
            int addr = m.getAddress();
            if (addr < 0 || addr > 0x2fff) return;
            int al = addr & ~3;
            int w;
            if (m.getLength() == 4) w = m.getValue();
            else {
                try { w = Memory.getInstance().getWordNoNotify(al); }
                catch (Exception e) { w = m.getValue(); }
            }
            print(String.format("@%08x: *%08x <= %08x", pc, al, w));
        }
    }

    private static void print(String s) {
        System.out.println(s);
        System.out.flush();
    }

    public static void main(String[] args) {
        CoLog7 c = new CoLog7();
        Simulator.getInstance().addObserver(c);
        RegisterFile.addRegistersObserver(c);
        Coprocessor0.addRegistersObserver(c);
        Memory.getInstance().addObserver(c);
        new MarsLaunch(args);
    }
}
