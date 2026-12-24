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