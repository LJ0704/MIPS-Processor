`timescale 1ns/1ps

module alu_control_tb;

    reg  [1:0] aluop;
    reg  [5:0] funct;
    wire [2:0] alucontrol;

    integer errors;

    alu_control uut (
        .aluop(aluop),
        .funct(funct),
        .alucontrol(alucontrol)
    );

    task check;
        input [1:0] op;
        input [5:0] fn;
        input [2:0] expected;
        begin
            aluop = op;
            funct = fn;
            #1;
            if (alucontrol !== expected) begin
                $display("FAIL: aluop=%b funct=%h alucontrol=%b expected=%b",
                         aluop, funct, alucontrol, expected);
                errors = errors + 1;
            end
            else
                $display("PASS: aluop=%b funct=%h alucontrol=%b",
                         aluop, funct, alucontrol);
        end
    endtask

    initial begin
        errors = 0;

        check(2'b00, 6'b000000, 3'b010);
        check(2'b00, 6'b100000, 3'b010);
        check(2'b01, 6'b000000, 3'b110);
        check(2'b01, 6'b100010, 3'b110);

        check(2'b10, 6'b100000, 3'b010);
        check(2'b10, 6'b100010, 3'b110);
        check(2'b10, 6'b100100, 3'b000);
        check(2'b10, 6'b100101, 3'b001);
        check(2'b10, 6'b101010, 3'b111);
        check(2'b10, 6'b100110, 3'b100);
        check(2'b10, 6'b000000, 3'b010);

        check(2'b11, 6'b100000, 3'b010);

        if (errors == 0)
            $display("ALL ALU CONTROL TESTS PASSED");
        else
            $display("ALU CONTROL TESTS FAILED: %0d errors", errors);

        $finish;
    end

endmodule
