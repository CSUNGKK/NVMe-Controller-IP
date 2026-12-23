`include "nvmc_drbb_def.svh"
module nvmc_drbb_data_partx #
(
 parameter CTRL_NUM            = 128,
 parameter NFC_INFO_DWID       = 32,
 parameter NFC_DWID            = 256,
 parameter NVMC_DWID           = 512,
 parameter CHNUM               = 16,
 parameter CHN_REQID_MAX       = 20,
 parameter AXIM_CMD_RD_AID     = 8,
 parameter AXIM_CMD_RD_AWID    = 64,
 parameter AXIM_CMD_RD_SIZE    = 13,
 parameter AXIM_CMD_RD_DWID    = 256,

 parameter AXIM_H_WR_AID       = 13,
 parameter AXIM_H_WR_AWID      = 64,
 parameter AXIM_H_WR_SIZE      = 13,
 parameter AXIM_H_WR_USER_DWID = 10,
 parameter DECRY_INFO_DWID     = 32,

 parameter BUF0_SEG_NUM_LOG2   = 1,
 parameter BUF0_DATA_DEP_LOG2  = $clog2(4096/(NVMC_DWID/8)),
 parameter BUF1_SEG_NUM_LOG2   = 1,
 parameter BUF1_DATA_DEP_LOG2  = $clog2(4096/(NVMC_DWID/8))
)
(
  input                                                 drbb_be0_req,
  input        [NFC_INFO_DWID-1:0]                      drbb_be0_req_info,
  output logic                                          drbb_be0_ack,
  input        [NFC_DWID-1:0]                           drbb_be0_din,
  input        [1:0]                                    drbb_be0_din_chid,
  input        [2:0]                                    drbb_be0_din_nlb,
  input        [1:0]                                    drbb_be0_ecc_sts,
  input                                                 drbb_be0_din_vld,
  output logic                                          drbb_be0_din_rdy,
  input                                                 drbb_be0_din_fst,
  input                                                 drbb_be0_din_lst,
  input                                                 drbb_be1_req,
  input        [NFC_INFO_DWID-1:0]                      drbb_be1_req_info,
  output logic                                          drbb_be1_ack,
  input        [NFC_DWID-1:0]                           drbb_be1_din,
  input        [1:0]                                    drbb_be1_din_chid,
  input        [2:0]                                    drbb_be1_din_nlb,
  input        [1:0]                                    drbb_be1_ecc_sts,
  input                                                 drbb_be1_din_vld,
  output logic                                          drbb_be1_din_rdy,
  input                                                 drbb_be1_din_fst,
  input                                                 drbb_be1_din_lst,
  input                                                 drbb_be2_req,
  input        [NFC_INFO_DWID-1:0]                      drbb_be2_req_info,
  output logic                                          drbb_be2_ack,
  input        [NFC_DWID-1:0]                           drbb_be2_din,
  input        [1:0]                                    drbb_be2_din_chid,
  input        [2:0]                                    drbb_be2_din_nlb,
  input        [1:0]                                    drbb_be2_ecc_sts,
  input                                                 drbb_be2_din_vld,
  output logic                                          drbb_be2_din_rdy,
  input                                                 drbb_be2_din_fst,
  input                                                 drbb_be2_din_lst,
  input                                                 drbb_be3_req,
  input        [NFC_INFO_DWID-1:0]                      drbb_be3_req_info,
  output logic                                          drbb_be3_ack,
  input        [NFC_DWID-1:0]                           drbb_be3_din,
  input        [1:0]                                    drbb_be3_din_chid,
  input        [2:0]                                    drbb_be3_din_nlb,
  input        [1:0]                                    drbb_be3_ecc_sts,
  input                                                 drbb_be3_din_vld,
  output logic                                          drbb_be3_din_rdy,
  input                                                 drbb_be3_din_fst,
  input                                                 drbb_be3_din_lst,

  input        [31:0]                                   slk_base_addr_h,
  input        [31:0]                                   slk_base_addr_l,
  input        [31:0]                                   hlk_base_addr_h,
  input        [31:0]                                   hlk_base_addr_l,
  input        [2:0]                                    cfg_max_burst_size,
  input                                                 ctrl0_cmb_en,
  input        [63:0]                                   ctrl0_cmb_start_addr,
  input        [63:0]                                   ctrl0_cmb_end_addr,
  input                                                 ctrl64_cmb_en,
  input        [63:0]                                   ctrl64_cmb_start_addr,
  input        [63:0]                                   ctrl64_cmb_end_addr,
  input                                                 ctrl0_pmr_en,
  input        [63:0]                                   ctrl0_pmr_start_addr,
  input        [63:0]                                   ctrl0_pmr_end_addr,
  input                                                 ctrl64_pmr_en,
  input        [63:0]                                   ctrl64_pmr_start_addr,
  input        [63:0]                                   ctrl64_pmr_end_addr,
  input        [CTRL_NUM-1:0]                           csr_ctrlx_en,

  output logic                                          amst_cmd_rd_req,
  input                                                 amst_cmd_rd_ack,
  output logic [AXIM_CMD_RD_AID-1:0]                    amst_cmd_rd_intid,
  output logic [AXIM_CMD_RD_AWID-1:0]                   amst_cmd_rd_addr,
  output logic [AXIM_CMD_RD_SIZE-1:0]                   amst_cmd_rd_size,
  input        [AXIM_CMD_RD_DWID-1:0]                   amst_cmd_rd_data,
  input                                                 amst_cmd_rd_valid,
  input        [1:0]                                    amst_cmd_rd_resp,
  input        [AXIM_CMD_RD_AID-1:0]                    amst_cmd_rd_retnid,
  input                                                 amst_cmd_rd_eop,

  output logic                                          amst_h_wr_req,
  input                                                 amst_h_wr_ack,
  output logic [AXIM_H_WR_AID-1:0]                      amst_h_wr_intid,
  output logic [AXIM_H_WR_AWID-1:0]                     amst_h_wr_addr,
  output logic [AXIM_H_WR_USER_DWID-1:0]                amst_h_wr_user,
  output logic [AXIM_H_WR_SIZE-1:0]                     amst_h_wr_size,
  output logic [NVMC_DWID-1:0]                          amst_h_wr_data,
  input        [1:0]                                    amst_h_wr_bresp,
  input        [AXIM_H_WR_AID-1:0]                      amst_h_wr_bretnid,
  input                                                 amst_h_wr_bvalid,
  output logic                                          amst_h_wr_bready,

  output logic                                          decry_arb_req,
  input                                                 decry_arb_ack,
  output logic                                          decry_req,
  input                                                 decry_ack,
  output logic [DECRY_INFO_DWID-1:0]                    decry_req_info,
  output logic [NVMC_DWID-1:0]                          decry_din,
  output logic                                          decry_din_vld,
  input                                                 decry_din_rdy,
  input        [NVMC_DWID-1:0]                          decry_dout,
  input                                                 decry_dout_vld,
  output logic                                          decry_dout_rdy,
  output logic [127:0]                                  decry_xts_tw_data,
  output logic [2:0]                                    decry_xts_tw_mem_id,
  output logic                                          decry_xts_tw_algo,
  output logic [3:0]                                    decry_xts_tw_key_id,
  output logic                                          decry_xts_tw_push,

  output logic                                          pi_req,
  input                                                 pi_ack,
  output logic [216-1:0]                                pi_req_info,
  output logic [NVMC_DWID-1:0]                          pi_din,
  output logic                                          pi_din_vld,
  input                                                 pi_din_rdy,
  input        [NVMC_DWID-1:0]                          pi_dout,
  input                                                 pi_dout_vld,
  output logic                                          pi_dout_rdy,
  input        [4:0]                                    pichk_sts_data,
  input                                                 pichk_sts_vld,
  output logic                                          pichk_sts_rdy,

  output logic                                          cq_req,
  output logic [10:0]                                   cq_req_uid,
  output logic [8:0]                                    cq_req_len,
  input  logic                                          cq_ack,

  output logic [63:0]                                   rdlk_resp_err_addr,
  output logic                                          rdlk_resp_err_vld,
  output logic                                          rdlk_resp_err_vld_de,
  output logic                                          rdlk_resp_err_more,
  output logic                                          rdlk_resp_err_more_de,
  input                                                 rdlk_resp_err_cnsm,
  input                                                 rdlk_resp_err_flush,
  input                                                 be_ccen_err_cnsm,
  output logic                                          be_ccen_err_vld,
  output logic [2:0]                                    be_ccen_err_data,
  output logic [3:0]                                    be_ccen_err_chid,
  output logic [$clog2(`CHN_REQID_MAX)-1:0]             be_ccen_err_reqid,
  input                                                 pichk_err_cnsm,
  output logic                                          pichk_err_vld,
  output logic [4:0]                                    pichk_err_data,
  output logic [3:0]                                    pichk_err_chid,
  output logic [$clog2(`CHN_REQID_MAX)-1:0]             pichk_err_reqid,
  output logic [10:0]                                   pichk_err_uid,
  output logic                                          pi_job_idle,
  input                                                 b0_sram_err_cnsm,
  output logic                                          b0_sram_err_vld,
  output logic [3:0]                                    b0_sram_err_chid,
  output logic [$clog2(`CHN_REQID_MAX)-1:0]             b0_sram_err_reqid,
  input                                                 b1_sram_err_cnsm,
  output logic                                          b1_sram_err_vld,
  output logic [3:0]                                    b1_sram_err_chid,
  output logic [$clog2(`CHN_REQID_MAX)-1:0]             b1_sram_err_reqid,
  input                                                 amst_h_err_cnsm,
  output logic                                          amst_h_err_vld,
  output logic [3:0]                                    amst_h_err_chid,
  output logic [$clog2(CHN_REQID_MAX)-1:0]              amst_h_err_reqid,
  input                                                 amst_cmb_err_cnsm,
  output logic                                          amst_cmb_err_vld,
  output logic [3:0]                                    amst_cmb_err_chid,
  output logic [$clog2(CHN_REQID_MAX)-1:0]              amst_cmb_err_reqid,
  output logic                                          errsts_clr,
  output logic [3:0]                                    errsts_clr_chid,
  output logic [$clog2(CHN_REQID_MAX)-1:0]              errsts_clr_reqid,
  output logic                                          errsts_rpt_vld,
  input                                                 errsts_rpt_cnsm,
  output logic [10:0]                                   errsts_rpt_uid,
  output logic [10:0]                                   errsts_rpt_data,

  output logic [BUF0_SEG_NUM_LOG2+BUF0_DATA_DEP_LOG2:0] buf00_sram_waddr,
  output logic                                          buf00_sram_wen,
  output logic [NVMC_DWID-1:0]                          buf00_sram_wdata,
  output logic [BUF0_SEG_NUM_LOG2+BUF0_DATA_DEP_LOG2:0] buf00_sram_raddr,
  output logic                                          buf00_sram_ren,
  input        [NVMC_DWID-1:0]                          buf00_sram_rdata,
  input        [1:0]                                    buf00_sram_ecc_errtp,
  output logic [BUF0_SEG_NUM_LOG2+BUF0_DATA_DEP_LOG2:0] buf01_sram_waddr,
  output logic                                          buf01_sram_wen,
  output logic [NVMC_DWID-1:0]                          buf01_sram_wdata,
  output logic [BUF0_SEG_NUM_LOG2+BUF0_DATA_DEP_LOG2:0] buf01_sram_raddr,
  output logic                                          buf01_sram_ren,
  input        [NVMC_DWID-1:0]                          buf01_sram_rdata,
  input        [1:0]                                    buf01_sram_ecc_errtp,
  output logic [BUF0_SEG_NUM_LOG2+BUF0_DATA_DEP_LOG2:0] buf02_sram_waddr,
  output logic                                          buf02_sram_wen,
  output logic [NVMC_DWID-1:0]                          buf02_sram_wdata,
  output logic [BUF0_SEG_NUM_LOG2+BUF0_DATA_DEP_LOG2:0] buf02_sram_raddr,
  output logic                                          buf02_sram_ren,
  input        [NVMC_DWID-1:0]                          buf02_sram_rdata,
  input        [1:0]                                    buf02_sram_ecc_errtp,
  output logic [BUF0_SEG_NUM_LOG2+BUF0_DATA_DEP_LOG2:0] buf03_sram_waddr,
  output logic                                          buf03_sram_wen,
  output logic [NVMC_DWID-1:0]                          buf03_sram_wdata,
  output logic [BUF0_SEG_NUM_LOG2+BUF0_DATA_DEP_LOG2:0] buf03_sram_raddr,
  output logic                                          buf03_sram_ren,
  input        [NVMC_DWID-1:0]                          buf03_sram_rdata,
  input        [1:0]                                    buf03_sram_ecc_errtp,
  output logic [BUF1_SEG_NUM_LOG2+BUF1_DATA_DEP_LOG2:0] buf1_sram_waddr,
  output logic                                          buf1_sram_wen,
  output logic [NVMC_DWID-1:0]                          buf1_sram_wdata,
  output logic [BUF1_SEG_NUM_LOG2+BUF1_DATA_DEP_LOG2:0] buf1_sram_raddr,
  output logic                                          buf1_sram_ren,
  input        [NVMC_DWID-1:0]                          buf1_sram_rdata,
  input        [1:0]                                    buf1_sram_ecc_errtp,

  input        [2047:0]                                 uid_exec_err_avail,
  input        [11:0]                                     chn_errsts[15:0][CHN_REQID_MAX-1:0],

  input                                                 clk,
  input                                                 rst_n
);

`define NVMC_DRBB_DEF_STRUCT
`include "nvmc_drbb_def.svh"
`undef NVMC_DRBB_DEF_STRUCT
localparam MAX_META_SIZE                = 128;
localparam DWID_BYTENUM                 = NVMC_DWID/8;
localparam BUF0_META_DEP_LOG2           = $clog2(MAX_META_SIZE*8/DWID_BYTENUM);
localparam BUF1_META_DEP_LOG2           = $clog2(MAX_META_SIZE*8/DWID_BYTENUM);
localparam BUF0_SEG_RSV_QUEUE_DWID      = BUF0_SEG_NUM_LOG2+7;
localparam BUF0_SEG_RSV_QUEUE_DEPLOG    = 1;
localparam BUF0_SEG_RSV_QUEUE_DEPTH     = 2**BUF0_SEG_RSV_QUEUE_DEPLOG;
localparam BUF1_SEG_RSV_QUEUE_DWID      = BUF1_SEG_NUM_LOG2+36+$clog2(CHN_REQID_MAX);
localparam BUF1_SEG_RSV_QUEUE_DEPLOG    = 1;
localparam BUF1_SEG_RSV_QUEUE_DEPTH     = 2**BUF1_SEG_RSV_QUEUE_DEPLOG;
localparam BUF1_RSV_KEYID_QUEUEU_DWID   = $clog2(CHN_REQID_MAX)+32;
localparam BUF1_RSV_KEYID_QUEUEU_DEPLOG = 1;
localparam BUF1_RSV_KEYID_QUEUEU_DEPTH  = 2**BUF1_SEG_RSV_QUEUE_DEPLOG;
localparam LKFIFO_ODWID                 = 128;

logic [CHNUM-1:0]                     chn_lkfifo_pop;
logic [CHNUM-1:0]                     chn_lkfifo_empty;
logic [LKFIFO_ODWID-1:0]              chn_lkfifo_dout[CHNUM-1:0];
logic [7:0]                           chn_req_nlb_reg[CHNUM-1:0];
logic [CHNUM-1:0]                     chn_rtry_lst_reg;
logic [CHNUM-1:0]                     chn_req_nlb_reg_vld;
logic [CHNUM-1:0]                     chn_req_nlb_reg_cnsm;
ctrl_link_s                                chn_ctrllk_reg[CHNUM-1:0];
pi_link_f_s                                chn_piflk_reg[CHNUM-1:0];
pi_link_s_s                                chn_pislk_reg[CHNUM-1:0];
logic [CHNUM-1:0]                     chn_baselk_reg_vld;
logic [CHNUM-1:0]                     chn_baselk_reg_cnsm;
logic [CHN_REQID_MAX-1:0]             req_id_exec_err_avail[CHNUM-1:0];

logic                                 buf00_seg_rsv_queue_push;
logic                                 buf00_seg_rsv_queue_pop;
logic                                 buf00_seg_rsv_queue_full;
logic                                 buf00_seg_rsv_queue_empty;
buf0_seg_rsv_queue_s                       buf00_seg_rsv_queue_din;
buf0_seg_rsv_queue_s                       buf00_seg_rsv_queue_dout;
logic [BUF0_SEG_RSV_QUEUE_DEPLOG-1:0] buf00_seg_rsv_queue_avail;
logic                                 buf01_seg_rsv_queue_push;
logic                                 buf01_seg_rsv_queue_pop;
logic                                 buf01_seg_rsv_queue_full;
logic                                 buf01_seg_rsv_queue_empty;
buf0_seg_rsv_queue_s                       buf01_seg_rsv_queue_din;
buf0_seg_rsv_queue_s                       buf01_seg_rsv_queue_dout;
logic [BUF0_SEG_RSV_QUEUE_DEPLOG-1:0] buf01_seg_rsv_queue_avail;
logic                                 buf02_seg_rsv_queue_push;
logic                                 buf02_seg_rsv_queue_pop;
logic                                 buf02_seg_rsv_queue_full;
logic                                 buf02_seg_rsv_queue_empty;
buf0_seg_rsv_queue_s                       buf02_seg_rsv_queue_din;
buf0_seg_rsv_queue_s                       buf02_seg_rsv_queue_dout;
logic [BUF0_SEG_RSV_QUEUE_DEPLOG-1:0] buf02_seg_rsv_queue_avail;
logic                                 buf03_seg_rsv_queue_push;
logic                                 buf03_seg_rsv_queue_pop;
logic                                 buf03_seg_rsv_queue_full;
logic                                 buf03_seg_rsv_queue_empty;
buf0_seg_rsv_queue_s                       buf03_seg_rsv_queue_din;
buf0_seg_rsv_queue_s                       buf03_seg_rsv_queue_dout;
logic [BUF0_SEG_RSV_QUEUE_DEPLOG-1:0] buf03_seg_rsv_queue_avail;
logic                                 buf1_seg_rsv_queue_push;
logic                                 buf1_seg_rsv_queue_pop;
logic                                 buf1_seg_rsv_queue_full;
logic                                 buf1_seg_rsv_queue_empty;
buf1_seg_rsv_queue_s                       buf1_seg_rsv_queue_din;
buf1_seg_rsv_queue_s                       buf1_seg_rsv_queue_dout;

logic                                 buf1_rsv_keyid_queue_push;
logic                                 buf1_rsv_keyid_queue_pop;
logic                                 buf1_rsv_keyid_queue_full;
logic                                 buf1_rsv_keyid_queue_empty;
buf1_rsv_keyid_queue_s                     buf1_rsv_keyid_queue_din;
buf1_rsv_keyid_queue_s                     buf1_rsv_keyid_queue_dout;

logic                                 buf00_seg_aval_ok;
logic [BUF0_SEG_NUM_LOG2-1:0]         buf00_seg_aval_idx;
logic                                 buf00_seg_aval_cnsm;
logic [BUF0_SEG_NUM_LOG2:0]           buf00_seg_aval_cnt;
logic                                 buf00_push_en;
logic [BUF0_SEG_NUM_LOG2-1:0]         buf00_push_seg;
logic [BUF0_DATA_DEP_LOG2:0]          buf00_push_ptr;
logic [NVMC_DWID-1:0]                 buf00_push_data;
logic                                 buf00_push_ord_sel;
logic                                 buf00_push_ord_full;
logic                                 buf00_pop_en;
logic [BUF0_SEG_NUM_LOG2-1:0]         buf00_pop_seg;
logic [BUF0_DATA_DEP_LOG2:0]          buf00_pop_ptr;
logic                                 buf00_pop_ord_sel;
logic                                 buf00_pop_ord_empty;
logic                                 buf00_pop_dvld;
logic [NVMC_DWID-1:0]                 buf00_pop_data;
logic [1:0]                           buf00_pop_eccsts;
logic                                 buf00_seg_rls_en;
logic [BUF0_SEG_NUM_LOG2-1:0]         buf00_seg_rls_idx;
logic                                 buf01_seg_aval_ok;
logic [BUF0_SEG_NUM_LOG2-1:0]         buf01_seg_aval_idx;
logic                                 buf01_seg_aval_cnsm;
logic [BUF0_SEG_NUM_LOG2:0]           buf01_seg_aval_cnt;
logic                                 buf01_push_en;
logic [BUF0_SEG_NUM_LOG2-1:0]         buf01_push_seg;
logic [BUF0_DATA_DEP_LOG2:0]          buf01_push_ptr;
logic [NVMC_DWID-1:0]                 buf01_push_data;
logic                                 buf01_push_ord_sel;
logic                                 buf01_push_ord_full;
logic                                 buf01_pop_en;
logic [BUF0_SEG_NUM_LOG2-1:0]         buf01_pop_seg;
logic [BUF0_DATA_DEP_LOG2:0]          buf01_pop_ptr;
logic                                 buf01_pop_ord_sel;
logic                                 buf01_pop_ord_empty;
logic                                 buf01_pop_dvld;
logic [NVMC_DWID-1:0]                 buf01_pop_data;
logic [1:0]                           buf01_pop_eccsts;
logic                                 buf01_seg_rls_en;
logic [BUF0_SEG_NUM_LOG2-1:0]         buf01_seg_rls_idx;
logic                                 buf02_seg_aval_ok;
logic [BUF0_SEG_NUM_LOG2-1:0]         buf02_seg_aval_idx;
logic                                 buf02_seg_aval_cnsm;
logic [BUF0_SEG_NUM_LOG2:0]           buf02_seg_aval_cnt;
logic                                 buf02_push_en;
logic [BUF0_SEG_NUM_LOG2-1:0]         buf02_push_seg;
logic [BUF0_DATA_DEP_LOG2:0]          buf02_push_ptr;
logic [NVMC_DWID-1:0]                 buf02_push_data;
logic                                 buf02_push_ord_sel;
logic                                 buf02_push_ord_full;
logic                                 buf02_pop_en;
logic [BUF0_SEG_NUM_LOG2-1:0]         buf02_pop_seg;
logic [BUF0_DATA_DEP_LOG2:0]          buf02_pop_ptr;
logic                                 buf02_pop_ord_sel;
logic                                 buf02_pop_ord_empty;
logic                                 buf02_pop_dvld;
logic [NVMC_DWID-1:0]                 buf02_pop_data;
logic [1:0]                           buf02_pop_eccsts;
logic                                 buf02_seg_rls_en;
logic [BUF0_SEG_NUM_LOG2-1:0]         buf02_seg_rls_idx;
logic                                 buf03_seg_aval_ok;
logic [BUF0_SEG_NUM_LOG2-1:0]         buf03_seg_aval_idx;
logic                                 buf03_seg_aval_cnsm;
logic [BUF0_SEG_NUM_LOG2:0]           buf03_seg_aval_cnt;
logic                                 buf03_push_en;
logic [BUF0_SEG_NUM_LOG2-1:0]         buf03_push_seg;
logic [BUF0_DATA_DEP_LOG2:0]          buf03_push_ptr;
logic [NVMC_DWID-1:0]                 buf03_push_data;
logic                                 buf03_push_ord_sel;
logic                                 buf03_push_ord_full;
logic                                 buf03_pop_en;
logic [BUF0_SEG_NUM_LOG2-1:0]         buf03_pop_seg;
logic [BUF0_DATA_DEP_LOG2:0]          buf03_pop_ptr;
logic                                 buf03_pop_ord_sel;
logic                                 buf03_pop_ord_empty;
logic                                 buf03_pop_dvld;
logic [NVMC_DWID-1:0]                 buf03_pop_data;
logic [1:0]                           buf03_pop_eccsts;
logic                                 buf03_seg_rls_en;
logic [BUF0_SEG_NUM_LOG2-1:0]         buf03_seg_rls_idx;

logic                                 buf1_seg_aval_ok;
logic [BUF0_SEG_NUM_LOG2-1:0]         buf1_seg_aval_idx;
logic                                 buf1_seg_aval_cnsm;
logic [BUF0_SEG_NUM_LOG2:0]           buf1_seg_aval_cnt;
logic                                 buf1_push_en;
logic [BUF0_SEG_NUM_LOG2-1:0]         buf1_push_seg;
logic [BUF0_DATA_DEP_LOG2:0]          buf1_push_ptr;
logic [NVMC_DWID-1:0]                 buf1_push_data;
logic                                 buf1_push_ord_sel;
logic                                 buf1_push_ord_full;
logic                                 buf1_pop_en;
logic [BUF0_SEG_NUM_LOG2-1:0]         buf1_pop_seg;
logic [BUF0_DATA_DEP_LOG2:0]          buf1_pop_ptr;
logic                                 buf1_pop_ord_sel;
logic                                 buf1_pop_ord_empty;
logic                                 buf1_pop_dvld;
logic [NVMC_DWID-1:0]                 buf1_pop_data;
logic [1:0]                           buf1_pop_eccsts;
logic                                 buf1_seg_rls_en;
logic [BUF0_SEG_NUM_LOG2-1:0]         buf1_seg_rls_idx;

logic [AXIM_H_WR_AWID-1:0]            xc_trans_addr;
logic [31:0]                          xc_trans_size;
logic                                 xc_trans_push_req;
logic                                 xc_trans_push_ack;
logic [10:0]                          xc_trans_uid;
logic [BUF1_SEG_NUM_LOG2-1:0]         xc_trans_seg_num;
logic [3:0]                           xc_trans_chid;
logic                                 xc_trans_lba_last_tr;
logic [6:0]                           xc_trans_ctrl_id;
logic                                 xc_trans_port_id;
logic [$clog2(CHN_REQID_MAX)-1:0]     xc_trans_req_id;
logic [3:0]                           xc_trans_dpkg_nlb;
logic                                 xc_trans_last_lba;


nvmc_drbb_rcv #(
  .CHNUM                     (CHNUM                    ),
  .CHN_REQID_MAX             (CHN_REQID_MAX            ),
  .NFC_INFO_DWID             (NFC_INFO_DWID            ),
  .NFC_DWID                  (NFC_DWID                 ),
  .NVMC_DWID                 (NVMC_DWID                ),
  .AXIM_CMD_RD_AID           (AXIM_CMD_RD_AID          ),
  .AXIM_CMD_RD_AWID          (AXIM_CMD_RD_AWID         ),
  .AXIM_CMD_RD_SIZE          (AXIM_CMD_RD_SIZE         ),
  .AXIM_CMD_RD_DWID          (AXIM_CMD_RD_DWID         ),
  .BUF0_DATA_DEP_LOG2        (BUF0_DATA_DEP_LOG2       ),
  .BUF0_SEG_RSV_QUEUE_DEPLOG (BUF0_SEG_RSV_QUEUE_DEPLOG)
  ) u_drbb_rcv (
  .drbb_be0_req              (drbb_be0_req             ),
  .drbb_be0_req_info         (drbb_be0_req_info        ),
  .drbb_be0_ack              (drbb_be0_ack             ),
  .drbb_be0_din              (drbb_be0_din             ),
  .drbb_be0_din_chid         (drbb_be0_din_chid        ),
  .drbb_be0_din_nlb          (drbb_be0_din_nlb         ),
  .drbb_be0_ecc_sts          (drbb_be0_ecc_sts         ),
  .drbb_be0_din_vld          (drbb_be0_din_vld         ),
  .drbb_be0_din_rdy          (drbb_be0_din_rdy         ),
  .drbb_be0_din_fst          (drbb_be0_din_fst         ),
  .drbb_be0_din_lst          (drbb_be0_din_lst         ),
  .drbb_be1_req              (drbb_be1_req             ),
  .drbb_be1_req_info         (drbb_be1_req_info        ),
  .drbb_be1_ack              (drbb_be1_ack             ),
  .drbb_be1_din_chid         (drbb_be1_din_chid        ),
  .drbb_be1_din_nlb          (drbb_be1_din_nlb         ),
  .drbb_be1_ecc_sts          (drbb_be1_ecc_sts         ),
  .drbb_be1_din              (drbb_be1_din             ),
  .drbb_be1_din_vld          (drbb_be1_din_vld         ),
  .drbb_be1_din_rdy          (drbb_be1_din_rdy         ),
  .drbb_be1_din_fst          (drbb_be1_din_fst         ),
  .drbb_be1_din_lst          (drbb_be1_din_lst         ),
  .drbb_be2_req              (drbb_be2_req             ),
  .drbb_be2_req_info         (drbb_be2_req_info        ),
  .drbb_be2_ack              (drbb_be2_ack             ),
  .drbb_be2_din_chid         (drbb_be2_din_chid        ),
  .drbb_be2_din_nlb          (drbb_be2_din_nlb         ),
  .drbb_be2_ecc_sts          (drbb_be2_ecc_sts         ),
  .drbb_be2_din              (drbb_be2_din             ),
  .drbb_be2_din_vld          (drbb_be2_din_vld         ),
  .drbb_be2_din_rdy          (drbb_be2_din_rdy         ),
  .drbb_be2_din_fst          (drbb_be2_din_fst         ),
  .drbb_be2_din_lst          (drbb_be2_din_lst         ),
  .drbb_be3_req              (drbb_be3_req             ),
  .drbb_be3_req_info         (drbb_be3_req_info        ),
  .drbb_be3_ack              (drbb_be3_ack             ),
  .drbb_be3_din_chid         (drbb_be3_din_chid        ),
  .drbb_be3_din_nlb          (drbb_be3_din_nlb         ),
  .drbb_be3_ecc_sts          (drbb_be3_ecc_sts         ),
  .drbb_be3_din              (drbb_be3_din             ),
  .drbb_be3_din_vld          (drbb_be3_din_vld         ),
  .drbb_be3_din_rdy          (drbb_be3_din_rdy         ),
  .drbb_be3_din_fst          (drbb_be3_din_fst         ),
  .drbb_be3_din_lst          (drbb_be3_din_lst         ),
  .drbb_mrd_req              (amst_cmd_rd_req          ),
  .drbb_mrd_ack              (amst_cmd_rd_ack          ),
  .drbb_mrd_reqid            (amst_cmd_rd_intid        ),
  .drbb_mrd_addr             (amst_cmd_rd_addr         ),
  .drbb_mrd_size             (amst_cmd_rd_size         ),
  .drbb_mrd_data             (amst_cmd_rd_data         ),
  .drbb_mrd_valid            (amst_cmd_rd_valid        ),
  .drbb_mrd_resp             (amst_cmd_rd_resp         ),
  .drbb_mrd_retnid           (amst_cmd_rd_retnid       ),
  .drbb_mrd_eop              (amst_cmd_rd_eop          ),
  .rdlk_resp_err_addr        (rdlk_resp_err_addr       ),
  .rdlk_resp_err_vld         (rdlk_resp_err_vld        ),
  .rdlk_resp_err_vld_de      (rdlk_resp_err_vld_de     ),
  .rdlk_resp_err_more        (rdlk_resp_err_more       ),
  .rdlk_resp_err_more_de     (rdlk_resp_err_more_de    ),
  .rdlk_resp_err_cnsm        (rdlk_resp_err_cnsm       ),
  .rdlk_resp_err_flush       (rdlk_resp_err_flush      ),
  .slk_base_addr_h           (slk_base_addr_h          ),
  .slk_base_addr_l           (slk_base_addr_l          ),
  .hlk_base_addr_h           (hlk_base_addr_h          ),
  .hlk_base_addr_l           (hlk_base_addr_l          ),
  .chn_lkfifo_pop            (chn_lkfifo_pop           ),
  .chn_lkfifo_empty          (chn_lkfifo_empty         ),
  .chn_lkfifo_dout           (chn_lkfifo_dout          ),
  .chn_req_nlb_reg           (chn_req_nlb_reg          ),
  .chn_rtry_lst_reg          (chn_rtry_lst_reg         ),
  .chn_req_nlb_reg_vld       (chn_req_nlb_reg_vld      ),
  .chn_req_nlb_reg_cnsm      (chn_req_nlb_reg_cnsm     ),
  .chn_ctrllk_reg            (chn_ctrllk_reg           ),
  .chn_piflk_reg             (chn_piflk_reg            ),
  .chn_pislk_reg             (chn_pislk_reg            ),
  .chn_baselk_reg_vld        (chn_baselk_reg_vld       ),
  .chn_baselk_reg_cnsm       (chn_baselk_reg_cnsm      ),
  .req_id_exec_err_avail     (req_id_exec_err_avail    ),
  .buf00_seg_aval_cnsm       (buf00_seg_aval_cnsm      ),
  .buf00_seg_aval_ok         (buf00_seg_aval_ok        ),
  .buf00_seg_aval_idx        (buf00_seg_aval_idx       ),
  .buf00_seg_aval_cnt        (buf00_seg_aval_cnt       ),
  .buf00_push_en             (buf00_push_en            ),
  .buf00_push_seg            (buf00_push_seg           ),
  .buf00_push_ptr            (buf00_push_ptr           ),
  .buf00_push_data           (buf00_push_data          ),
  .buf00_push_ord_sel        (buf00_push_ord_sel       ),
  .buf01_seg_aval_cnsm       (buf01_seg_aval_cnsm      ),
  .buf01_seg_aval_ok         (buf01_seg_aval_ok        ),
  .buf01_seg_aval_idx        (buf01_seg_aval_idx       ),
  .buf01_seg_aval_cnt        (buf01_seg_aval_cnt       ),
  .buf01_push_en             (buf01_push_en            ),
  .buf01_push_seg            (buf01_push_seg           ),
  .buf01_push_ptr            (buf01_push_ptr           ),
  .buf01_push_data           (buf01_push_data          ),
  .buf01_push_ord_sel        (buf01_push_ord_sel       ),
  .buf02_seg_aval_cnsm       (buf02_seg_aval_cnsm      ),
  .buf02_seg_aval_ok         (buf02_seg_aval_ok        ),
  .buf02_seg_aval_idx        (buf02_seg_aval_idx       ),
  .buf02_seg_aval_cnt        (buf02_seg_aval_cnt       ),
  .buf02_push_en             (buf02_push_en            ),
  .buf02_push_seg            (buf02_push_seg           ),
  .buf02_push_ptr            (buf02_push_ptr           ),
  .buf02_push_data           (buf02_push_data          ),
  .buf02_push_ord_sel        (buf02_push_ord_sel       ),
  .buf03_seg_aval_cnsm       (buf03_seg_aval_cnsm      ),
  .buf03_seg_aval_ok         (buf03_seg_aval_ok        ),
  .buf03_seg_aval_idx        (buf03_seg_aval_idx       ),
  .buf03_seg_aval_cnt        (buf03_seg_aval_cnt       ),
  .buf03_push_en             (buf03_push_en            ),
  .buf03_push_seg            (buf03_push_seg           ),
  .buf03_push_ptr            (buf03_push_ptr           ),
  .buf03_push_data           (buf03_push_data          ),
  .buf03_push_ord_sel        (buf03_push_ord_sel       ),
  .buf00_seg_rsv_queue_full  (buf00_seg_rsv_queue_full ),
  .buf00_seg_rsv_queue_push  (buf00_seg_rsv_queue_push ),
  .buf00_seg_rsv_queue_din   (buf00_seg_rsv_queue_din  ),
  .buf00_seg_rsv_queue_avail (buf00_seg_rsv_queue_avail),
  .buf01_seg_rsv_queue_full  (buf01_seg_rsv_queue_full ),
  .buf01_seg_rsv_queue_push  (buf01_seg_rsv_queue_push ),
  .buf01_seg_rsv_queue_din   (buf01_seg_rsv_queue_din  ),
  .buf01_seg_rsv_queue_avail (buf01_seg_rsv_queue_avail),
  .buf02_seg_rsv_queue_full  (buf02_seg_rsv_queue_full ),
  .buf02_seg_rsv_queue_push  (buf02_seg_rsv_queue_push ),
  .buf02_seg_rsv_queue_din   (buf02_seg_rsv_queue_din  ),
  .buf02_seg_rsv_queue_avail (buf02_seg_rsv_queue_avail),
  .buf03_seg_rsv_queue_full  (buf03_seg_rsv_queue_full ),
  .buf03_seg_rsv_queue_push  (buf03_seg_rsv_queue_push ),
  .buf03_seg_rsv_queue_din   (buf03_seg_rsv_queue_din  ),
  .buf03_seg_rsv_queue_avail (buf03_seg_rsv_queue_avail),
  .clk                       (clk                      ),
  .rst_n                     (rst_n                    )
);

nvmc_drbb_sec_proc #(
  .CTRL_NUM           (CTRL_NUM          ),
  .CHNUM              (CHNUM             ),
  .CHN_REQID_MAX      (CHN_REQID_MAX     ),
  .LKFIFO_ODWID       (LKFIFO_ODWID      ),
  .DECRY_INFO_DWID    (DECRY_INFO_DWID   ),
  .NVMC_DWID          (NVMC_DWID         ),
  .BUF0_SEG_NUM_LOG2  (BUF0_SEG_NUM_LOG2 ),
  .BUF0_DATA_DEP_LOG2 (BUF0_DATA_DEP_LOG2),
  .BUF0_META_DEP_LOG2 (BUF0_META_DEP_LOG2),
  .BUF1_SEG_NUM_LOG2  (BUF1_SEG_NUM_LOG2 ),
  .BUF1_DATA_DEP_LOG2 (BUF1_DATA_DEP_LOG2),
  .BUF1_META_DEP_LOG2 (BUF1_META_DEP_LOG2)
  ) u_drbb_sec_proc (
  .chn_ctrllk_reg            (chn_ctrllk_reg           ),
  .chn_piflk_reg             (chn_piflk_reg            ),
  .chn_pislk_reg             (chn_pislk_reg            ),
  .chn_baselk_reg_vld        (chn_baselk_reg_vld       ),
  .chn_baselk_reg_cnsm       (chn_baselk_reg_cnsm      ),
  .chn_req_nlb_reg_vld       (chn_req_nlb_reg_vld      ),
  .chn_req_nlb_reg_cnsm      (chn_req_nlb_reg_cnsm     ),
  .chn_req_nlb_reg           (chn_req_nlb_reg          ),
  .chn_rtry_lst_reg          (chn_rtry_lst_reg         ),
  .buf00_pop_en              (buf00_pop_en             ),
  .buf00_pop_seg             (buf00_pop_seg            ),
  .buf00_pop_ptr             (buf00_pop_ptr            ),
  .buf00_pop_ord_sel         (buf00_pop_ord_sel        ),
  .buf00_pop_ord_empty       (buf00_pop_ord_empty      ),
  .buf00_pop_dvld            (buf00_pop_dvld           ),
  .buf00_pop_data            (buf00_pop_data           ),
  .buf00_pop_eccsts          (buf00_pop_eccsts         ),
  .buf00_seg_rls_en          (buf00_seg_rls_en         ),
  .buf00_seg_rls_idx         (buf00_seg_rls_idx        ),
  .buf01_pop_en              (buf01_pop_en             ),
  .buf01_pop_seg             (buf01_pop_seg            ),
  .buf01_pop_ptr             (buf01_pop_ptr            ),
  .buf01_pop_ord_sel         (buf01_pop_ord_sel        ),
  .buf01_pop_ord_empty       (buf01_pop_ord_empty      ),
  .buf01_pop_dvld            (buf01_pop_dvld           ),
  .buf01_pop_data            (buf01_pop_data           ),
  .buf01_pop_eccsts          (buf01_pop_eccsts         ),
  .buf01_seg_rls_en          (buf01_seg_rls_en         ),
  .buf01_seg_rls_idx         (buf01_seg_rls_idx        ),
  .buf02_pop_en              (buf02_pop_en             ),
  .buf02_pop_seg             (buf02_pop_seg            ),
  .buf02_pop_ptr             (buf02_pop_ptr            ),
  .buf02_pop_ord_sel         (buf02_pop_ord_sel        ),
  .buf02_pop_ord_empty       (buf02_pop_ord_empty      ),
  .buf02_pop_dvld            (buf02_pop_dvld           ),
  .buf02_pop_data            (buf02_pop_data           ),
  .buf02_pop_eccsts          (buf02_pop_eccsts         ),
  .buf02_seg_rls_en          (buf02_seg_rls_en         ),
  .buf02_seg_rls_idx         (buf02_seg_rls_idx        ),
  .buf03_pop_en              (buf03_pop_en             ),
  .buf03_pop_seg             (buf03_pop_seg            ),
  .buf03_pop_ptr             (buf03_pop_ptr            ),
  .buf03_pop_ord_sel         (buf03_pop_ord_sel        ),
  .buf03_pop_ord_empty       (buf03_pop_ord_empty      ),
  .buf03_pop_dvld            (buf03_pop_dvld           ),
  .buf03_pop_data            (buf03_pop_data           ),
  .buf03_pop_eccsts          (buf03_pop_eccsts         ),
  .buf03_seg_rls_en          (buf03_seg_rls_en         ),
  .buf03_seg_rls_idx         (buf03_seg_rls_idx        ),
  .buf00_seg_rsv_queue_empty (buf00_seg_rsv_queue_empty),
  .buf00_seg_rsv_queue_pop   (buf00_seg_rsv_queue_pop  ),
  .buf00_seg_rsv_queue_dout  (buf00_seg_rsv_queue_dout ),
  .buf01_seg_rsv_queue_empty (buf01_seg_rsv_queue_empty),
  .buf01_seg_rsv_queue_pop   (buf01_seg_rsv_queue_pop  ),
  .buf01_seg_rsv_queue_dout  (buf01_seg_rsv_queue_dout ),
  .buf02_seg_rsv_queue_empty (buf02_seg_rsv_queue_empty),
  .buf02_seg_rsv_queue_pop   (buf02_seg_rsv_queue_pop  ),
  .buf02_seg_rsv_queue_dout  (buf02_seg_rsv_queue_dout ),
  .buf03_seg_rsv_queue_empty (buf03_seg_rsv_queue_empty),
  .buf03_seg_rsv_queue_pop   (buf03_seg_rsv_queue_pop  ),
  .buf03_seg_rsv_queue_dout  (buf03_seg_rsv_queue_dout ),
  .decry_arb_req             (decry_arb_req            ),
  .decry_arb_ack             (decry_arb_ack            ),
  .decry_req                 (decry_req                ),
  .decry_ack                 (decry_ack                ),
  .decry_req_info            (decry_req_info           ),
  .decry_din                 (decry_din                ),
  .decry_din_vld             (decry_din_vld            ),
  .decry_din_rdy             (decry_din_rdy            ),
  .decry_dout                (decry_dout               ),
  .decry_dout_vld            (decry_dout_vld           ),
  .decry_dout_rdy            (decry_dout_rdy           ),
  .decry_xts_tw_data         (decry_xts_tw_data        ),
  .decry_xts_tw_mem_id       (decry_xts_tw_mem_id      ),
  .decry_xts_tw_algo         (decry_xts_tw_algo        ),
  .decry_xts_tw_key_id       (decry_xts_tw_key_id      ),
  .decry_xts_tw_push         (decry_xts_tw_push        ),
  .pi_req                    (pi_req                   ),
  .pi_ack                    (pi_ack                   ),
  .pi_req_info               (pi_req_info              ),
  .pi_din                    (pi_din                   ),
  .pi_din_vld                (pi_din_vld               ),
  .pi_din_rdy                (pi_din_rdy               ),
  .pi_dout                   (pi_dout                  ),
  .pi_dout_vld               (pi_dout_vld              ),
  .pi_dout_rdy               (pi_dout_rdy              ),
  .pichk_sts_data            (pichk_sts_data           ),
  .pichk_sts_vld             (pichk_sts_vld            ),
  .pichk_sts_rdy             (pichk_sts_rdy            ),
  .buf1_seg_aval_ok          (buf1_seg_aval_ok         ),
  .buf1_seg_aval_idx         (buf1_seg_aval_idx        ),
  .buf1_seg_aval_cnsm        (buf1_seg_aval_cnsm       ),
  .buf1_seg_aval_cnt         (buf1_seg_aval_cnt        ),
  .buf1_push_en              (buf1_push_en             ),
  .buf1_push_seg             (buf1_push_seg            ),
  .buf1_push_ptr             (buf1_push_ptr            ),
  .buf1_push_data            (buf1_push_data           ),
  .buf1_push_ord_sel         (buf1_push_ord_sel        ),
  .buf1_push_ord_full        (buf1_push_ord_full       ),
  .buf1_seg_rsv_queue_full   (buf1_seg_rsv_queue_full  ),
  .buf1_seg_rsv_queue_empty  (buf1_seg_rsv_queue_empty ),
  .buf1_seg_rsv_queue_push   (buf1_seg_rsv_queue_push  ),
  .buf1_seg_rsv_queue_din    (buf1_seg_rsv_queue_din   ),
  .buf1_rsv_keyid_queue_full (buf1_rsv_keyid_queue_full),
  .buf1_rsv_keyid_queue_push (buf1_rsv_keyid_queue_push),
  .buf1_rsv_keyid_queue_din  (buf1_rsv_keyid_queue_din ),
  .be_ccen_err_cnsm          (be_ccen_err_cnsm         ),
  .be_ccen_err_vld           (be_ccen_err_vld          ),
  .be_ccen_err_data          (be_ccen_err_data         ),
  .be_ccen_err_chid          (be_ccen_err_chid         ),
  .be_ccen_err_reqid         (be_ccen_err_reqid        ),
  .pichk_err_cnsm            (pichk_err_cnsm           ),
  .pichk_err_vld             (pichk_err_vld            ),
  .pichk_err_data            (pichk_err_data           ),
  .pichk_err_chid            (pichk_err_chid           ),
  .pichk_err_reqid           (pichk_err_reqid          ),
  .pichk_err_uid             (pichk_err_uid            ),
  .pi_job_idle               (pi_job_idle              ),
  .b0_sram_err_cnsm          (b0_sram_err_cnsm         ),
  .b0_sram_err_vld           (b0_sram_err_vld          ),
  .b0_sram_err_chid          (b0_sram_err_chid         ),
  .b0_sram_err_reqid         (b0_sram_err_reqid        ),
  .uid_exec_err_avail        (uid_exec_err_avail       ),
  .req_id_exec_err_avail     (req_id_exec_err_avail    ),
  .chn_errsts                (chn_errsts               ),
  .csr_ctrlx_en              (csr_ctrlx_en             ),
  .clk                       (clk                      ),
  .rst_n                     (rst_n                    )
);

