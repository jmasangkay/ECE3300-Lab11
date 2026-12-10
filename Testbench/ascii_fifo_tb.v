`timescale 1ns / 1ps

module ascii_fifo_tb;

    reg clk = 0;
    reg reset_n = 0;
    reg we = 0;
    reg re = 0;
    reg [7:0] din = 0;

    wire [7:0] dout;
    wire empty;
    wire full;

    integer tests = 0;
    integer errors = 0;
    integer i;

    always #5 clk = ~clk;

    ascii_fifo uut (
        .clk(clk),
        .reset_n(reset_n),
        .we(we),
        .re(re),
        .din(din),
        .dout(dout),
        .empty(empty),
        .full(full)
    );

    task write_data;
        input [7:0] value;
        begin
            @(negedge clk);
            we = 1;
            re = 0;
            din = value;

            @(posedge clk);
            #1;
            we = 0;
        end
    endtask

    task read_data;
        input [7:0] expected;
        begin
            @(negedge clk);
            we = 0;
            re = 1;

            @(posedge clk);
            #1;
            re = 0;

            tests = tests + 1;

            if (dout === expected)
                $display("Test %0d: PASS - Data = %h",
                         tests, dout);
            else begin
                errors = errors + 1;
                $display("Test %0d: FAIL", tests);
                $display("Expected: %h Got: %h",
                         expected, dout);
            end
        end
    endtask

    task check_flags;
        input expected_empty;
        input expected_full;
        begin
            tests = tests + 1;

            if (empty === expected_empty &&
                full === expected_full)
                $display("Test %0d: PASS - Flags correct",
                         tests);
            else begin
                errors = errors + 1;
                $display("Test %0d: FAIL - Flags incorrect",
                         tests);
            end
        end
    endtask

    initial begin

        repeat (3) @(negedge clk);
        reset_n = 1;

        // Check empty FIFO
        check_flags(1, 0);

        // Write A, B, C
        write_data(8'h41);
        write_data(8'h42);
        write_data(8'h43);

        check_flags(0, 0);

        // Verify correct order
        read_data(8'h41);
        read_data(8'h42);
        read_data(8'h43);

        check_flags(1, 0);

        // Prevent reading an empty FIFO
        read_data(8'h43);
        check_flags(1, 0);

        // Fill all 16 locations
        for (i = 0; i < 16; i = i + 1)
            write_data(i);

        check_flags(0, 1);

        // Prevent writing when full
        write_data(8'hFF);
        check_flags(0, 1);

        // Read all 16 locations
        for (i = 0; i < 16; i = i + 1)
            read_data(i);

        check_flags(1, 0);

        $display("-------------------------");
        $display("Total Tests: %0d", tests);
        $display("Total Errors: %0d", errors);
        $display("-------------------------");

        $finish;

    end

endmodule