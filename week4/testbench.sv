`timescale 1ns/1ps

module tb_async_fifo_rand;

    parameter DSIZE = 8;
    parameter ASIZE = 4; // Depth = 16

    // Signals
    logic wclk, wrst_n, winc;
    logic [DSIZE-1:0] wdata;
    logic wfull;

    logic rclk, rrst_n, rinc;
    logic [DSIZE-1:0] rdata;
    logic rempty;

    // Instantiate DUT
    async_fifo #(.DSIZE(DSIZE), .ASIZE(ASIZE)) dut (
        .wclk(wclk), .wrst_n(wrst_n), .winc(winc), .wdata(wdata), .wfull(wfull),
        .rclk(rclk), .rrst_n(rrst_n), .rinc(rinc), .rdata(rdata), .rempty(rempty)
    );

    // Reference Scoreboard Queue
    logic [DSIZE-1:0] scoreboard [$];
    logic [DSIZE-1:0] expected_data;

    // Verification & Coverage Counters
    int total_writes  = 0;
    int total_reads   = 0;
    int errors        = 0;
    int full_hits     = 0;
    int empty_hits    = 0;
    int simul_rw_hits = 0;

    // Dynamic Clock Generation (Random Clock Ratios)
    real wclk_period = 10.0; // Default 100 MHz
    real rclk_period = 15.0; // Default ~66 MHz

    initial begin
        wclk = 0;
        forever #(wclk_period/2.0) wclk = ~wclk;
    end

    initial begin
        rclk = 0;
        forever #(rclk_period/2.0) rclk = ~rclk;
    end

    // Track corner cases
    always @(posedge wclk) begin
        if (wrst_n && wfull) full_hits++;
        if (wrst_n && rrst_n && winc && !wfull && rinc && !rempty) simul_rw_hits++;
    end

    always @(posedge rclk) begin
        if (rrst_n && rempty) empty_hits++;
    end

    // Scoreboard Checker (Read Side)
    always @(posedge rclk) begin
        if (rrst_n && rinc && !rempty) begin
            if (scoreboard.size() == 0) begin
                $display("[FAIL] @ %0t: Read occurred when scoreboard is EMPTY!", $time);
                errors++;
            end else begin
                expected_data = scoreboard.pop_front();
                if (rdata !== expected_data) begin
                    $display("[FAIL] @ %0t: Data mismatch! Exp: %0h, Got: %0h", $time, expected_data, rdata);
                    errors++;
                end else begin
                    total_reads++;
                end
            end
        end
    end

    // Scoreboard Push (Write Side)
    always @(posedge wclk) begin
        if (wrst_n && winc && !wfull) begin
            scoreboard.push_back(wdata);
            total_writes++;
        end
    end

    // Reset Task
    task reset_fifo();
        wrst_n = 0; rrst_n = 0;
        winc   = 0; rinc   = 0;
        wdata  = 0;
        scoreboard.delete();
        repeat (5) @(posedge wclk);
        repeat (5) @(posedge rclk);
        wrst_n = 1; rrst_n = 1;
        repeat (2) @(posedge wclk);
    endtask

    // Random Phase Task
    task run_random_phase(string phase_name, real w_per, real r_per, int cycles, int w_prob, int r_prob);
        wclk_period = w_per;
        rclk_period = r_per;
        $display("--- Starting Phase: %s (w_per=%0.1fns, r_per=%0.1fns, cycles=%0d) ---",
                 phase_name, w_per, r_per, cycles);

        for (int i = 0; i < cycles; i++) begin
            @(negedge wclk);
            winc  = ($urandom_range(0, 99) < w_prob);
            wdata = $urandom_range(0, (1 << DSIZE)-1);

            @(negedge rclk);
            rinc  = ($urandom_range(0, 99) < r_prob);
        end
        winc = 0; rinc = 0;
    endtask

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, tb_async_fifo_rand);

        reset_fifo();

        // Phase 1: Fast Write, Slow Read (Forces FULL condition & burst writes)
        run_random_phase("Fast-Write / Slow-Read", 10.0, 25.0, 1000, 80, 30);

        // Phase 2: Slow Write, Fast Read (Forces EMPTY condition & burst reads)
        run_random_phase("Slow-Write / Fast-Read", 25.0, 10.0, 1000, 30, 80);

        // Phase 3: Balanced Heavy Stress (Simultaneous R/W)
        run_random_phase("Heavy Simultaneous R/W", 12.0, 12.0, 1500, 75, 75);

        // Drain remaining items in FIFO
        winc = 0;
        rinc = 1;
        repeat (50) @(posedge rclk);
        rinc = 0;

        // Final Sign-off Summary
        $display("\n========================================");
        $display("      WEEK 4 VERIFICATION SUMMARY       ");
        $display("========================================");
        $display("Total Writes       : %0d", total_writes);
        $display("Total Reads        : %0d", total_reads);
        $display("Scoreboard Left    : %0d", scoreboard.size());
        $display("Full Hits          : %0d", full_hits);
        $display("Empty Hits         : %0d", empty_hits);
        $display("Simultaneous R/W   : %0d", simul_rw_hits);
        $display("Errors             : %0d", errors);
        $display("----------------------------------------");
        if (errors == 0 && scoreboard.size() == 0 && full_hits > 0 && empty_hits > 0 && simul_rw_hits > 0)
            $display("STATUS: PASS (ALL CORNER CASES HIT)");
        else
            $display("STATUS: FAIL");
        $display("========================================\n");

        $finish;
    end

endmodule