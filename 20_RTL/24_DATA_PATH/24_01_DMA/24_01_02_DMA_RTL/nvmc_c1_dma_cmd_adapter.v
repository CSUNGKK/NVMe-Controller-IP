`timescale 1ns/1ps

module nvmc_c1_dma_cmd_adapter #(
    parameter ADDR_W = 64,
    parameter LEN_W  = 32,
    parameter TAG_W  = 8,
    parameter PAGE_W = 12
) (
    input  wire                 clk,
    input  wire                 rst_n,

    input  wire                 s_valid,
    output wire                 s_ready,
    input  wire [ADDR_W-1:0]    s_addr,
    input  wire [LEN_W-1:0]     s_len,
    input  wire [1:0]           s_axcmb,
    input  wire                 s_last,

    output wire                 m_valid,
    input  wire                 m_ready,
    output wire [ADDR_W-1:0]    m_addr,
    output wire [LEN_W-1:0]     m_len,
    output wire [1:0]           m_axcmb,
    output wire                 m_last,
    output wire                 busy_o,
    output wire [7:0]           status_o
);

    wire                    aln_valid;
    wire                    aln_ready;
    wire [ADDR_W-1:0]       aln_addr;
    wire [LEN_W-1:0]        aln_len;
    wire [TAG_W-1:0]        aln_tag;
    wire                    aln_last;

    wire                    dsc_valid;
    wire                    dsc_ready;
    wire [ADDR_W-1:0]       dsc_addr;
    wire [LEN_W-1:0]        dsc_len;
    wire [7:0]              dsc_flags;
    wire [TAG_W-1:0]        dsc_tag;
    wire                    dsc_last;

    wire                    cmd_valid;
    wire                    cmd_ready;
    wire                    cmd_req_ready;
    wire [ADDR_W-1:0]       cmd_addr;
    wire [LEN_W-1:0]        cmd_len;
    wire                    cmd_last;

    wire [1:0]              arb_req;
    wire [1:0]              arb_gnt;
    wire                    arb_valid;
    wire                    arb_ready;
    wire [2:0]              arb_idx;
    wire [7:0]              aln_status;
    wire [7:0]              dsc_status;
    wire [7:0]              cmd_status;
    wire [7:0]              arb_status;

    reg  [1:0]              cur_axcmb;
    reg                     cur_seg_last;

    assign s_ready = aln_ready;

    wire cmd_fire = dsc_valid && cmd_ready;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            cur_axcmb    <= 2'b0;
            cur_seg_last <= 1'b0;
        end else if (cmd_fire) begin
            cur_axcmb    <= dsc_flags[1:0];
            cur_seg_last <= dsc_flags[2];
        end
    end

    nvmc_prp_aligner #(
        .ADDR_W (ADDR_W), .LEN_W (LEN_W), .TAG_W (TAG_W), .PAGE_W (PAGE_W)
    ) u_align (
        .clk     (clk),
        .rst_n   (rst_n),
        .s_valid (s_valid),
        .s_ready (aln_ready),
        .s_addr  (s_addr),
        .s_len   (s_len),
        .s_tag   ({6'h0, s_axcmb}),
        .s_last  (s_last),
        .m_valid (aln_valid),
        .m_ready (dsc_ready),
        .m_addr  (aln_addr),
        .m_len   (aln_len),
        .m_tag   (aln_tag),
        .m_last  (aln_last),
        .status_o(aln_status)
    );

    nvmc_c1_dma_descr_engine #(
        .ADDR_W (ADDR_W), .LEN_W (LEN_W), .FLAG_W (8),
        .TAG_W (TAG_W), .DEPTH (4), .PTR_W (2), .CNT_W (3)
    ) u_descr (
        .clk          (clk),
        .rst_n        (rst_n),
        .s_desc_valid (aln_valid),
        .s_desc_ready (dsc_ready),
        .s_desc_addr  (aln_addr),
        .s_desc_len   (aln_len),
        .s_desc_flags ({5'h0, aln_last, aln_tag[1:0]}),
        .s_desc_tag   (aln_tag),
        .m_desc_valid (dsc_valid),
        .m_desc_ready (cmd_ready),
        .m_desc_addr  (dsc_addr),
        .m_desc_len   (dsc_len),
        .m_desc_flags (dsc_flags),
        .m_desc_tag   (dsc_tag),
        .m_desc_first (),
        .m_desc_last  (),
        .status_o     (dsc_status)
    );

    nvmc_dma_addr_engine #(
        .ADDR_W (ADDR_W), .LEN_W (LEN_W), .TAG_W (TAG_W), .PAGE_W (PAGE_W)
    ) u_addr (
        .clk          (clk),
        .rst_n        (rst_n),
        .s_cmd_valid  (dsc_valid),
        .s_cmd_ready  (cmd_ready),
        .s_cmd_dir    (1'b0),
        .s_cmd_base   (dsc_addr),
        .s_cmd_offset ({ADDR_W{1'b0}}),
        .s_cmd_len    (dsc_len),
        .s_cmd_tag    (dsc_tag),
        .m_req_valid  (cmd_valid),
        .m_req_ready  (cmd_req_ready),
        .m_req_addr   (cmd_addr),
        .m_req_len    (cmd_len),
        .m_req_last   (cmd_last),
        .m_req_dir    (),
        .m_req_tag    (),
        .status_o     (cmd_status)
    );

    assign arb_req       = {1'b0, cmd_valid};
    assign arb_ready     = m_ready;
    assign cmd_req_ready = arb_gnt[0] && m_ready;

    nvmc_dma_bus_arb #(
        .REQ_N (2), .IDX_W (3), .REQ_IDX_W (1)
    ) u_arb (
        .clk     (clk),
        .rst_n   (rst_n),
        .req     (arb_req),
        .gnt     (arb_gnt),
        .m_valid (arb_valid),
        .m_ready (m_ready),
        .m_idx   (arb_idx),
        .status_o(arb_status)
    );

    assign m_valid = arb_valid;
    assign m_addr  = cmd_addr;
    assign m_len   = cmd_len;
    assign m_axcmb = cur_axcmb;
    assign m_last  = cmd_last && cur_seg_last;
    assign busy_o  = aln_valid | dsc_valid | cmd_valid | arb_valid |
                     (s_valid & ~s_ready);
    assign status_o = aln_status | dsc_status | cmd_status | arb_status;

endmodule
