`include "nvmc_dma_def.svh"

module nvmc_dma_cmpl_gen #(
  parameter RETN_TSEQW    = `D_NVMC_DMA_RETN_TSEQW,
  parameter CMPL_TSEQW    = `D_NVMC_DMA_CMPL_TSEQW,
  parameter BUSERR_TSEQW  = `D_NVMC_DMA_BUSERR_TSEQW,
  parameter INTIDW        = `D_NVMC_DMA_DESC_WBUS_INTIDW,
  parameter DATAW         = `D_NVMC_DMA_DESC_BUS_DW,
  parameter CMNCQ_IFOW    = `D_NVMC_DMA_CMNCQ_IFOW,
  parameter LOCCQ_IFOW    = `D_NVMC_DMA_LOCCQ_IFOW,
  parameter ERR_RPT2_IFOW = `D_NVMC_DMA_ERR_RPT2_IFOW,
  parameter FCH_IDW       = `D_NVMC_DMA_DESC_FCH_IDW,
  parameter CID_W         = `D_NVMC_DMA_CID_W,
  parameter CMD_NUM       = 4
)(
  output logic                     amst_wr_req, input amst_wr_ack,
  output logic [63:0]              amst_wr_addr, output logic [6:0] amst_wr_size,
  output logic [INTIDW-1:0]        amst_wr_intid, output logic amst_wr_wuser,
  output logic [DATAW-1:0]         amst_wr_data, output logic [DATAW/8-1:0] amst_wr_parity,
  input                            amst_wr_bvalid, input [INTIDW-1:0] amst_wr_bretid,
  input        [1:0]               amst_wr_bresp, output logic amst_wr_bready,
  output logic                     retn_tseq_full, input retn_tseq_push,
  input        [RETN_TSEQW-1:0]    retn_tseq_din,
  output logic                     cmpl_tseq_full, input cmpl_tseq_push,
  input        [CMPL_TSEQW-1:0]    cmpl_tseq_din,
  input                            nvmwr_flow_suspd, input nvmrd_flow_suspd,
  input                            dmacq_full, output logic dmacq_push,
  output logic [CMNCQ_IFOW-1:0]    dmacq_info,
  input        [2:0]               dmacq_rls_stat, input dmacq_rls_vld,
  output logic                     dmacq_rls_rdy,
  input                            hww_stat_full, output logic hww_stat_push,
  output logic [7:0]               hww_stat_cmd_id, output logic [31:0] hww_stat_push_data,
  input                            rpt_nvmwr_full, output logic rpt_nvmwr_push,
  output logic [ERR_RPT2_IFOW-1:0] rpt_nvmwr_status,
  output logic [CID_W-1:0]         rpt_nvmwr_dmacid,
  output logic [FCH_IDW-1:0]       rpt_nvmwr_fch_idx,
  input                            rpt_nvmrd_full, output logic rpt_nvmrd_push,
  output logic [ERR_RPT2_IFOW-1:0] rpt_nvmrd_status,
  output logic [CID_W-1:0]         rpt_nvmrd_dmacid,
  output logic [FCH_IDW-1:0]       rpt_nvmrd_fch_idx,
  input                            clk, input rst_n
);
  `define NVMC_DMA_DEF_STRUCT
