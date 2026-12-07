import mars.Globals;
import mars.ProcessingException;
import mars.ProgramStatement;
import mars.Settings;
import mars.mips.hardware.AddressErrorException;
import mars.mips.hardware.RegisterFile;
import mars.mips.instructions.InstructionLoad;
import mars.simulator.DelayedBranch;

// 读一个字节，零扩展写 rt（地址不用对齐）
public class lbz implements InstructionLoad {
    public String getTemplate() { return "lbz $t0, -100($t1)"; }
    public String getDescription() { return "读字节零扩展"; }
    public String getFormatStr() { return "I"; }
    public String getEncoding() { return "111011 ttttt fffff ssssssssssssssss"; }
    public void simulate(ProgramStatement s) throws ProcessingException {
        int[] a = s.getOperands();
        int addr = RegisterFile.getValue(a[2]) + ((short) a[1]);
        try {
            RegisterFile.updateRegister(a[0], Globals.memory.getByte(addr) & 0xff);
        } catch (AddressErrorException e) {
            throw new ProcessingException(s, e);
        }
    }
}
