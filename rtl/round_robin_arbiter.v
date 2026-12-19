`timescale 1ns/1ps

module round_robin_arbiter #(
    parameter integer N = 4,
    parameter integer PTR_WIDTH = (N <= 2) ? 1 : $clog2(N)
) (
    input  wire             clk,
    input  wire             rst,       // Active-high synchronous reset
    input  wire [N-1:0]     req,
    output reg  [N-1:0]     grant
);

    reg [PTR_WIDTH-1:0] priority_ptr;
    integer offset;
    integer index;

    // Combinational round-robin selection.
    // Search begins at priority_ptr and wraps around to requester 0.
    always @* begin
        grant = {N{1'b0}};

        for (offset = 0; offset < N; offset = offset + 1) begin
            index = priority_ptr + offset;
            if (index >= N)
                index = index - N;

            if ((grant == {N{1'b0}}) && req[index])
                grant[index] = 1'b1;
        end
    end

    // After a grant, begin the next search at the following requester.
    always @(posedge clk) begin
        if (rst) begin
            priority_ptr <= {PTR_WIDTH{1'b0}};
        end else if (|grant) begin
            if (grant[N-1])
                priority_ptr <= {PTR_WIDTH{1'b0}};
            else begin
                for (integer i = 0; i < N; i = i + 1) begin
                    if (grant[i])
                        priority_ptr <= i + 1;
                end
            end
        end
    end

endmodule
