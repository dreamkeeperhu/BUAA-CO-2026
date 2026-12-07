import mars.ProgramStatement;
import mars.mips.hardware.RegisterFile;
import mars.mips.instructions.InstructionLoad;

public class orix implements InstructionLoad {
    public String getTemplate() { return "orix $t0, $t1, 100"; }
    public String getDescription() { return "test plugin: same encoding as ori"; }
    public String getFormatStr() { return "I"; }
    public String getEncoding() { return "001101 sssss fffff tttttttttttttttt"; }
    public void simulate(ProgramStatement s) {
        int[] a = s.getOperands();
        RegisterFile.updateRegister(a[0], RegisterFile.getValue(a[1]) | (a[2] & 0xffff));
    }
}
