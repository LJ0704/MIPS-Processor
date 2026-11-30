`timescale 1ns/1ps

module instruction_memory_tb;

    reg  [31:0] A;
    wire [31:0] RD;

    integer errors;

    instruction_memory uut (
        .A(A),
        .RD(RD)
    );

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
        A = 0;
        errors = 0;

        #1;
        uut.memory[0]   = 32'h2008000A;
        uut.memory[1]   = 32'h20090006;
        uut.memory[2]   = 32'h01095020;
        uut.memory[100] = 32'hDEADBEEF;

        check(32'd0,   32'h2008000A);
        check(32'd4,   32'h20090006);
        check(32'd8,   32'h01095020);
        check(32'd400, 32'hDEADBEEF);
        check(32'd403, 32'hDEADBEEF);
        check(32'd402, 32'hDEADBEEF);

        if (errors == 0)
            $display("ALL INSTRUCTION MEMORY TESTS PASSED");
        else
            $display("INSTRUCTION MEMORY TESTS FAILED: %0d errors", errors);

        $finish;
    end

endmodule
