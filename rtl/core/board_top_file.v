/*
@Description : Top level for the DE10-Lite board.

               SW[9]   = mode      0 = game, 1 = single-step
               SW[8:7] = debug display select (step mode only)
                           00 = PC, 01 = ALU result, 10 = instruction,
                           11 = last register write-back
               SW[6:0] = game guess (game mode only)

               KEY[0]  = reset (active-low)
               KEY[1]  = single-step / submit (active-low)

               Game mode : processor free-runs, reads SW[6:0] as the guess and
                           drives LEDR with a hint (1=higher, 2=lower, 4=correct).
               Step mode : each KEY[1] press advances one instruction; LEDR shows
                           the low 10 bits of the PC and HEX shows the selected
                           internal value.

@Author : Manasi
@Date : 11/29/2026
*/

module board_top_file(
    input  wire       CLOCK_50,
    input  wire [1:0] KEY,
    input  wire [9:0] SW,
    output wire [9:0] LEDR,
    output wire [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5
);
    wire reset = ~KEY[0];
    wire mode  = SW[9];   // 0 = game, 1 = step

    // ------------------------------------------------------------------
    // Free-running counter used to seed the game's secret number.
    // It is intentionally not reset: its value when reset is released
    // depends on how long the board has been powered, which varies the
    // secret between power cycles.
    // ------------------------------------------------------------------
    reg [31:0] counter;

    always @(posedge CLOCK_50)
        counter <= counter + 32'd1;

    // ------------------------------------------------------------------
    // Clock enable and debounced button
    // ------------------------------------------------------------------
    wire ce, btn_level;

    step_control #(
        .GAME_DIV(50_000),      // 1 kHz free-run in game mode
        .DEBOUNCE_DIV(500_000)  // 10 ms debounce
    ) stepper (
        .clk(CLOCK_50),
        .reset(reset),
        .mode(mode),
        .key(KEY[1]),
        .ce(ce),
        .btn_level(btn_level)
    );

    // ------------------------------------------------------------------
    // Processor
    // ------------------------------------------------------------------
    wire [31:0] dbg_pc, dbg_aluout, dbg_instr, dbg_result;
    wire        dbg_zero, dbg_regwrite;
    wire [9:0]  mmio_ledr;
    wire [23:0] mmio_hex;

    mips_processor cpu (
        .clk(CLOCK_50),
        .reset(reset),
        .ce(ce),
        .sw(SW),
        .btn(btn_level),
        .counter(counter),
        .ledr(mmio_ledr),
        .hex(mmio_hex),
        .dbg_pc(dbg_pc),
        .dbg_aluout(dbg_aluout),
        .dbg_instr(dbg_instr),
        .dbg_result(dbg_result),
        .dbg_zero(dbg_zero),
        .dbg_regwrite(dbg_regwrite)
    );

    // ------------------------------------------------------------------
    // Last value written back to the register file (persists across jumps)
    // ------------------------------------------------------------------
    reg [31:0] last_result;

    always @(posedge CLOCK_50) begin
        if (ce && dbg_regwrite)
            last_result <= dbg_result;
    end

    // ------------------------------------------------------------------
    // Step-mode debug display select
    // ------------------------------------------------------------------
    reg [23:0] dbg_disp;

    always @(*) begin
        case (SW[8:7])
            2'b00:   dbg_disp = dbg_pc[23:0];
            2'b01:   dbg_disp = dbg_aluout[23:0];
            2'b10:   dbg_disp = dbg_instr[23:0];
            2'b11:   dbg_disp = last_result[23:0];
        endcase
    end

    wire [23:0] disp = mode ? dbg_disp : mmio_hex;

    seven_seg h5 (.hex(disp[23:20]), .seg(HEX5));
    seven_seg h4 (.hex(disp[19:16]), .seg(HEX4));
    seven_seg h3 (.hex(disp[15:12]), .seg(HEX3));
    seven_seg h2 (.hex(disp[11:8]),  .seg(HEX2));
    seven_seg h1 (.hex(disp[7:4]),   .seg(HEX1));
    seven_seg h0 (.hex(disp[3:0]),   .seg(HEX0));

    // Game mode : hint LEDs (1=higher, 2=lower, 4=correct)
    // Step mode : low 10 bits of the PC
    assign LEDR = mode ? dbg_pc[9:0] : mmio_ledr;
endmodule
