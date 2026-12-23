`include "nvmc_dma_def.svh"

module nvmc_dma_status_cmd #(
  parameter HPTRERR_IFOW = `D_NVMC_DMA_HPTRERR_IFOW,
  parameter PIERR_IFOW   = `D_NVMC_DMA_PIERR_IFOW,
  parameter CMPR_IFOW    = `D_NVMC_DMA_CMPR_IFOW,
  parameter START_TSEQW  = `D_NVMC_DMA_START_TSEQW,
  parameter CMPL_TSEQW   = `D_NVMC_DMA_CMPL_TSEQW,
  parameter CMPL_IMMED   = 1,
  parameter CID_W        = 12
)(
  input                           cmd_set_en,
  input        [START_TSEQW-1:0]  cmd_set_start_tseq,
  output logic                    cmd_get_vld,
  output logic [START_TSEQW-1:0]  cmd_get_start_tseq,
  input        [1:0]              start_onsite_push,
  input                           vckerr_info_push,
  input                           hrp_buserr_info_push,
  input                           hwp_buserr_info_push,
  input                           mrp_buserr_info_push,
  input                           mwp_buserr_info_push,
  input                           hrd_buserr_info_push,
  input                           mwd_buserr_info_push,
  input                           mrd_buserr_info_push,
  input                           hwd_buserr_info_push,
  input        [HPTRERR_IFOW-1:0] hrp_ptrerr_info_din,
  input                           hrp_ptrerr_info_push,
  input                           hrp_ptrdone_set,
  input        [HPTRERR_IFOW-1:0] hwp_ptrerr_info_din,
  input                           hwp_ptrerr_info_push,
  input                           hwp_ptrdone_set,
  input                           mrp_ptrerr_info_push,
  input                           mwp_ptrerr_info_push,
  input        [PIERR_IFOW-1:0]   h2m_pierr_info_din,
  input                           h2m_pierr_info_push,
  input        [PIERR_IFOW-1:0]   m2h_pierr_info_din,
  input                           m2h_pierr_info_push,
  input                           h2m_rsmecc_info_push,
  input                           h2m_wsmecc_info_push,
  input                           m2h_rsmecc_info_push,
  input                           m2h_wsmecc_info_push,
  input                           m2h_xsmecc_info_push,
  input                           mvh_sm0ecc_info_push,
  input                           mvh_sm1ecc_info_push,
  input        [CMPR_IFOW-1:0]    mvh_cmpr_info_din,
  input                           mvh_cmpr_info_push,
  input                           h2m_done_info_din,
  input                           h2m_done_info_push,
  input                           m2h_done_info_din,
  input                           m2h_done_info_push,
  input                           ccen_drop_info_push,
  input                           sq_delete_info_push,
  input                           pmr_health_err,
  input                           pmr_target_push,
  output logic [CID_W-1:0]        itrn_dtct_err_cid,
  output logic                    itrn_dtct_err_actv,
  input                           itrn_dtct_err_full,
  output logic                    itrn_dtct_err_push,
  output logic [CMPL_TSEQW-1:0]   extn_cmpl_tseq_din,
  output logic                    extn_cmpl_tseq_avail,
  input                           extn_cmpl_tseq_cnsum,
  output logic                    extn_cmpl_tseq_push,
  input                           clk,
  input                           rst_n
);

  localparam [1:0]  LDMA_MODE                   = 2'h2;
  localparam [7:0]  SC_DATA_TRANSFER_ERROR      = 8'h04;
  localparam [7:0]  SC_INVALID_FIELD            = 8'h02;
  localparam [7:0]  SC_INVALID_SGL_SEG          = 8'h0d;
  localparam [7:0]  SC_INVALID_SGL_DESC         = 8'h0e;
  localparam [7:0]  SC_DATA_SGL_LEN_INVALID     = 8'h0f;
  localparam [7:0]  SC_META_SGL_LEN_INVALID     = 8'h10;
  localparam [7:0]  SC_SGL_DESC_TYPE_INVALID    = 8'h11;
  localparam [7:0]  SC_INVALID_CMB              = 8'h12;
  localparam [7:0]  SC_PRP_OFFSET_INVALID       = 8'h13;
  localparam [7:0]  SC_SGL_GRANULARITY_INVALID  = 8'h1e;
  localparam [7:0]  SC_INVALID_PI               = 8'h81;
  localparam [7:0]  SC_E2E_GUARD                = 8'h82;
  localparam [7:0]  SC_E2E_APP_TAG              = 8'h83;
  localparam [7:0]  SC_E2E_REF_TAG              = 8'h84;
  localparam [7:0]  SC_E2E_STORAGE_TAG          = 8'h88;
  localparam integer DMA_CID_W                  = `D_NVMC_DMA_CID_W;

  logic                         cmd_capture;
  logic                         cmd_vld_nxt;
  logic [1:0]                   cmd_onsite_q;
  logic [1:0]                   cmd_onsite_nxt;
  logic                         cmd_hxp_ptrdone_q;
  logic                         cmd_hxp_ptrdone_nxt;
  logic [1:0]                   cmpr_done_q;
  logic [1:0]                   cmpr_done_nxt;
  logic                         lc_cmd_cmpr_quit;
  logic                         lc_itrn_err_ocurd;
  logic                         lc_itrn_err_raise;
  logic                         lc_itrn_err_ocurd_nxt;
  logic                         itrn_dtct_err_actv_nxt;
  logic                         lc_extn_cmpl_raise;
  logic                         lc_done_push_to_cmpl;
  logic [10:0]                  cq_sct_q;
  logic [10:0]                  cq_sct_nxt;
  logic [31:0]                  err_q;
  logic [31:0]                  err_set;
  logic [23:0]                  err_rpt;
  logic                         pmr_dte_final;
  logic [DMA_CID_W-1:0]         cmd_dmacid;
  logic [1:0]                   cmd_opr_mode;
  logic [2:0]                   cmpl_sct;
  logic [7:0]                   cmpl_sc;

  logic [HPTRERR_IFOW-1:0]      hrp_evt;
  logic [HPTRERR_IFOW-1:0]      hwp_evt;
  logic [HPTRERR_IFOW-1:0]      ptr_evt;
  logic [PIERR_IFOW-1:0]        h2m_evt;
  logic [PIERR_IFOW-1:0]        m2h_evt;
  logic [PIERR_IFOW-1:0]        pi_evt;
  logic                         unused_nvmc_ok;

  assign cmd_capture = (~cmd_get_vld) & cmd_set_en;

  assign hrp_evt = hrp_ptrerr_info_push ? hrp_ptrerr_info_din : {HPTRERR_IFOW{1'b0}};
  assign hwp_evt = hwp_ptrerr_info_push ? hwp_ptrerr_info_din : {HPTRERR_IFOW{1'b0}};
  assign ptr_evt = hrp_evt | hwp_evt;
  assign h2m_evt = h2m_pierr_info_push ? h2m_pierr_info_din : {PIERR_IFOW{1'b0}};
  assign m2h_evt = m2h_pierr_info_push ? m2h_pierr_info_din : {PIERR_IFOW{1'b0}};
  assign pi_evt  = h2m_evt | m2h_evt;
  assign unused_nvmc_ok = &{1'b0, h2m_wsmecc_info_push, m2h_wsmecc_info_push, ptr_evt[19], pi_evt[15:0]};

  assign cmd_dmacid   = cmd_get_start_tseq[DMA_CID_W-1:0];
  assign cmd_opr_mode = cmd_get_start_tseq[DMA_CID_W+1:DMA_CID_W];


  assign cmd_vld_nxt = cmd_capture | (cmd_get_vld & ~extn_cmpl_tseq_push);
  assign cmd_onsite_nxt = cmd_capture ? 2'b00 :
                          (cmd_onsite_q | ({2{cmd_get_vld}} & start_onsite_push));
  assign cmd_hxp_ptrdone_nxt = cmd_capture ?
      (cmd_set_start_tseq[DMA_CID_W+1:DMA_CID_W] == LDMA_MODE) :
      (cmd_hxp_ptrdone_q | hrp_ptrdone_set | hwp_ptrdone_set | vckerr_info_push);
  assign cmpr_done_nxt = cmd_capture ? 2'b00 :
      (cmpr_done_q | ({2{mvh_cmpr_info_push}} & mvh_cmpr_info_din[1:0]));
  assign lc_cmd_cmpr_quit = mvh_cmpr_info_push
      & (mvh_cmpr_info_din[0] | cmpr_done_q[0])
      & (mvh_cmpr_info_din[1] | cmpr_done_q[1]);

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      cmd_get_vld <= 1'b0;
      cmd_get_start_tseq <= {START_TSEQW{1'b0}};
      cmd_onsite_q <= 2'b00;
      cmd_hxp_ptrdone_q <= 1'b0;
      cmpr_done_q <= 2'b00;
    end else begin
      cmd_get_vld <= cmd_vld_nxt;
      if (cmd_capture) cmd_get_start_tseq <= cmd_set_start_tseq;
      cmd_onsite_q <= cmd_onsite_nxt;
      cmd_hxp_ptrdone_q <= cmd_hxp_ptrdone_nxt;
      cmpr_done_q <= cmpr_done_nxt;
    end
  end


  assign err_set = {
    pmr_health_err,
    pmr_target_push,
    cmd_get_vld & (ccen_drop_info_push | sq_delete_info_push),
    mvh_cmpr_info_push & mvh_cmpr_info_din[2],
    m2h_xsmecc_info_push,
    m2h_rsmecc_info_push | mvh_sm0ecc_info_push |
        (h2m_rsmecc_info_push & (cmd_opr_mode == LDMA_MODE)),
    m2h_rsmecc_info_push,
    h2m_rsmecc_info_push | mvh_sm1ecc_info_push,
    h2m_rsmecc_info_push & (cmd_opr_mode != LDMA_MODE),
    cmd_get_vld & hwd_buserr_info_push,
    cmd_get_vld & (hrp_buserr_info_push | hwp_buserr_info_push | hrd_buserr_info_push),
    cmd_get_vld & mwd_buserr_info_push,
    cmd_get_vld & (mrp_buserr_info_push | mwp_buserr_info_push | mrd_buserr_info_push),
    cmd_get_vld & ptr_evt[10],
    cmd_get_vld & ptr_evt[14],
    cmd_get_vld & (ptr_evt[13] | ptr_evt[17] | ptr_evt[18]),
    cmd_get_vld & (ptr_evt[11] | ptr_evt[12]),
    cmd_get_vld & (ptr_evt[15] | ptr_evt[16]),
    cmd_get_vld & ptr_evt[1],
    cmd_get_vld & ptr_evt[5],
    cmd_get_vld & (ptr_evt[4] | ptr_evt[8] | ptr_evt[9]),
    cmd_get_vld & (ptr_evt[2] | ptr_evt[3]),
    cmd_get_vld & (ptr_evt[6] | ptr_evt[7]),
    cmd_get_vld & (ptr_evt[0] | mrp_ptrerr_info_push | mwp_ptrerr_info_push),
    cmd_get_vld & pi_evt[16],
    cmd_get_vld & pi_evt[17],
    cmd_get_vld & pi_evt[18],
    cmd_get_vld & pi_evt[19],
    cmd_get_vld & pi_evt[20],
    cmd_get_vld & (|ptr_evt[24:20]),
    cmd_get_vld & (mrp_ptrerr_info_push | mwp_ptrerr_info_push),
    cmd_get_vld & vckerr_info_push
  };

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n)
      err_q <= 32'b0;
    else
      err_q <= extn_cmpl_tseq_push ? 32'b0 : (err_q | err_set);
  end

  assign err_rpt = {
    err_q[0] | err_q[1],
    err_q[2],
    err_q[3],
    err_q[4],
    err_q[5],
    err_q[6],
    err_q[7],
    err_q[8],
    err_q[14],
    err_q[15],
    err_q[16],
    err_q[17],
    err_q[18],
    err_q[9],
    err_q[10],
    err_q[11],
    err_q[12],
    err_q[13],
    err_q[20] | err_q[24],
    err_q[19] | err_q[25],
    err_q[22] | err_q[26] | err_q[27],
    err_q[21] | err_q[23],
    err_q[28],
    err_q[29]
  };


  always_comb begin
    cq_sct_nxt = cq_sct_q;
    if (!cmd_get_vld) begin
      cq_sct_nxt = 11'h000;
    end else if (hrp_buserr_info_push | hrd_buserr_info_push |
                 hwp_buserr_info_push | hwd_buserr_info_push) begin
      cq_sct_nxt = {3'h0, SC_DATA_TRANSFER_ERROR};
    end else if (ptr_evt[2]) begin
      cq_sct_nxt = {3'h0, SC_INVALID_FIELD};
    end else if (ptr_evt[6] | ptr_evt[3] | ptr_evt[2]) begin
      cq_sct_nxt = {3'h0, SC_INVALID_SGL_SEG};
    end else if (ptr_evt[7]) begin
      cq_sct_nxt = {3'h0, SC_INVALID_SGL_DESC};
    end else if (ptr_evt[8] | ptr_evt[9]) begin
      cq_sct_nxt = {3'h0, SC_DATA_SGL_LEN_INVALID};
    end else if (ptr_evt[17] | ptr_evt[18]) begin
      cq_sct_nxt = {3'h0, SC_META_SGL_LEN_INVALID};
    end else if (ptr_evt[1]) begin
      cq_sct_nxt = {3'h0, SC_SGL_DESC_TYPE_INVALID};
    end else if (|ptr_evt[24:20]) begin
      cq_sct_nxt = {3'h0, SC_INVALID_CMB};
    end else if (ptr_evt[0]) begin
      cq_sct_nxt = {3'h0, SC_PRP_OFFSET_INVALID};
    end else if (ptr_evt[5]) begin
      cq_sct_nxt = {3'h0, SC_SGL_GRANULARITY_INVALID};
    end else if (pi_evt[20]) begin
      cq_sct_nxt = {3'h1, SC_INVALID_PI};
    end else if (pi_evt[16]) begin
      cq_sct_nxt = {3'h2, SC_E2E_GUARD};
    end else if (pi_evt[17]) begin
      cq_sct_nxt = {3'h2, SC_E2E_APP_TAG};
    end else if (pi_evt[18]) begin
      cq_sct_nxt = {3'h2, SC_E2E_REF_TAG};
    end else if (pi_evt[19]) begin
      cq_sct_nxt = {3'h2, SC_E2E_STORAGE_TAG};
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n)
      cq_sct_q <= 11'h000;
    else
      cq_sct_q <= cq_sct_nxt;
  end

  assign pmr_dte_final = (err_q[30] | pmr_target_push)
      & (pmr_health_err | err_q[31])
      & ~(|err_rpt)
      & (cq_sct_q == 11'h000);

  assign lc_itrn_err_raise = ~lc_itrn_err_ocurd & (|err_rpt) & (~err_q[0])
      & cmd_get_vld & (&cmd_onsite_q);
  assign itrn_dtct_err_push = ~itrn_dtct_err_full & itrn_dtct_err_actv;
  assign itrn_dtct_err_cid = cmd_dmacid[CID_W-1:0];
  assign lc_itrn_err_ocurd_nxt = (~cmd_set_en) & (lc_itrn_err_ocurd | lc_itrn_err_raise);
  assign itrn_dtct_err_actv_nxt = lc_itrn_err_raise
      | (itrn_dtct_err_actv & ~itrn_dtct_err_push);

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      lc_itrn_err_ocurd <= 1'b0;
      itrn_dtct_err_actv <= 1'b0;
    end else begin
      lc_itrn_err_ocurd <= lc_itrn_err_ocurd_nxt;
      itrn_dtct_err_actv <= itrn_dtct_err_actv_nxt;
    end
  end

  generate
    if (CMPL_IMMED[0]) begin : gen_cmpl_immediate
      assign lc_extn_cmpl_raise = (~extn_cmpl_tseq_avail) & cmd_get_vld
          & cmd_hxp_ptrdone_q
          & ((|err_rpt) | lc_done_push_to_cmpl | pmr_dte_final);

      always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
          lc_done_push_to_cmpl <= 1'b0;
        else if (extn_cmpl_tseq_push)
          lc_done_push_to_cmpl <= 1'b0;
        else if (cmd_get_vld & (
            (lc_cmd_cmpr_quit & ~mvh_cmpr_info_din[2])
          | (h2m_done_info_push & ~h2m_done_info_din)
          | (m2h_done_info_push & ~m2h_done_info_din)))
          lc_done_push_to_cmpl <= 1'b1;
      end
    end else begin : gen_cmpl_stable
      assign lc_extn_cmpl_raise = (~extn_cmpl_tseq_avail) & cmd_get_vld
          & cmd_hxp_ptrdone_q
          & (lc_done_push_to_cmpl | pmr_dte_final);

      always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n)
          lc_done_push_to_cmpl <= 1'b0;
        else if (cmd_get_vld)
          lc_done_push_to_cmpl <= (~extn_cmpl_tseq_avail) & (
              (lc_cmd_cmpr_quit & ~mvh_cmpr_info_din[2])
            | h2m_done_info_push
            | m2h_done_info_push
            | vckerr_info_push);
      end
    end
  endgenerate

  assign extn_cmpl_tseq_push = extn_cmpl_tseq_avail & extn_cmpl_tseq_cnsum;
  assign cmpl_sct = pmr_dte_final ? 3'h0 : cq_sct_q[10:8];
  assign cmpl_sc  = pmr_dte_final ? SC_DATA_TRANSFER_ERROR : cq_sct_q[7:0];
  assign extn_cmpl_tseq_din = {
    err_rpt,
    cmd_opr_mode,
    cmd_dmacid[DMA_CID_W-1],
    cmpl_sct,
    cmpl_sc,
    cmd_dmacid
  };

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n)
      extn_cmpl_tseq_avail <= 1'b0;
    else
      extn_cmpl_tseq_avail <= lc_extn_cmpl_raise
          | (extn_cmpl_tseq_avail & ~extn_cmpl_tseq_push);
  end

endmodule
