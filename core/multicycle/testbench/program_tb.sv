`timescale 1ns/1ps
`include "utils.svh"

module program_tb;
    `include "processor_helpers.svh"

    // Sum 3 + 2 + 1, store it, reload it, then consume the load.
    initial begin
        uut.MEM.memory_cells[0] = 32'h00300093; // addi x1, x0, 3
        uut.MEM.memory_cells[1] = 32'h00000113; // addi x2, x0, 0
        uut.MEM.memory_cells[2] = 32'h00110133; // loop: add x2, x2, x1
        uut.MEM.memory_cells[3] = 32'hfff08093; // addi x1, x1, -1
        uut.MEM.memory_cells[4] = 32'h00008463; // beq x1, x0, done
        uut.MEM.memory_cells[5] = 32'hff5ff06f; // jal x0, loop
        uut.MEM.memory_cells[6] = 32'h10202023; // done: sw x2, 256(x0)
        uut.MEM.memory_cells[7] = 32'h10002183; // lw x3, 256(x0)
        uut.MEM.memory_cells[8] = 32'h00218233; // add x4, x3, x2
        start_cpu();
        repeat (80) begin
            @(posedge clk); #1;
            if (uut.PC == 36 && uut.M_CTRL.CTRL_FSM.fsm_current_state ==
                                uut.M_CTRL.CTRL_FSM.FETCH) begin
                `assert_equal(uut.RF.reg_file[1], 0)
                `assert_equal(uut.RF.reg_file[2], 6)
                `assert_equal(uut.MEM.memory_cells[64], 6)
                `assert_equal(uut.RF.reg_file[3], 6)
                `assert_equal(uut.RF.reg_file[4], 12)
                $finish;
            end
        end
        $fatal(1, "Program timed out at PC=%h", uut.PC);
    end

    `SETUP_VCD_DUMP(program_tb)
endmodule