nvmc_drbb_link_parse #(
  .CHN_REQID_MAX           (CHN_REQID_MAX          ),
  .BUF1_SEG_NUM_LOG2       (BUF1_SEG_NUM_LOG2      ),
  .BUF1_SEG_RSV_QUEUE_DWID (BUF1_SEG_RSV_QUEUE_DWID),
  .LKFIFO_ODWID            (LKFIFO_ODWID           ),
  .AXIM_H_WR_AWID          (AXIM_H_WR_AWID         ),
  .CHNUM                   (CHNUM                  )
  ) u_drbb_link_parse (
  .buf1_seg_rsv_queue_empty (buf1_seg_rsv_queue_empty),
  .buf1_seg_rsv_queue_pop   (buf1_seg_rsv_queue_pop  ),
  .buf1_seg_rsv_queue_dout  (buf1_seg_rsv_queue_dout ),
  .link_fifo_pop            (chn_lkfifo_pop          ),
  .link_fifo_empty          (chn_lkfifo_empty        ),
  .link_fifo_dout           (chn_lkfifo_dout         ),
  .trans_addr               (xc_trans_addr           ),
  .trans_size               (xc_trans_size           ),
  .trans_uid                (xc_trans_uid            ),
  .trans_seg_num            (xc_trans_seg_num        ),
  .trans_chid               (xc_trans_chid           ),
  .trans_lba_last_tr        (xc_trans_lba_last_tr    ),
  .trans_ctrl_id            (xc_trans_ctrl_id        ),
  .trans_port_id            (xc_trans_port_id        ),
  .trans_req_id             (xc_trans_req_id         ),
  .trans_dpkg_nlb           (xc_trans_dpkg_nlb       ),
  .trans_last_lba           (xc_trans_last_lba       ),
  .trans_push_req           (xc_trans_push_req       ),
  .trans_push_ack           (xc_trans_push_ack       ),
  .req_id_exec_err_avail    (req_id_exec_err_avail   ),
  .clk                      (clk                     ),
  .rst_n                    (rst_n                   )
);

