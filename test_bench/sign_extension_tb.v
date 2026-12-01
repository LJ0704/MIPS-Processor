`timescale 1ns/1ps

module sign_extension_tb;

    reg  [15:0] instr;
    wire [31:0] signimm;

    integer errors;

    sign_extend uut (
        .instr(instr),
        .signimm(signimm)
    );

    task check;
        input [15:0] tinstr;
        input [31:0] expected;
        begin
            instr = tinstr;
            #1;
            if (signimm !== expected) begin
                $display("FAIL: instr=%h signimm=%h expected=%h",
                         instr, signimm, expected);
                errors = errors + 1;
            end
            else
                $display("PASS: instr=%h signimm=%h", instr, signimm);
        end
    endtask

    initial begin
        errors = 0;

        check(16'h0000, 32'h00000000);
        check(16'h0005, 32'h00000005);
        check(16'h7FFF, 32'h00007FFF);
        check(16'h1234, 32'h00001234);
        check(16'h8000, 32'hFFFF8000);
        check(16'hFFFF, 32'hFFFFFFFF);
        check(16'hFFFB, 32'hFFFFFFFB);

        if (errors == 0)
            $display("ALL SIGN EXTENSION TESTS PASSED");
        else
            $display("SIGN EXTENSION TESTS FAILED: %0d errors", errors);

        $finish;
    end

endmodule
