module intr_pending_table#(
    parameter QUEUE_NUM     = 256,
    parameter QUEUE_NUM_LOG = 9
)(
    input                          clk,
    input                          rst_n,
    input      [127:0]             ctrl_rst_n_vec,
    input                          seg256_0_en,
    input      [6:0]               seg256_0_for_ctrl,
    input                          seg128_0_en,
    input      [6:0]               seg128_0_for_ctrl,
    input                          seg128_1_en,
    input      [6:0]               seg128_1_for_ctrl,
    input                          seg64_0_en,
    input      [6:0]               seg64_0_for_ctrl,

    input                          pend_table_wr,
    input      [6:0]               pend_table_wr_ctrl,
    input      [QUEUE_NUM_LOG-1:0] pend_table_wr_vec,
    input      [63:0]              pend_table_wr_be,
    input                          pend_table_wr_data,

    input                          pend_table_rd,
    input      [6:0]               pend_table_rd_ctrl,
    input      [5:0]               pend_table_rd_addr,
    output reg [63:0]              pend_table_rd_data
);






    reg  [63:0]  pend_base      [0:127];
    reg  [63:0]  pend_seg64;
    reg  [127:0] pend_seg128_0;
    reg  [127:0] pend_seg128_1;
    reg  [255:0] pend_seg256;

    wire [2:0]   wr_grp     = pend_table_wr_vec[QUEUE_NUM_LOG-1:6];
    wire [2:0]   wr_off     = wr_grp - 3'd1;
    wire [4:0]   wr_grp_oh  = 5'b00001 << wr_grp;

    wire         base_wr_en      = pend_table_wr && (wr_grp == 3'd0);
    wire         seg64_wr_en     = pend_table_wr && wr_grp_oh[1] && seg64_0_en;
    wire         seg128_0_wr_en  = pend_table_wr && (wr_grp_oh[1] | wr_grp_oh[2]) && seg128_0_en;
    wire         seg128_1_wr_en  = pend_table_wr && (wr_grp_oh[1] | wr_grp_oh[2]) && seg128_1_en;
    wire         seg256_wr_en    = pend_table_wr && (|wr_grp_oh[4:1]) && seg256_0_en;

    integer lb;
    integer ls64;
    integer ls128a;
    integer ls128b;
    integer ls256;
    genvar  g;

    generate
        for (g = 0; g < 128; g = g + 1) begin : base_bank
            always @(posedge clk or negedge rst_n) begin
                if (!rst_n) begin
                    pend_base[g] <= 64'd0;
                end else if (!ctrl_rst_n_vec[g]) begin
                    pend_base[g] <= 64'd0;
                end else if (base_wr_en && (pend_table_wr_ctrl == g[6:0])) begin
                    for (lb = 0; lb < 64; lb = lb + 1) begin
                        if (pend_table_wr_be[lb]) begin
                            pend_base[g][lb] <= pend_table_wr_data;
                        end
                    end
                end
            end
        end
    endgenerate






    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pend_seg64 <= 64'd0;
        end else if (!ctrl_rst_n_vec[seg64_0_for_ctrl] && seg64_0_en) begin
            pend_seg64 <= 64'd0;
        end else if (seg64_wr_en && (pend_table_wr_ctrl == seg64_0_for_ctrl)) begin
            for (ls64 = 0; ls64 < 64; ls64 = ls64 + 1) begin
                if (pend_table_wr_be[ls64]) begin
                    pend_seg64[ls64] <= pend_table_wr_data;
                end
            end
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pend_seg128_0 <= 128'd0;
        end else if (!ctrl_rst_n_vec[seg128_0_for_ctrl] && seg128_0_en) begin
            pend_seg128_0 <= 128'd0;
        end else if (seg128_0_wr_en && (pend_table_wr_ctrl == seg128_0_for_ctrl)) begin
            for (ls128a = 0; ls128a < 64; ls128a = ls128a + 1) begin
                if (pend_table_wr_be[ls128a]) begin
                    pend_seg128_0[wr_off[0]*64 + ls128a] <= pend_table_wr_data;
                end
            end
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pend_seg128_1 <= 128'd0;
        end else if (!ctrl_rst_n_vec[seg128_1_for_ctrl] && seg128_1_en) begin
            pend_seg128_1 <= 128'd0;
        end else if (seg128_1_wr_en && (pend_table_wr_ctrl == seg128_1_for_ctrl)) begin
            for (ls128b = 0; ls128b < 64; ls128b = ls128b + 1) begin
                if (pend_table_wr_be[ls128b]) begin
                    pend_seg128_1[wr_off[0]*64 + ls128b] <= pend_table_wr_data;
                end
            end
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pend_seg256 <= 256'd0;
        end else if (!ctrl_rst_n_vec[seg256_0_for_ctrl] && seg256_0_en) begin
            pend_seg256 <= 256'd0;
        end else if (seg256_wr_en && (pend_table_wr_ctrl == seg256_0_for_ctrl)) begin
            for (ls256 = 0; ls256 < 64; ls256 = ls256 + 1) begin
                if (pend_table_wr_be[ls256]) begin
                    pend_seg256[wr_off*64 + ls256] <= pend_table_wr_data;
                end
            end
        end
    end





    wire [2:0]  rd_grp = pend_table_rd_addr[5:3];

    wire        rd_base_hit     = (rd_grp == 3'd0);
    wire        rd_seg64_hit    = (pend_table_rd_ctrl == seg64_0_for_ctrl) && seg64_0_en;
    wire        rd_seg128_0_hit = (pend_table_rd_ctrl == seg128_0_for_ctrl) && seg128_0_en;
    wire        rd_seg128_1_hit = (pend_table_rd_ctrl == seg128_1_for_ctrl) && seg128_1_en;
    wire        rd_seg256_hit   = (pend_table_rd_ctrl == seg256_0_for_ctrl) && seg256_0_en;

    wire [63:0] rd_base_word     = pend_base[pend_table_rd_ctrl];
    wire [63:0] rd_seg64_word    = pend_seg64;
    wire [63:0] rd_seg128_0_word = (rd_grp < 3'd2) ? pend_seg128_0[rd_grp[0]*64 +: 64] : 64'd0;
    wire [63:0] rd_seg128_1_word = (rd_grp < 3'd2) ? pend_seg128_1[rd_grp[0]*64 +: 64] : 64'd0;
    wire [63:0] rd_seg256_word   = (rd_grp < 3'd4) ? pend_seg256[rd_grp*64 +: 64] : 64'd0;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pend_table_rd_data <= 64'd0;
        end else if (!pend_table_rd) begin
            pend_table_rd_data <= pend_table_rd_data;
        end else if (rd_base_hit) begin
            pend_table_rd_data <= rd_base_word;
        end else if (rd_seg64_hit) begin
            pend_table_rd_data <= rd_seg64_word;
        end else if (rd_seg128_0_hit) begin
            pend_table_rd_data <= rd_seg128_0_word;
        end else if (rd_seg128_1_hit) begin
            pend_table_rd_data <= rd_seg128_1_word;
        end else if (rd_seg256_hit) begin
            pend_table_rd_data <= rd_seg256_word;
        end else begin
            pend_table_rd_data <= pend_table_rd_data;
        end
    end

endmodule
