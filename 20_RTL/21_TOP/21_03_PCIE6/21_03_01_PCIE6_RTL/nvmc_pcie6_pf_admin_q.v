module nvmc_pcie6_pf_admin_q #(
    parameter integer PORT = 0
) (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        cfg_en,
    input  wire        cfg_wr,
    input  wire        cfg_sel,
    input  wire [63:0] cfg_base,
    input  wire [15:0] cfg_size,
    input  wire [15:0] cfg_head,
    input  wire [15:0] cfg_tail,
    input  wire        db_wr,
    input  wire [15:0] db_tail,
    output reg         q_en,
    output reg  [63:0] q_base,
    output reg  [15:0] q_size,
    output reg  [15:0] q_head,
    output reg  [15:0] q_tail
);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            q_en   <= 1'b0;
            q_base <= 64'd0;
            q_size <= 16'd0;
            q_head <= 16'd0;
            q_tail <= 16'd0;
        end else begin
            q_en <= cfg_en;
            if (cfg_wr && !cfg_sel) begin
                q_base <= cfg_base;
                q_size <= cfg_size;
            end
            if (cfg_wr && cfg_sel) begin
                q_head <= cfg_head;
                q_tail <= cfg_tail;
            end
            if (db_wr) q_tail <= db_tail;
        end
    end
endmodule
