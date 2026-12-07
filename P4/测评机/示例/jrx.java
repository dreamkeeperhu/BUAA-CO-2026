import mars.ProgramStatement;
import mars.mips.hardware.RegisterFile;
import mars.mips.instructions.InstructionLoad;
public class jrx implements InstructionLoad {
    public String getTemplate() { return "jrx $t0"; }
    public String getDescription() { return "test: PC = GPR[rs]"; }
    public String getFormatStr() { return "R"; }
    public String getEncoding() { return "110100 fffff 00000 00000 00000 000000"; }
    public void simulate(ProgramStatement s) {
        int[] a = s.getOperands();
        RegisterFile.setProgramCounter(RegisterFile.getValue(a[0]));
    }
}
