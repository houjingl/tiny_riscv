`timescale 1ns/1ps
`include "utils.svh"

module beq_tb;
    `include "processor_helpers.svh"

    task automatic branch(input [31:0] pc, instruction, offset, input taken);
        decode(pc, instruction);
        `assert_equal(uut.immExt, offset)
        `assert_equal(uut.ALUResult, (pc + offset))
        step(uut.M_CTRL.CTRL_FSM.BEQ);
        `assert_equal(uut.Result, (pc + offset))
        `assert_equal(uut.zeroFlag, taken)
        `assert_equal(uut.PCWrite, taken)
        step(uut.M_CTRL.CTRL_FSM.FETCH);
        `assert_equal(uut.PC, (taken ? pc + offset : pc + 4))
    endtask

    initial begin
        uut.RF.reg_file[1] = 17;
        uut.RF.reg_file[2] = 18;
        uut.MEM.memory_cells[0] = 32'h00208463; // beq x1, x2, +8
        uut.MEM.memory_cells[1] = 32'h00108463; // beq x1, x1, +8
        uut.MEM.memory_cells[3] = 32'hfe000ce3; // beq x0, x0, -8
        start_cpu();
        branch(0, 'h00208463, 8, 0);
        branch(4, 'h00108463, 8, 1);
        branch(12, 'hfe000ce3, -8, 1);
        decode(4, 'h00108463);
        $finish;
    end

    `SETUP_VCD_DUMP(beq_tb)
endmodule