`include "nvmc_dma_def.svh"
`undef NVMC_DMA_DEF_STRUCT

  localparam integer CG_DBN   = DATAW / 8;
  localparam integer CG_SELW  = $clog2(CMD_NUM);
  localparam integer CG_SHIFT = (CG_DBN / 32 > 1) ? (32 * 8) : 0;
  localparam [1:0]   CG_RDMA  = 2'h1;
  localparam [2:0]   CG_ST_IDLE   = 3'd5;
  localparam [2:0]   CG_ST_CFG    = 3'd2;
  localparam [2:0]   CG_ST_CQ     = 3'd7;
  localparam [2:0]   CG_ST_DESCR  = 3'd1;
  localparam [2:0]   CG_ST_REPORT = 3'd4;
  localparam [2:0]   CG_ST_SUSPD  = 3'd0;
  localparam [CMD_NUM-1:0] CG_CHK_RST = {{(CMD_NUM-1){1'b0}}, 1'b1};

  logic                 cg_chk_busy, cg_chk_free, cg_retn_start, cg_retn_done;
  logic                 cg_sel_en, cg_retn_vld;
  logic [CMD_NUM-1:0]   cg_head_vld, cg_chk_onehot, cg_head_set, cg_body_set;
  logic [CG_SELW-1:0]   cg_retn_sel;
  logic [CG_SELW:0]     cg_sel_q, cg_sel_nxt;
  retn_tseq_head_t      cg_retn_din_head, cg_slot_head [0:CMD_NUM-1];
  retn_tseq_body_t      cg_retn_din_body, cg_slot_body [0:CMD_NUM-1];
  cmpl_tseq_head_t      cg_cmpl_din_s, cg_cmpl_head, cg_cmpl_head_nxt;
  retn_tseq_head_t      cg_retn_head;
  retn_tseq_body_t      cg_retn_body;
  logic [2:0]           cg_st, cg_st_nxt, cg_suspd_then, cg_suspd_then_nxt;
  logic                 cg_cur_suspd, cg_cmpl_full_nxt, cg_ckov_pulse;
  logic                 cg_cq_push_req, cg_cq_push_req_nxt;
  logic                 cg_cq_rls_done, cg_cq_rls_done_nxt;
  logic                 cg_cq_rls_rdy, cg_cq_rls_rdy_nxt, cg_cq_rls_vld_d;
  logic                 cg_stat_req, cg_stat_req_nxt, cg_stat_to_hww, cg_stat_ack;
  logic                 cg_rpt_wr_req, cg_rpt_wr_req_nxt;
  logic                 cg_rpt_rd_req, cg_rpt_rd_req_nxt;
  logic                 cg_wbus_err;
  logic                 cg_fifo_full, cg_fifo_empty;
  cmpl_tseq_head_t      cg_fifo_dout;
  logic                 cg_cq_opr_rdma, cg_cq_port_id, cg_cq_adm;
  logic [6:0]           cg_cq_ctrl_id;
  logic [7:0]           cg_cq_phy_cqid, cg_cq_phy_sqid;
  logic [2:0]           cg_cq_sct;
  logic [7:0]           cg_cq_sc;
  logic [15:0]          cg_cq_nvme_cid, cg_cq_logi_sqid;
  logic [31:0]          cg_stat_dw1;
  logic [DATAW/8-1:0]   cg_parity_base;
  integer               cg_k;

  assign cg_retn_din_head = retn_tseq_din;
  assign cg_retn_din_body = retn_tseq_din;
  assign cg_cmpl_din_s    = cmpl_tseq_din;
  assign cg_chk_busy      = |(cg_head_vld & cg_chk_onehot);
  assign cg_chk_free      = ~cg_chk_busy;
  assign cg_retn_start    = retn_tseq_push & (cg_retn_din_head.seqt == `D_NVMC_DMA_COMNT_HEAD);
  assign {cg_retn_vld, cg_retn_sel} = cg_sel_q;
  assign cg_retn_head     = cg_slot_head[cg_retn_sel];
  assign cg_retn_body     = cg_slot_body[cg_retn_sel];
  assign cg_retn_done     = rpt_nvmwr_push | rpt_nvmrd_push;
  assign cg_cur_suspd     = (cg_cmpl_head.is_nvmrd & nvmrd_flow_suspd) |
                            (~cg_cmpl_head.is_nvmrd & nvmwr_flow_suspd);
  assign cg_stat_dw1      = {cg_cmpl_head.err_info, 2'h0, 5'h0, cg_retn_vld};
  assign cg_stat_ack      = (~cg_stat_to_hww & amst_wr_ack) |
                            (cg_stat_to_hww & ~hww_stat_full);
  assign cg_parity_base   = {{(CG_DBN-8){1'b0}},
                             ^cg_stat_dw1[31:24], ^cg_stat_dw1[23:16],
                             ^cg_stat_dw1[15:8],  ^cg_stat_dw1[7:0], 4'h0};

  always_comb begin
    amst_wr_bready     = 1'b0;
    cg_sel_en          = 1'b0;
    cg_st_nxt          = cg_st;
    cg_suspd_then_nxt  = cg_suspd_then;
    cg_cmpl_full_nxt   = 1'b1;
    cg_cmpl_head_nxt   = cg_cmpl_head;
    cg_cq_push_req_nxt = cg_cq_push_req;
    cg_cq_rls_done_nxt = cg_cq_rls_done;
    cg_cq_rls_rdy_nxt  = 1'b0;
    cg_stat_req_nxt    = 1'b0;
    cg_rpt_wr_req_nxt  = 1'b0;
    cg_rpt_rd_req_nxt  = 1'b0;
    case (cg_st)
      CG_ST_IDLE: begin
        if (cmpl_tseq_push) begin
          cg_st_nxt          = CG_ST_CFG;
          cg_cmpl_full_nxt   = 1'b1;
          cg_cmpl_head_nxt   = cg_cmpl_din_s;
          cg_sel_en          = 1'b1;
          cg_cq_push_req_nxt = 1'b0;
          cg_cq_rls_done_nxt = 1'b0;
          cg_cq_rls_rdy_nxt  = 1'b0;
        end else if (dmacq_rls_vld) begin
          cg_cmpl_full_nxt = 1'b1;
          if (cg_cq_rls_vld_d) begin
            cg_st_nxt          = CG_ST_CFG;
            cg_cmpl_head_nxt   = cg_fifo_dout;
            cg_cmpl_head_nxt.err_info.vld_chk_err       = |dmacq_rls_stat;
            cg_cmpl_head_nxt.err_info.discrd_for_reset  = |dmacq_rls_stat;
            cg_cmpl_head_nxt.err_info.sgl_dblk_len_err  = dmacq_rls_stat[2];
            cg_cmpl_head_nxt.err_info.sgl_dblk_granul_err = dmacq_rls_stat[1];
            cg_cmpl_head_nxt.err_info.sgl_type_err      = dmacq_rls_stat[0];
            cg_sel_en          = 1'b1;
            cg_cq_rls_done_nxt = 1'b1;
            cg_cq_rls_rdy_nxt  = 1'b1;
          end
        end else begin
          cg_cmpl_full_nxt = cg_fifo_full;
        end
      end
      CG_ST_CFG: begin
        if ((((~|cg_cmpl_head.err_info) && cg_retn_head.gen_succ_cmpl) ||
             (( |cg_cmpl_head.err_info) && cg_retn_head.gen_err_cmpl)) && !cg_cq_rls_done) begin
          cg_st_nxt         = cg_cur_suspd ? CG_ST_SUSPD : CG_ST_CQ;
          cg_suspd_then_nxt = cg_cur_suspd ? CG_ST_CQ : cg_suspd_then;
        end else if (cg_retn_head.descr_retn_en) begin
          cg_st_nxt             = cg_cur_suspd ? CG_ST_SUSPD : CG_ST_DESCR;
          cg_suspd_then_nxt     = cg_cur_suspd ? CG_ST_DESCR : cg_suspd_then;
          cg_stat_req_nxt       = cg_cur_suspd ? 1'b0 : 1'b1;
        end else begin
          cg_st_nxt         = cg_cur_suspd ? CG_ST_SUSPD : CG_ST_REPORT;
          cg_suspd_then_nxt = cg_cur_suspd ? CG_ST_REPORT : cg_suspd_then;
        end
      end
      CG_ST_CQ: begin
        if (dmacq_push) begin
          cg_st_nxt          = CG_ST_IDLE;
          cg_cq_push_req_nxt = 1'b0;
        end else begin
          cg_cq_push_req_nxt = 1'b1;
        end
      end
      CG_ST_DESCR: begin
        if (cg_stat_req && cg_stat_ack) begin
          cg_st_nxt       = CG_ST_REPORT;
          cg_stat_req_nxt = 1'b0;
        end else begin
          cg_stat_req_nxt = 1'b1;
        end
      end
      CG_ST_REPORT: begin
        amst_wr_bready = 1'b1;
        if (amst_wr_bvalid ||
            (~cg_retn_head.descr_retn_en || cg_retn_head.hww_en) ||
            (cg_rpt_wr_req || cg_rpt_rd_req)) begin
          if (rpt_nvmwr_push || rpt_nvmrd_push) begin
            cg_st_nxt         = CG_ST_IDLE;
            cg_rpt_wr_req_nxt = 1'b0;
            cg_rpt_rd_req_nxt = 1'b0;
          end else begin
            cg_rpt_wr_req_nxt = ~cg_retn_head.is_nvmrd;
            cg_rpt_rd_req_nxt =  cg_retn_head.is_nvmrd;
          end
        end
      end
      CG_ST_SUSPD: begin
        if (cg_cur_suspd) begin
          cg_st_nxt       = CG_ST_SUSPD;
          cg_stat_req_nxt = 1'b0;
        end else begin
          cg_st_nxt       = cg_suspd_then;
          cg_stat_req_nxt = (cg_suspd_then == CG_ST_DESCR) ? 1'b1 : 1'b0;
        end
      end
      default: cg_st_nxt = CG_ST_IDLE;
    endcase
    cg_sel_nxt = {(CG_SELW+1){1'b0}};
    if ((CMD_NUM == 2) || (CMD_NUM == 4) || (CMD_NUM == 8)) begin
      for (cg_k = CMD_NUM - 1; cg_k >= 0; cg_k = cg_k - 1) begin
        if (cg_cmpl_head_nxt.dmacid == cg_slot_body[cg_k].dmacid) begin
          cg_sel_nxt[CG_SELW]     = 1'b1;
          cg_sel_nxt[CG_SELW-1:0] = cg_k[CG_SELW-1:0];
        end
      end
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      cg_chk_onehot    <= CG_CHK_RST;
      retn_tseq_full   <= 1'b0;
      cg_st            <= CG_ST_IDLE;
      cg_suspd_then    <= CG_ST_IDLE;
      cmpl_tseq_full   <= 1'b0;
      cg_cmpl_head     <= {CMPL_TSEQW{1'b0}};
      cg_cq_push_req   <= 1'b0;
      cg_cq_rls_done   <= 1'b0;
      cg_cq_rls_rdy    <= 1'b0;
      cg_stat_req      <= 1'b0;
      cg_rpt_wr_req    <= 1'b0;
      cg_rpt_rd_req    <= 1'b0;
      cg_sel_q         <= {(CG_SELW+1){1'b0}};
      cg_ckov_pulse    <= 1'b0;
      cg_cq_opr_rdma   <= 1'b0;
      cg_cq_port_id    <= 1'b0;
      cg_cq_ctrl_id    <= 7'h0;
      cg_cq_phy_cqid   <= 8'h0;
      cg_cq_phy_sqid   <= 8'h0;
      cg_cq_sct        <= 3'h0;
      cg_cq_sc         <= 8'h0;
      cg_cq_nvme_cid   <= 16'h0;
      cg_cq_logi_sqid  <= 16'h0;
      cg_cq_adm        <= 1'b0;
      dmacq_push       <= 1'b0;
      cg_cq_rls_vld_d  <= 1'b0;
      cg_stat_to_hww   <= 1'b0;
      amst_wr_addr     <= 64'h0;
      amst_wr_data     <= {DATAW{1'b0}};
      amst_wr_parity   <= {CG_DBN{1'b0}};
      hww_stat_cmd_id  <= 8'h0;
      hww_stat_push_data <= 32'h0;
      cg_wbus_err      <= 1'b0;
    end else begin
      cg_ckov_pulse    <= cg_sel_en;
      cg_sel_q         <= cg_sel_en ? cg_sel_nxt : cg_sel_q;
      if ((~&cg_head_vld) & cg_chk_busy)
        cg_chk_onehot <= {cg_chk_onehot[CMD_NUM-2:0], cg_chk_onehot[CMD_NUM-1]};
      if ((&cg_head_vld) & (|cg_body_set))
        retn_tseq_full <= 1'b1;
      else if (cg_chk_free)
        retn_tseq_full <= 1'b0;
      cg_st          <= cg_st_nxt;
      cg_suspd_then  <= cg_suspd_then_nxt;
      cmpl_tseq_full <= cg_cmpl_full_nxt;
      cg_cmpl_head   <= cg_cmpl_head_nxt;
      cg_cq_push_req <= cg_cq_push_req_nxt;
      cg_cq_rls_done <= cg_cq_rls_done_nxt;
      cg_cq_rls_rdy  <= cg_cq_rls_rdy_nxt;
      cg_stat_req    <= cg_stat_req_nxt;
      cg_rpt_wr_req  <= cg_rpt_wr_req_nxt;
      cg_rpt_rd_req  <= cg_rpt_rd_req_nxt;
      dmacq_push     <= ~dmacq_push & ~(dmacq_full | cg_fifo_full) &
                        cg_cq_push_req & cg_retn_vld;
      if (~cg_fifo_empty)
        cg_cq_rls_vld_d <= dmacq_rls_vld;
      if (cg_ckov_pulse) begin
        cg_cq_opr_rdma  <= (cg_retn_head.opr_mode == CG_RDMA);
        cg_cq_port_id   <= cg_retn_head.port_id;
        cg_cq_ctrl_id   <= cg_retn_head.ctrl_id;
        cg_cq_phy_cqid  <= cg_retn_head.phy_cqid;
        cg_cq_phy_sqid  <= cg_retn_head.phy_sqid;
        cg_cq_sct       <= cg_cmpl_head.sct;
        cg_cq_sc        <= cg_cmpl_head.sc;
        cg_cq_nvme_cid  <= cg_retn_head.nvme_cid;
        cg_cq_logi_sqid <= cg_retn_head.logi_sqid;
        cg_cq_adm       <= ~(|cg_retn_head.logi_sqid);
        cg_stat_to_hww  <= cg_retn_head.hww_en;
        amst_wr_addr    <= {16'h0, cg_retn_body.descr_addr + 48'h4};
        amst_wr_data    <= { {(DATAW-64){1'b0}}, cg_stat_dw1, 32'h0 } <<
                           (cg_retn_body.descr_addr[5] ? CG_SHIFT : 0);
        amst_wr_parity  <= cg_parity_base <<
                           (cg_retn_body.descr_addr[5] ? (CG_SHIFT/8) : 0);
        hww_stat_cmd_id <= cg_retn_body.fch_idx[7:0];
        hww_stat_push_data <= cg_stat_dw1;
        cg_wbus_err     <= 1'b0;
      end else if (amst_wr_bvalid && (amst_wr_bresp != 2'h0)) begin
        cg_wbus_err <= 1'b1;
      end
    end
  end

  genvar gi;
  generate
    for (gi = 0; gi < CMD_NUM; gi = gi + 1) begin : CG_SLOT
      assign cg_head_set[gi] = ~cg_head_vld[gi] & cg_chk_onehot[gi] & cg_retn_start;
      assign cg_body_set[gi] = cg_head_vld[gi] & retn_tseq_push &
                               (cg_retn_din_body.seqt == `D_NVMC_DMA_RETNT_BODY) &
                               (cg_retn_din_body.dmacid == cg_slot_head[gi].dmacid);
      always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
          cg_head_vld[gi]  <= 1'b0;
          cg_slot_head[gi] <= {RETN_TSEQW{1'b0}};
          cg_slot_body[gi] <= {RETN_TSEQW{1'b0}};
        end else begin
          if (cg_head_set[gi]) begin
            cg_head_vld[gi]  <= 1'b1;
            cg_slot_head[gi] <= retn_tseq_din;
          end else if (cg_retn_done & cg_retn_vld & (cg_retn_sel == gi[CG_SELW-1:0])) begin
            cg_head_vld[gi] <= 1'b0;
          end
          if (cg_body_set[gi])
            cg_slot_body[gi] <= retn_tseq_din;
        end
      end
    end
  endgenerate

  nvmc_sync_fifo #(.WIDTH(CMPL_TSEQW), .DEPTH(8)) cg_otsd_q (
    .clk(clk), .rst_n(rst_n), .push(dmacq_push), .pop(cg_cq_rls_rdy), .flush(1'b0),
    .data_in(cg_cmpl_head), .data_out(cg_fifo_dout),
    .empty(cg_fifo_empty), .full(cg_fifo_full), .avail()
  );

  assign dmacq_rls_rdy     = cg_cq_rls_rdy;
  assign dmacq_info        = {cg_cq_port_id, cg_cq_ctrl_id, 3'h0, cg_cq_opr_rdma,
                              4'h0, 8'h0, cg_cq_phy_cqid, 8'h0, cg_cq_phy_sqid,
                              cg_cq_adm, 4'h0, cg_cq_sct, cg_cq_sc, cg_cq_nvme_cid,
                              cg_cq_logi_sqid, 32'h0, 32'h0};
  assign amst_wr_size      = 7'd4;
  assign amst_wr_intid     = {INTIDW{1'b0}};
  assign amst_wr_wuser     = 1'b0;
  assign amst_wr_req       = ~cg_stat_to_hww & cg_stat_req;
  assign hww_stat_push     = cg_stat_to_hww & cg_stat_req;
  assign rpt_nvmwr_dmacid  = cg_cmpl_head.dmacid;
  assign rpt_nvmrd_dmacid  = cg_cmpl_head.dmacid;
  assign rpt_nvmwr_fch_idx = cg_retn_body.fch_idx[FCH_IDW-1:0];
  assign rpt_nvmrd_fch_idx = cg_retn_body.fch_idx[FCH_IDW-1:0];
  assign rpt_nvmwr_status  = {cg_cmpl_head.err_info, cg_wbus_err, 1'b0};
  assign rpt_nvmrd_status  = {cg_cmpl_head.err_info, cg_wbus_err, 1'b0};
  assign rpt_nvmwr_push    = cg_rpt_wr_req & ~rpt_nvmwr_full;
  assign rpt_nvmrd_push    = cg_rpt_rd_req & ~rpt_nvmrd_full;
endmodule
