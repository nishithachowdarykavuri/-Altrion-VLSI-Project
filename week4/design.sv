`timescale 1ns/1ps
// 1. 2-FF Synchronizer (sync_2ff.v)
module sync_2ff #(parameter ADDRSIZE = 4) (
    output reg [ADDRSIZE:0] q2,
    input  wire [ADDRSIZE:0] d,
    input  wire              clk,
    input  wire              rst_n
);
    reg [ADDRSIZE:0] q1;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            {q2, q1} <= 0;
        end else begin
            {q2, q1} <= {q1, d};
        end
    end
endmodule

// 2. FIFO Memory (fifomem.v)
module fifomem #(parameter DATASIZE = 8, parameter ADDRSIZE = 4) (
    output wire [DATASIZE-1:0] rdata,
    input  wire [DATASIZE-1:0] wdata,
    input  wire [ADDRSIZE-1:0] waddr, raddr,
    input  wire                wclken, wfull, wclk
);
    localparam DEPTH = 1 << ADDRSIZE;
    reg [DATASIZE-1:0] mem [0:DEPTH-1];

    assign rdata = mem[raddr];

    always @(posedge wclk) begin
        if (wclken && !wfull)
            mem[waddr] <= wdata;
    end
endmodule

// 3. Read Pointer & Empty Generation (rptr_empty.v)
module rptr_empty #(parameter ADDRSIZE = 4) (
    output reg                rempty,
    output wire [ADDRSIZE-1:0] raddr,
    output reg  [ADDRSIZE:0]   rptr,
    input  wire [ADDRSIZE:0]   rq2_wptr,
    input  wire                rinc, rclk, rrst_n
);
    reg  [ADDRSIZE:0] rbin;
    wire [ADDRSIZE:0] rgraynext, rbinnext;
    wire              rempty_val;

    always @(posedge rclk or negedge rrst_n) begin
        if (!rrst_n)
            {rbin, rptr} <= 0;
        else
            {rbin, rptr} <= {rbinnext, rgraynext};
    end

    assign raddr     = rbin[ADDRSIZE-1:0];
    assign rbinnext  = rbin + (rinc & ~rempty);
    assign rgraynext = (rbinnext >> 1) ^ rbinnext;

    // Empty when next rptr == synchronized wptr
    assign rempty_val = (rgraynext == rq2_wptr);

    always @(posedge rclk or negedge rrst_n) begin
        if (!rrst_n)
            rempty <= 1'b1;
        else
            rempty <= rempty_val;
    end
endmodule

// 4. Write Pointer & Full Generation (wptr_full.v)
module wptr_full #(parameter ADDRSIZE = 4) (
    output reg                wfull,
    output wire [ADDRSIZE-1:0] waddr,
    output reg  [ADDRSIZE:0]   wptr,
    input  wire [ADDRSIZE:0]   wq2_rptr,
    input  wire                winc, wclk, wrst_n
);
    reg  [ADDRSIZE:0] wbin;
    wire [ADDRSIZE:0] wgraynext, wbinnext;
    wire              wfull_val;

    always @(posedge wclk or negedge wrst_n) begin
        if (!wrst_n)
            {wbin, wptr} <= 0;
        else
            {wbin, wptr} <= {wbinnext, wgraynext};
    end

    assign waddr     = wbin[ADDRSIZE-1:0];
    assign wbinnext  = wbin + (winc & ~wfull);
    assign wgraynext = (wbinnext >> 1) ^ wbinnext;

    // Full condition in Gray code: top 2 bits inverted, remaining bits equal
    assign wfull_val = (wgraynext == {~wq2_rptr[ADDRSIZE:ADDRSIZE-1], wq2_rptr[ADDRSIZE-2:0]});

    always @(posedge wclk or negedge wrst_n) begin
        if (!wrst_n)
            wfull <= 1'b0;
        else
            wfull <= wfull_val;
    end
endmodule

// 5. Top Module (async_fifo.v)
module async_fifo #(parameter DSIZE = 8, parameter ASIZE = 4) (
    output wire [DSIZE-1:0] rdata,
    output wire             wfull,
    output wire             rempty,
    input  wire [DSIZE-1:0] wdata,
    input  wire             winc, wclk, wrst_n,
    input  wire             rinc, rclk, rrst_n
);
    wire [ASIZE-1:0] waddr, raddr;
    wire [ASIZE:0]   wptr, rptr, wq2_rptr, rq2_wptr;

    sync_2ff #(ASIZE) sync_r2w (.q2(wq2_rptr), .d(rptr), .clk(wclk), .rst_n(wrst_n));
    sync_2ff #(ASIZE) sync_w2r (.q2(rq2_wptr), .d(wptr), .clk(rclk), .rst_n(rrst_n));

    fifomem #(DSIZE, ASIZE) fifomem (
        .rdata(rdata), .wdata(wdata), .waddr(waddr), .raddr(raddr),
        .wclken(winc), .wfull(wfull), .wclk(wclk)
    );

    rptr_empty #(ASIZE) rptr_empty (
        .rempty(rempty), .raddr(raddr), .rptr(rptr),
        .rq2_wptr(rq2_wptr), .rinc(rinc), .rclk(rclk), .rrst_n(rrst_n)
    );

    wptr_full #(ASIZE) wptr_full (
        .wfull(wfull), .waddr(waddr), .wptr(wptr),
        .wq2_rptr(wq2_rptr), .winc(winc), .wclk(wclk), .wrst_n(wrst_n)
    );
endmodule