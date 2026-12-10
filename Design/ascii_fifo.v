`timescale 1ns / 1ps

module ascii_fifo(
    input clk,
    input reset_n,
    input we,
    input re,
    input [7:0] din,
    output reg [7:0] dout,
    output empty,
    output full
);

    reg [7:0] mem [0:15];

    reg [3:0] wr_ptr;
    reg [3:0] rd_ptr;
    reg [4:0] count;

    assign empty = (count == 0);
    assign full = (count == 16);

    wire write_en;
    wire read_en;

    assign write_en = we && !full;
    assign read_en = re && !empty;

    always @(posedge clk) begin
        if (!reset_n) begin
            wr_ptr <= 0;
            rd_ptr <= 0;
            count <= 0;
            dout <= 0;
        end
        else begin

            if (write_en) begin
                mem[wr_ptr] <= din;
                wr_ptr <= wr_ptr + 1'b1;
            end

            if (read_en) begin
                dout <= mem[rd_ptr];
                rd_ptr <= rd_ptr + 1'b1;
            end

            case ({write_en, read_en})
                2'b10: count <= count + 1'b1;
                2'b01: count <= count - 1'b1;
                default: count <= count;
            endcase

        end
    end

endmodule