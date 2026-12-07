import mars.ProgramStatement;
import mars.mips.hardware.RegisterFile;
import mars.mips.instructions.InstructionLoad;

public class addx implements InstructionLoad {
    public String getTemplate() { return "addx $t0, $t1, $t2"; }
    public String getDescription() { return "test plugin: same encoding as addu"; }
    public String getFormatStr() { return "R"; }
    public String getEncoding() { return "000000 sssss ttttt fffff 00000 100001"; }
    public void simulate(ProgramStatement s) {
        int[] a = s.getOperands();
        RegisterFile.updateRegister(a[0], RegisterFile.getValue(a[1]) + RegisterFile.getValue(a[2]));
    }
}
