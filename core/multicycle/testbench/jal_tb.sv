`timescale 1ns/1ps
`include "utils.svh"

module jal_tb;
    `include "processor_helpers.svh"

    task automatic jump(input [31:0] pc, instruction, offset);
        decode(pc, instruction);
        `assert_equal(uut.immExt, offset)
        `assert_equal(uut.ALUResult, (pc + offset))
        step(uut.M_CTRL.CTRL_FSM.JAL);
        `assert_equal(uut.PCWrite, 1)
        `assert_equal(uut.Result, (pc + offset))
        `assert_equal(uut.ALUResult, (pc + 4))
        writeback(instruction[11:7], pc + 4, pc + offset);
    endtask

    initial begin
        uut.MEM.memory_cells[0] = 32'h00c000ef; // jal x1, +12
        uut.MEM.memory_cells[3] = 32'hff9ff16f; // jal x2, -8
        uut.MEM.memory_cells[1] = 32'h0080006f; // jal x0, +8
        start_cpu();
        jump(0, 'h00c000ef, 12);
        jump(12, 'hff9ff16f, -8);
        jump(4, 'h0080006f, 8);
        decode(12, 'hff9ff16f);
        `assert_equal(uut.RF.reg_file[1], 4)
        `assert_equal(uut.RF.reg_file[2], 16)
        $finish;
    end

    `SETUP_VCD_DUMP(jal_tb)
endmodule
