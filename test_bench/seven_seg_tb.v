`timescale 1ns/1ps

module seven_seg_tb;

    reg  [3:0] hex;
    wire [6:0] seg;

    integer errors;

    seven_seg uut (
        .hex(hex),
        .seg(seg)
    );

    task check;
        input [3:0] h;
        input [6:0] expected;
        begin
            hex = h;
            #1;
            if (seg !== expected) begin
                $display("FAIL: hex=%h seg=%b expected=%b", hex, seg, expected);
                errors = errors + 1;
            end
            else
                $display("PASS: hex=%h seg=%b", hex, seg);
        end
    endtask

    initial begin
        errors = 0;

        check(4'h0, 7'b1000000);
        check(4'h1, 7'b1111001);
        check(4'h2, 7'b0100100);
        check(4'h3, 7'b0110000);
        check(4'h4, 7'b0011001);
        check(4'h5, 7'b0010010);
        check(4'h6, 7'b0000010);
        check(4'h7, 7'b1111000);
        check(4'h8, 7'b0000000);
        check(4'h9, 7'b0010000);
        check(4'hA, 7'b0001000);
        check(4'hB, 7'b0000011);
        check(4'hC, 7'b1000110);
        check(4'hD, 7'b0100001);
        check(4'hE, 7'b0000110);
        check(4'hF, 7'b0001110);

        if (errors == 0)
            $display("ALL SEVEN SEGMENT TESTS PASSED");
        else
            $display("SEVEN SEGMENT TESTS FAILED: %0d errors", errors);

        $finish;
    end

endmodule
