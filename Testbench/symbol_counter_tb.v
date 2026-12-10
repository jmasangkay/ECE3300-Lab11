`timescale 1ns / 1ps

module symbol_counter_tb;

    reg clk = 0;
    reg reset_n = 0;
    reg enable = 0;

    wire [2:0] Q;
    wire load;

    integer tests = 0;
    integer errors = 0;

    always #5 clk = ~clk;

    assign load = (Q == 3'd5);

    udl_counter #(
        .BITS(3)
    ) uut (
        .clk(clk),
        .reset_n(reset_n),
        .enable(enable),
        .up(1'b1),
        .load(load),
        .D(3'b000),
        .Q(Q)
    );

    task check;
        input [2:0] expected;
        begin
            @(posedge clk);
            #1;

            tests = tests + 1;

            if (Q === expected)
                $display("Test %0d: PASS", tests);
            else begin
                errors = errors + 1;
                $display("Test %0d: FAIL", tests);
                $display("Expected: %d Got: %d",
                         expected, Q);
            end
        end
    endtask

    initial begin

        // Test 1: Reset
        check(3'd0);

        // Test 2: First symbol
        @(negedge clk);
        reset_n = 1;
        enable = 1;
        check(3'd1);

        // Test 3: Second symbol
        check(3'd2);

        // Test 4: Third symbol
        check(3'd3);

        // Test 5: Fourth symbol
        check(3'd4);

        // Test 6: Fifth symbol
        check(3'd5);

        // Test 7: Hold at five
        @(negedge clk);
        enable = 0;
        check(3'd5);

        // Test 8: Rollover
        @(negedge clk);
        enable = 1;
        check(3'd0);

        // Test 9: Count again
        check(3'd1);

        // Test 10: Reset after letter
        @(negedge clk);
        reset_n = 0;
        check(3'd0);

        $display("-------------------------");
        $display("Total Tests: %0d", tests);
        $display("Total Errors: %0d", errors);
        $display("-------------------------");

        $finish;

    end

endmodule