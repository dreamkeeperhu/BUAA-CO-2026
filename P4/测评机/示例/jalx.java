import mars.ProgramStatement;
import mars.mips.hardware.RegisterFile;
import mars.mips.instructions.InstructionLoad;
public class jalx implements InstructionLoad {
    public String getTemplate() { return "jalx label"; }
    public String getDescription() { return "test: set PC first, then write $31"; }
    public String getFormatStr() { return "J"; }
    public String getEncoding() { return "011101 ffffffffffffffffffffffffff"; }
    public void simulate(ProgramStatement s) {
        int[] a = s.getOperands();
        int ret = RegisterFile.getProgramCounter();
        RegisterFile.setProgramCounter((RegisterFile.getProgramCounter() & 0xf0000000) | (a[0] << 2));
        RegisterFile.updateRegister(31, ret);
    }
}