nvmc_drbb_xfer_ctrl #(
  .CHNUM               (CHNUM              ),
  .CHN_REQID_MAX       (CHN_REQID_MAX      ),
  .AXIM_H_WR_AID       (AXIM_H_WR_AID      ),
  .AXIM_H_WR_AWID      (AXIM_H_WR_AWID     ),
  .AXIM_H_WR_SIZE      (AXIM_H_WR_SIZE     ),
  .AXIM_H_WR_USER_DWID (AXIM_H_WR_USER_DWID),
  .NVMC_DWID           (NVMC_DWID          ),
  .BUF1_SEG_NUM_LOG2   (BUF1_SEG_NUM_LOG2  ),
  .BUF1_META_DEP_LOG2  (BUF1_META_DEP_LOG2 )
  ) u_drbb_xfer_ctrl (
  .trans_push_req             (xc_trans_push_req         ),
  .trans_push_ack             (xc_trans_push_ack         ),
  .trans_addr                 (xc_trans_addr             ),
  .trans_size                 (xc_trans_size             ),
  .trans_uid                  (xc_trans_uid              ),
  .trans_seg_num              (xc_trans_seg_num          ),
  .trans_chid                 (xc_trans_chid             ),
  .trans_lba_last_tr          (xc_trans_lba_last_tr      ),
  .trans_ctrl_id              (xc_trans_ctrl_id          ),
  .trans_port_id              (xc_trans_port_id          ),
  .trans_req_id               (xc_trans_req_id           ),
  .trans_dpkg_nlb             (xc_trans_dpkg_nlb         ),
  .trans_last_lba             (xc_trans_last_lba         ),
  .buf1_pop_en                (buf1_pop_en               ),
  .buf1_pop_seg               (buf1_pop_seg              ),
  .buf1_pop_ptr               (buf1_pop_ptr              ),
  .buf1_pop_ord_sel           (buf1_pop_ord_sel          ),
  .buf1_pop_ord_empty         (buf1_pop_ord_empty        ),
  .buf1_pop_dvld              (buf1_pop_dvld             ),
  .buf1_pop_data              (buf1_pop_data             ),
  .buf1_pop_eccsts            (buf1_pop_eccsts           ),
  .buf1_seg_rls_en            (buf1_seg_rls_en           ),
  .buf1_seg_rls_idx           (buf1_seg_rls_idx          ),
  .buf1_rsv_keyid_queue_pop   (buf1_rsv_keyid_queue_pop  ),
  .buf1_rsv_keyid_queue_dout  (buf1_rsv_keyid_queue_dout ),
  .buf1_rsv_keyid_queue_empty (buf1_rsv_keyid_queue_empty),
  .amst_h_wr_req              (amst_h_wr_req             ),
  .amst_h_wr_ack              (amst_h_wr_ack             ),
  .amst_h_wr_intid            (amst_h_wr_intid           ),
  .amst_h_wr_addr             (amst_h_wr_addr            ),
  .amst_h_wr_user             (amst_h_wr_user            ),
  .amst_h_wr_size             (amst_h_wr_size            ),
  .amst_h_wr_data             (amst_h_wr_data            ),
  .amst_h_wr_bresp            (amst_h_wr_bresp           ),
  .amst_h_wr_bretnid          (amst_h_wr_bretnid         ),
  .amst_h_wr_bvalid           (amst_h_wr_bvalid          ),
  .amst_h_wr_bready           (amst_h_wr_bready          ),
  .amst_h_err_cnsm            (amst_h_err_cnsm           ),
  .amst_h_err_vld             (amst_h_err_vld            ),
  .amst_h_err_chid            (amst_h_err_chid           ),
  .amst_h_err_reqid           (amst_h_err_reqid          ),
  .amst_cmb_err_cnsm          (amst_cmb_err_cnsm         ),
  .amst_cmb_err_vld           (amst_cmb_err_vld          ),
  .amst_cmb_err_chid          (amst_cmb_err_chid         ),
  .amst_cmb_err_reqid         (amst_cmb_err_reqid        ),
  .b1_sram_err_cnsm           (b1_sram_err_cnsm          ),
  .b1_sram_err_vld            (b1_sram_err_vld           ),
  .pichk_err_vld              (pichk_err_vld             ),
  .pichk_err_uid              (pichk_err_uid             ),
  .pichk_err_data             (pichk_err_data            ),
  .pi_job_idle                (pi_job_idle               ),
  .b1_sram_err_chid           (b1_sram_err_chid          ),
  .b1_sram_err_reqid          (b1_sram_err_reqid         ),
  .errsts_clr                 (errsts_clr                ),
  .errsts_clr_chid            (errsts_clr_chid           ),
  .errsts_clr_reqid           (errsts_clr_reqid          ),
  .errsts_rpt_vld             (errsts_rpt_vld            ),
  .errsts_rpt_cnsm            (errsts_rpt_cnsm           ),
  .errsts_rpt_uid             (errsts_rpt_uid            ),
  .errsts_rpt_data            (errsts_rpt_data           ),
  .cq_req                     (cq_req                    ),
  .cq_req_uid                 (cq_req_uid                ),
  .cq_req_len                 (cq_req_len                ),
  .cq_ack                     (cq_ack                    ),
  .cfg_max_burst_size         (cfg_max_burst_size        ),
  .ctrl0_cmb_en               (ctrl0_cmb_en              ),
  .ctrl0_cmb_start_addr       (ctrl0_cmb_start_addr      ),
  .ctrl0_cmb_end_addr         (ctrl0_cmb_end_addr        ),
  .ctrl64_cmb_en              (ctrl64_cmb_en             ),
  .ctrl64_cmb_start_addr      (ctrl64_cmb_start_addr     ),
  .ctrl64_cmb_end_addr        (ctrl64_cmb_end_addr       ),
  .ctrl0_pmr_en               (ctrl0_pmr_en              ),
  .ctrl0_pmr_start_addr       (ctrl0_pmr_start_addr      ),
  .ctrl0_pmr_end_addr         (ctrl0_pmr_end_addr        ),
  .ctrl64_pmr_en              (ctrl64_pmr_en             ),
  .ctrl64_pmr_start_addr      (ctrl64_pmr_start_addr     ),
  .ctrl64_pmr_end_addr        (ctrl64_pmr_end_addr       ),
  .uid_exec_err_avail         (uid_exec_err_avail        ),
  .req_id_exec_err_avail      (req_id_exec_err_avail     ),
  .chn_errsts                 (chn_errsts                ),
  .clk                        (clk                       ),
  .rst_n                      (rst_n                     )
);

