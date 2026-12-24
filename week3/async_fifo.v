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