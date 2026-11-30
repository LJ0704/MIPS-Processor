`timescale 1ns/1ps

module adder_tb;

    reg  [31:0] a, b;
    wire [31:0] y;

    integer errors;

    adder uut (
        .a(a),
        .b(b),
        .y(y)
    );

    task check;
        input [31:0] ta, tb, expected;
        begin
            a = ta;
            b = tb;
            #1;
            if (y !== expected) begin
                $display("FAIL: a=%h b=%h y=%h expected=%h",
                         a, b, y, expected);
                errors = errors + 1;
            end
            else
                $display("PASS: a=%h b=%h y=%h", a, b, y);
        end
    endtask

    initial begin
        errors = 0;

        check(32'd0, 32'd0, 32'd0);
        check(32'd5, 32'd3, 32'd8);
        check(32'd1000000, 32'd2000000, 32'd3000000);
        check(32'h7FFFFFFF, 32'd1, 32'h80000000);
        check(32'hFFFFFFFF, 32'd1, 32'd0);
        check(32'hFFFFFFFF, 32'hFFFFFFFF, 32'hFFFFFFFE);

        if (errors == 0)
            $display("ALL ADDER TESTS PASSED");
        else
            $display("ADDER TESTS FAILED: %0d errors", errors);

        $finish;
    end

endmodule