nvmc_seg_buffer #(
  .SEG_NUM_LOG2  (BUF0_SEG_NUM_LOG2   ),
  .SEG_NUM       (2**BUF0_SEG_NUM_LOG2),
  .DATA_DEP_LOG2 (BUF0_DATA_DEP_LOG2  ),
  .META_PART_EN  (1                   ),
  .META_DEP_LOG2 (BUF0_META_DEP_LOG2  ),
  .ORDER_ACC     (0                   ),
  .DATAW         (NVMC_DWID           )
  ) u_buf00_seg_buffer (
  .seg_aval_cnsm  (buf00_seg_aval_cnsm ),
  .seg_aval_ok    (buf00_seg_aval_ok   ),
  .seg_aval_idx   (buf00_seg_aval_idx  ),
  .seg_aval_cnt   (buf00_seg_aval_cnt  ),
  .seg_rls_en     (buf00_seg_rls_en    ),
  .seg_rls_idx    (buf00_seg_rls_idx   ),
  .push_seg       (buf00_push_seg      ),
  .push_en        (buf00_push_en       ),
  .push_ptr       (buf00_push_ptr      ),
  .push_data      (buf00_push_data     ),
  .push_ord_sel   (buf00_push_ord_sel  ),
  .push_ord_full  (buf00_push_ord_full ),
  .pop_seg        (buf00_pop_seg       ),
  .pop_en         (buf00_pop_en        ),
  .pop_ptr        (buf00_pop_ptr       ),
  .pop_dvld       (buf00_pop_dvld      ),
  .pop_data       (buf00_pop_data      ),
  .pop_eccsts     (buf00_pop_eccsts    ),
  .pop_ord_sel    (buf00_pop_ord_sel   ),
  .pop_ord_empty  (buf00_pop_ord_empty ),
  .sram_waddr     (buf00_sram_waddr    ),
  .sram_wen       (buf00_sram_wen      ),
  .sram_wdata     (buf00_sram_wdata    ),
  .sram_raddr     (buf00_sram_raddr    ),
  .sram_ren       (buf00_sram_ren      ),
  .sram_rdata     (buf00_sram_rdata    ),
  .sram_ecc_error (buf00_sram_ecc_errtp),

  .clk            (clk                 ),
  .rst_n          (rst_n               )
);

