`timescale 1ns/1ps

module control_tb;

    reg  [5:0] opcode;
    wire       regwrite, regdst, branch, branch_ne, jump;
    wire       memtoreg, memwrite, alusrc;
    wire [1:0] aluop;

    integer errors;

    control uut (
        .opcode(opcode),
        .regwrite(regwrite),
        .regdst(regdst),
        .branch(branch),
        .branch_ne(branch_ne),
        .jump(jump),
        .memtoreg(memtoreg),
        .aluop(aluop),
        .memwrite(memwrite),
        .alusrc(alusrc)
    );

    task check;
        input [5:0] op;
        input       e_regwrite, e_regdst, e_branch, e_branch_ne, e_jump;
        input       e_memtoreg, e_memwrite, e_alusrc;
        input [1:0] e_aluop;
        begin
            opcode = op;
            #1;
            if (regwrite !== e_regwrite ||
                regdst   !== e_regdst   ||
                branch   !== e_branch   ||
                branch_ne!== e_branch_ne||
                jump     !== e_jump     ||
                memtoreg !== e_memtoreg ||
                memwrite !== e_memwrite ||
                alusrc   !== e_alusrc   ||
                aluop    !== e_aluop) begin
                $display("FAIL: opcode=%h rw=%b rd=%b br=%b bne=%b j=%b mt=%b mw=%b as=%b aluop=%b",
                         opcode, regwrite, regdst, branch, branch_ne, jump,
                         memtoreg, memwrite, alusrc, aluop);
                errors = errors + 1;
            end
            else
                $display("PASS: opcode=%h", opcode);
        end
    endtask

    initial begin
        errors = 0;

        check(6'b000000, 1, 1, 0, 0, 0, 0, 0, 0, 2'b10);
        check(6'b001000, 1, 0, 0, 0, 0, 0, 0, 1, 2'b00);
        check(6'b000010, 0, 0, 0, 0, 1, 0, 0, 0, 2'b00);
        check(6'b100011, 1, 0, 0, 0, 0, 1, 0, 1, 2'b00);
        check(6'b101011, 0, 0, 0, 0, 0, 0, 1, 1, 2'b00);
        check(6'b000100, 0, 0, 1, 0, 0, 0, 0, 0, 2'b01);
        check(6'b000101, 0, 0, 1, 1, 0, 0, 0, 0, 2'b01);
        check(6'b111111, 0, 0, 0, 0, 0, 0, 0, 0, 2'b00);

        if (errors == 0)
            $display("ALL CONTROL TESTS PASSED");
        else
            $display("CONTROL TESTS FAILED: %0d errors", errors);

        $finish;
    end

endmodule
