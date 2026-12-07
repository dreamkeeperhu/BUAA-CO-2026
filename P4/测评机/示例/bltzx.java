import mars.ProgramStatement;
import mars.mips.hardware.RegisterFile;
import mars.mips.instructions.InstructionLoad;
public class bltzx implements InstructionLoad {
    public String getTemplate() { return "bltzx $t0, label"; }
    public String getDescription() { return "test: branch if GPR[rs] < 0"; }
    public String getFormatStr() { return "B"; }
    public String getEncoding() { return "110110 fffff 00000 ssssssssssssssss"; }
    public void simulate(ProgramStatement s) {
        int[] a = s.getOperands();
        if (RegisterFile.getValue(a[0]) < 0)
            RegisterFile.setProgramCounter(RegisterFile.getProgramCounter() + (((short) a[1]) << 2));
    }
}