nvmc_seg_buffer #(
  .SEG_NUM_LOG2  (BUF0_SEG_NUM_LOG2   ),
  .SEG_NUM       (2**BUF0_SEG_NUM_LOG2),
  .DATA_DEP_LOG2 (BUF0_DATA_DEP_LOG2  ),
  .META_PART_EN  (1                   ),
  .META_DEP_LOG2 (BUF0_META_DEP_LOG2  ),
  .ORDER_ACC     (0                   ),
  .DATAW         (NVMC_DWID           )
  ) u_buf01_seg_buffer (
  .seg_aval_cnsm  (buf01_seg_aval_cnsm ),
  .seg_aval_ok    (buf01_seg_aval_ok   ),
  .seg_aval_idx   (buf01_seg_aval_idx  ),
  .seg_aval_cnt   (buf01_seg_aval_cnt  ),
  .seg_rls_en     (buf01_seg_rls_en    ),
  .seg_rls_idx    (buf01_seg_rls_idx   ),
  .push_seg       (buf01_push_seg      ),
  .push_en        (buf01_push_en       ),
  .push_ptr       (buf01_push_ptr      ),
  .push_data      (buf01_push_data     ),
  .push_ord_sel   (buf01_push_ord_sel  ),
  .push_ord_full  (buf01_push_ord_full ),
  .pop_seg        (buf01_pop_seg       ),
  .pop_en         (buf01_pop_en        ),
  .pop_ptr        (buf01_pop_ptr       ),
  .pop_dvld       (buf01_pop_dvld      ),
  .pop_data       (buf01_pop_data      ),
  .pop_eccsts     (buf01_pop_eccsts    ),
  .pop_ord_sel    (buf01_pop_ord_sel   ),
  .pop_ord_empty  (buf01_pop_ord_empty ),
  .sram_waddr     (buf01_sram_waddr    ),
  .sram_wen       (buf01_sram_wen      ),
  .sram_wdata     (buf01_sram_wdata    ),
  .sram_raddr     (buf01_sram_raddr    ),
  .sram_ren       (buf01_sram_ren      ),
  .sram_rdata     (buf01_sram_rdata    ),
  .sram_ecc_error (buf01_sram_ecc_errtp),

  .clk            (clk                 ),
  .rst_n          (rst_n               )
);

