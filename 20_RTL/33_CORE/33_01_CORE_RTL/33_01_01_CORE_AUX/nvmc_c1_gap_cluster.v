`timescale 1ns/1ps

module nvmc_c1_gap_cluster #(
    parameter APB_ADDR_W = 28,
    parameter APB_DATA_W = 32,
    parameter ADDR_W     = 64,
    parameter DATA_W     = 128,
    parameter LEN_W      = 16,
    parameter TAG_W      = 8,
    parameter FLAG_W     = 8,
    parameter DESC_N     = 16
) (
    input  wire                     clk,
    input  wire                     rst_n,

    input  wire [APB_ADDR_W-1:0]    paddr,
    input  wire                     psel,
    input  wire                     penable,
    input  wire                     pwrite,
    input  wire [APB_DATA_W-1:0]    pwdata,
    output wire                     pready,
    output wire [APB_DATA_W-1:0]    prdata,
    output wire                     pslverr,

    output wire                     irq,
    output wire [31:0]              status_o
);

    localparam [7:0] R_CTRL       = 8'h00;
    localparam [7:0] R_PRP_ADDR_L = 8'h04;
    localparam [7:0] R_PRP_ADDR_H = 8'h08;
    localparam [7:0] R_PRP_LEN    = 8'h0C;
    localparam [7:0] R_PRP_FLAGS  = 8'h10;
    localparam [7:0] R_DMA_BASE_L = 8'h14;
    localparam [7:0] R_DMA_BASE_H = 8'h18;
    localparam [7:0] R_ITV_KEY    = 8'h1C;
    localparam [7:0] R_ITV_OP     = 8'h20;
    localparam [7:0] R_ITV_WD_L   = 8'h24;
    localparam [7:0] R_ITV_WD_H   = 8'h28;
    localparam [7:0] R_STATUS     = 8'h2C;
    localparam [7:0] R_PRP_CNT    = 8'h30;
    localparam [7:0] R_DMA_CNT    = 8'h34;
    localparam [7:0] R_ARB_CNT    = 8'h38;
    localparam [7:0] R_ITV_RD_L   = 8'h3C;
    localparam [7:0] R_ITV_RD_H   = 8'h40;
    localparam [7:0] R_ITV_HIT    = 8'h44;
    localparam [7:0] R_ITV_STS    = 8'h48;
    localparam [7:0] R_ERR        = 8'h4C;

    reg  [31:0]              ctrl;
    reg  [63:0]              prp_addr;
    reg  [LEN_W-1:0]         prp_len;
    reg  [FLAG_W-1:0]        prp_flags;
    reg  [63:0]              dma_base;
    reg  [15:0]              itv_key;
    reg  [1:0]               itv_op;
    reg  [63:0]              itv_wdata;

    reg  [31:0]              prp_cnt;
    reg  [31:0]              dma_cnt;
    reg  [31:0]              arb_cnt;
    reg  [31:0]              itv_rd;
    reg                      itv_hit_ff;
    reg  [1:0]               itv_status_ff;
    reg  [31:0]              err_ff;

    reg  [DATA_W-1:0]        desc_mem [0:DESC_N-1];

    reg                      prp_req;
    reg                      itv_req;
    reg                      mem_rsp_valid;
    reg  [DATA_W-1:0]        mem_rsp_data;

    wire                     apb_wr;
    wire                     apb_rd;
    wire [7:0]               reg_idx;
    wire                     desc_we;
    wire [3:0]               desc_idx;
    wire [1:0]               desc_word;

    wire                     prp_req_ready;
    wire                     prp_mem_valid;
    wire                     prp_mem_ready;
    wire [ADDR_W-1:0]        prp_mem_addr;
    wire                     prp_mem_s_ready;
    wire                     aln_s_ready;
    wire                     aln_m_ready;
    wire [DATA_W-1:0]        meta_data;
    wire                     meta_valid;
    wire                     meta_ready;
    wire                     meta_last;
    wire [TAG_W-1:0]         meta_tag;

    wire [ADDR_W-1:0]        def_addr;
    wire [LEN_W-1:0]         def_len;
    wire [FLAG_W-1:0]        def_flags;
    wire [TAG_W-1:0]         def_tag;
    wire                     def_valid;

    wire                     aln_valid;
    wire [ADDR_W-1:0]        aln_addr;
    wire [LEN_W-1:0]         aln_len;
    wire [TAG_W-1:0]         aln_tag;
    wire                     aln_last;
    wire [7:0]               aln_status;

    wire                     dsc_valid;
    wire                     dsc_ready;
    wire [ADDR_W-1:0]        dsc_addr;
    wire [LEN_W-1:0]         dsc_len;
    wire [FLAG_W-1:0]        dsc_flags;
    wire [TAG_W-1:0]         dsc_tag;
    wire                     dsc_first;
    wire                     dsc_last;
    wire [7:0]               dsc_status;

    wire                     cmd_valid;
    wire                     cmd_ready;
    wire                     req_valid;
    wire                     req_ready;
    wire [ADDR_W-1:0]        req_addr;
    wire [LEN_W-1:0]         req_len;
    wire                     req_last;
    wire                     req_dir;
    wire [TAG_W-1:0]         req_tag;
    wire [7:0]               addr_status;

    wire [1:0]               arb_req;
    wire [1:0]               arb_gnt;
    wire                     arb_valid;
    wire                     arb_ready;
    wire [2:0]               arb_idx;
    wire [7:0]               arb_status;

    wire                     itv_s0_ready;
    wire                     itv_s1_ready;
    wire                     itv_done;
    wire [1:0]               itv_status;
    wire [63:0]              itv_rdata;
    wire                     itv_hit;
    wire [TAG_W-1:0]         itv_tag;
    wire                     itv_src;
    wire [7:0]               itv_status_o;

    wire [7:0]               meta_status;
    wire [7:0]               def_unused;
    wire [7:0]               prp_status;

    assign apb_wr   = psel && penable && pwrite;
    assign apb_rd   = psel && penable && !pwrite;
    assign reg_idx  = paddr[7:0];
    assign desc_we  = apb_wr && (paddr[9:8] == 2'b01);
    assign desc_idx = paddr[7:4];
    assign desc_word= paddr[3:2];

    assign pready   = psel && penable;
    assign pslverr  = 1'b0;

    assign prp_mem_ready = 1'b1;

    assign prp_status = meta_status | aln_status | dsc_status | addr_status |
                        arb_status | itv_status_o;
    assign irq = (prp_cnt != 32'h0) && (meta_status != 8'h0);

    assign status_o = {8'h0, prp_cnt[7:0], dma_cnt[7:0], arb_cnt[7:0]};


    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            ctrl       <= 32'h0;
            prp_addr   <= 64'h0;
            prp_len    <= {LEN_W{1'b0}};
            prp_flags  <= {FLAG_W{1'b0}};
            dma_base   <= 64'h0;
            itv_key    <= 16'h0;
            itv_op     <= 2'b0;
            itv_wdata  <= 64'h0;
            prp_cnt    <= 32'h0;
            dma_cnt    <= 32'h0;
            arb_cnt    <= 32'h0;
            itv_rd     <= 32'h0;
            itv_hit_ff <= 1'b0;
            itv_status_ff <= 2'b0;
            err_ff     <= 32'h0;
            prp_req    <= 1'b0;
            itv_req    <= 1'b0;
            mem_rsp_valid <= 1'b0;
            mem_rsp_data  <= {DATA_W{1'b0}};
        end else begin
            if (desc_we)
                desc_mem[desc_idx][desc_word*32 +: 32] <= pwdata;

            if (apb_wr) begin
                case (reg_idx)
                    R_CTRL: begin
                        ctrl <= pwdata;
                        if (pwdata[0])
                            prp_req <= 1'b1;
                        if (pwdata[1])
                            itv_req <= 1'b1;
                        if (pwdata[2]) begin
                            prp_cnt <= 32'h0;
                            dma_cnt <= 32'h0;
                            arb_cnt <= 32'h0;
                            itv_rd  <= 32'h0;
                            itv_hit_ff <= 1'b0;
                            err_ff  <= 32'h0;
                        end
                    end
                    R_PRP_ADDR_L: prp_addr[31:0]  <= pwdata;
                    R_PRP_ADDR_H: prp_addr[63:32] <= pwdata;
                    R_PRP_LEN:    prp_len <= pwdata[LEN_W-1:0];
                    R_PRP_FLAGS:  prp_flags <= pwdata[FLAG_W-1:0];
                    R_DMA_BASE_L: dma_base[31:0]  <= pwdata;
                    R_DMA_BASE_H: dma_base[63:32] <= pwdata;
                    R_ITV_KEY:    itv_key <= pwdata[15:0];
                    R_ITV_OP:     itv_op <= pwdata[1:0];
                    R_ITV_WD_L:   itv_wdata[31:0]  <= pwdata;
                    R_ITV_WD_H:   itv_wdata[63:32] <= pwdata;
                    default: begin
                    end
                endcase
            end

            if (prp_req && prp_req_ready)
                prp_req <= 1'b0;
            if (itv_req && itv_s0_ready)
                itv_req <= 1'b0;

            if (meta_valid && meta_ready)
                prp_cnt <= prp_cnt + 32'h1;
            if (dsc_valid && dsc_ready)
                dma_cnt <= dma_cnt + 32'h1;
            if (arb_valid && arb_ready)
                arb_cnt <= arb_cnt + 32'h1;

            if (itv_done) begin
                itv_rd        <= itv_rdata[31:0];
                itv_hit_ff    <= itv_hit;
                itv_status_ff <= itv_status;
                if (itv_status != 2'b00)
                    err_ff <= err_ff + 32'h1;
            end

            if (meta_status != 8'h0 || aln_status != 8'h0 ||
                dsc_status != 8'h0 || addr_status != 8'h0 ||
                arb_status != 8'h0 || itv_status_o != 8'h0)
                err_ff <= err_ff + 32'h1;
        end
    end


    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            mem_rsp_valid <= 1'b0;
            mem_rsp_data  <= {DATA_W{1'b0}};
        end else begin
            if (prp_mem_valid && prp_mem_ready) begin
                mem_rsp_valid <= 1'b1;
                mem_rsp_data  <= desc_mem[prp_mem_addr[5:2]];
            end else if (mem_rsp_valid && prp_mem_s_ready) begin
                mem_rsp_valid <= 1'b0;
            end
        end
    end

    nvmc_prp_meta_fetch #(
        .ADDR_W (ADDR_W), .DATA_W (DATA_W), .TAG_W (TAG_W), .BEAT_W (8)
    ) u_prp_meta (
        .clk        (clk),
        .rst_n      (rst_n),
        .s_req_valid(prp_req),
        .s_req_ready(prp_req_ready),
        .s_req_addr ({56'h0, prp_addr[5:2], 4'h0}),
        .s_req_beats(8'h1),
        .s_req_tag  ({4'h0, prp_addr[5:2]}),
        .m_mem_valid(prp_mem_valid),
        .m_mem_ready(prp_mem_ready),
        .m_mem_addr (prp_mem_addr),
        .s_mem_valid(mem_rsp_valid),
        .s_mem_ready(prp_mem_s_ready),
        .s_mem_data (mem_rsp_data),
        .s_mem_resp (2'b00),
        .m_meta_valid(meta_valid),
        .m_meta_ready(meta_ready),
        .m_meta_data(meta_data),
        .m_meta_tag (meta_tag),
        .m_meta_last(meta_last),
        .status_o   (meta_status)
    );

    nvmc_prp_def #(
        .ADDR_W (ADDR_W), .LEN_W (LEN_W), .FLAG_W (FLAG_W), .TAG_W (TAG_W)
    ) u_prp_def (
        .desc_i  (meta_data),
        .addr_o  (def_addr),
        .len_o   (def_len),
        .flags_o (def_flags),
        .tag_o   (def_tag),
        .valid_o (def_valid)
    );

    assign meta_ready = aln_s_ready;

    nvmc_prp_aligner #(
        .ADDR_W (ADDR_W), .LEN_W (LEN_W), .TAG_W (TAG_W), .PAGE_W (12)
    ) u_prp_align (
        .clk     (clk),
        .rst_n   (rst_n),
        .s_valid (meta_valid && def_valid),
        .s_ready (aln_s_ready),
        .s_addr  (def_addr),
        .s_len   (def_len),
        .s_tag   (def_tag),
        .s_last  (meta_last),
        .m_valid (aln_valid),
        .m_ready (aln_m_ready),
        .m_addr  (aln_addr),
        .m_len   (aln_len),
        .m_tag   (aln_tag),
        .m_last  (aln_last),
        .status_o(aln_status)
    );

    nvmc_c1_dma_descr_engine #(
        .ADDR_W (ADDR_W), .LEN_W (LEN_W), .FLAG_W (FLAG_W),
        .TAG_W (TAG_W), .DEPTH (4), .PTR_W (2), .CNT_W (3)
    ) u_dma_desc (
        .clk          (clk),
        .rst_n        (rst_n),
        .s_desc_valid (aln_valid),
        .s_desc_ready (aln_m_ready),
        .s_desc_addr  (aln_addr),
        .s_desc_len   (aln_len),
        .s_desc_flags (def_flags),
        .s_desc_tag   (aln_tag),
        .m_desc_valid (dsc_valid),
        .m_desc_ready (dsc_ready),
        .m_desc_addr  (dsc_addr),
        .m_desc_len   (dsc_len),
        .m_desc_flags (dsc_flags),
        .m_desc_tag   (dsc_tag),
        .m_desc_first (dsc_first),
        .m_desc_last  (dsc_last),
        .status_o     (dsc_status)
    );

    nvmc_dma_addr_engine #(
        .ADDR_W (ADDR_W), .LEN_W (LEN_W), .TAG_W (TAG_W), .PAGE_W (12)
    ) u_dma_addr (
        .clk          (clk),
        .rst_n        (rst_n),
        .s_cmd_valid  (dsc_valid),
        .s_cmd_ready  (dsc_ready),
        .s_cmd_dir    (1'b0),
        .s_cmd_base   (dsc_addr),
        .s_cmd_offset (dma_base),
        .s_cmd_len    (dsc_len),
        .s_cmd_tag    (dsc_tag),
        .m_req_valid  (req_valid),
        .m_req_ready  (req_ready),
        .m_req_addr   (req_addr),
        .m_req_len    (req_len),
        .m_req_last   (req_last),
        .m_req_dir    (req_dir),
        .m_req_tag    (req_tag),
        .status_o     (addr_status)
    );

    assign arb_req   = {1'b0, req_valid};
    assign arb_ready = 1'b1;
    assign req_ready = arb_gnt[0] && arb_ready;

    nvmc_dma_bus_arb #(
        .REQ_N (2), .IDX_W (3), .REQ_IDX_W (1)
    ) u_dma_arb (
        .clk     (clk),
        .rst_n   (rst_n),
        .req     (arb_req),
        .gnt     (arb_gnt),
        .m_valid (arb_valid),
        .m_ready (arb_ready),
        .m_idx   (arb_idx),
        .status_o(arb_status)
    );

    nvmc_itv_ctl #(
        .ADDR_W (16), .DATA_W (64), .BE_W (8), .TAG_W (TAG_W),
        .KEY_W (16), .DEPTH (8), .IDX_W (4)
    ) u_itv_ctl (
        .clk       (clk),
        .rst_n     (rst_n),
        .s0_valid  (itv_req),
        .s0_ready  (itv_s0_ready),
        .s0_op     (itv_op),
        .s0_addr   (itv_key),
        .s0_wdata  (itv_wdata),
        .s0_be     (8'hFF),
        .s0_tag    (8'h0),
        .s1_valid  (1'b0),
        .s1_ready  (itv_s1_ready),
        .s1_op     (2'b0),
        .s1_addr   (16'h0),
        .s1_wdata  (64'h0),
        .s1_be     (8'h0),
        .s1_tag    (8'h0),
        .m_done    (itv_done),
        .m_status  (itv_status),
        .m_rdata   (itv_rdata),
        .m_hit     (itv_hit),
        .m_tag     (itv_tag),
        .m_src     (itv_src),
        .status_o  (itv_status_o)
    );


    assign prdata =
        (reg_idx == R_CTRL)       ? ctrl :
        (reg_idx == R_PRP_ADDR_L) ? prp_addr[31:0] :
        (reg_idx == R_PRP_ADDR_H) ? prp_addr[63:32] :
        (reg_idx == R_PRP_LEN)    ? {{(APB_DATA_W-LEN_W){1'b0}}, prp_len} :
        (reg_idx == R_PRP_FLAGS)  ? {{(APB_DATA_W-FLAG_W){1'b0}}, prp_flags} :
        (reg_idx == R_DMA_BASE_L) ? dma_base[31:0] :
        (reg_idx == R_DMA_BASE_H) ? dma_base[63:32] :
        (reg_idx == R_ITV_KEY)    ? {16'h0, itv_key} :
        (reg_idx == R_ITV_OP)     ? {30'h0, itv_op} :
        (reg_idx == R_ITV_WD_L)   ? itv_wdata[31:0] :
        (reg_idx == R_ITV_WD_H)   ? itv_wdata[63:32] :
        (reg_idx == R_STATUS)     ? {8'h0, prp_cnt[7:0], dma_cnt[7:0], arb_cnt[7:0]} :
        (reg_idx == R_PRP_CNT)    ? prp_cnt :
        (reg_idx == R_DMA_CNT)    ? dma_cnt :
        (reg_idx == R_ARB_CNT)    ? arb_cnt :
        (reg_idx == R_ITV_RD_L)   ? itv_rd :
        (reg_idx == R_ITV_RD_H)   ? 32'h0 :
        (reg_idx == R_ITV_HIT)    ? {31'h0, itv_hit_ff} :
        (reg_idx == R_ITV_STS)    ? {30'h0, itv_status_ff} :
        (reg_idx == R_ERR)        ? err_ff :
        (paddr[9:8] == 2'b01)     ? desc_mem[paddr[7:4]][paddr[3:2]*32 +: 32] :
                                    32'h0;

endmodule
