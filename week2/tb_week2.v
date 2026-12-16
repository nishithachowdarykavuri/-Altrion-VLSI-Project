`timescale 1ns/1ps

module tb_week2;

    reg clk;
    reg rst_n;

    reg async_in;
    wire sync_out;

    reg [3:0] binary_in;
    wire [3:0] gray_out;
    wire [3:0] binary_out;

    reg [3:0] previous_gray;

    integer b;
    integer errors;

    // Clock generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Two-flop synchronizer
    two_flop_sync #(.WIDTH(1)) sync_inst (
        .clk(clk),
        .rst_n(rst_n),
        .async_in(async_in),
        .sync_out(sync_out)
    );

    // Binary-to-Gray converter
    binary_to_gray #(.WIDTH(4)) b2g_inst (
        .binary(binary_in),
        .gray(gray_out)
    );

    // Gray-to-Binary converter
    gray_to_binary #(.WIDTH(4)) g2b_inst (
        .gray(gray_out),
        .binary(binary_out)
    );

    // Function to count set bits
    function integer count_ones;
        input [3:0] value;
        integer k;
        begin
            count_ones = 0;
            for (k = 0; k < 4; k = k + 1)
                count_ones = count_ones + value[k];
        end
    endfunction

    initial begin

        $dumpfile("week2.vcd");
        $dumpvars(0, tb_week2);

        errors = 0;
        rst_n = 0;
        async_in = 0;
        binary_in = 0;
        previous_gray = 0;

        // Apply reset
        repeat (2) @(negedge clk);
        rst_n = 1;

        // Test all 16 binary values
        for (b = 0; b < 16; b = b + 1) begin

            binary_in = b;
            #1;

            // Check round-trip conversion
            if (binary_out !== binary_in) begin
                $display("ERROR: Conversion failed at %b",
                         binary_in);
                errors = errors + 1;
            end

            // Check one-bit Gray code transition
            if (b > 0) begin
                if (count_ones(gray_out ^ previous_gray) != 1) begin
                    $display("ERROR: Gray transition failed");
                    errors = errors + 1;
                end
            end

            previous_gray = gray_out;

            $display("Binary=%b Gray=%b Binary_out=%b",
                     binary_in, gray_out, binary_out);
        end

        // Test synchronizer
        @(negedge clk);
        async_in = 1'b1;

        @(posedge clk);
        #1;

        if (sync_out !== 1'b0) begin
            $display("ERROR: Synchronizer first clock check");
            errors = errors + 1;
        end

        @(posedge clk);
        #1;

        if (sync_out !== 1'b1) begin
            $display("ERROR: Synchronizer second clock check");
            errors = errors + 1;
        end

        // Final result
        if (errors == 0) begin
            $display("================================");
            $display("ALL TESTS PASSED SUCCESSFULLY");
            $display("================================");
        end
        else begin
            $display("TEST FAILED: %0d errors", errors);
        end

        #10;
        $finish;

    end

endmodule