nvmc_seg_buffer #(
  .SEG_NUM_LOG2  (BUF0_SEG_NUM_LOG2   ),
  .SEG_NUM       (2**BUF0_SEG_NUM_LOG2),
  .DATA_DEP_LOG2 (BUF0_DATA_DEP_LOG2  ),
  .META_PART_EN  (1                   ),
  .META_DEP_LOG2 (BUF0_META_DEP_LOG2  ),
  .ORDER_ACC     (0                   ),
  .DATAW         (NVMC_DWID           )
  ) u_buf02_seg_buffer (
  .seg_aval_cnsm  (buf02_seg_aval_cnsm ),
  .seg_aval_ok    (buf02_seg_aval_ok   ),
  .seg_aval_idx   (buf02_seg_aval_idx  ),
  .seg_aval_cnt   (buf02_seg_aval_cnt  ),
  .seg_rls_en     (buf02_seg_rls_en    ),
  .seg_rls_idx    (buf02_seg_rls_idx   ),
  .push_seg       (buf02_push_seg      ),
  .push_en        (buf02_push_en       ),
  .push_ptr       (buf02_push_ptr      ),
  .push_data      (buf02_push_data     ),
  .push_ord_sel   (buf02_push_ord_sel  ),
  .push_ord_full  (buf02_push_ord_full ),
  .pop_seg        (buf02_pop_seg       ),
  .pop_en         (buf02_pop_en        ),
  .pop_ptr        (buf02_pop_ptr       ),
  .pop_dvld       (buf02_pop_dvld      ),
  .pop_data       (buf02_pop_data      ),
  .pop_eccsts     (buf02_pop_eccsts    ),
  .pop_ord_sel    (buf02_pop_ord_sel   ),
  .pop_ord_empty  (buf02_pop_ord_empty ),
  .sram_waddr     (buf02_sram_waddr    ),
  .sram_wen       (buf02_sram_wen      ),
  .sram_wdata     (buf02_sram_wdata    ),
  .sram_raddr     (buf02_sram_raddr    ),
  .sram_ren       (buf02_sram_ren      ),
  .sram_rdata     (buf02_sram_rdata    ),
  .sram_ecc_error (buf02_sram_ecc_errtp),

  .clk            (clk                 ),
  .rst_n          (rst_n               )
);

