`timescale 1ns/1ps

module mips_processor_tb;

    reg  clk;
    reg  reset;

    wire [31:0] dbg_pc, dbg_aluout, dbg_instr, dbg_result;
    wire        dbg_zero, dbg_regwrite;
    wire [9:0]  ledr;
    wire [23:0] hex;

    integer errors;

    mips_processor uut (
        .clk(clk),
        .reset(reset),
        .ce(1'b1),
        .sw(10'd0),
        .btn(1'b0),
        .counter(32'd0),
        .ledr(ledr),
        .hex(hex),
        .dbg_pc(dbg_pc),
        .dbg_aluout(dbg_aluout),
        .dbg_instr(dbg_instr),
        .dbg_result(dbg_result),
        .dbg_zero(dbg_zero),
        .dbg_regwrite(dbg_regwrite)
    );

    always #5 clk = ~clk;

    task check_reg;
        input [4:0] regnum;
        input [31:0] expected;
        begin
            if (uut.dp.rf.registers[regnum] !== expected) begin
                $display("FAIL: R%0d=%h expected=%h",
                         regnum, uut.dp.rf.registers[regnum], expected);
                errors = errors + 1;
            end
            else
                $display("PASS: R%0d=%h", regnum, uut.dp.rf.registers[regnum]);
        end
    endtask

    initial begin
        clk = 0;
        reset = 1;
        errors = 0;

        #1;
        uut.imem.memory[0]  = 32'h2008000A;
        uut.imem.memory[1]  = 32'h20090006;
        uut.imem.memory[2]  = 32'h01095020;
        uut.imem.memory[3]  = 32'h01095822;
        uut.imem.memory[4]  = 32'h01096024;
        uut.imem.memory[5]  = 32'h01096825;
        uut.imem.memory[6]  = 32'h01098026;
        uut.imem.memory[7]  = 32'h0128882A;
        uut.imem.memory[8]  = 32'h0109902A;
        uut.imem.memory[9]  = 32'hAC080000;
        uut.imem.memory[10] = 32'h8C130000;
        uut.imem.memory[11] = 32'h11080001;
        uut.imem.memory[12] = 32'h2014006F;
        uut.imem.memory[13] = 32'h20140001;
        uut.imem.memory[14] = 32'h15080001;
        uut.imem.memory[15] = 32'h20150002;
        uut.imem.memory[16] = 32'h20160003;
        uut.imem.memory[17] = 32'h15090001;
        uut.imem.memory[18] = 32'h201600DE;
        uut.imem.memory[19] = 32'h20170004;
        uut.imem.memory[20] = 32'h08000016;
        uut.imem.memory[21] = 32'h2017014D;
        uut.imem.memory[22] = 32'h20040005;
        uut.imem.memory[23] = 32'h20050007;
        uut.imem.memory[24] = 32'h08000018;

        repeat (3) @(posedge clk);
        @(negedge clk);
        reset = 0;

        repeat (60) @(posedge clk);
        #1;

        check_reg(8,  32'd10);
        check_reg(9,  32'd6);
        check_reg(10, 32'd16);
        check_reg(11, 32'd4);
        check_reg(12, 32'd2);
        check_reg(13, 32'd14);
        check_reg(16, 32'd12);
        check_reg(17, 32'd1);
        check_reg(18, 32'd0);
        check_reg(19, 32'd10);
        check_reg(20, 32'd1);
        check_reg(21, 32'd2);
        check_reg(22, 32'd3);
        check_reg(23, 32'd4);
        check_reg(4,  32'd5);
        check_reg(5,  32'd7);

        if (uut.dmem.memory[0] !== 32'd10) begin
            $display("FAIL: dmem[0]=%h expected=0000000a", uut.dmem.memory[0]);
            errors = errors + 1;
        end
        else
            $display("PASS: dmem[0]=%h", uut.dmem.memory[0]);

        if (dbg_pc !== 32'd96) begin
            $display("FAIL: final pc=%h expected=00000060", dbg_pc);
            errors = errors + 1;
        end
        else
            $display("PASS: final pc=%h", dbg_pc);

        if (errors == 0)
            $display("ALL PROCESSOR TESTS PASSED");
        else
            $display("PROCESSOR TESTS FAILED: %0d errors", errors);

        $finish;
    end

endmodule
