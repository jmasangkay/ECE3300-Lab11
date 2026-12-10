`timescale 1ns / 1ps

module morse_ascii_top #(
    parameter TIMER_FINAL_VALUE = 6_999_999
)(
    input clk,
    input reset_n,
    input b,
    input re,

    output [7:0] ascii_out,
    output empty,
    output full
);

    wire dot, dash, lg, wg;
    wire shift;
    wire clear_symbol;

    wire [4:0] symbol;
    wire [2:0] symbol_count;

    wire [7:0] rom_addr;
    wire [7:0] rom_data;

    reg wg_delayed;
    reg write_pending;

    wire we;

    assign shift = dot | dash;
    assign clear_symbol = lg | wg;

    // Morse decoder
    morse_decoder_2 #(
        .TIMER_FINAL_VALUE(TIMER_FINAL_VALUE)
    ) DECODER (
        .clk(clk),
        .reset_n(reset_n),
        .b(b),
        .dot(dot),
        .dash(dash),
        .lg(lg),
        .wg(wg)
    );

    // Store dots and dashes
    shift_register_5bit SHIFT_REG (
        .clk(clk),
        .reset_n(reset_n & ~clear_symbol),
        .shift(shift),
        .SI(dash),
        .symbol(symbol)
    );

    // Count Morse symbols
    udl_counter #(
        .BITS(3)
    ) COUNTER (
        .clk(clk),
        .reset_n(reset_n),
        .enable(shift | clear_symbol),
        .up(1'b1),
        .load(clear_symbol |
              (symbol_count == 3'd5)),
        .D(3'b000),
        .Q(symbol_count)
    );

    // Select letter or space address
    assign rom_addr = wg_delayed ?
                      8'b110_00000 :
                      {symbol_count, symbol};

    // Morse-to-ASCII lookup table
    synch_rom ROM (
        .clk(clk),
        .addr(rom_addr),
        .data(rom_data)
    );

    // Account for synchronous ROM delay
    always @(posedge clk) begin
        if (!reset_n) begin
            wg_delayed <= 0;
            write_pending <= 0;
        end
        else begin
            wg_delayed <= wg;

            write_pending <=
                ((lg | wg) &&
                (symbol_count != 0)) |
                wg_delayed;
        end
    end

    assign we = write_pending & ~full;

    // Store decoded ASCII characters
    ascii_fifo FIFO (
        .clk(clk),
        .reset_n(reset_n),
        .we(we),
        .re(re),
        .din(rom_data),
        .dout(ascii_out),
        .empty(empty),
        .full(full)
    );

endmodule