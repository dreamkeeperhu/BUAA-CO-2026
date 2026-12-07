import mars.Globals;
import mars.ProcessingException;
import mars.ProgramStatement;
import mars.Settings;
import mars.mips.hardware.AddressErrorException;
import mars.mips.hardware.RegisterFile;
import mars.mips.instructions.InstructionLoad;
import mars.simulator.DelayedBranch;

// 乘累加：{HI, LO} <- {HI, LO} + GPR[rs] * GPR[rt]（有符号）。MARS 里 HI = 33、LO = 34。
public class mac implements InstructionLoad {
    public String getTemplate() { return "mac $t1, $t2"; }
    public String getDescription() { return "有符号乘累加到 HI LO"; }
    public String getFormatStr() { return "R"; }
    public String getEncoding() { return "000000 fffff sssss 00000 00000 111110"; }
    public void simulate(ProgramStatement s) throws ProcessingException {
        int[] a = s.getOperands();
        long acc = ((long) RegisterFile.getValue(33) << 32) | (RegisterFile.getValue(34) & 0xffffffffL);
        acc += (long) RegisterFile.getValue(a[0]) * (long) RegisterFile.getValue(a[1]);
        RegisterFile.updateRegister(33, (int) (acc >> 32));
        RegisterFile.updateRegister(34, (int) acc);
    }
}
