`timescale 1ns/1ps

module tb_async_fifo;
    parameter DSIZE = 8;
    parameter ASIZE = 4; // Depth = 16

    reg              wclk = 0, rclk = 0;
    reg              wrst_n = 0, rrst_n = 0;
    reg              winc = 0, rinc = 0;
    reg  [DSIZE-1:0] wdata = 0;
    wire [DSIZE-1:0] rdata;
    wire             wfull, rempty;

    async_fifo #(DSIZE, ASIZE) dut (
        .rdata(rdata), .wfull(wfull), .rempty(rempty),
        .wdata(wdata), .winc(winc), .wclk(wclk), .wrst_n(wrst_n),
        .rinc(rinc), .rclk(rclk), .rrst_n(rrst_n)
    );

    // 50 MHz Write Clock (20ns period)
    always #10 wclk = ~wclk;

    // 33 MHz Read Clock (~30.3ns period)
    always #15.15 rclk = ~rclk;

    initial begin
        $dumpfile("async_fifo.vcd");
        $dumpvars(0, tb_async_fifo);

        // Reset both domains cleanly synchronized to their respective clocks
        wrst_n = 0; rrst_n = 0;
        repeat(3) @(posedge wclk);
        @(negedge wclk) wrst_n = 1;

        repeat(3) @(posedge rclk);
        @(negedge rclk) rrst_n = 1;

        // Test 1: Fill the FIFO completely to trigger wfull
        for (int i = 1; i <= 18; i++) begin
            @(negedge wclk);
            if (!wfull) begin
                winc  = 1;
                wdata = i;
            end else begin
                winc  = 0;
                $display("FIFO FULL triggered at iteration %0d, time %0t", i, $time);
            end
        end
        @(negedge wclk) winc = 0;

        // Wait a few read cycles for synchronization
        repeat(4) @(posedge rclk);

        // Test 2: Drain the FIFO completely to trigger rempty
        for (int i = 1; i <= 18; i++) begin
            @(negedge rclk);
            if (!rempty) begin
                rinc = 1;
            end else begin
                rinc = 0;
                $display("FIFO EMPTY triggered at iteration %0d, time %0t", i, $time);
            end
        end
        @(negedge rclk) rinc = 0;

        repeat(5) @(posedge rclk);
        $finish;
    end
endmodule
