import mars.Globals;
import mars.ProcessingException;
import mars.ProgramStatement;
import mars.mips.hardware.AddressErrorException;
import mars.mips.hardware.RegisterFile;
import mars.mips.instructions.InstructionLoad;

public class lwy implements InstructionLoad {
    public String getTemplate() { return "lwy $t0, -100($t1)"; }
    public String getDescription() { return "test plugin: same encoding as lw"; }
    public String getFormatStr() { return "I"; }
    public String getEncoding() { return "100011 ttttt fffff ssssssssssssssss"; }
    public void simulate(ProgramStatement s) throws ProcessingException {
        int[] a = s.getOperands();
        try {
            RegisterFile.updateRegister(a[0], Globals.memory.getWord(RegisterFile.getValue(a[2]) + (short) a[1]));
        } catch (AddressErrorException e) {
            throw new ProcessingException(s, e);
        }
    }
}
