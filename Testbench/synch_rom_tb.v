`timescale 1ns / 1ps

module synch_rom_tb;

    reg clk = 0;
    reg [7:0] addr = 0;

    wire [7:0] data;

    integer tests = 0;
    integer errors = 0;

    always #5 clk = ~clk;

    synch_rom uut (
        .clk(clk),
        .addr(addr),
        .data(data)
    );

    task check;
        input [7:0] address;
        input [7:0] expected;
        begin

            @(negedge clk);
            addr = address;

            @(posedge clk);
            #1;

            tests = tests + 1;

            if (data === expected)
                $display("Test %0d: PASS - ASCII = %h (%c)",
                         tests, data, data);
            else begin
                errors = errors + 1;
                $display("Test %0d: FAIL", tests);
                $display("Expected: %h Got: %h",
                         expected, data);
            end
        end
    endtask

    initial begin

        // Letters
        check(8'b001_00000, 8'h45); // E
        check(8'b001_00001, 8'h54); // T
        check(8'b010_00001, 8'h41); // A
        check(8'b100_01000, 8'h42); // B
        check(8'b100_01010, 8'h43); // C
        check(8'b011_00000, 8'h53); // S
        check(8'b011_00111, 8'h4F); // O

        // Numbers
        check(8'b101_11111, 8'h30); // 0
        check(8'b101_01111, 8'h31); // 1
        check(8'b101_00000, 8'h35); // 5
        check(8'b101_11110, 8'h39); // 9

        // Space
        check(8'b110_00000, 8'h20);

        // Invalid address
        check(8'hFF, 8'h3F);

        $display("-------------------------");
        $display("Total Tests: %0d", tests);
        $display("Total Errors: %0d", errors);
        $display("-------------------------");

        $finish;

    end

endmodule