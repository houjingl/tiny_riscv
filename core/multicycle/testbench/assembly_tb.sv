`timescale 1ns/1ps
`include "utils.svh"

module assembly_tb;
    `include "processor_helpers.svh"

    // Expected byte addresses and latencies follow assembly.S.
    task automatic execute(input integer cycles, next_pc);
        integer i;
        reg [31:0] pc;
        pc = uut.PC;
        for (i = 1; i <= cycles; i++) begin
            @(posedge clk); #1;
            if ((uut.M_CTRL.CTRL_FSM.fsm_current_state == uut.M_CTRL.CTRL_FSM.FETCH)
                !== (i == cycles))
                $fatal(1, "Unexpected FETCH timing at PC=%h cycle=%0d", pc, i);
            if (uut.OLDPc !== pc)
                $fatal(1, "Expected instruction PC=%h, got %h", pc, uut.OLDPc);
            if (uut.MemWrite !== (i == 3 && (pc == 28 || pc == 76 || pc == 80)))
                $fatal(1, "Incorrect MemWrite at PC=%h cycle=%0d", pc, i);
        end
        if (uut.PC !== next_pc)
            $fatal(1, "At PC=%h expected next PC=%h, got %h", pc, next_pc, uut.PC);
    endtask

    initial begin
        $readmemh("core/multicycle/testbench/assembly.hex", uut.MEM.memory_cells, 0, 21);
        start_cpu();
        execute(4, 4);
        execute(4, 8);
        execute(4, 12);
        for (integer remaining = 2; remaining >= 0; remaining--) begin
            execute(4, 16); // add
            execute(4, 20); // addi
            `assert_equal(uut.RF.reg_file[1], remaining)
            execute(3, remaining == 0 ? 28 : 24); // beq
            if (remaining != 0) execute(4, 12);   // jal
        end
        `assert_equal(uut.RF.reg_file[2], 6)
        execute(4, 32); // sw
        `assert_equal(uut.MEM.memory_cells[64], 6)
        execute(5, 36); // lw
        `assert_equal(uut.RF.reg_file[4], 6)

        for (integer pc = 36; pc <= 64; pc += 4)
            execute(4, pc + 4);
        `assert_equal(uut.RF.reg_file[5], -6)
        `assert_equal(uut.RF.reg_file[6], 1)
        `assert_equal(uut.RF.reg_file[7], 0)
        `assert_equal(uut.RF.reg_file[8], 32'h123450a5)
        `assert_equal(uut.RF.reg_file[9], 32'hfa)
        `assert_equal(uut.RF.reg_file[10], 32'h123450ff)
        `assert_equal(uut.RF.reg_file[11], 32'ha0)

        execute(4, 76); // jal skips the store at PC=72
        `assert_equal(uut.RF.reg_file[12], 72)
        execute(4, 80);
        execute(4, 84);
        execute(4, 84); // halt loop
        `assert_equal(uut.MEM.memory_cells[64], 6)
        `assert_equal(uut.MEM.memory_cells[65], 32'h123450ff)
        `assert_equal(uut.MEM.memory_cells[66], 32'ha0)
        $finish;
    end

    `SETUP_VCD_DUMP(assembly_tb)
endmodule
