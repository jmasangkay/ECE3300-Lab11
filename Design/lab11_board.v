`timescale 1ns / 1ps

module lab11_board(
    input clk,
    input btnC,
    input btnD,
    input btnR,

    output [1:0] led,
    output reg [7:0] an,
    output reg [6:0] sseg,
    output dp
);

    wire reset_n;
    wire morse_button;
    wire read_pulse;

    wire [7:0] ascii_out;
    wire empty, full;

    assign reset_n = ~btnD;

    // Morse input button
    button B0 (
        .clk(clk),
        .reset_n(reset_n),
        .noisy(btnC),
        .debounced(morse_button),
        .p_edge(),
        .n_edge(),
        ._edge()
    );

    // FIFO read button
    button B1 (
        .clk(clk),
        .reset_n(reset_n),
        .noisy(btnR),
        .debounced(),
        .p_edge(read_pulse),
        .n_edge(),
        ._edge()
    );

    // Morse-to-ASCII system
    morse_ascii_top #(
        .TIMER_FINAL_VALUE(14_999_999)
    ) CORE (
        .clk(clk),
        .reset_n(reset_n),
        .b(morse_button),
        .re(read_pulse),
        .ascii_out(ascii_out),
        .empty(empty),
        .full(full)
    );

    assign led[0] = empty;
    assign led[1] = full;
    assign dp = 1'b1;

    // Seven-segment refresh counter
    reg [16:0] refresh;
    reg [3:0] digit;

    always @(posedge clk) begin
        if (!reset_n)
            refresh <= 0;
        else
            refresh <= refresh + 1'b1;
    end

    // Select hexadecimal digit
    always @(*) begin
        if (refresh[16] == 0) begin
            an = 8'b11111110;
            digit = ascii_out[3:0];
        end
        else begin
            an = 8'b11111101;
            digit = ascii_out[7:4];
        end
    end

    // Hexadecimal seven-segment decoder
    always @(*) begin
        case (digit)
            4'h0: sseg = 7'b1000000;
            4'h1: sseg = 7'b1111001;
            4'h2: sseg = 7'b0100100;
            4'h3: sseg = 7'b0110000;
            4'h4: sseg = 7'b0011001;
            4'h5: sseg = 7'b0010010;
            4'h6: sseg = 7'b0000010;
            4'h7: sseg = 7'b1111000;
            4'h8: sseg = 7'b0000000;
            4'h9: sseg = 7'b0010000;
            4'hA: sseg = 7'b0001000;
            4'hB: sseg = 7'b0000011;
            4'hC: sseg = 7'b1000110;
            4'hD: sseg = 7'b0100001;
            4'hE: sseg = 7'b0000110;
            4'hF: sseg = 7'b0001110;
            default: sseg = 7'b1111111;
        endcase
    end

endmodule