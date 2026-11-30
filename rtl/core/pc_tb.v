`timescale 1ns/1ps

module pc_tb;

    reg  [31:0] next_pc;
    reg         reset;
    reg         clk;
    wire [31:0] pc;

    integer errors;

    program_counter uut (
        .next_pc(next_pc),
        .reset(reset),
        .clk(clk),
        .ce(1'b1),
        .pc(pc)
    );

    always #5 clk = ~clk;

    task check;
        input [31:0] expected;
        begin
            #1;
            if (pc !== expected) begin
                $display("FAIL: pc=%h expected=%h", pc, expected);
                errors = errors + 1;
            end
            else
                $display("PASS: pc=%h", pc);
        end
    endtask

    initial begin
        clk = 0;
        reset = 1;
        next_pc = 32'hDEADBEEF;
        errors = 0;

        @(posedge clk);
        check(32'd0);

        next_pc = 32'd100;
        @(posedge clk);
        check(32'd0);

        @(negedge clk);
        reset = 0;
        next_pc = 32'd4;
        @(posedge clk);
        check(32'd4);

        @(negedge clk);
        next_pc = 32'd8;
        @(posedge clk);
        check(32'd8);

        @(negedge clk);
        next_pc = 32'h12345678;
        #2;
        check(32'd8);

        @(posedge clk);
        check(32'h12345678);

        if (errors == 0)
            $display("ALL PC TESTS PASSED");
        else
            $display("PC TESTS FAILED: %0d errors", errors);

        $finish;
    end

endmodule
