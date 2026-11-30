`timescale 1ns/1ps

module data_memory_tb;

    reg         clk;
    reg         WE;
    reg  [31:0] WD;
    reg  [31:0] A;
    wire [31:0] RD;

    integer errors;

    data_memory uut (
        .clock(clk),
        .WE(WE),
        .WD(WD),
        .A(A),
        .RD(RD)
    );

    always #5 clk = ~clk;

    task write_word;
        input [31:0] addr;
        input [31:0] data;
        begin
            @(negedge clk);
            A = addr;
            WD = data;
            WE = 1'b1;
            @(posedge clk);
            #1;
            @(negedge clk);
            WE = 1'b0;
        end
    endtask

    task check;
        input [31:0] addr;
        input [31:0] expected;
        begin
            A = addr;
            #1;
            if (RD !== expected) begin
                $display("FAIL: A=%0d RD=%h expected=%h", addr, RD, expected);
                errors = errors + 1;
            end
            else
                $display("PASS: A=%0d RD=%h", addr, RD);
        end
    endtask

    initial begin
        clk = 0;
        WE = 0;
        WD = 0;
        A = 0;
        errors = 0;

        write_word(32'd0, 32'hDEADBEEF);
        check(32'd0, 32'hDEADBEEF);

        write_word(32'd4, 32'h12345678);
        check(32'd4, 32'h12345678);
        check(32'd0, 32'hDEADBEEF);
        check(32'd7, 32'h12345678);
        check(32'd6, 32'h12345678);

        @(negedge clk);
        A = 32'd0;
        WD = 32'h00000000;
        WE = 1'b0;
        @(posedge clk);
        #1;
        check(32'd0, 32'hDEADBEEF);

        write_word(32'd1020, 32'hCAFEBABE);
        check(32'd1020, 32'hCAFEBABE);
        check(32'd0, 32'hDEADBEEF);

        if (errors == 0)
            $display("ALL DATA MEMORY TESTS PASSED");
        else
            $display("DATA MEMORY TESTS FAILED: %0d errors", errors);

        $finish;
    end

endmodule
