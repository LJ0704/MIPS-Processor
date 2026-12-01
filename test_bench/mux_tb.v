`timescale 1ns/1ps

module mux_tb;

    reg  [31:0] d0, d1;
    reg         sel;
    wire [31:0] y;

    integer errors;

    mux uut (
        .d0(d0),
        .d1(d1),
        .sel(sel),
        .y(y)
    );

    task check;
        input        tsel;
        input [31:0] td0, td1, expected;
        begin
            sel = tsel;
            d0 = td0;
            d1 = td1;
            #1;
            if (y !== expected) begin
                $display("FAIL: sel=%b d0=%h d1=%h y=%h expected=%h",
                         sel, d0, d1, y, expected);
                errors = errors + 1;
            end
            else
                $display("PASS: sel=%b y=%h", sel, y);
        end
    endtask

    initial begin
        errors = 0;

        check(1'b0, 32'hAAAAAAAA, 32'h55555555, 32'hAAAAAAAA);
        check(1'b1, 32'hAAAAAAAA, 32'h55555555, 32'h55555555);
        check(1'b0, 32'd0, 32'd1, 32'd0);
        check(1'b1, 32'd0, 32'd1, 32'd1);
        check(1'b0, 32'hFFFFFFFF, 32'h00000000, 32'hFFFFFFFF);
        check(1'b1, 32'hFFFFFFFF, 32'h00000000, 32'h00000000);

        if (errors == 0)
            $display("ALL MUX TESTS PASSED");
        else
            $display("MUX TESTS FAILED: %0d errors", errors);

        $finish;
    end

endmodule
