import mars.ProgramStatement;
import mars.mips.hardware.RegisterFile;
import mars.mips.instructions.InstructionLoad;

public class xorx implements InstructionLoad {
    public String getTemplate() { return "xorx $t0, $t1, $t2"; }
    public String getDescription() { return "test plugin: new opcode, rd = rs ^ rt"; }
    public String getFormatStr() { return "R"; }
    public String getEncoding() { return "111101 sssss ttttt fffff 00000 000000"; }
    public void simulate(ProgramStatement s) {
        int[] a = s.getOperands();
        RegisterFile.updateRegister(a[0], RegisterFile.getValue(a[1]) ^ RegisterFile.getValue(a[2]));
    }
}
