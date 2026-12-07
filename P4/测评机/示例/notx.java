import mars.ProgramStatement;
import mars.mips.hardware.RegisterFile;
import mars.mips.instructions.InstructionLoad;
public class notx implements InstructionLoad {
    public String getTemplate() { return "notx $t0, $t1"; }
    public String getDescription() { return "test: GPR[rt] = ~GPR[rs]"; }
    public String getFormatStr() { return "R"; }
    public String getEncoding() { return "110101 sssss fffff 00000 00000 000000"; }
    public void simulate(ProgramStatement s) {
        int[] a = s.getOperands();
        RegisterFile.updateRegister(a[0], ~RegisterFile.getValue(a[1]));
    }
}
