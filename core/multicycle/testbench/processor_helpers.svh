// Include inside each processor testbench.
reg clk = 0;
reg rstn = 0;
always #5 clk = ~clk;

multi_cycle uut (.clk(clk), .rstn(rstn));

task automatic step(input [4:0] state);
    @(posedge clk); #1;
    `assert_equal(uut.M_CTRL.CTRL_FSM.fsm_current_state, state)
    `assert_equal(uut.IRWrite, (state == uut.M_CTRL.CTRL_FSM.FETCH))
    `assert_equal(uut.MemWrite, (state == uut.M_CTRL.CTRL_FSM.MEMWRITE))
    `assert_equal(uut.RegWrite, (state == uut.M_CTRL.CTRL_FSM.ALUWB ||
                                 state == uut.M_CTRL.CTRL_FSM.MEMWB))
endtask

task automatic start_cpu;
    step(uut.M_CTRL.CTRL_FSM.FETCH);
    `assert_equal(uut.PC, 0)
    rstn = 1;
endtask

task automatic decode(input [31:0] pc, instruction);
    `assert_equal(uut.Adr, pc)
    step(uut.M_CTRL.CTRL_FSM.DECODE);
    `assert_equal(uut.OLDPc, pc)
    `assert_equal(uut.PC, (pc + 4))
    `assert_equal(uut.instr, instruction)
endtask

task automatic writeback(input [4:0] rd, input [31:0] value, next_pc);
    step(uut.M_CTRL.CTRL_FSM.ALUWB);
    `assert_equal(uut.Result, value)
    `assert_equal(uut.PC, next_pc)
    step(uut.M_CTRL.CTRL_FSM.FETCH);
    if (rd != 0) begin
        `assert_equal(uut.RF.reg_file[rd], value)
    end
    `assert_equal(uut.PC, next_pc)
endtask