nvmc_seg_buffer #(
  .SEG_NUM_LOG2  (BUF0_SEG_NUM_LOG2   ),
  .SEG_NUM       (2**BUF0_SEG_NUM_LOG2),
  .DATA_DEP_LOG2 (BUF0_DATA_DEP_LOG2  ),
  .META_PART_EN  (1                   ),
  .META_DEP_LOG2 (BUF0_META_DEP_LOG2  ),
  .ORDER_ACC     (0                   ),
  .DATAW         (NVMC_DWID           )
  ) u_buf03_seg_buffer (
  .seg_aval_cnsm  (buf03_seg_aval_cnsm ),
  .seg_aval_ok    (buf03_seg_aval_ok   ),
  .seg_aval_idx   (buf03_seg_aval_idx  ),
  .seg_aval_cnt   (buf03_seg_aval_cnt  ),
  .seg_rls_en     (buf03_seg_rls_en    ),
  .seg_rls_idx    (buf03_seg_rls_idx   ),
  .push_seg       (buf03_push_seg      ),
  .push_en        (buf03_push_en       ),
  .push_ptr       (buf03_push_ptr      ),
  .push_data      (buf03_push_data     ),
  .pop_eccsts     (buf03_pop_eccsts    ),
  .push_ord_sel   (buf03_push_ord_sel  ),
  .push_ord_full  (buf03_push_ord_full ),
  .pop_seg        (buf03_pop_seg       ),
  .pop_en         (buf03_pop_en        ),
  .pop_ptr        (buf03_pop_ptr       ),
  .pop_dvld       (buf03_pop_dvld      ),
  .pop_data       (buf03_pop_data      ),
  .pop_ord_sel    (buf03_pop_ord_sel   ),
  .pop_ord_empty  (buf03_pop_ord_empty ),
  .sram_waddr     (buf03_sram_waddr    ),
  .sram_wen       (buf03_sram_wen      ),
  .sram_wdata     (buf03_sram_wdata    ),
  .sram_raddr     (buf03_sram_raddr    ),
  .sram_ren       (buf03_sram_ren      ),
  .sram_rdata     (buf03_sram_rdata    ),
  .sram_ecc_error (buf03_sram_ecc_errtp),

  .clk            (clk                 ),
  .rst_n          (rst_n               )
);

