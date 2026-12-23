`timescale 1ns/1ps

module nvmc_dma_bus_arb #(
    parameter REQ_N = 2,
    parameter IDX_W = 3,
    parameter REQ_IDX_W = 1
) (
    input  wire                 clk,
    input  wire                 rst_n,
    input  wire [REQ_N-1:0]     req,
    output wire [REQ_N-1:0]     gnt,
    output wire                 m_valid,
    input  wire                 m_ready,
    output wire [IDX_W-1:0]     m_idx,
    output wire [7:0]           status_o
);

    reg  [REQ_N-1:0]    gnt_ff;
    reg  [IDX_W-1:0]    ptr;
    reg  [IDX_W-1:0]    gnt_idx;
    reg  [IDX_W-1:0]    scan_idx;
    reg                 err_sticky;

    integer             i;
    reg                 found;
    localparam [IDX_W-1:0] LAST_IDX = REQ_N - 1;
    reg  [REQ_N-1:0]    sel_gnt;
    reg  [IDX_W-1:0]    sel_idx;

    wire                m_fire;
    wire                gnt_alive;

    assign gnt       = gnt_ff;
    assign m_valid   = |gnt_ff;
    assign m_idx     = gnt_idx;
    assign status_o  = {7'b0, err_sticky};
    assign m_fire    = m_valid && m_ready;
    assign gnt_alive = |(req & gnt_ff);

    always @(*) begin
        sel_gnt  = {REQ_N{1'b0}};
        sel_idx  = {IDX_W{1'b0}};
        found    = 1'b0;
        scan_idx = ptr;
        for (i = 0; i < REQ_N; i = i + 1) begin
            if (!found && req[scan_idx[REQ_IDX_W-1:0]]) begin
                sel_gnt[scan_idx[REQ_IDX_W-1:0]] = 1'b1;
                sel_idx           = scan_idx;
                found             = 1'b1;
            end
            if (scan_idx == LAST_IDX)
                scan_idx = {IDX_W{1'b0}};
            else
                scan_idx = scan_idx + {{(IDX_W-1){1'b0}}, 1'b1};
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            gnt_ff     <= {REQ_N{1'b0}};
            gnt_idx    <= {IDX_W{1'b0}};
            ptr        <= {IDX_W{1'b0}};
            err_sticky <= 1'b0;
        end else begin
            if (!(|gnt_ff)) begin
                if (found) begin
                    gnt_ff  <= sel_gnt;
                    gnt_idx <= sel_idx;
                end
            end else if (!gnt_alive) begin
                gnt_ff <= {REQ_N{1'b0}};
            end else if (m_fire) begin
                gnt_ff <= {REQ_N{1'b0}};
                if (gnt_idx == LAST_IDX)
                    ptr <= {IDX_W{1'b0}};
                else
                    ptr <= gnt_idx + {{(IDX_W-1){1'b0}}, 1'b1};
            end

            if (REQ_N > (1 << IDX_W))
                err_sticky <= 1'b1;
        end
    end

endmodule
