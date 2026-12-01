`timescale 1ns/1ps

module clock_divider_tb;

    reg  clk_in;
    reg  reset;
    wire clk_out;

    integer errors;
    integer rise_count;
    time    last_rise;
    time    period;

    clock_divider #(.DIV(4)) uut (
        .clk_in(clk_in),
        .reset(reset),
        .clk_out(clk_out)
    );

    always #5 clk_in = ~clk_in;

    always @(posedge clk_out) begin
        if (rise_count > 0) begin
            period = $time - last_rise;
            if (period != 80) begin
                $display("FAIL: clk_out period = %0d ns, expected 80 ns", period);
                errors = errors + 1;
            end
            else
                $display("PASS: clk_out period = %0d ns", period);
        end
        last_rise = $time;
        rise_count = rise_count + 1;
    end

    initial begin
        errors = 0;
        rise_count = 0;
        last_rise = 0;
        clk_in = 0;
        reset = 1;

        #22;
        if (clk_out !== 1'b0) begin
            $display("FAIL: clk_out = %b during reset, expected 0", clk_out);
            errors = errors + 1;
        end
        else
            $display("PASS: clk_out held low during reset");

        reset = 0;

        @(posedge clk_out);
        @(posedge clk_out);
        @(posedge clk_out);
        @(posedge clk_out);

        if (errors == 0)
            $display("ALL CLOCK DIVIDER TESTS PASSED");
        else
            $display("CLOCK DIVIDER TESTS FAILED: %0d errors", errors);

        $finish;
    end

endmodule
