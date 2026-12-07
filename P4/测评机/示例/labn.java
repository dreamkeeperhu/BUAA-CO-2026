import mars.ProgramStatement;
import mars.mips.hardware.RegisterFile;
import mars.mips.instructions.InstructionLoad;

// 测试用：addr = GPR[rs] + ext(imm); result = addr + GPR[rt]; GPR[rt] <- result; result[31]=1 时 PC <- PC + 4 + (ext(imm) << 2)
public class labn implements InstructionLoad {
    public String getTemplate() { return "labn $t0, -100($t1)"; }
    public String getDescription() { return "test plugin: data-dependent jump"; }
    public String getFormatStr() { return "I"; }
    public String getEncoding() { return "110011 ttttt fffff ssssssssssssssss"; }
    public void simulate(ProgramStatement s) {
        int[] a = s.getOperands();
        int imm = (short) a[1];
        int r = RegisterFile.getValue(a[2]) + imm + RegisterFile.getValue(a[0]);
        RegisterFile.updateRegister(a[0], r);
        if (r < 0) RegisterFile.setProgramCounter(RegisterFile.getProgramCounter() + (imm << 2));
    }
}
