import mars.Globals;
import mars.ProcessingException;
import mars.ProgramStatement;
import mars.Settings;
import mars.mips.hardware.AddressErrorException;
import mars.mips.hardware.RegisterFile;
import mars.mips.instructions.InstructionLoad;
import mars.simulator.DelayedBranch;

public class bsltl implements InstructionLoad {
    public String getTemplate() { return "bsltl $t0, $t1, label"; }
    public String getDescription() { return "有符号小于则跳转并链接，不跳则作废延迟槽"; }
    public String getFormatStr() { return "B"; }
    public String getEncoding() { return "010100 fffff sssss tttttttttttttttt"; }
    public void simulate(ProgramStatement s) throws ProcessingException {
        int[] a = s.getOperands();
        int x = RegisterFile.getValue(a[0]), y = RegisterFile.getValue(a[1]);
        int pc = RegisterFile.getProgramCounter();           // 已经是本条地址 + 4
        boolean c = x < y;
        if (c) {
            RegisterFile.updateRegister(31, pc + 4);
            int target = pc + (((short) a[2]) << 2);
            if (Globals.getSettings().getBooleanSetting(Settings.DELAYED_BRANCHING_ENABLED)) DelayedBranch.register(target);
            else RegisterFile.setProgramCounter(target);
        } else {
            RegisterFile.setProgramCounter(pc + 4);      // 作废延迟槽
        }
    }
}
