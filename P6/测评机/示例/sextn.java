import mars.Globals;
import mars.ProcessingException;
import mars.ProgramStatement;
import mars.Settings;
import mars.mips.hardware.AddressErrorException;
import mars.mips.hardware.RegisterFile;
import mars.mips.instructions.InstructionLoad;
import mars.simulator.DelayedBranch;

public class sextn implements InstructionLoad {
    public String getTemplate() { return "sextn $t0, $t1, $t2"; }
    public String getDescription() { return "从指定位做符号扩展"; }
    public String getFormatStr() { return "R"; }
    public String getEncoding() { return "000000 sssss ttttt fffff 00000 101100"; }
    public void simulate(ProgramStatement s) throws ProcessingException {
        int[] a = s.getOperands();
        int x = RegisterFile.getValue(a[1]), y = RegisterFile.getValue(a[2]);
        RegisterFile.updateRegister(a[0], (x << (31 - (y & 31))) >> (31 - (y & 31)));
    }
}
