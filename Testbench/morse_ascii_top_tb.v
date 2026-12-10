`timescale 1ns / 1ps

module morse_ascii_top_tb;

    reg clk = 0;
    reg reset_n = 0;
    reg b = 0;
    reg re = 0;

    wire [7:0] ascii_out;
    wire empty;
    wire full;

    integer tests = 0;
    integer errors = 0;

    always #5 clk = ~clk;

    morse_ascii_top #(
        .TIMER_FINAL_VALUE(9)
    ) uut (
        .clk(clk),
        .reset_n(reset_n),
        .b(b),
        .re(re),
        .ascii_out(ascii_out),
        .empty(empty),
        .full(full)
    );

    task send_dot;
        begin
            @(negedge clk);
            b = 1;
            repeat (15) @(negedge clk);
            b = 0;
        end
    endtask

    task send_dash;
        begin
            @(negedge clk);
            b = 1;
            repeat (35) @(negedge clk);
            b = 0;
        end
    endtask

    task symbol_gap;
        begin
            repeat (15) @(negedge clk);
        end
    endtask

    task letter_gap;
        begin
            repeat (40) @(negedge clk);
        end
    endtask

    task word_gap;
        begin
            repeat (90) @(negedge clk);
        end
    endtask

    task read_check;
        input [7:0] expected;
        begin
            @(negedge clk);
            re = 1;

            @(posedge clk);
            #1;
            re = 0;

            tests = tests + 1;

            if (ascii_out === expected)
                $display(
                    "Test %0d: PASS - ASCII = %h (%c)",
                    tests, ascii_out, ascii_out
                );
            else begin
                errors = errors + 1;
                $display("Test %0d: FAIL", tests);
                $display("Expected: %h Got: %h",
                         expected, ascii_out);
            end
        end
    endtask

    initial begin

        repeat (5) @(negedge clk);
        reset_n = 1;
        repeat (15) @(negedge clk);

        // Send E
        send_dot;
        letter_gap;

        // Send T
        send_dash;
        word_gap;

        // Send A
        send_dot;
        symbol_gap;
        send_dash;
        word_gap;

        // Verify FIFO contents
        read_check(8'h45); // E
        read_check(8'h54); // T
        read_check(8'h20); // Space
        read_check(8'h41); // A
        read_check(8'h20); // Space

        // Verify FIFO is empty
        tests = tests + 1;

        if (empty === 1'b1)
            $display("Test %0d: PASS - FIFO empty",
                     tests);
        else begin
            errors = errors + 1;
            $display("Test %0d: FAIL", tests);
        end

        $display("-------------------------");
        $display("Total Tests: %0d", tests);
        $display("Total Errors: %0d", errors);
        $display("-------------------------");

        $finish;

    end

endmodule