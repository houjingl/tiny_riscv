`timescale 1ns/1ps
`include "utils.svh"

module sw_tb;
    `include "processor_helpers.svh"

    task automatic store_word(input [31:0] pc, instruction, offset, addr, data);
        decode(pc, instruction);
        `assert_equal(uut.immExt, offset)
        step(uut.M_CTRL.CTRL_FSM.MEMADR);
        `assert_equal(uut.srcA, 'ha8)
        `assert_equal(uut.srcB, offset)
        `assert_equal(uut.ALUResult, addr)
        step(uut.M_CTRL.CTRL_FSM.MEMWRITE);
        `assert_equal(uut.Adr, addr)
        `assert_equal(uut.memDataWt, data)
        `assert_equal(uut.MEM.memory_cells[addr/4], 0)
        step(uut.M_CTRL.CTRL_FSM.FETCH);
        `assert_equal(uut.MEM.memory_cells[addr/4], data)
        `assert_equal(uut.PC, (pc + 4))
    endtask

    initial begin
        uut.RF.reg_file[2] = 'ha8;
        uut.RF.reg_file[3] = 'hdeadbeef;
        uut.RF.reg_file[4] = 'hcafebabe;
        uut.MEM.memory_cells[0] = 32'h00312023; // sw x3, 0(x2)
        uut.MEM.memory_cells[1] = 32'h00412223; // sw x4, 4(x2)
        uut.MEM.memory_cells[2] = 32'hfe312c23; // sw x3, -8(x2)
        uut.MEM.memory_cells[3] = 32'h00412283; // lw x5, 4(x2)
        for (integer i = 40; i <= 43; i++) uut.MEM.memory_cells[i] = 0;
        start_cpu();
        store_word(0, 'h00312023, 0, 'ha8, 'hdeadbeef);
        store_word(4, 'h00412223, 4, 'hac, 'hcafebabe);
        store_word(8, 'hfe312c23, -8, 'ha0, 'hdeadbeef);
        `assert_equal(uut.MEM.memory_cells[41], 0)
        decode(12, 'h00412283);
        step(uut.M_CTRL.CTRL_FSM.MEMADR);
        step(uut.M_CTRL.CTRL_FSM.MEMREAD);
        step(uut.M_CTRL.CTRL_FSM.MEMWB);
        step(uut.M_CTRL.CTRL_FSM.FETCH);
        `assert_equal(uut.RF.reg_file[5], 'hcafebabe)
        $finish;
    end

    `SETUP_VCD_DUMP(sw_tb)
endmodule
