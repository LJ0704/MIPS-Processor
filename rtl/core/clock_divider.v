/*
@Description : Clock divider that toggles clk_out every 25,000,000 input clock cycles 
               to generate a 1 Hz clock from a 50 MHz input clock. 
@Author : Likhita Jonnakuti
@Date : 11/25/2026
*/



module clock_divider(
    input  wire clk_in,
    input  wire reset,
    output reg  clk_out
);
    reg [24:0] count;

    always @(posedge clk_in) 
    begin
        if (reset) 
            begin
                count   <= 0;
                clk_out <= 0;
            end 
        else if (count == 25000000 - 1) 
            begin
                count   <= 0;
                clk_out <= ~clk_out;
            end 
        else 
            begin
                count <= count + 1;
            end
    end
endmodule