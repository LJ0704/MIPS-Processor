/*
@Description : Clock-enable generator and button conditioner for the board demo.

               In GAME mode (mode = 0) the processor free-runs with a periodic
               clock enable (default 1 kHz) so the game program continuously reads
               the switches and updates the LEDs / seven-segment display.

               In STEP mode (mode = 1) the processor advances exactly one
               instruction each time KEY[1] is pressed and released.  The button
               is synchronized to the clock and debounced so a single press
               produces exactly one clock-enable pulse.

@Author : Manasi
@Date : 11/29/2026
*/

module step_control #(
    parameter GAME_DIV     = 50_000,    // CLOCK_50 / GAME_DIV = free-run enable rate
    parameter DEBOUNCE_DIV = 500_000    // CLOCK_50 / DEBOUNCE_DIV = debounce interval
)(
    input  wire clk,
    input  wire reset,
    input  wire mode,       // SW[9]: 0 = game (free-run), 1 = step
    input  wire key,        // raw KEY[1], active-low
    output wire ce,         // processor clock enable
    output wire btn_level   // debounced button level (1 = pressed)
);

    // ------------------------------------------------------------------
    // Free-running periodic clock enable (game mode)
    // ------------------------------------------------------------------
    reg [25:0] game_cnt;
    reg        free_ce;

    always @(posedge clk) begin
        if (reset) begin
            game_cnt <= 26'd0;
            free_ce  <= 1'b0;
        end else if (game_cnt == (GAME_DIV - 1)) begin
            game_cnt <= 26'd0;
            free_ce  <= 1'b1;
        end else begin
            game_cnt <= game_cnt + 26'd1;
            free_ce  <= 1'b0;
        end
    end

    // ------------------------------------------------------------------
    // Two-flop synchronizer for the active-low button and the mode switch
    // ------------------------------------------------------------------
    wire       key_pressed = ~key;
    reg  [1:0] key_sync;
    reg  [1:0] mode_sync;

    always @(posedge clk) begin
        if (reset) begin
            key_sync  <= 2'b00;
            mode_sync <= 2'b00;
        end else begin
            key_sync  <= {key_sync[0],  key_pressed};
            mode_sync <= {mode_sync[0], mode};
        end
    end

    wire mode_s = mode_sync[1];

    // ------------------------------------------------------------------
    // Debounce the synchronized button
    // ------------------------------------------------------------------
    reg [19:0] db_cnt;
    reg        stable;

    always @(posedge clk) begin
        if (reset) begin
            db_cnt <= 20'd0;
            stable <= 1'b0;
        end else if (key_sync[1] != stable) begin
            if (db_cnt == (DEBOUNCE_DIV - 1)) begin
                db_cnt <= 20'd0;
                stable <= key_sync[1];
            end else begin
                db_cnt <= db_cnt + 20'd1;
            end
        end else begin
            db_cnt <= 20'd0;
        end
    end

    // ------------------------------------------------------------------
    // Single-cycle pulse on the rising edge of the debounced button
    // ------------------------------------------------------------------
    reg pressed_d;

    always @(posedge clk) begin
        if (reset) pressed_d <= 1'b0;
        else       pressed_d <= stable;
    end

    wire press_pulse = stable & ~pressed_d;

    // ------------------------------------------------------------------
    // Clock-enable selection
    //
    // ce_raw is then suppressed if it was high on the previous cycle, so the
    // processor enable is *never* asserted on two consecutive cycles.  This
    // guarantees the 2-cycle multicycle path constraint on the CPU is valid
    // even during a mode switch that coincides with a button press.
    // ------------------------------------------------------------------
    wire ce_raw = mode_s ? press_pulse : free_ce;

    reg ce_d;

    always @(posedge clk) begin
        if (reset) ce_d <= 1'b0;
        else       ce_d <= ce_raw;
    end

    assign ce        = ce_raw & ~ce_d;
    assign btn_level = stable;

endmodule
