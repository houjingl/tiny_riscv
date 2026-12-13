`timescale 1ns/1ps
`include "utils.svh"

module alu_tb;
    `include "processor_helpers.svh"

    integer pc = 0;
    task automatic run_alu(input [31:0] instruction, lhs, rhs, expected);
        uut.MEM.memory_cells[pc/4] = instruction;
        decode(pc, instruction);
        case (instruction[6:0])
            7'h33: step(uut.M_CTRL.CTRL_FSM.EXECUTER);
            7'h13: step(uut.M_CTRL.CTRL_FSM.EXECUTEI);
            7'h37: step(uut.M_CTRL.CTRL_FSM.LUI);
            default: $fatal(1, "Invalid ALU test instruction");
        endcase
        if (instruction[6:0] != 7'h33) begin
            `assert_equal(uut.immExt, rhs)
        end
        `assert_equal(uut.srcA, lhs)
        `assert_equal(uut.srcB, rhs)
        `assert_equal(uut.ALUResult, expected)
        `assert_equal(uut.zeroFlag, (expected == 0))
        pc = pc + 4;
        writeback(instruction[11:7], expected, pc);
    endtask

    initial begin
        start_cpu();
        run_alu(32'h800000b7, 0, 'h80000000, 'h80000000); // lui x1, 0x80000
        run_alu(32'hfff00113, 0, -1, -1);                 // addi x2, x0, -1
        run_alu(32'h002081b3, 'h80000000, -1, 'h7fffffff); // add x3, x1, x2
        run_alu(32'h40218233, 'h7fffffff, -1, 'h80000000); // sub x4, x3, x2
        run_alu(32'h0030a2b3, 'h80000000, 'h7fffffff, 1); // slt x5, x1, x3
        run_alu(32'h0011a2b3, 'h7fffffff, 'h80000000, 0); // slt x5, x3, x1
        run_alu(32'h0030e333, 'h80000000, 'h7fffffff, -1); // or x6, x1, x3
        run_alu(32'h003373b3, -1, 'h7fffffff, 'h7fffffff); // and x7, x6, x3
        run_alu(32'h80000413, 0, -2048, -2048);            // addi x8, x0, -2048
        run_alu(32'h7ff42493, -2048, 2047, 1);             // slti x9, x8, 2047
        run_alu(32'h80042493, -2048, -2048, 0);            // slti x9, x8, -2048
        run_alu(32'h05546513, -2048, 'h55, 'hfffff855);   // ori x10, x8, 85
        run_alu(32'hff057513, 'hfffff855, -16, 'hfffff850); // andi x10, x10, -16
        run_alu(32'h00100013, 0, 1, 1);                    // addi x0, x0, 1
        run_alu(32'h00000fb3, 0, 0, 0);                    // add x31, x0, x0
        $finish;
    end

    `SETUP_VCD_DUMP(alu_tb)
endmodule
