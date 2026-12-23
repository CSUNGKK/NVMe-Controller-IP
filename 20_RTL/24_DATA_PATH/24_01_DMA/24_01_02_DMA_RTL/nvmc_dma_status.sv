`include "nvmc_dma_def.svh"

module nvmc_dma_status #(
  parameter START_TSEQW   = `D_NVMC_DMA_START_TSEQW,
  parameter VCKERR_TSEQW  = `D_NVMC_DMA_VCKERR_TSEQW,
  parameter BUSERR_TSEQW  = `D_NVMC_DMA_BUSERR_TSEQW,
  parameter PIERR_TSEQW   = `D_NVMC_DMA_PIERR_TSEQW,
  parameter HPTRERR_TSEQW = `D_NVMC_DMA_HPTRERR_TSEQW,
  parameter MPTRERR_TSEQW = `D_NVMC_DMA_MPTRERR_TSEQW,
  parameter CMPR_TSEQW    = `D_NVMC_DMA_CMPR_TSEQW,
  parameter DONE_TSEQW    = `D_NVMC_DMA_DONE_TSEQW,
  parameter CMPL_TSEQW    = `D_NVMC_DMA_CMPL_TSEQW,
  parameter ERR_RPT2_IFOW = `D_NVMC_DMA_ERR_RPT2_IFOW,
  parameter ABDN_TSEQW    = `D_NVMC_DMA_ABDN_TSEQW,
  parameter WDUP_TSEQW    = `D_NVMC_DMA_WDUP_TSEQW,
  parameter DESC_SRC_NUM  = `D_NVMC_DMA_DESC_SRC_NUM,
  parameter DESC_FCH_IDW  = `D_NVMC_DMA_DESC_FCH_IDW,
  parameter FSRC_W        = `D_NVMC_DMA_DESC_SRC_NUM_LOG2,
  parameter CTRL_NUM      = (2**`D_NVMC_DMA_MAX_CTRL_NUM_LOG2),
  parameter SQ_NUM        = (2**`D_NVMC_DMA_MAX_SQ_NUM_LOG2),
  parameter CID_W         = `D_NVMC_DMA_CID_W,
  parameter CMD_NUM       = 8
)(
  output logic                     start_tseq_full,
  input                            start_tseq_push,
  input        [START_TSEQW-1:0]   start_tseq_din,
  input        [CID_W-1:0]         start_onsite_cid[1:0],
  input        [1:0]               start_onsite_push,
  output logic                     start_ldma_busy,
  output logic                     start_wcdma_busy,

  output logic                     vckerr_tseq_full,
  input                            vckerr_tseq_push,
  input        [VCKERR_TSEQW-1:0]  vckerr_tseq_din,

  output logic                     mrs_buserr_tseq_full,
  input                            mrs_buserr_tseq_push,
  input        [BUSERR_TSEQW-1:0]  mrs_buserr_tseq_din,
  input        [DESC_FCH_IDW-1:0]  mrs_buserr_fch_idx,
  output logic                     hrp_buserr_tseq_full,
  input                            hrp_buserr_tseq_push,
  input        [BUSERR_TSEQW-1:0]  hrp_buserr_tseq_din,
  output logic                     hwp_buserr_tseq_full,
  input                            hwp_buserr_tseq_push,
  input        [BUSERR_TSEQW-1:0]  hwp_buserr_tseq_din,
  output logic                     mrp_buserr_tseq_full,
  input                            mrp_buserr_tseq_push,
  input        [BUSERR_TSEQW-1:0]  mrp_buserr_tseq_din,
  output logic                     mwp_buserr_tseq_full,
  input                            mwp_buserr_tseq_push,
  input        [BUSERR_TSEQW-1:0]  mwp_buserr_tseq_din,
  output logic                     hrd_buserr_tseq_full,
  input                            hrd_buserr_tseq_push,
  input        [BUSERR_TSEQW-1:0]  hrd_buserr_tseq_din,
  output logic                     mwd_buserr_tseq_full,
  input                            mwd_buserr_tseq_push,
  input        [BUSERR_TSEQW-1:0]  mwd_buserr_tseq_din,
  output logic                     mrd_buserr_tseq_full,
  input                            mrd_buserr_tseq_push,
  input        [BUSERR_TSEQW-1:0]  mrd_buserr_tseq_din,
  output logic                     hwd_buserr_tseq_full,
  input                            hwd_buserr_tseq_push,
  input        [BUSERR_TSEQW-1:0]  hwd_buserr_tseq_din,
  output logic                     hrp_ptrerr_tseq_full,
  input                            hrp_ptrerr_tseq_push,
  input        [HPTRERR_TSEQW-1:0] hrp_ptrerr_tseq_din,
  input                            hrp_ptrdone_set,
  input        [CID_W-1:0]         hrp_ptrdone_dmacid,
  output logic                     hwp_ptrerr_tseq_full,
  input                            hwp_ptrerr_tseq_push,
  input        [HPTRERR_TSEQW-1:0] hwp_ptrerr_tseq_din,
  input                            hwp_ptrdone_set,
  input        [CID_W-1:0]         hwp_ptrdone_dmacid,
  output logic                     mrp_ptrerr_tseq_full,
  input                            mrp_ptrerr_tseq_push,
  input        [MPTRERR_TSEQW-1:0] mrp_ptrerr_tseq_din,
  output logic                     mwp_ptrerr_tseq_full,
  input                            mwp_ptrerr_tseq_push,
  input        [MPTRERR_TSEQW-1:0] mwp_ptrerr_tseq_din,
  output logic                     h2m_pierr_tseq_full,
  input                            h2m_pierr_tseq_push,
  input        [PIERR_TSEQW-1:0]   h2m_pierr_tseq_din,
  output logic                     m2h_pierr_tseq_full,
  input                            m2h_pierr_tseq_push,
  input        [PIERR_TSEQW-1:0]   m2h_pierr_tseq_din,
  input        [CID_W-1:0]         h2m_rsmecc_tseq_din,
  input                            h2m_rsmecc_tseq_push,
  input        [CID_W-1:0]         h2m_wsmecc_tseq_din,
  input                            h2m_wsmecc_tseq_push,
  input        [CID_W-1:0]         m2h_rsmecc_tseq_din,
  input                            m2h_rsmecc_tseq_push,
  input        [CID_W-1:0]         m2h_wsmecc_tseq_din,
  input                            m2h_wsmecc_tseq_push,
  input        [CID_W-1:0]         m2h_xsmecc_tseq_din,
  input                            m2h_xsmecc_tseq_push,
  input        [CID_W-1:0]         mvh_sm0ecc_tseq_din,
  input                            mvh_sm0ecc_tseq_push,
  input        [CID_W-1:0]         mvh_sm1ecc_tseq_din,
  input                            mvh_sm1ecc_tseq_push,
  output logic                     mvh_cmpr_tseq_full,
  input                            mvh_cmpr_tseq_push,
  input        [CMPR_TSEQW-1:0]    mvh_cmpr_tseq_din,
  output logic                     h2m_done_tseq_full,
  input                            h2m_done_tseq_push,
  input        [DONE_TSEQW-1:0]    h2m_done_tseq_din,
  output logic                     m2h_done_tseq_full,
  input                            m2h_done_tseq_push,
  input        [DONE_TSEQW-1:0]    m2h_done_tseq_din,
  input  logic [CTRL_NUM-1:0]      csr_ctrlx_cc_en,
  input  logic [CTRL_NUM-1:0]      csr_ctrlx_pmr_health_err,
  input  logic [CTRL_NUM-1:0]      hwp_pmr_target_push,
  input  logic [SQ_NUM-1:0]        csr_nvme_sqx_en,

  input                            cmpl_tseq_full,
  output logic                     cmpl_tseq_push,
  output logic [CMPL_TSEQW-1:0]    cmpl_tseq_din,

  output logic                     nvmwr_err_ocurd,
  output logic [FSRC_W:0]          nvmwr_err_efsrc,
  output logic                     nvmrd_err_ocurd,
  output logic [FSRC_W:0]          nvmrd_err_efsrc,
  input                            hrp_abdn_tseq_full,
  output logic                     hrp_abdn_tseq_push,
  output logic [ABDN_TSEQW-1:0]    hrp_abdn_tseq_din,
  input                            hwp_abdn_tseq_full,
  output logic                     hwp_abdn_tseq_push,
  output logic [ABDN_TSEQW-1:0]    hwp_abdn_tseq_din,
  input                            mrp_abdn_tseq_full,
  output logic                     mrp_abdn_tseq_push,
  output logic [ABDN_TSEQW-1:0]    mrp_abdn_tseq_din,
  input                            mwp_abdn_tseq_full,
  output logic                     mwp_abdn_tseq_push,
  output logic [ABDN_TSEQW-1:0]    mwp_abdn_tseq_din,
  input                            hrd_abdn_tseq_full,
  output logic                     hrd_abdn_tseq_push,
  output logic [ABDN_TSEQW-1:0]    hrd_abdn_tseq_din,
  input                            h2m_abdn_tseq_full,
  output logic                     h2m_abdn_tseq_push,
  output logic [ABDN_TSEQW-1:0]    h2m_abdn_tseq_din,
  input                            mwd_abdn_tseq_full,
  output logic                     mwd_abdn_tseq_push,
  output logic [ABDN_TSEQW-1:0]    mwd_abdn_tseq_din,
  input                            mrd_abdn_tseq_full,
  output logic                     mrd_abdn_tseq_push,
  output logic [ABDN_TSEQW-1:0]    mrd_abdn_tseq_din,
  input                            m2h_abdn_tseq_full,
  output logic                     m2h_abdn_tseq_push,
  output logic [ABDN_TSEQW-1:0]    m2h_abdn_tseq_din,
  input                            hwd_abdn_tseq_full,
  output logic                     hwd_abdn_tseq_push,
  output logic [ABDN_TSEQW-1:0]    hwd_abdn_tseq_din,
  input                            mvh_abdn_tseq_full,
  output logic                     mvh_abdn_tseq_push,
  output logic [ABDN_TSEQW-1:0]    mvh_abdn_tseq_din,
  input                            hrp_wdup_tseq_full,
  output logic                     hrp_wdup_tseq_push,
  output logic [WDUP_TSEQW-1:0]    hrp_wdup_tseq_din,
  input                            hwp_wdup_tseq_full,
  output logic                     hwp_wdup_tseq_push,
  output logic [WDUP_TSEQW-1:0]    hwp_wdup_tseq_din,
  input                            mrp_wdup_tseq_full,
  output logic                     mrp_wdup_tseq_push,
  output logic [WDUP_TSEQW-1:0]    mrp_wdup_tseq_din,
  input                            mwp_wdup_tseq_full,
  output logic                     mwp_wdup_tseq_push,
  output logic [WDUP_TSEQW-1:0]    mwp_wdup_tseq_din,

  output logic                     cmpl_rpt_nvmwr_full,
  input                            cmpl_rpt_nvmwr_push,
  input        [ERR_RPT2_IFOW-1:0] cmpl_rpt_nvmwr_status,
  input        [CID_W-1:0]         cmpl_rpt_nvmwr_dmacid,
  input        [DESC_FCH_IDW-1:0]  cmpl_rpt_nvmwr_fch_idx,
  output logic                     cmpl_rpt_nvmrd_full,
  input                            cmpl_rpt_nvmrd_push,
  input        [ERR_RPT2_IFOW-1:0] cmpl_rpt_nvmrd_status,
  input        [CID_W-1:0]         cmpl_rpt_nvmrd_dmacid,
  input        [DESC_FCH_IDW-1:0]  cmpl_rpt_nvmrd_fch_idx,
  output logic [DESC_SRC_NUM-1:0]  csr_rpt_nvmwrx_valid,
  output logic [DESC_SRC_NUM-1:0]  csr_rpt_nvmwrx_more,
  output logic [ERR_RPT2_IFOW-1:0] csr_rpt_nvmwrx_status[DESC_SRC_NUM-1:0],
  output logic [DESC_FCH_IDW-1:0]  csr_rpt_nvmwrx_dmacid[DESC_SRC_NUM-1:0],
  input        [DESC_SRC_NUM-1:0]  csr_rpt_nvmwrx_ready,
  input        [DESC_SRC_NUM-1:0]  csr_rpt_nvmwrx_clear,
  output logic [DESC_SRC_NUM-1:0]  csr_rpt_nvmwrx_busy,
  output logic [DESC_SRC_NUM-1:0]  csr_rpt_nvmrdx_valid,
  output logic [DESC_SRC_NUM-1:0]  csr_rpt_nvmrdx_more,
  output logic [ERR_RPT2_IFOW-1:0] csr_rpt_nvmrdx_status[DESC_SRC_NUM-1:0],
  output logic [DESC_FCH_IDW-1:0]  csr_rpt_nvmrdx_dmacid[DESC_SRC_NUM-1:0],
  input        [DESC_SRC_NUM-1:0]  csr_rpt_nvmrdx_ready,
  input        [DESC_SRC_NUM-1:0]  csr_rpt_nvmrdx_clear,
  output logic [DESC_SRC_NUM-1:0]  csr_rpt_nvmrdx_busy,
  output logic                     csr_rpt_nvmhww_busy,

  input                            clk,
  input                            rst_n
);
  `define NVMC_DMA_DEF_STRUCT
