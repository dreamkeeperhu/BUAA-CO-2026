import mars.ProgramStatement;
import mars.mips.hardware.RegisterFile;
import mars.mips.instructions.InstructionLoad;

public class beqx implements InstructionLoad {
    public String getTemplate() { return "beqx $t0, $t1, label"; }
    public String getDescription() { return "test plugin: same encoding as beq"; }
    public String getFormatStr() { return "B"; }
    public String getEncoding() { return "000100 fffff sssss tttttttttttttttt"; }
    public void simulate(ProgramStatement s) {
        int[] a = s.getOperands();
        if (RegisterFile.getValue(a[0]) == RegisterFile.getValue(a[1])) {
            RegisterFile.setProgramCounter(RegisterFile.getProgramCounter() + (((short) a[2]) << 2));
        }
    }
}
