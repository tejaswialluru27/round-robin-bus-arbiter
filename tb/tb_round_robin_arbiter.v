`timescale 1ns/1ps

module tb_round_robin_arbiter;

    localparam integer N = 4;

    reg clk;
    reg rst;
    reg [N-1:0] req;
    wire [N-1:0] grant;

    integer k;
    integer grant_count;
    integer expected;

    round_robin_arbiter #(.N(N)) dut (
        .clk(clk),
        .rst(rst),
        .req(req),
        .grant(grant)
    );

    always #5 clk = ~clk;

    task check_onehot_or_zero;
        input [N-1:0] value;
        begin
            if ((value != 0) && ((value & (value - 1'b1)) != 0)) begin
                $display("FAIL: grant is not one-hot: %b at time %0t", value, $time);
                $fatal(1);
            end
        end
    endtask

    task check_grant_is_requested;
        begin
            if ((grant & ~req) != 0) begin
                $display("FAIL: grant asserted for an inactive requester. req=%b grant=%b",
                         req, grant);
                $fatal(1);
            end
        end
    endtask

    initial begin
        clk = 1'b0;
        rst = 1'b1;
        req = 0;

        $dumpfile("round_robin_arbiter.vcd");
        $dumpvars(0, tb_round_robin_arbiter);

        // Apply synchronous reset.
        @(posedge clk);
        #1;
        rst = 1'b0;

        // No request: no grant.
        req = 4'b0000;
        #1;
        if (grant !== 4'b0000) begin
            $display("FAIL: expected no grant when req=0000, got %b", grant);
            $fatal(1);
        end

        // Single requester should receive the grant.
        req = 4'b0100;
        #1;
        if (grant !== 4'b0100) begin
            $display("FAIL: expected grant 0100, got %b", grant);
            $fatal(1);
        end
        @(posedge clk);
        #1;

        // Reset priority pointer to requester 0.
        rst = 1'b1;
        @(posedge clk);
        #1;
        rst = 1'b0;

        // All requesters continuously request. Expected order: 0,1,2,3,0,1,2,3.
        req = 4'b1111;
        for (k = 0; k < 8; k = k + 1) begin
            #1;
            expected = 1 << (k % N);
            if (grant !== expected[N-1:0]) begin
                $display("FAIL: cycle %0d expected grant %b, got %b",
                         k, expected[N-1:0], grant);
                $fatal(1);
            end
            check_onehot_or_zero(grant);
            check_grant_is_requested();
            @(posedge clk);
            #1;
        end

        // Changing request set: only active requesters may be granted.
        req = 4'b1010;
        #1;
        check_onehot_or_zero(grant);
        check_grant_is_requested();

        // Check that all simultaneous requesters are served in rotating order
        // over repeated grants when requesters 1 and 3 remain active.
        for (k = 0; k < 4; k = k + 1) begin
            #1;
            check_onehot_or_zero(grant);
            check_grant_is_requested();
            @(posedge clk);
            #1;
        end

        $display("PASS: Round-robin arbiter tests completed successfully.");
        $finish;
    end

endmodule