`include "nvmc_dma_def.svh"
`undef NVMC_DMA_DEF_STRUCT
  localparam CMD_NUM_W         = $clog2(CMD_NUM);
  localparam CTRL_NUM_W        = $clog2(CTRL_NUM);
  localparam SQ_NUM_W          = $clog2(SQ_NUM);
  localparam FULLWIDTH_CMD_NUM = (2**CMD_NUM_W);
  localparam VCKERR_IFOW       = `D_NVMC_DMA_VCKERR_IFOW;
  localparam BUSERR_IFOW       = `D_NVMC_DMA_BUSERR_IFOW;
  localparam HPTRERR_IFOW      = `D_NVMC_DMA_HPTRERR_IFOW;
  localparam MPTRERR_IFOW      = `D_NVMC_DMA_MPTRERR_IFOW;
  localparam PIERR_IFOW        = `D_NVMC_DMA_PIERR_IFOW;
  localparam ERR_RPT1_IFOW     = `D_NVMC_DMA_ERR_RPT1_IFOW;
  localparam CMPR_IFOW         = `D_NVMC_DMA_CMPR_IFOW;

  localparam RPT_FIFO_W        = ERR_RPT2_IFOW+CID_W;
  typedef struct packed {
    err_rpt2_info_t   err_info;
    dmacid_t          dmacid;
  } rpt_fifo_data_t;

  dmacid_t                  start_dmacid;
  start_tseq_head_t         start_tseq_din_s      ;
  vckerr_tseq_t             vckerr_tseq_din_s     ;
  dmacid_t                  mrs_buserr_tseq_dmacid;
  buserr_tseq_t             mrs_buserr_tseq_din_s ;
  buserr_tseq_t             hrp_buserr_tseq_din_s ;
  buserr_tseq_t             hwp_buserr_tseq_din_s ;
  buserr_tseq_t             mrp_buserr_tseq_din_s ;
  buserr_tseq_t             mwp_buserr_tseq_din_s ;
  buserr_tseq_t             hrd_buserr_tseq_din_s ;
  buserr_tseq_t             mwd_buserr_tseq_din_s ;
  buserr_tseq_t             mrd_buserr_tseq_din_s ;
  buserr_tseq_t             hwd_buserr_tseq_din_s ;
  hptrerr_tseq_t            hrp_ptrerr_tseq_din_s ;
  hptrerr_tseq_t            hwp_ptrerr_tseq_din_s ;
  mptrerr_tseq_t            mrp_ptrerr_tseq_din_s ;
  mptrerr_tseq_t            mwp_ptrerr_tseq_din_s ;
  pierr_tseq_t              h2m_pierr_tseq_din_s  ;
  pierr_tseq_t              m2h_pierr_tseq_din_s  ;
  cmpr_tseq_head_t          mvh_cmpr_tseq_din_s   ;
  done_tseq_head_t          h2m_done_tseq_din_s   ;
  done_tseq_head_t          m2h_done_tseq_din_s   ;
  dmacid_t                  mvh_cmpr_dmacid_s     ;
  dmacid_t                  h2m_done_dmacid_s     ;
  dmacid_t                  m2h_done_dmacid_s     ;
  dmacid_t                  vckerr_dmacid_s       ;
  dmacid_t                  cmpl_rpt_nvmwr_dmacid_s;
  dmacid_t                  cmpl_rpt_nvmrd_dmacid_s;
  logic [CTRL_NUM-1:0]          ctrlx_cc_en_d;
  logic [SQ_NUM-1:0]            nvme_sqx_en_d;

  logic [CMD_NUM-1:0]           cmd_slot_busy;
  logic [CMD_NUM-1:0]           cmd_slot_push_cgen;
  logic [CMD_NUM-1:0]           cmd_slot_chk_1hot;
  logic                         cmd_slot_chk_busy;
  logic [CMD_NUM_W-1:0]         cmd_ldma_cnt;
  logic                         cmd_ldma_add;
  logic                         cmd_ldma_minus;
  logic [CMD_NUM_W-1:0]         cmd_wcdma_cnt;
  logic                         cmd_wcdma_add;
  logic                         cmd_wcdma_minus;
  genvar ci;
  start_tseq_head_t     cmd_set_start_tseq_va [CMD_NUM-1:0];
  start_tseq_head_t     cmd_get_start_tseq_va [CMD_NUM-1:0];
  logic [CID_W+1:0]             cur_ongo_dmacid_va[CMD_NUM-1:0];
  logic [CMD_NUM-1:0]           cmd_get_vld_va;
  logic [CMD_NUM-1:0]           cmd_set_en_nxt_va;
  logic [CMD_NUM-1:0]           cmd_set_en_va;
  dmacid_t              lc_vckerr_dmacid  ;
  logic                         lc_vckerr_set;

  logic [CMD_NUM-1:0]           itrn_dtct_err_actv_va;
  logic [CMD_NUM-1:0]           itrn_dtct_err_actv_d_va;
  logic [CMD_NUM-1:0]           itrn_dtct_err_full_va;
  logic [CMD_NUM-1:0]           itrn_dtct_err_push_va;
  logic [CID_W-1:0]             itrn_dtct_err_cid_va[CMD_NUM-1:0];
  logic                         dtct_err_dispose_nxt;
  logic                         dtct_err_dispose;
  logic [CID_W-1:0]             dtct_err_dmacid;
  logic [1:0]                   dtct_err_opr_mode;
  logic [CMD_NUM-1:0]           dtct_err_arb_req;
  logic [CMD_NUM-1:0]           dtct_err_arb_ack;
  logic [CMD_NUM_W-1:0]         dtct_err_arb_sel;
  logic [FULLWIDTH_CMD_NUM-1:0] fulw_dtct_err_arb_req;
  logic [FULLWIDTH_CMD_NUM-1:0] fulw_dtct_err_arb_ack;

  logic [CMD_NUM-1:0]           extn_cmpl_tseq_avail_va;
  logic [CMD_NUM-1:0]           extn_cmpl_tseq_cnsum_va;
  logic [CMD_NUM-1:0]           extn_cmpl_tseq_push_va;
  cmpl_tseq_head_t      extn_cmpl_tseq_din_va [CMD_NUM-1:0];
  logic [CMD_NUM-1:0]           cmpl_push_arb_req;
  logic [CMD_NUM-1:0]           cmpl_push_arb_ack;
  logic [CMD_NUM_W-1:0]         cmpl_push_arb_sel;
  logic                         cmpl_tseq_push_nxt;
  cmpl_tseq_head_t      cmpl_tseq_din_s;
  dmacid_t              cmpl_tseq_dmacid;
  logic [FULLWIDTH_CMD_NUM-1:0] fulw_cmpl_push_arb_req;
  logic [FULLWIDTH_CMD_NUM-1:0] fulw_cmpl_push_arb_ack;

  logic [CMD_NUM-1:0]           vckerr_info_push_va;
  logic [CMD_NUM-1:0]           start_onsite_push_va[1:0];
  logic [CMD_NUM-1:0]           hrp_buserr_info_push_va;
  logic [CMD_NUM-1:0]           hwp_buserr_info_push_va;
  logic [CMD_NUM-1:0]           mrp_buserr_info_push_va;
  logic [CMD_NUM-1:0]           mwp_buserr_info_push_va;
  logic [CMD_NUM-1:0]           hrd_buserr_info_push_va;
  logic [CMD_NUM-1:0]           mwd_buserr_info_push_va;
  logic [CMD_NUM-1:0]           mrd_buserr_info_push_va;
  logic [CMD_NUM-1:0]           hwd_buserr_info_push_va;
  logic [CMD_NUM-1:0]           hrp_ptrerr_info_push_va;
  hptrerr_info_t        hrp_ptrerr_info_din     ;
  logic [CMD_NUM-1:0]           hrp_ptrdone_set_va;
  logic [CMD_NUM-1:0]           hwp_ptrerr_info_push_va;
  hptrerr_info_t        hwp_ptrerr_info_din     ;
  logic [CMD_NUM-1:0]           hwp_ptrdone_set_va;
  logic [CMD_NUM-1:0]           mrp_ptrerr_info_push_va;
  logic [CMD_NUM-1:0]           mwp_ptrerr_info_push_va;
  logic [CMD_NUM-1:0]           h2m_pierr_info_push_va;
  pierr_info_t          h2m_pierr_info_din      ;
  logic [CMD_NUM-1:0]           m2h_pierr_info_push_va;
  pierr_info_t          m2h_pierr_info_din      ;
  logic [CMD_NUM-1:0]           h2m_rsmecc_info_push_va;
  logic [CMD_NUM-1:0]           h2m_wsmecc_info_push_va;
  logic [CMD_NUM-1:0]           m2h_rsmecc_info_push_va;
  logic [CMD_NUM-1:0]           m2h_wsmecc_info_push_va;
  logic [CMD_NUM-1:0]           m2h_xsmecc_info_push_va;
  logic [CMD_NUM-1:0]           mvh_sm0ecc_info_push_va;
  logic [CMD_NUM-1:0]           mvh_sm1ecc_info_push_va;
  logic [CMD_NUM-1:0]           mvh_cmpr_info_push_va;
  logic [CMPR_IFOW-1:0]         mvh_cmpr_info_din;
  logic [CMD_NUM-1:0]           h2m_done_info_push_va;
  logic                         h2m_done_info_din;
  logic [CMD_NUM-1:0]           m2h_done_info_push_va;
  logic                         m2h_done_info_din;
  logic [CMD_NUM-1:0]           ccen_drop_info_push_va;
  logic [CMD_NUM-1:0]           sq_delete_info_push_va;

  logic                         any_abdn_tseq_full;
  logic                         all_abdn_tseq_push;
  logic                         all_abdn_tseq_push_req;
  logic [CID_W-1:0]             all_abdn_tseq_dmacid;
  logic [CMD_NUM-1:0]           cmd_abdn_push_req_raise_va;
  logic [CMD_NUM-1:0]           cmd_abdn_push_req_va;
  logic [CMD_NUM-1:0]           cmd_abdn_push_ack_va;
  logic [CID_W-1:0]             cmd_abdn_dmacid_va[CMD_NUM-1:0];
  logic [2**2-1:0]              cmd_abdn_opr_bmk_va[CMD_NUM-1:0];
  logic [CMD_NUM_W-1:0]         abdn_push_arb_sel;
  logic [FULLWIDTH_CMD_NUM-1:0] fulw_abdn_push_arb_req;
  logic [FULLWIDTH_CMD_NUM-1:0] fulw_abdn_push_arb_ack;

  genvar fsrc_i;
  logic                         lc_rpt_nvmwr_start_push;
  logic [FSRC_W:0]              lc_rpt_nvmwr_start_fch_src;
  logic                         lc_rpt_nvmwr_done_push;
  logic [FSRC_W:0]              lc_rpt_nvmwr_done_fch_src;
  logic                         lc_nvmwr_vckerr_done_req;
  logic [FSRC_W:0]              lc_nvmwr_vckerr_fch_src;
  logic                         lc_nvmwr_cmpr_done_req;
  logic [FSRC_W:0]              lc_nvmwr_cmpr_fch_src;
  logic                         lc_cmpl_rpt_nvmwr_raise;
  logic                         lc_cmpl_rpt_nvmwr_avail;
  logic [ERR_RPT2_IFOW-1:0]     lc_cmpl_rpt_nvmwr_status;
  logic [FSRC_W:0]              lc_cmpl_rpt_nvmwr_fch_src;
  logic [DESC_FCH_IDW-1:0]      lc_cmpl_rpt_nvmwr_fch_idx;
  logic [DESC_SRC_NUM-1:0]      lc_cmpl_rpt_nvmwrx_cnsum;
  logic                         lc_abor_rpt_nvmwr_raise;
  logic                         lc_abor_rpt_nvmwr_avail;
  logic [FSRC_W:0]              lc_abor_rpt_nvmwr_fch_src;
  logic [DESC_FCH_IDW-1:0]      lc_abor_rpt_nvmwr_fch_idx;
  logic [DESC_SRC_NUM-1:0]      lc_abor_rpt_nvmwrx_cnsum;
  logic [DESC_SRC_NUM-1:0]      lc_rpt_nvmwrx_full;
  logic [DESC_SRC_NUM-1:0]      lc_rpt_nvmwrx_empty;
  logic                         lc_cmpl_rpt_nvmhww_cnsum;

  logic                         lc_rpt_nvmrd_start_push;
  logic [FSRC_W-1:0]            lc_rpt_nvmrd_start_fch_src;
  logic                         lc_rpt_nvmrd_done_push;
  logic [FSRC_W-1:0]            lc_rpt_nvmrd_done_fch_src;
  logic                         lc_nvmrd_vckerr_done_req;
  logic [FSRC_W-1:0]            lc_nvmrd_vckerr_fch_src;
  logic                         lc_nvmrd_cmpr_done_req;
  logic [FSRC_W-1:0]            lc_nvmrd_cmpr_fch_src;
  logic                         lc_cmpl_rpt_nvmrd_raise;
  logic                         lc_cmpl_rpt_nvmrd_avail;
  logic [ERR_RPT2_IFOW-1:0]     lc_cmpl_rpt_nvmrd_status;
  logic [FSRC_W-1:0]            lc_cmpl_rpt_nvmrd_fch_src;
  logic [DESC_FCH_IDW-1:0]      lc_cmpl_rpt_nvmrd_fch_idx;
  logic [DESC_SRC_NUM-1:0]      lc_cmpl_rpt_nvmrdx_cnsum;
  logic                         lc_abor_rpt_nvmrd_raise;
  logic                         lc_abor_rpt_nvmrd_avail;
  logic [FSRC_W-1:0]            lc_abor_rpt_nvmrd_fch_src;
  logic [DESC_FCH_IDW-1:0]      lc_abor_rpt_nvmrd_fch_idx;
  logic [DESC_SRC_NUM-1:0]      lc_abor_rpt_nvmrdx_cnsum;
  logic [DESC_SRC_NUM-1:0]      lc_rpt_nvmrdx_full;
  logic [DESC_SRC_NUM-1:0]      lc_rpt_nvmrdx_empty;

  logic                         lc_opr0_err_dispose;
  logic                         lc_opr1_err_dispose;
  logic                         lc_opr2_err_dispose;
  logic                         lc_opr3_err_dispose;
  logic                         lc_any_wdup_push_locked;
  logic                         lc_any_wdup_push_unlock;
  logic                         lc_any_wdup_push_req;
  logic                         lc_hrp_wdup_push_req;
  logic                         lc_hwp_wdup_push_req;
  logic                         lc_mrp_wdup_push_req;
  logic                         lc_mwp_wdup_push_req;
  logic                         lc_any_wdup_push_full;
  wdup_tseq_head_t          lc_wdup_tseq_din_s      ;



  assign start_tseq_din_s        = start_tseq_din;
  assign start_dmacid            = start_tseq_din_s.dmacid;
  assign cmpl_tseq_din_s         = cmpl_tseq_din;
  assign cmpl_tseq_dmacid        = cmpl_tseq_din_s.dmacid;
  assign cmpl_rpt_nvmwr_dmacid_s = cmpl_rpt_nvmwr_dmacid;
  assign cmpl_rpt_nvmrd_dmacid_s = cmpl_rpt_nvmrd_dmacid;
  assign mrs_buserr_tseq_dmacid  = mrs_buserr_tseq_din_s.dmacid;
  assign mrs_buserr_tseq_din_s   = mrs_buserr_tseq_din;
  assign hrp_buserr_tseq_din_s   = hrp_buserr_tseq_din;
  assign hwp_buserr_tseq_din_s   = hwp_buserr_tseq_din;
  assign mrp_buserr_tseq_din_s   = mrp_buserr_tseq_din;
  assign mwp_buserr_tseq_din_s   = mwp_buserr_tseq_din;
  assign hrd_buserr_tseq_din_s   = hrd_buserr_tseq_din;
  assign mwd_buserr_tseq_din_s   = mwd_buserr_tseq_din;
  assign mrd_buserr_tseq_din_s   = mrd_buserr_tseq_din;
  assign hwd_buserr_tseq_din_s   = hwd_buserr_tseq_din;
  assign hrp_ptrerr_tseq_din_s   = hrp_ptrerr_tseq_din;
  assign hwp_ptrerr_tseq_din_s   = hwp_ptrerr_tseq_din;
  assign mrp_ptrerr_tseq_din_s   = mrp_ptrerr_tseq_din;
  assign mwp_ptrerr_tseq_din_s   = mwp_ptrerr_tseq_din;
  assign h2m_pierr_tseq_din_s    = h2m_pierr_tseq_din;
  assign m2h_pierr_tseq_din_s    = m2h_pierr_tseq_din;
  assign mvh_cmpr_tseq_din_s     = mvh_cmpr_tseq_din;
  assign h2m_done_tseq_din_s     = h2m_done_tseq_din;
  assign m2h_done_tseq_din_s     = m2h_done_tseq_din;
  assign mvh_cmpr_dmacid_s       = mvh_cmpr_tseq_din_s.dmacid;
  assign h2m_done_dmacid_s       = h2m_done_tseq_din_s.dmacid;
  assign m2h_done_dmacid_s       = m2h_done_tseq_din_s.dmacid;

  assign start_tseq_full        = cmd_slot_chk_busy;
  assign cmd_slot_chk_busy      = |( cmd_slot_busy &cmd_slot_chk_1hot);
  assign dtct_err_dmacid        = itrn_dtct_err_cid_va[dtct_err_arb_sel[CMD_NUM_W-1:0]];
  assign dtct_err_opr_mode      = cmd_get_start_tseq_va[dtct_err_arb_sel[CMD_NUM_W-1:0]].opr_mode;
  assign cmpl_tseq_push_nxt     = ~cmpl_tseq_full &(~cmpl_tseq_push) &(|cmpl_push_arb_req);
  assign cmpl_tseq_din          = extn_cmpl_tseq_din_va[cmpl_push_arb_sel[CMD_NUM_W-1:0]];
  assign fulw_dtct_err_arb_req  = {{(FULLWIDTH_CMD_NUM-CMD_NUM){1'b0}},dtct_err_arb_req};
  assign fulw_cmpl_push_arb_req = {{(FULLWIDTH_CMD_NUM-CMD_NUM){1'b0}},cmpl_push_arb_req};
  assign dtct_err_arb_ack       = fulw_dtct_err_arb_ack[CMD_NUM-1:0];
  assign cmpl_push_arb_ack      = fulw_cmpl_push_arb_ack[CMD_NUM-1:0];
  assign dtct_err_dispose_nxt = (|dtct_err_arb_req) &~(|dtct_err_arb_ack)
                                  &(~dtct_err_dispose);

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      cmd_slot_chk_1hot <= {{(CMD_NUM-1){1'b0}},1'b1};
    else if((~&cmd_slot_busy) &cmd_slot_chk_busy)
      cmd_slot_chk_1hot <= {cmd_slot_chk_1hot[CMD_NUM-2:0],
                              cmd_slot_chk_1hot[CMD_NUM-1]};
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      dtct_err_dispose <= 1'b0;
    else
      dtct_err_dispose <= dtct_err_dispose_nxt;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      cmpl_tseq_push <= 1'b0;
    else
      cmpl_tseq_push <= cmpl_tseq_push_nxt;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      ctrlx_cc_en_d <= {CTRL_NUM{1'b0}};
    else if((|cmd_get_vld_va) ||start_tseq_push)
      ctrlx_cc_en_d <= csr_ctrlx_cc_en;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      nvme_sqx_en_d <= {SQ_NUM{1'b0}};
    else if((|cmd_get_vld_va) ||start_tseq_push)
      nvme_sqx_en_d <= csr_nvme_sqx_en;
  end

  assign cmd_ldma_add    = start_tseq_push &(start_tseq_din_s.opr_mode==2'b10);
  assign cmd_ldma_minus  = cmpl_tseq_push &(cmpl_tseq_din_s.opr_mode==2'b10);
  assign cmd_wcdma_add   = start_tseq_push &((start_tseq_din_s.opr_mode==2'b00) |(start_tseq_din_s.opr_mode==2'b11));
  assign cmd_wcdma_minus = cmpl_tseq_push &((cmpl_tseq_din_s.opr_mode==2'b00) |(cmpl_tseq_din_s.opr_mode==2'b11));

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
      cmd_ldma_cnt <= {CMD_NUM_W{1'b0}};
    end else if(cmd_ldma_add) begin
      if(cmd_ldma_minus)
        cmd_ldma_cnt <= cmd_ldma_cnt;
      else
        cmd_ldma_cnt <= cmd_ldma_cnt +1'b1;
    end else if(cmd_ldma_minus) begin
      cmd_ldma_cnt <= cmd_ldma_cnt -1'b1;
    end else begin
      cmd_ldma_cnt <= cmd_ldma_cnt;
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
      cmd_wcdma_cnt <= {CMD_NUM_W{1'b0}};
    end else if(cmd_wcdma_add) begin
      if(cmd_wcdma_minus)
        cmd_wcdma_cnt <= cmd_wcdma_cnt;
      else
        cmd_wcdma_cnt <= cmd_wcdma_cnt +1'b1;
    end else if(cmd_wcdma_minus) begin
      cmd_wcdma_cnt <= cmd_wcdma_cnt -1'b1;
    end else begin
      cmd_wcdma_cnt <= cmd_wcdma_cnt;
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      start_ldma_busy <= 1'b0;
    else if(cmd_ldma_add)
      start_ldma_busy <= 1'b1;
    else if(  ~(|cmd_ldma_cnt[CMD_NUM_W-1:1]) &cmd_ldma_cnt[0]
            & cmd_ldma_minus)
      start_ldma_busy <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      start_wcdma_busy <= 1'b0;
    else if(cmd_wcdma_add)
      start_wcdma_busy <= 1'b1;
    else if(  ~(|cmd_wcdma_cnt[CMD_NUM_W-1:1]) &cmd_wcdma_cnt[0]
            & cmd_wcdma_minus)
      start_wcdma_busy <= 1'b0;
  end



  assign vckerr_tseq_full     = 1'b0;
  assign hrp_buserr_tseq_full = 1'b0;
  assign hwp_buserr_tseq_full = 1'b0;
  assign mrp_buserr_tseq_full = 1'b0;
  assign mwp_buserr_tseq_full = 1'b0;
  assign hrd_buserr_tseq_full = 1'b0;
  assign mwd_buserr_tseq_full = 1'b0;
  assign mrd_buserr_tseq_full = 1'b0;
  assign hwd_buserr_tseq_full = 1'b0;
  assign hrp_ptrerr_tseq_full = 1'b0;
  assign hwp_ptrerr_tseq_full = 1'b0;
  assign mrp_ptrerr_tseq_full = 1'b0;
  assign mwp_ptrerr_tseq_full = 1'b0;
  assign h2m_pierr_tseq_full  = 1'b0;
  assign m2h_pierr_tseq_full  = 1'b0;
  assign mvh_cmpr_tseq_full   = 1'b0;
  assign h2m_done_tseq_full   = 1'b0;
  assign m2h_done_tseq_full   = 1'b0;

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      lc_vckerr_dmacid <= {CID_W{1'b0}};
    else if(start_tseq_push &start_tseq_din_s.vld_chk_err)
      lc_vckerr_dmacid <= start_tseq_din_s.dmacid;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      lc_vckerr_set <= 1'b0;
    else
      lc_vckerr_set <= (start_tseq_push &start_tseq_din_s.vld_chk_err);
  end









  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      hrp_ptrerr_info_din <= {HPTRERR_IFOW{1'b0}};
    else if(hrp_ptrerr_tseq_push)
      hrp_ptrerr_info_din <= hrp_ptrerr_tseq_din_s.info;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      hwp_ptrerr_info_din <= {HPTRERR_IFOW{1'b0}};
    else if(hwp_ptrerr_tseq_push)
      hwp_ptrerr_info_din <= hwp_ptrerr_tseq_din_s.info;
  end



  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      h2m_pierr_info_din <= {PIERR_IFOW{1'b0}};
    else if(h2m_pierr_tseq_push)
      h2m_pierr_info_din <= h2m_pierr_tseq_din_s.info;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      m2h_pierr_info_din <= {PIERR_IFOW{1'b0}};
    else if(m2h_pierr_tseq_push)
      m2h_pierr_info_din <= m2h_pierr_tseq_din_s.info;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      mvh_cmpr_info_din <= {(CMPR_TSEQW-CID_W){1'b0}};
    else if(mvh_cmpr_tseq_push)
      mvh_cmpr_info_din <= mvh_cmpr_tseq_din_s[CMPR_TSEQW-1:CID_W];
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      h2m_done_info_din <= 1'b0;
    else if(h2m_done_tseq_push)
      h2m_done_info_din <= h2m_done_tseq_din_s.failed;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      m2h_done_info_din <= 1'b0;
    else if(m2h_done_tseq_push)
      m2h_done_info_din <= m2h_done_tseq_din_s.failed;
  end




  assign fulw_abdn_push_arb_req = { {(FULLWIDTH_CMD_NUM-CMD_NUM){1'b0}},
                                    cmd_abdn_push_req_va };
  assign cmd_abdn_push_ack_va = fulw_abdn_push_arb_ack[CMD_NUM-1:0];
  assign all_abdn_tseq_push = (|(cmd_abdn_push_req_va &cmd_abdn_push_ack_va))
                              &(~any_abdn_tseq_full);
  assign all_abdn_tseq_dmacid = cmd_abdn_dmacid_va[abdn_push_arb_sel];

  assign hrp_abdn_tseq_push = all_abdn_tseq_push &
                          (cmd_abdn_opr_bmk_va[abdn_push_arb_sel][0]
                          |cmd_abdn_opr_bmk_va[abdn_push_arb_sel][3]);
  assign mwp_abdn_tseq_push = all_abdn_tseq_push &
                          (cmd_abdn_opr_bmk_va[abdn_push_arb_sel][0]
                          |cmd_abdn_opr_bmk_va[abdn_push_arb_sel][2]);
  assign mrp_abdn_tseq_push = all_abdn_tseq_push &
                          (cmd_abdn_opr_bmk_va[abdn_push_arb_sel][1]
                          |cmd_abdn_opr_bmk_va[abdn_push_arb_sel][2]
                          |cmd_abdn_opr_bmk_va[abdn_push_arb_sel][3]);
  assign hwp_abdn_tseq_push = all_abdn_tseq_push &
                          (cmd_abdn_opr_bmk_va[abdn_push_arb_sel][1]);
  assign hrd_abdn_tseq_push = all_abdn_tseq_push &
                          (cmd_abdn_opr_bmk_va[abdn_push_arb_sel][0]
                          |cmd_abdn_opr_bmk_va[abdn_push_arb_sel][3]);
  assign h2m_abdn_tseq_push = all_abdn_tseq_push &
                          (cmd_abdn_opr_bmk_va[abdn_push_arb_sel][0]
                          |cmd_abdn_opr_bmk_va[abdn_push_arb_sel][2]
                          |cmd_abdn_opr_bmk_va[abdn_push_arb_sel][3]);
  assign mwd_abdn_tseq_push = all_abdn_tseq_push &
                          (cmd_abdn_opr_bmk_va[abdn_push_arb_sel][0]
                          |cmd_abdn_opr_bmk_va[abdn_push_arb_sel][2]);
  assign mrd_abdn_tseq_push = all_abdn_tseq_push &
                          (cmd_abdn_opr_bmk_va[abdn_push_arb_sel][1]
                          |cmd_abdn_opr_bmk_va[abdn_push_arb_sel][2]
                          |cmd_abdn_opr_bmk_va[abdn_push_arb_sel][3]);
  assign m2h_abdn_tseq_push = all_abdn_tseq_push &
                          (cmd_abdn_opr_bmk_va[abdn_push_arb_sel][1]
                          |cmd_abdn_opr_bmk_va[abdn_push_arb_sel][2]
                          |cmd_abdn_opr_bmk_va[abdn_push_arb_sel][3]);
  assign hwd_abdn_tseq_push = all_abdn_tseq_push &
                          (cmd_abdn_opr_bmk_va[abdn_push_arb_sel][1]);
  assign mvh_abdn_tseq_push = all_abdn_tseq_push &
                          (cmd_abdn_opr_bmk_va[abdn_push_arb_sel][3]);

  assign hrp_abdn_tseq_din = all_abdn_tseq_dmacid;
  assign mwp_abdn_tseq_din = all_abdn_tseq_dmacid;
  assign mrp_abdn_tseq_din = all_abdn_tseq_dmacid;
  assign hwp_abdn_tseq_din = all_abdn_tseq_dmacid;
  assign hrd_abdn_tseq_din = all_abdn_tseq_dmacid;
  assign h2m_abdn_tseq_din = all_abdn_tseq_dmacid;
  assign mwd_abdn_tseq_din = all_abdn_tseq_dmacid;
  assign mrd_abdn_tseq_din = all_abdn_tseq_dmacid;
  assign m2h_abdn_tseq_din = all_abdn_tseq_dmacid;
  assign hwd_abdn_tseq_din = all_abdn_tseq_dmacid;
  assign mvh_abdn_tseq_din = all_abdn_tseq_dmacid;


  assign lc_opr0_err_dispose = dtct_err_dispose &(dtct_err_opr_mode==2'h0);
  assign lc_opr1_err_dispose = dtct_err_dispose &(dtct_err_opr_mode==2'h1);
  assign lc_opr2_err_dispose = dtct_err_dispose &(dtct_err_opr_mode==2'h2);
  assign lc_opr3_err_dispose = dtct_err_dispose &(dtct_err_opr_mode==2'h3);
  assign hrp_wdup_tseq_push  = lc_hrp_wdup_push_req &~hrp_wdup_tseq_full;
  assign hwp_wdup_tseq_push  = lc_hwp_wdup_push_req &~hwp_wdup_tseq_full;
  assign mrp_wdup_tseq_push  = lc_mrp_wdup_push_req &~mrp_wdup_tseq_full;
  assign mwp_wdup_tseq_push  = lc_mwp_wdup_push_req &~mwp_wdup_tseq_full;
  assign hrp_wdup_tseq_din   = lc_wdup_tseq_din_s;
  assign hwp_wdup_tseq_din   = lc_wdup_tseq_din_s;
  assign mrp_wdup_tseq_din   = lc_wdup_tseq_din_s;
  assign mwp_wdup_tseq_din   = lc_wdup_tseq_din_s;
  assign lc_any_wdup_push_req =   lc_hrp_wdup_push_req
                                | lc_hwp_wdup_push_req
                                | lc_mrp_wdup_push_req
                                | lc_mwp_wdup_push_req;
  assign lc_any_wdup_push_unlock = (lc_any_wdup_push_locked
                                    &~lc_any_wdup_push_req);

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      lc_any_wdup_push_full <= 1'b0;
    else
      lc_any_wdup_push_full <= hrp_wdup_tseq_full |hwp_wdup_tseq_full
                              |mrp_wdup_tseq_full |mwp_wdup_tseq_full;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      lc_any_wdup_push_locked <= 1'b0;
    else if(dtct_err_dispose)
      lc_any_wdup_push_locked <= 1'b1;
    else if(lc_any_wdup_push_unlock)
      lc_any_wdup_push_locked <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      lc_hrp_wdup_push_req <= 1'b0;
    else if((lc_opr0_err_dispose |lc_opr3_err_dispose) |hrp_wdup_tseq_push)
      lc_hrp_wdup_push_req <= (lc_opr0_err_dispose |lc_opr3_err_dispose);
    else
      lc_hrp_wdup_push_req <= lc_hrp_wdup_push_req;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      lc_hwp_wdup_push_req <= 1'b0;
    else if(lc_opr1_err_dispose |hwp_wdup_tseq_push)
      lc_hwp_wdup_push_req <= lc_opr1_err_dispose;
    else
      lc_hwp_wdup_push_req <= lc_hwp_wdup_push_req;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      lc_mrp_wdup_push_req <= 1'b0;
    else if((lc_opr1_err_dispose |lc_opr2_err_dispose |lc_opr3_err_dispose) |mrp_wdup_tseq_push)
      lc_mrp_wdup_push_req <= (lc_opr1_err_dispose |lc_opr2_err_dispose |lc_opr3_err_dispose);
    else
      lc_mrp_wdup_push_req <= lc_mrp_wdup_push_req;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      lc_mwp_wdup_push_req <= 1'b0;
    else if((lc_opr0_err_dispose |lc_opr2_err_dispose) |mwp_wdup_tseq_push)
      lc_mwp_wdup_push_req <= (lc_opr0_err_dispose |lc_opr2_err_dispose);
    else
      lc_mwp_wdup_push_req <= lc_mwp_wdup_push_req;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      lc_wdup_tseq_din_s <= {WDUP_TSEQW{1'b0}};
    else if(dtct_err_dispose) begin
      lc_wdup_tseq_din_s.opr_mode <= dtct_err_opr_mode;
      lc_wdup_tseq_din_s.seqt     <= `D_NVMC_DMA_COMNT_WDUP;
      lc_wdup_tseq_din_s.dmacid   <= dtct_err_dmacid;
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      any_abdn_tseq_full <= 1'b0;
    else if(all_abdn_tseq_push)
      any_abdn_tseq_full <= 1'b1;
    else if(|cmd_slot_busy)
      any_abdn_tseq_full     <=   hrp_abdn_tseq_full
                                | hwp_abdn_tseq_full
                                | mrp_abdn_tseq_full
                                | mwp_abdn_tseq_full
                                | hrd_abdn_tseq_full
                                | h2m_abdn_tseq_full
                                | mwd_abdn_tseq_full
                                | mrd_abdn_tseq_full
                                | m2h_abdn_tseq_full
                                | hwd_abdn_tseq_full
                                | mvh_abdn_tseq_full;
  end










  assign mrs_buserr_tseq_full       = lc_abor_rpt_nvmwr_avail |lc_abor_rpt_nvmrd_avail;

  assign lc_rpt_nvmwr_start_push    = start_tseq_push &~start_dmacid.fch_type;
  assign lc_rpt_nvmwr_start_fch_src = {start_dmacid.fch_hwb,start_dmacid.fch_src};
  assign lc_rpt_nvmwr_done_push     = (h2m_done_tseq_push |lc_nvmwr_cmpr_done_req |lc_nvmwr_vckerr_done_req);
  assign lc_rpt_nvmwr_done_fch_src = h2m_done_tseq_push?
                                        {h2m_done_dmacid_s.fch_hwb,h2m_done_dmacid_s.fch_src}:
                                        lc_nvmwr_cmpr_done_req?
                                          lc_nvmwr_cmpr_fch_src:
                                          lc_nvmwr_vckerr_fch_src;
  assign cmpl_rpt_nvmwr_full = lc_cmpl_rpt_nvmwr_avail |lc_abor_rpt_nvmwr_avail;
  assign lc_abor_rpt_nvmwr_raise = ~lc_abor_rpt_nvmwr_avail
                    &(mrs_buserr_tseq_push &~mrs_buserr_tseq_dmacid.fch_type);
  assign lc_cmpl_rpt_nvmwr_raise = ~lc_cmpl_rpt_nvmwr_avail &cmpl_rpt_nvmwr_push
                                    &~cmpl_rpt_nvmwr_full &~cmpl_rpt_nvmwr_dmacid_s.fch_hwb;

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      lc_nvmwr_cmpr_done_req <= 1'b0;
    else if(mvh_cmpr_tseq_push &(~mvh_cmpr_dmacid_s.fch_type))
      lc_nvmwr_cmpr_done_req <= 1'b1;
    else if(lc_nvmwr_cmpr_done_req &~(m2h_done_tseq_push))
      lc_nvmwr_cmpr_done_req <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      lc_nvmwr_cmpr_fch_src <= {(FSRC_W+1){1'b0}};
    else if(mvh_cmpr_tseq_push &(~mvh_cmpr_dmacid_s.fch_type))
      lc_nvmwr_cmpr_fch_src <= {mvh_cmpr_dmacid_s.fch_hwb,mvh_cmpr_dmacid_s.fch_src};
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      lc_nvmwr_vckerr_done_req <= 1'b0;
    else if(lc_vckerr_set &(~lc_vckerr_dmacid.fch_type))
      lc_nvmwr_vckerr_done_req <= 1'b1;
    else if(lc_nvmwr_vckerr_done_req &~(h2m_done_tseq_push |lc_nvmwr_cmpr_done_req))
      lc_nvmwr_vckerr_done_req <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      lc_nvmwr_vckerr_fch_src <= {(FSRC_W+1){1'b0}};
    else if(lc_vckerr_set &(~lc_vckerr_dmacid.fch_type))
      lc_nvmwr_vckerr_fch_src <= {lc_vckerr_dmacid.fch_hwb,lc_vckerr_dmacid.fch_src};
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      lc_abor_rpt_nvmwr_avail <= 1'b0;
    else if(mrs_buserr_tseq_push &~mrs_buserr_tseq_dmacid.fch_type)
      lc_abor_rpt_nvmwr_avail <= 1'b1;
    else if(lc_abor_rpt_nvmwr_avail &(|lc_abor_rpt_nvmwrx_cnsum))
      lc_abor_rpt_nvmwr_avail <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      lc_abor_rpt_nvmwr_fch_src <= {(FSRC_W+1){1'b0}};
    else if(lc_abor_rpt_nvmwr_raise)
      lc_abor_rpt_nvmwr_fch_src <= {mrs_buserr_tseq_dmacid.fch_hwb,
                                    mrs_buserr_tseq_dmacid.fch_src};
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      lc_abor_rpt_nvmwr_fch_idx <= {DESC_FCH_IDW{1'b0}};
    else if(lc_abor_rpt_nvmwr_raise)
      lc_abor_rpt_nvmwr_fch_idx <= mrs_buserr_fch_idx;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      lc_cmpl_rpt_nvmwr_avail <= 1'b0;
    else if(lc_cmpl_rpt_nvmwr_raise)
      lc_cmpl_rpt_nvmwr_avail <= 1'b1;
    else if(lc_cmpl_rpt_nvmwr_avail
            &( (|lc_cmpl_rpt_nvmwrx_cnsum)
              |(lc_cmpl_rpt_nvmhww_cnsum) ))
      lc_cmpl_rpt_nvmwr_avail <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      lc_cmpl_rpt_nvmwr_fch_src <= {(FSRC_W+1){1'b0}};
    else if(lc_cmpl_rpt_nvmwr_raise)
      lc_cmpl_rpt_nvmwr_fch_src <= {cmpl_rpt_nvmwr_dmacid_s.fch_hwb,
                                    cmpl_rpt_nvmwr_dmacid_s.fch_src};
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      lc_cmpl_rpt_nvmwr_fch_idx <= {DESC_FCH_IDW{1'b0}};
    else if(lc_cmpl_rpt_nvmwr_raise)
      lc_cmpl_rpt_nvmwr_fch_idx <= cmpl_rpt_nvmwr_fch_idx;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      lc_cmpl_rpt_nvmwr_status <= {ERR_RPT2_IFOW{1'b0}};
    else if(lc_cmpl_rpt_nvmwr_raise)
      lc_cmpl_rpt_nvmwr_status <= cmpl_rpt_nvmwr_status;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      nvmwr_err_ocurd <= 1'b0;
    else
      nvmwr_err_ocurd <= cmpl_rpt_nvmwr_push &(|cmpl_rpt_nvmwr_status);
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      nvmwr_err_efsrc <= {(FSRC_W+1){1'b0}};
    else if(cmpl_rpt_nvmwr_push)
      nvmwr_err_efsrc <= {cmpl_rpt_nvmwr_dmacid_s.fch_hwb,
                          cmpl_rpt_nvmwr_dmacid_s.fch_src};
  end

generate for(fsrc_i=0; fsrc_i<DESC_SRC_NUM; fsrc_i++) begin: RPT_NVMWR_FSRC

nvmc_dma_status_rpt #(
  .STAT_W    (ERR_RPT2_IFOW),
  .CID_W     (DESC_FCH_IDW ),
  .CMD_NUM_W (CMD_NUM_W    ),
  .CHNID_W   (FSRC_W+1     ),
  .MY_CHNID  (fsrc_i       )
) rpt_chn (
  .start_push  (lc_rpt_nvmwr_start_push         ),
  .start_chnid (lc_rpt_nvmwr_start_fch_src      ),
  .done_push   (lc_rpt_nvmwr_done_push          ),
  .done_chnid  (lc_rpt_nvmwr_done_fch_src       ),
  .cmpl_avail  (lc_cmpl_rpt_nvmwr_avail         ),
  .cmpl_cnsum  (lc_cmpl_rpt_nvmwrx_cnsum[fsrc_i]),
  .cmpl_chnid  (lc_cmpl_rpt_nvmwr_fch_src       ),
  .cmpl_status (lc_cmpl_rpt_nvmwr_status        ),
  .cmpl_dmacid (lc_cmpl_rpt_nvmwr_fch_idx       ),
  .abor_avail  (lc_abor_rpt_nvmwr_avail         ),
  .abor_cnsum  (lc_abor_rpt_nvmwrx_cnsum[fsrc_i]),
  .abor_chnid  (lc_abor_rpt_nvmwr_fch_src       ),
  .abor_dmacid (lc_abor_rpt_nvmwr_fch_idx       ),
  .rpt_dmacid  (csr_rpt_nvmwrx_dmacid[fsrc_i]   ),
  .rpt_status  (csr_rpt_nvmwrx_status[fsrc_i]   ),
  .rpt_avail   (csr_rpt_nvmwrx_valid[fsrc_i]    ),
  .rpt_cnsum   (csr_rpt_nvmwrx_ready[fsrc_i]    ),
  .rpt_more    (csr_rpt_nvmwrx_more[fsrc_i]     ),
  .rpt_flush   (csr_rpt_nvmwrx_clear[fsrc_i]    ),
  .rpt_full    (lc_rpt_nvmwrx_full[fsrc_i]      ),
  .rpt_empty   (lc_rpt_nvmwrx_empty[fsrc_i]     ),
  .stat_busy   (csr_rpt_nvmwrx_busy[fsrc_i]     ),
  .clk         (clk                             ),
  .rst_n       (rst_n                           )
);

end
endgenerate

nvmc_dma_status_rpt #(
  .STAT_W    (ERR_RPT2_IFOW),
  .CID_W     (DESC_FCH_IDW ),
  .CMD_NUM_W (CMD_NUM_W    ),
  .CHNID_W   (1            ),
  .MY_CHNID  (1            ),
  .NO_REPORT (1            )
) hww_rpt_chn (
  .start_push  (lc_rpt_nvmwr_start_push          ),
  .start_chnid (start_dmacid.fch_hwb             ),
  .done_push   (lc_rpt_nvmwr_done_push           ),
  .done_chnid  (lc_rpt_nvmwr_done_fch_src[FSRC_W]),
  .cmpl_avail  (lc_cmpl_rpt_nvmwr_avail          ),
  .cmpl_cnsum  (lc_cmpl_rpt_nvmhww_cnsum         ),
  .cmpl_chnid  (cmpl_rpt_nvmwr_dmacid_s.fch_hwb  ),
  .cmpl_status (lc_cmpl_rpt_nvmwr_status         ),
  .cmpl_dmacid ({DESC_FCH_IDW{1'b0}}             ),
  .abor_avail  (1'b0                             ),
  .abor_cnsum  (),
  .abor_chnid  (),
  .abor_dmacid (),
  .rpt_dmacid  (),
  .rpt_status  (),
  .rpt_avail   (),
  .rpt_cnsum   (1'b0                             ),
  .rpt_more    (),
  .rpt_flush   (1'b0                             ),
  .rpt_full    (),
  .rpt_empty   (),
  .stat_busy   (csr_rpt_nvmhww_busy              ),
  .clk         (clk                              ),
  .rst_n       (rst_n                            )
);





  assign lc_rpt_nvmrd_start_push    = start_tseq_push & start_dmacid.fch_type;
  assign lc_rpt_nvmrd_start_fch_src = start_dmacid.fch_src;
  assign lc_rpt_nvmrd_done_push     = (m2h_done_tseq_push |lc_nvmrd_cmpr_done_req |lc_nvmrd_vckerr_done_req);
  assign lc_rpt_nvmrd_done_fch_src = m2h_done_tseq_push?
                                        m2h_done_dmacid_s.fch_src:
                                        lc_nvmrd_cmpr_done_req?
                                          lc_nvmrd_cmpr_fch_src:
                                          lc_nvmrd_vckerr_fch_src;
  assign cmpl_rpt_nvmrd_full = lc_cmpl_rpt_nvmrd_avail |lc_abor_rpt_nvmrd_avail;
  assign lc_abor_rpt_nvmrd_raise = ~lc_abor_rpt_nvmrd_avail
                    &(mrs_buserr_tseq_push & mrs_buserr_tseq_dmacid.fch_type);
  assign lc_cmpl_rpt_nvmrd_raise = ~lc_cmpl_rpt_nvmrd_avail &cmpl_rpt_nvmrd_push
                                    &~cmpl_rpt_nvmrd_full;


  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      lc_nvmrd_cmpr_done_req <= 1'b0;
    else if(mvh_cmpr_tseq_push &( mvh_cmpr_dmacid_s.fch_type))
      lc_nvmrd_cmpr_done_req <= 1'b1;
    else if(lc_nvmrd_cmpr_done_req &~(m2h_done_tseq_push))
      lc_nvmrd_cmpr_done_req <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      lc_nvmrd_cmpr_fch_src <= {FSRC_W{1'b0}};
    else if(mvh_cmpr_tseq_push &( mvh_cmpr_dmacid_s.fch_type))
      lc_nvmrd_cmpr_fch_src <= mvh_cmpr_dmacid_s.fch_src;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      lc_nvmrd_vckerr_done_req <= 1'b0;
    else if(lc_vckerr_set &( lc_vckerr_dmacid.fch_type))
      lc_nvmrd_vckerr_done_req <= 1'b1;
    else if(lc_nvmrd_vckerr_done_req &~(m2h_done_tseq_push |lc_nvmrd_cmpr_done_req))
      lc_nvmrd_vckerr_done_req <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      lc_nvmrd_vckerr_fch_src <= {FSRC_W{1'b0}};
    else if(lc_vckerr_set &( lc_vckerr_dmacid.fch_type))
      lc_nvmrd_vckerr_fch_src <= lc_vckerr_dmacid.fch_src;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      lc_abor_rpt_nvmrd_avail <= 1'b0;
    else if(mrs_buserr_tseq_push & mrs_buserr_tseq_dmacid.fch_type)
      lc_abor_rpt_nvmrd_avail <= 1'b1;
    else if(lc_abor_rpt_nvmrd_avail &(|lc_abor_rpt_nvmrdx_cnsum))
      lc_abor_rpt_nvmrd_avail <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      lc_abor_rpt_nvmrd_fch_src <= {FSRC_W{1'b0}};
    else if(lc_abor_rpt_nvmrd_raise)
      lc_abor_rpt_nvmrd_fch_src <= mrs_buserr_tseq_dmacid.fch_src;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      lc_abor_rpt_nvmrd_fch_idx <= {DESC_FCH_IDW{1'b0}};
    else if(lc_abor_rpt_nvmrd_raise)
      lc_abor_rpt_nvmrd_fch_idx <= mrs_buserr_fch_idx;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      lc_cmpl_rpt_nvmrd_avail <= 1'b0;
    else if(lc_cmpl_rpt_nvmrd_raise)
      lc_cmpl_rpt_nvmrd_avail <= 1'b1;
    else if(lc_cmpl_rpt_nvmrd_avail &(|lc_cmpl_rpt_nvmrdx_cnsum))
      lc_cmpl_rpt_nvmrd_avail <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      lc_cmpl_rpt_nvmrd_fch_src <= {FSRC_W{1'b0}};
    else if(lc_cmpl_rpt_nvmrd_raise)
      lc_cmpl_rpt_nvmrd_fch_src <= cmpl_rpt_nvmrd_dmacid_s.fch_src;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      lc_cmpl_rpt_nvmrd_fch_idx <= {DESC_FCH_IDW{1'b0}};
    else if(lc_cmpl_rpt_nvmrd_raise)
      lc_cmpl_rpt_nvmrd_fch_idx <= cmpl_rpt_nvmrd_fch_idx;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      lc_cmpl_rpt_nvmrd_status <= {ERR_RPT2_IFOW{1'b0}};
    else if(lc_cmpl_rpt_nvmrd_raise)
      lc_cmpl_rpt_nvmrd_status <= cmpl_rpt_nvmrd_status;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      nvmrd_err_ocurd <= 1'b0;
    else
      nvmrd_err_ocurd <= cmpl_rpt_nvmrd_push &(|cmpl_rpt_nvmrd_status);
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      nvmrd_err_efsrc <= {(FSRC_W+1){1'b0}};
    else if(cmpl_rpt_nvmrd_push)
      nvmrd_err_efsrc <= {1'b0, cmpl_rpt_nvmrd_dmacid_s.fch_src};
  end


generate for(fsrc_i=0; fsrc_i<DESC_SRC_NUM; fsrc_i++) begin: RPT_NVMRD_FSRC

nvmc_dma_status_rpt #(
  .STAT_W    (ERR_RPT2_IFOW),
  .CID_W     (DESC_FCH_IDW ),
  .CMD_NUM_W (CMD_NUM_W    ),
  .CHNID_W   (FSRC_W       ),
  .MY_CHNID  (fsrc_i       )
) rpt_chn (
  .start_push  (lc_rpt_nvmrd_start_push         ),
  .start_chnid (lc_rpt_nvmrd_start_fch_src      ),
  .done_push   (lc_rpt_nvmrd_done_push          ),
  .done_chnid  (lc_rpt_nvmrd_done_fch_src       ),
  .cmpl_avail  (lc_cmpl_rpt_nvmrd_avail         ),
  .cmpl_cnsum  (lc_cmpl_rpt_nvmrdx_cnsum[fsrc_i]),
  .cmpl_chnid  (lc_cmpl_rpt_nvmrd_fch_src       ),
  .cmpl_status (lc_cmpl_rpt_nvmrd_status        ),
  .cmpl_dmacid (lc_cmpl_rpt_nvmrd_fch_idx       ),
  .abor_avail  (lc_abor_rpt_nvmrd_avail         ),
  .abor_cnsum  (lc_abor_rpt_nvmrdx_cnsum[fsrc_i]),
  .abor_chnid  (lc_abor_rpt_nvmrd_fch_src       ),
  .abor_dmacid (lc_abor_rpt_nvmrd_fch_idx       ),
  .rpt_dmacid  (csr_rpt_nvmrdx_dmacid[fsrc_i]   ),
  .rpt_status  (csr_rpt_nvmrdx_status[fsrc_i]   ),
  .rpt_avail   (csr_rpt_nvmrdx_valid[fsrc_i]    ),
  .rpt_cnsum   (csr_rpt_nvmrdx_ready[fsrc_i]    ),
  .rpt_more    (csr_rpt_nvmrdx_more[fsrc_i]     ),
  .rpt_flush   (csr_rpt_nvmrdx_clear[fsrc_i]    ),
  .rpt_full    (lc_rpt_nvmrdx_full[fsrc_i]      ),
  .rpt_empty   (lc_rpt_nvmrdx_empty[fsrc_i]     ),
  .stat_busy   (csr_rpt_nvmrdx_busy[fsrc_i]     ),
  .clk         (clk                             ),
  .rst_n       (rst_n                           )
);

end
endgenerate





nvmc_dma_bus_wr_arb #(
  .ARB_NUM_LOG2 (CMD_NUM_W),
  .SDBD_NEED    (0        )
) dtct_err_arbiter (
  .arb_req_vec  (fulw_dtct_err_arb_req),
  .arb_ack_vec  (fulw_dtct_err_arb_ack),
  .arb_sel_idx  (dtct_err_arb_sel     ),
  .arb_sel_rls  (1'b0                 ),
  .sdbd_din_arr (),
  .sdbd_dout    (),
  .clk          (clk                  ),
  .rst_n        (rst_n                )
);

nvmc_dma_bus_wr_arb #(
  .ARB_NUM_LOG2 (CMD_NUM_W),
  .SDBD_NEED    (0        )
) cmpl_push_arbiter (
  .arb_req_vec  (fulw_cmpl_push_arb_req),
  .arb_ack_vec  (fulw_cmpl_push_arb_ack),
  .arb_sel_idx  (cmpl_push_arb_sel     ),
  .arb_sel_rls  (1'b0                  ),
  .sdbd_din_arr (),
  .sdbd_dout    (),
  .clk          (clk                   ),
  .rst_n        (rst_n                 )
);

nvmc_dma_bus_wr_arb #(
  .ARB_NUM_LOG2 (CMD_NUM_W),
  .SDBD_NEED    (0        )
) abdn_push_arbiter (
  .arb_req_vec  (fulw_abdn_push_arb_req),
  .arb_ack_vec  (fulw_abdn_push_arb_ack),
  .arb_sel_idx  (abdn_push_arb_sel     ),
  .arb_sel_rls  (1'b0                  ),
  .sdbd_din_arr (),
  .sdbd_dout    (),
  .clk          (clk                   ),
  .rst_n        (rst_n                 )
);


generate for(ci=0; ci<CMD_NUM; ci++) begin: EACH_CMD_SLOT

  assign cmd_set_en_nxt_va[ci]       = (~cmd_slot_busy[ci] &cmd_slot_chk_1hot[ci] &start_tseq_push);
  assign dtct_err_arb_req[ci]        = itrn_dtct_err_actv_va[ci];
  assign cmpl_push_arb_req[ci]       = extn_cmpl_tseq_avail_va[ci];
  assign itrn_dtct_err_full_va[ci]   = ~(dtct_err_arb_ack[ci] &lc_any_wdup_push_unlock);
  assign extn_cmpl_tseq_cnsum_va[ci] = cmpl_push_arb_ack[ci] &cmpl_tseq_push;
  assign cur_ongo_dmacid_va[ci]      = {cmd_get_start_tseq_va[ci].opr_mode,cmd_get_start_tseq_va[ci].dmacid};

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      cmd_set_en_va[ci] <= 1'b0;
    else
      cmd_set_en_va[ci] <= cmd_set_en_nxt_va[ci];
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      cmd_slot_busy[ci] <= 1'b0;
    else if(  (cmd_set_en_nxt_va[ci])
            ||(extn_cmpl_tseq_push_va[ci]) )
      cmd_slot_busy[ci] <= cmd_set_en_nxt_va[ci] |(~extn_cmpl_tseq_push_va[ci]);
    else
      cmd_slot_busy[ci] <= cmd_slot_busy[ci];
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      cmd_slot_push_cgen[ci] <= 1'b0;
    else if(  (cmd_set_en_nxt_va[ci])
            ||(extn_cmpl_tseq_push_va[ci]) )
      cmd_slot_push_cgen[ci] <= cmd_set_en_nxt_va[ci] |(~extn_cmpl_tseq_push_va[ci]);
    else
      cmd_slot_push_cgen[ci] <= cmd_slot_push_cgen[ci];
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      cmd_set_start_tseq_va[ci] <= {START_TSEQW{1'b0}};
    else if(cmd_set_en_nxt_va[ci])
      cmd_set_start_tseq_va[ci] <= start_tseq_din;
  end


  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      start_onsite_push_va[0][ci] <= 1'b0;
    else if(cmd_slot_push_cgen[ci])
      start_onsite_push_va[0][ci] <= start_onsite_push[0]
                                    &(cmd_set_start_tseq_va[ci].dmacid==start_onsite_cid[0]);
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      start_onsite_push_va[1][ci] <= 1'b0;
    else if(cmd_slot_push_cgen[ci])
      start_onsite_push_va[1][ci] <= start_onsite_push[1]
                                    &(cmd_set_start_tseq_va[ci].dmacid==start_onsite_cid[1]);
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      vckerr_info_push_va[ci] <= 1'b0;
    else if(cmd_slot_push_cgen[ci])
      vckerr_info_push_va[ci] <= lc_vckerr_set
                                &(cmd_set_start_tseq_va[ci].dmacid==lc_vckerr_dmacid);
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      hrp_buserr_info_push_va[ci] <= 1'b0;
    else if(cmd_slot_push_cgen[ci])
      hrp_buserr_info_push_va[ci] <= hrp_buserr_tseq_push
                                &(cmd_set_start_tseq_va[ci].dmacid==hrp_buserr_tseq_din_s.dmacid);
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      hwp_buserr_info_push_va[ci] <= 1'b0;
    else if(cmd_slot_push_cgen[ci])
      hwp_buserr_info_push_va[ci] <= hwp_buserr_tseq_push
                                &(cmd_set_start_tseq_va[ci].dmacid==hwp_buserr_tseq_din_s.dmacid);
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      mrp_buserr_info_push_va[ci] <= 1'b0;
    else if(cmd_slot_push_cgen[ci])
      mrp_buserr_info_push_va[ci] <= mrp_buserr_tseq_push
                                &(cmd_set_start_tseq_va[ci].dmacid==mrp_buserr_tseq_din_s.dmacid);
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      mwp_buserr_info_push_va[ci] <= 1'b0;
    else if(cmd_slot_push_cgen[ci])
      mwp_buserr_info_push_va[ci] <= mwp_buserr_tseq_push
                                &(cmd_set_start_tseq_va[ci].dmacid==mwp_buserr_tseq_din_s.dmacid);
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      hrd_buserr_info_push_va[ci] <= 1'b0;
    else if(cmd_slot_push_cgen[ci])
      hrd_buserr_info_push_va[ci] <= hrd_buserr_tseq_push
                                &(cmd_set_start_tseq_va[ci].dmacid==hrd_buserr_tseq_din_s.dmacid);
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      mwd_buserr_info_push_va[ci] <= 1'b0;
    else if(cmd_slot_push_cgen[ci])
      mwd_buserr_info_push_va[ci] <= mwd_buserr_tseq_push
                                &(cmd_set_start_tseq_va[ci].dmacid==mwd_buserr_tseq_din_s.dmacid);
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      mrd_buserr_info_push_va[ci] <= 1'b0;
    else if(cmd_slot_push_cgen[ci])
      mrd_buserr_info_push_va[ci] <= mrd_buserr_tseq_push
                                &(cmd_set_start_tseq_va[ci].dmacid==mrd_buserr_tseq_din_s.dmacid);
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      hwd_buserr_info_push_va[ci] <= 1'b0;
    else if(cmd_slot_push_cgen[ci])
      hwd_buserr_info_push_va[ci] <= hwd_buserr_tseq_push
                                &(cmd_set_start_tseq_va[ci].dmacid==hwd_buserr_tseq_din_s.dmacid);
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      hrp_ptrerr_info_push_va[ci] <= 1'b0;
    else if(cmd_slot_push_cgen[ci])
      hrp_ptrerr_info_push_va[ci] <= hrp_ptrerr_tseq_push
                                &(cmd_set_start_tseq_va[ci].dmacid==hrp_ptrerr_tseq_din_s.dmacid);
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      hrp_ptrdone_set_va[ci] <= 1'b0;
    else if(cmd_slot_push_cgen[ci])
      hrp_ptrdone_set_va[ci] <= hrp_ptrdone_set
                                &(cmd_set_start_tseq_va[ci].dmacid==hrp_ptrdone_dmacid);
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      hwp_ptrerr_info_push_va[ci] <= 1'b0;
    else if(cmd_slot_push_cgen[ci])
      hwp_ptrerr_info_push_va[ci] <= hwp_ptrerr_tseq_push
                                &(cmd_set_start_tseq_va[ci].dmacid==hwp_ptrerr_tseq_din_s.dmacid);
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      hwp_ptrdone_set_va[ci] <= 1'b0;
    else if(cmd_slot_push_cgen[ci])
      hwp_ptrdone_set_va[ci] <= hwp_ptrdone_set
                                &(cmd_set_start_tseq_va[ci].dmacid==hwp_ptrdone_dmacid);
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      mrp_ptrerr_info_push_va[ci] <= 1'b0;
    else if(cmd_slot_push_cgen[ci])
      mrp_ptrerr_info_push_va[ci] <= mrp_ptrerr_tseq_push
                                &(cmd_set_start_tseq_va[ci].dmacid==mrp_ptrerr_tseq_din_s.dmacid);
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      mwp_ptrerr_info_push_va[ci] <= 1'b0;
    else if(cmd_slot_push_cgen[ci])
      mwp_ptrerr_info_push_va[ci] <= mwp_ptrerr_tseq_push
                                &(cmd_set_start_tseq_va[ci].dmacid==mwp_ptrerr_tseq_din_s.dmacid);
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      h2m_pierr_info_push_va[ci] <= 1'b0;
    else if(cmd_slot_push_cgen[ci])
      h2m_pierr_info_push_va[ci] <= h2m_pierr_tseq_push
                                &(cmd_set_start_tseq_va[ci].dmacid==h2m_pierr_tseq_din_s.dmacid);
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      m2h_pierr_info_push_va[ci] <= 1'b0;
    else if(cmd_slot_push_cgen[ci])
      m2h_pierr_info_push_va[ci] <= m2h_pierr_tseq_push
                                &(cmd_set_start_tseq_va[ci].dmacid==m2h_pierr_tseq_din_s.dmacid);
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      h2m_rsmecc_info_push_va[ci] <= 1'b0;
    else if(cmd_slot_push_cgen[ci])
      h2m_rsmecc_info_push_va[ci] <= h2m_rsmecc_tseq_push
                                &(cmd_set_start_tseq_va[ci].dmacid==h2m_rsmecc_tseq_din[CID_W-1:0]);
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      h2m_wsmecc_info_push_va[ci] <= 1'b0;
    else if(cmd_slot_push_cgen[ci])
      h2m_wsmecc_info_push_va[ci] <= h2m_wsmecc_tseq_push
                                &(cmd_set_start_tseq_va[ci].dmacid==h2m_wsmecc_tseq_din[CID_W-1:0]);
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      m2h_rsmecc_info_push_va[ci] <= 1'b0;
    else if(cmd_slot_push_cgen[ci])
      m2h_rsmecc_info_push_va[ci] <= m2h_rsmecc_tseq_push
                                &(cmd_set_start_tseq_va[ci].dmacid==m2h_rsmecc_tseq_din[CID_W-1:0]);
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      m2h_wsmecc_info_push_va[ci] <= 1'b0;
    else if(cmd_slot_push_cgen[ci])
      m2h_wsmecc_info_push_va[ci] <= m2h_wsmecc_tseq_push
                                &(cmd_set_start_tseq_va[ci].dmacid==m2h_wsmecc_tseq_din[CID_W-1:0]);
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      m2h_xsmecc_info_push_va[ci] <= 1'b0;
    else if(cmd_slot_push_cgen[ci])
      m2h_xsmecc_info_push_va[ci] <= m2h_xsmecc_tseq_push
                                &(cmd_set_start_tseq_va[ci].dmacid==m2h_xsmecc_tseq_din[CID_W-1:0]);
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      mvh_sm0ecc_info_push_va[ci] <= 1'b0;
    else if(cmd_slot_push_cgen[ci])
      mvh_sm0ecc_info_push_va[ci] <= mvh_sm0ecc_tseq_push
                                &(cmd_set_start_tseq_va[ci].dmacid==mvh_sm0ecc_tseq_din[CID_W-1:0]);
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      mvh_sm1ecc_info_push_va[ci] <= 1'b0;
    else if(cmd_slot_push_cgen[ci])
      mvh_sm1ecc_info_push_va[ci] <= mvh_sm1ecc_tseq_push
                                &(cmd_set_start_tseq_va[ci].dmacid==mvh_sm1ecc_tseq_din[CID_W-1:0]);
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      mvh_cmpr_info_push_va[ci] <= 1'b0;
    else if(cmd_slot_push_cgen[ci])
      mvh_cmpr_info_push_va[ci] <= mvh_cmpr_tseq_push
                                &(cmd_set_start_tseq_va[ci].dmacid==mvh_cmpr_tseq_din_s.dmacid);
  end


  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      h2m_done_info_push_va[ci] <= 1'b0;
    else if(cmd_slot_push_cgen[ci])
      h2m_done_info_push_va[ci] <= h2m_done_tseq_push
                                &(cmd_set_start_tseq_va[ci].dmacid==h2m_done_tseq_din_s.dmacid);
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      m2h_done_info_push_va[ci] <= 1'b0;
    else if(cmd_slot_push_cgen[ci])
      m2h_done_info_push_va[ci] <= m2h_done_tseq_push
                                &(cmd_set_start_tseq_va[ci].dmacid==m2h_done_tseq_din_s.dmacid);
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      ccen_drop_info_push_va[ci] <= 1'b0;
    else if(cmd_slot_push_cgen[ci])
      ccen_drop_info_push_va[ci] <=
                  (~cmd_set_start_tseq_va[ci].ccsq_chk_off)
                & (~ctrlx_cc_en_d[cmd_set_start_tseq_va[ci].ctrl_id[CTRL_NUM_W-1:0]]);
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      sq_delete_info_push_va[ci] <= 1'b0;
    else if(cmd_slot_push_cgen[ci])
      sq_delete_info_push_va[ci] <=
                  (~(cmd_set_start_tseq_va[ci].ccsq_chk_off |cmd_set_start_tseq_va[ci].is_adm_cmd))
                & (~nvme_sqx_en_d[cmd_set_start_tseq_va[ci].phy_sqid[SQ_NUM_W-1:0]]);
  end





  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      itrn_dtct_err_actv_d_va[ci] <= 1'b0;
    else if(cmd_get_vld_va[ci])
      itrn_dtct_err_actv_d_va[ci] <= itrn_dtct_err_actv_va[ci];
  end

  assign cmd_abdn_push_req_raise_va[ci] = (  ~itrn_dtct_err_actv_d_va[ci]
                                            & itrn_dtct_err_actv_va[ci]);

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      cmd_abdn_push_req_va[ci] <= 1'b0;
    else if(  (cmd_abdn_push_ack_va[ci] &all_abdn_tseq_push)
            ||(cmd_abdn_push_req_raise_va[ci]) )
      cmd_abdn_push_req_va[ci] <= ~(cmd_abdn_push_ack_va[ci] &all_abdn_tseq_push) &cmd_abdn_push_req_raise_va[ci];
    else
      cmd_abdn_push_req_va[ci] <= cmd_abdn_push_req_va[ci];
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      cmd_abdn_dmacid_va[ci] <= {CID_W{1'b0}};
    else if(cmd_abdn_push_ack_va[ci] &all_abdn_tseq_push)
      cmd_abdn_dmacid_va[ci] <= {CID_W{1'b0}};
    else if(cmd_abdn_push_req_raise_va[ci])
      cmd_abdn_dmacid_va[ci] <= cmd_get_start_tseq_va[ci].dmacid;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      cmd_abdn_opr_bmk_va[ci] <= 4'h0;
    else if(cmd_abdn_push_req_raise_va[ci]) begin
      cmd_abdn_opr_bmk_va[ci][0] <= ~|(cmd_get_start_tseq_va[ci].opr_mode ^2'h0);
      cmd_abdn_opr_bmk_va[ci][1] <= ~|(cmd_get_start_tseq_va[ci].opr_mode ^2'h1);
      cmd_abdn_opr_bmk_va[ci][2] <= ~|(cmd_get_start_tseq_va[ci].opr_mode ^2'h2);
      cmd_abdn_opr_bmk_va[ci][3] <= ~|(cmd_get_start_tseq_va[ci].opr_mode ^2'h3);
    end
  end




nvmc_dma_status_cmd #(
  .START_TSEQW (START_TSEQW),
  .CMPL_IMMED  (0          ),
  .CID_W       (CID_W      )
) status_for_cmd (
  .cmd_set_en         (cmd_set_en_va[ci]        ),
  .cmd_set_start_tseq (cmd_set_start_tseq_va[ci]),
  .cmd_get_vld        (cmd_get_vld_va[ci]       ),
  .cmd_get_start_tseq (cmd_get_start_tseq_va[ci]),
  .start_onsite_push    ({start_onsite_push_va[1][ci],
                          start_onsite_push_va[0][ci]}),
  .vckerr_info_push     (vckerr_info_push_va[ci]                                    ),
  .hrp_buserr_info_push (hrp_buserr_info_push_va[ci]                                ),
  .hwp_buserr_info_push (hwp_buserr_info_push_va[ci]                                ),
  .mrp_buserr_info_push (mrp_buserr_info_push_va[ci]                                ),
  .mwp_buserr_info_push (mwp_buserr_info_push_va[ci]                                ),
  .hrd_buserr_info_push (hrd_buserr_info_push_va[ci]                                ),
  .mwd_buserr_info_push (mwd_buserr_info_push_va[ci]                                ),
  .mrd_buserr_info_push (mrd_buserr_info_push_va[ci]                                ),
  .hwd_buserr_info_push (hwd_buserr_info_push_va[ci]                                ),
  .hrp_ptrerr_info_push (hrp_ptrerr_info_push_va[ci]                                ),
  .hrp_ptrerr_info_din  (hrp_ptrerr_info_din                                        ),
  .hrp_ptrdone_set      (hrp_ptrdone_set_va[ci]                                     ),
  .hwp_ptrerr_info_push (hwp_ptrerr_info_push_va[ci]                                ),
  .hwp_ptrerr_info_din  (hwp_ptrerr_info_din                                        ),
  .hwp_ptrdone_set      (hwp_ptrdone_set_va[ci]                                     ),
  .mrp_ptrerr_info_push (mrp_ptrerr_info_push_va[ci]                                ),
  .mwp_ptrerr_info_push (mwp_ptrerr_info_push_va[ci]                                ),
  .h2m_pierr_info_push  (h2m_pierr_info_push_va[ci]                                 ),
  .h2m_pierr_info_din   (h2m_pierr_info_din                                         ),
  .m2h_pierr_info_push  (m2h_pierr_info_push_va[ci]                                 ),
  .m2h_pierr_info_din   (m2h_pierr_info_din                                         ),
  .h2m_rsmecc_info_push (h2m_rsmecc_info_push_va[ci]                                ),
  .h2m_wsmecc_info_push (h2m_wsmecc_info_push_va[ci]                                ),
  .m2h_rsmecc_info_push (m2h_rsmecc_info_push_va[ci]                                ),
  .m2h_wsmecc_info_push (m2h_wsmecc_info_push_va[ci]                                ),
  .m2h_xsmecc_info_push (m2h_xsmecc_info_push_va[ci]                                ),
  .mvh_sm0ecc_info_push (mvh_sm0ecc_info_push_va[ci]                                ),
  .mvh_sm1ecc_info_push (mvh_sm1ecc_info_push_va[ci]                                ),
  .mvh_cmpr_info_push   (mvh_cmpr_info_push_va[ci]                                  ),
  .mvh_cmpr_info_din    (mvh_cmpr_info_din                                          ),
  .h2m_done_info_push   (h2m_done_info_push_va[ci]                                  ),
  .h2m_done_info_din    (h2m_done_info_din                                          ),
  .m2h_done_info_push   (m2h_done_info_push_va[ci]                                  ),
  .m2h_done_info_din    (m2h_done_info_din                                          ),
  .ccen_drop_info_push  (ccen_drop_info_push_va[ci]                                 ),
  .sq_delete_info_push  (sq_delete_info_push_va[ci]                                 ),


  .pmr_health_err       (csr_ctrlx_pmr_health_err[cmd_get_start_tseq_va[ci].ctrl_id]),
  .pmr_target_push      (hwp_pmr_target_push[cmd_get_start_tseq_va[ci].ctrl_id]     ),
  .itrn_dtct_err_actv   (itrn_dtct_err_actv_va[ci]                                  ),
  .itrn_dtct_err_full   (itrn_dtct_err_full_va[ci]                                  ),
  .itrn_dtct_err_push   (itrn_dtct_err_push_va[ci]                                  ),
  .itrn_dtct_err_cid    (itrn_dtct_err_cid_va[ci]                                   ),
  .extn_cmpl_tseq_avail (extn_cmpl_tseq_avail_va[ci]                                ),
  .extn_cmpl_tseq_cnsum (extn_cmpl_tseq_cnsum_va[ci]                                ),
  .extn_cmpl_tseq_push  (extn_cmpl_tseq_push_va[ci]                                 ),
  .extn_cmpl_tseq_din   (extn_cmpl_tseq_din_va[ci]                                  ),
  .clk                  (clk                                                        ),
  .rst_n                (rst_n                                                      )
);


end
endgenerate


endmodule
