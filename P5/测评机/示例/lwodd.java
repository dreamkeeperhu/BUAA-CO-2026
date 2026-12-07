import mars.Globals;
import mars.ProcessingException;
import mars.ProgramStatement;
import mars.Settings;
import mars.mips.hardware.AddressErrorException;
import mars.mips.hardware.RegisterFile;
import mars.mips.instructions.InstructionLoad;
import mars.simulator.DelayedBranch;

public class lwodd implements InstructionLoad {
    public String getTemplate() { return "lwodd $t0, -100($t1)"; }
    public String getDescription() { return "读出奇数则写到相邻的寄存器"; }
    public String getFormatStr() { return "I"; }
    public String getEncoding() { return "110010 ttttt fffff ssssssssssssssss"; }
    public void simulate(ProgramStatement s) throws ProcessingException {
        int[] a = s.getOperands();
        int addr = RegisterFile.getValue(a[2]) + ((short) a[1]);
        try {
            int m = Globals.memory.getWord(addr);
            RegisterFile.updateRegister((m & 1) != 0 ? (a[0] ^ 1) : a[0], m);
        } catch (AddressErrorException e) {
            throw new ProcessingException(s, e);
        }
    }
}
