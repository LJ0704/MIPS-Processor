`timescale 1ns/1ps

module game_program_tb;

    reg  clk, reset, ce;
    reg  [9:0]  sw;
    reg         btn;
    reg  [31:0] counter;

    wire [9:0]  ledr;
    wire [23:0] hex;
    wire [31:0] dbg_pc, dbg_aluout, dbg_instr, dbg_result;
    wire        dbg_zero, dbg_regwrite;

    integer errors;

    mips_processor uut (
        .clk(clk), .reset(reset), .ce(ce),
        .sw(sw), .btn(btn), .counter(counter),
        .ledr(ledr), .hex(hex),
        .dbg_pc(dbg_pc), .dbg_aluout(dbg_aluout), .dbg_instr(dbg_instr),
        .dbg_result(dbg_result), .dbg_zero(dbg_zero), .dbg_regwrite(dbg_regwrite)
    );

    always #5 clk = ~clk;

    task step;
        input integer n;
        integer i;
        begin
            for (i = 0; i < n; i = i + 1) begin
                @(negedge clk); ce = 1'b1;
                @(posedge clk); #1;
                @(negedge clk); ce = 1'b0;
            end
        end
    endtask

    task start;
        input [31:0] secret;
        input [9:0]  guess;
        begin
            reset = 1'b1; ce = 1'b0; sw = guess; counter = secret; btn = 1'b0;
            @(negedge clk); @(negedge clk);
            reset = 1'b0;
        end
    endtask

    task check_reg;
        input [4:0]  regnum;
        input [31:0] expected;
        begin
            if (uut.dp.rf.registers[regnum] !== expected) begin
                $display("FAIL: R%0d=%h expected=%h",
                         regnum, uut.dp.rf.registers[regnum], expected);
                errors = errors + 1;
            end else
                $display("PASS: R%0d=%h", regnum, uut.dp.rf.registers[regnum]);
        end
    endtask

    task check_ledr;
        input [9:0] expected;
        begin
            if (ledr !== expected) begin
                $display("FAIL: ledr=%b expected=%b", ledr, expected);
                errors = errors + 1;
            end else
                $display("PASS: ledr=%b", ledr);
        end
    endtask

    initial begin
        clk = 0; reset = 1; ce = 0; sw = 0; btn = 0; counter = 0;
        errors = 0;

        // --- Preamble: run the first 11 instructions, check ALU results ---
        start(32'd42, 10'd0);
        step(11);
        check_reg(8,  32'd127);  // t0 = 127 (instr 9)
        check_reg(9,  32'd6);    // t1 = 6
        check_reg(10, 32'd16);   // t2 = add
        check_reg(11, 32'd4);    // t3 = sub
        check_reg(12, 32'd2);    // t4 = and
        check_reg(13, 32'd14);   // t5 = or
        check_reg(14, 32'd12);   // t6 = xor
        check_reg(15, 32'd1);    // t7 = slt(t1,t0)
        check_reg(16, 32'd42);   // s0 = secret = counter & 127

        // --- Correct guess ---
        start(32'd42, 10'd42);
        step(100);
        check_ledr(10'd4);
        if (hex[6:0] !== 7'd42) begin
            $display("FAIL: hex guess=%0d expected 42", hex[6:0]);
            errors = errors + 1;
        end else
            $display("PASS: hex guess=42");

        // --- Guess too low -> secret is higher (hint 1) ---
        start(32'd42, 10'd10);
        step(100);
        check_ledr(10'd1);

        // --- Guess too high -> secret is lower (hint 2) ---
        start(32'd42, 10'd100);
        step(100);
        check_ledr(10'd2);

        if (errors == 0)
            $display("ALL GAME PROGRAM TESTS PASSED");
        else
            $display("GAME PROGRAM TESTS FAILED: %0d errors", errors);

        $finish;
    end

endmodule
