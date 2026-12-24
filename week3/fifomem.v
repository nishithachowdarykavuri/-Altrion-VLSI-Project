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