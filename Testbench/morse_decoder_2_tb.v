`timescale 1ns / 1ps

module morse_decoder_2_tb;

    reg clk = 0;
    reg reset_n = 0;
    reg b = 0;

    wire dot, dash, lg, wg;

    integer errors = 0;
    integer tests = 0;

    integer dots = 0;
    integer dashes = 0;
    integer letters = 0;
    integer words = 0;

    always #5 clk = ~clk;

    morse_decoder_2 #(
        .TIMER_FINAL_VALUE(9)
    ) uut (
        .clk(clk),
        .reset_n(reset_n),
        .b(b),
        .dot(dot),
        .dash(dash),
        .lg(lg),
        .wg(wg)
    );

    always @(posedge clk) begin
        #1;
        if (reset_n) begin
            if (dot) dots = dots + 1;
            if (dash) dashes = dashes + 1;
            if (lg) letters = letters + 1;
            if (wg) words = words + 1;
        end
    end

    task check;
        input integer d;
        input integer a;
        input integer l;
        input integer w;
        begin
            tests = tests + 1;

            if (dots == d && dashes == a &&
                letters == l && words == w)
                $display("Test %0d: PASS", tests);
            else begin
                errors = errors + 1;
                $display("Test %0d: FAIL", tests);
                $display("dot=%0d dash=%0d lg=%0d wg=%0d",
                         dots, dashes, letters, words);
            end
        end
    endtask

    initial begin

        repeat (5) @(negedge clk);
        reset_n = 1;

        // Test 1: Dot
        b = 1;
        repeat (15) @(negedge clk);
        b = 0;
        repeat (15) @(negedge clk);
        check(1, 0, 0, 0);

        // Test 2: Dash
        b = 1;
        repeat (35) @(negedge clk);
        b = 0;
        repeat (35) @(negedge clk);
        check(1, 1, 0, 0);

        // Test 3: Letter gap
        b = 1;
        repeat (5) @(negedge clk);
        check(1, 1, 1, 0);

        // Test 4: Second dot
        repeat (10) @(negedge clk);
        b = 0;
        repeat (10) @(negedge clk);
        check(2, 1, 1, 0);

        // Test 5: Word gap
        repeat (75) @(negedge clk);
        check(2, 1, 1, 1);

        // Test 6: New word begins
        b = 1;
        repeat (35) @(negedge clk);
        b = 0;
        repeat (10) @(negedge clk);
        check(2, 2, 1, 1);

        $display("-------------------------");
        $display("Total Tests: %0d", tests);
        $display("Total Errors: %0d", errors);
        $display("-------------------------");

        $finish;

    end

endmodule