nvmc_seg_buffer #(
  .SEG_NUM_LOG2  (BUF1_SEG_NUM_LOG2   ),
  .SEG_NUM       (2**BUF1_SEG_NUM_LOG2),
  .DATA_DEP_LOG2 (BUF1_DATA_DEP_LOG2  ),
  .META_PART_EN  (1                   ),
  .META_DEP_LOG2 (BUF1_META_DEP_LOG2  ),
  .ORDER_ACC     (1                   ),
  .DATAW         (NVMC_DWID           )
  ) u_buf1_seg_buffer (
  .seg_aval_cnsm  (buf1_seg_aval_cnsm ),
  .seg_aval_ok    (buf1_seg_aval_ok   ),
  .seg_aval_idx   (buf1_seg_aval_idx  ),
  .seg_aval_cnt   (buf1_seg_aval_cnt  ),
  .seg_rls_en     (buf1_seg_rls_en    ),
  .seg_rls_idx    (buf1_seg_rls_idx   ),
  .push_seg       (buf1_push_seg      ),
  .push_en        (buf1_push_en       ),
  .push_ptr       (buf1_push_ptr      ),
  .push_data      (buf1_push_data     ),
  .push_ord_sel   (buf1_push_ord_sel  ),
  .push_ord_full  (buf1_push_ord_full ),
  .pop_seg        (buf1_pop_seg       ),
  .pop_en         (buf1_pop_en        ),
  .pop_ptr        (buf1_pop_ptr       ),
  .pop_dvld       (buf1_pop_dvld      ),
  .pop_data       (buf1_pop_data      ),
  .pop_eccsts     (buf1_pop_eccsts    ),
  .pop_ord_sel    (buf1_pop_ord_sel   ),
  .pop_ord_empty  (buf1_pop_ord_empty ),
  .sram_waddr     (buf1_sram_waddr    ),
  .sram_wen       (buf1_sram_wen      ),
  .sram_wdata     (buf1_sram_wdata    ),
  .sram_raddr     (buf1_sram_raddr    ),
  .sram_ren       (buf1_sram_ren      ),
  .sram_rdata     (buf1_sram_rdata    ),
  .sram_ecc_error (buf1_sram_ecc_errtp),

  .clk            (clk                ),
  .rst_n          (rst_n              )
);

nvmc_sync_fifo #(
  .WIDTH    (BUF0_SEG_RSV_QUEUE_DWID  ),
  .DEPTH    (BUF0_SEG_RSV_QUEUE_DEPTH ),
  .DEPTHLOG (BUF0_SEG_RSV_QUEUE_DEPLOG)
) u_buf00_seg_rsv_queue (
  .clk      (clk                      ),
  .rst_n    (rst_n                    ),
  .push     (buf00_seg_rsv_queue_push ),
  .pop      (buf00_seg_rsv_queue_pop  ),
  .flush    (1'b0                     ),
  .data_in  (buf00_seg_rsv_queue_din  ),
  .data_out (buf00_seg_rsv_queue_dout ),
  .empty    (buf00_seg_rsv_queue_empty),
  .full     (buf00_seg_rsv_queue_full ),
  .avail    (buf00_seg_rsv_queue_avail)
);

nvmc_sync_fifo #(
  .WIDTH    (BUF0_SEG_RSV_QUEUE_DWID  ),
  .DEPTH    (BUF0_SEG_RSV_QUEUE_DEPTH ),
  .DEPTHLOG (BUF0_SEG_RSV_QUEUE_DEPLOG)
) u_buf01_seg_rsv_queue (
  .clk      (clk                      ),
  .rst_n    (rst_n                    ),
  .push     (buf01_seg_rsv_queue_push ),
  .pop      (buf01_seg_rsv_queue_pop  ),
  .flush    (1'b0                     ),
  .data_in  (buf01_seg_rsv_queue_din  ),
  .data_out (buf01_seg_rsv_queue_dout ),
  .empty    (buf01_seg_rsv_queue_empty),
  .full     (buf01_seg_rsv_queue_full ),
  .avail    (buf01_seg_rsv_queue_avail)
);

nvmc_sync_fifo #(
  .WIDTH    (BUF0_SEG_RSV_QUEUE_DWID  ),
  .DEPTH    (BUF0_SEG_RSV_QUEUE_DEPTH ),
  .DEPTHLOG (BUF0_SEG_RSV_QUEUE_DEPLOG)
) u_buf02_seg_rsv_queue (
  .clk      (clk                      ),
  .rst_n    (rst_n                    ),
  .push     (buf02_seg_rsv_queue_push ),
  .pop      (buf02_seg_rsv_queue_pop  ),
  .flush    (1'b0                     ),
  .data_in  (buf02_seg_rsv_queue_din  ),
  .data_out (buf02_seg_rsv_queue_dout ),
  .empty    (buf02_seg_rsv_queue_empty),
  .full     (buf02_seg_rsv_queue_full ),
  .avail    (buf02_seg_rsv_queue_avail)
);

nvmc_sync_fifo #(
  .WIDTH    (BUF0_SEG_RSV_QUEUE_DWID  ),
  .DEPTH    (BUF0_SEG_RSV_QUEUE_DEPTH ),
  .DEPTHLOG (BUF0_SEG_RSV_QUEUE_DEPLOG)
) u_buf03_seg_rsv_queue (
  .clk      (clk                      ),
  .rst_n    (rst_n                    ),
  .push     (buf03_seg_rsv_queue_push ),
  .pop      (buf03_seg_rsv_queue_pop  ),
  .flush    (1'b0                     ),
  .data_in  (buf03_seg_rsv_queue_din  ),
  .data_out (buf03_seg_rsv_queue_dout ),
  .empty    (buf03_seg_rsv_queue_empty),
  .full     (buf03_seg_rsv_queue_full ),
  .avail    (buf03_seg_rsv_queue_avail)
);

nvmc_sync_fifo #(
  .WIDTH    (BUF1_SEG_RSV_QUEUE_DWID  ),
  .DEPTH    (BUF1_SEG_RSV_QUEUE_DEPTH ),
  .DEPTHLOG (BUF1_SEG_RSV_QUEUE_DEPLOG)
) u_buf1_seg_rsv_queue (
  .clk      (clk                     ),
  .rst_n    (rst_n                   ),
  .push     (buf1_seg_rsv_queue_push ),
  .pop      (buf1_seg_rsv_queue_pop  ),
  .flush    (1'b0                    ),
  .data_in  (buf1_seg_rsv_queue_din  ),
  .data_out (buf1_seg_rsv_queue_dout ),
  .empty    (buf1_seg_rsv_queue_empty),
  .full     (buf1_seg_rsv_queue_full ),
  .avail    ()
);

nvmc_sync_fifo #(
  .WIDTH    (BUF1_RSV_KEYID_QUEUEU_DWID  ),
  .DEPTH    (BUF1_RSV_KEYID_QUEUEU_DEPTH ),
  .DEPTHLOG (BUF1_RSV_KEYID_QUEUEU_DEPLOG)
) u_buf1_rsv_keyid_queue (
  .clk      (clk                       ),
  .rst_n    (rst_n                     ),
  .push     (buf1_rsv_keyid_queue_push ),
  .pop      (buf1_rsv_keyid_queue_pop  ),
  .flush    (1'b0                      ),
  .data_in  (buf1_rsv_keyid_queue_din  ),
  .data_out (buf1_rsv_keyid_queue_dout ),
  .empty    (buf1_rsv_keyid_queue_empty),
  .full     (buf1_rsv_keyid_queue_full ),
  .avail    ()
);

endmodule
