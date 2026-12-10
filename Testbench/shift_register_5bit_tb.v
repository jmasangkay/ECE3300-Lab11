`timescale 1ns / 1ps

module shift_register_5bit_tb;

    reg clk = 0;
    reg reset_n = 0;
    reg shift = 0;
    reg SI = 0;

    wire [4:0] symbol;

    integer errors = 0;
    integer tests = 0;

    always #5 clk = ~clk;

    shift_register_5bit uut (
        .clk(clk),
        .reset_n(reset_n),
        .shift(shift),
        .SI(SI),
        .symbol(symbol)
    );

    task check;
        input [4:0] expected;
        begin
            @(posedge clk);
            #1;

            tests = tests + 1;

            if (symbol === expected)
                $display("Test %0d: PASS", tests);
            else begin
                errors = errors + 1;
                $display("Test %0d: FAIL", tests);
                $display("Expected: %b Got: %b",
                         expected, symbol);
            end
        end
    endtask

    initial begin

        // Test 1: Reset
        check(5'b00000);

        // Test 2: Shift in a dot
        @(negedge clk);
        reset_n = 1;
        shift = 1;
        SI = 0;
        check(5'b00000);

        // Test 3: Shift in a dash
        @(negedge clk);
        SI = 1;
        check(5'b00001);

        // Test 4: Shift in another dash
        @(negedge clk);
        SI = 1;
        check(5'b00011);

        // Test 5: Shift in a dot
        @(negedge clk);
        SI = 0;
        check(5'b00110);

        // Test 6: Hold current value
        @(negedge clk);
        shift = 0;
        check(5'b00110);

        // Test 7: Reset register
        @(negedge clk);
        reset_n = 0;
        check(5'b00000);

        $display("-------------------------");
        $display("Total Tests: %0d", tests);
        $display("Total Errors: %0d", errors);
        $display("-------------------------");

        $finish;

    end

endmodule