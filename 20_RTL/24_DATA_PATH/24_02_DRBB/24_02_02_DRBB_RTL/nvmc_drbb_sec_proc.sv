`include "nvmc_drbb_def.svh"
module nvmc_drbb_sec_proc #(
  parameter CTRL_NUM           = 128,
  parameter CHNUM              = 16,
  parameter CHN_REQID_MAX      = 20,
  parameter LKFIFO_ODWID       = 128,
  parameter DECRY_INFO_DWID    = 32,
  parameter NVMC_DWID          = 512,
  parameter BUF0_SEG_NUM_LOG2  = 2,
  parameter BUF0_DATA_DEP_LOG2 = 12,
  parameter BUF0_META_DEP_LOG2 = 10,
  parameter BUF1_SEG_NUM_LOG2  = 4,
  parameter BUF1_DATA_DEP_LOG2 = 12,
  parameter BUF1_META_DEP_LOG2 = 7
)(
  input        [16*8-1:0]                                       chn_ctrllk_reg[CHNUM-1:0],
  input        [16*8-1:0]                                       chn_piflk_reg[CHNUM-1:0],
  input        [16*8-1:0]                                       chn_pislk_reg[CHNUM-1:0],
  input        [CHNUM-1:0]                                      chn_baselk_reg_vld,
  output logic [CHNUM-1:0]                                      chn_baselk_reg_cnsm,

  input        [CHNUM-1:0]                                      chn_req_nlb_reg_vld,
  output logic [CHNUM-1:0]                                      chn_req_nlb_reg_cnsm,
  input        [7:0]                                            chn_req_nlb_reg[CHNUM-1:0],
  input        [CHNUM-1:0]                                      chn_rtry_lst_reg,

  output                                                        buf00_pop_en,
  output logic [BUF0_SEG_NUM_LOG2-1:0]                          buf00_pop_seg,
  output logic [BUF0_DATA_DEP_LOG2:0]                           buf00_pop_ptr,
  output logic                                                  buf00_pop_ord_sel,
  input                                                         buf00_pop_ord_empty,
  input                                                         buf00_pop_dvld,
  input        [NVMC_DWID-1:0]                                  buf00_pop_data,
  input        [1:0]                                            buf00_pop_eccsts,
  output logic                                                  buf00_seg_rls_en,
  output logic [BUF1_SEG_NUM_LOG2-1:0]                          buf00_seg_rls_idx,
  output                                                        buf01_pop_en,
  output logic [BUF0_SEG_NUM_LOG2-1:0]                          buf01_pop_seg,
  output logic [BUF0_DATA_DEP_LOG2:0]                           buf01_pop_ptr,
  output logic                                                  buf01_pop_ord_sel,
  input                                                         buf01_pop_ord_empty,
  input                                                         buf01_pop_dvld,
  input        [NVMC_DWID-1:0]                                  buf01_pop_data,
  input        [1:0]                                            buf01_pop_eccsts,
  output logic                                                  buf01_seg_rls_en,
  output logic [BUF1_SEG_NUM_LOG2-1:0]                          buf01_seg_rls_idx,
  output                                                        buf02_pop_en,
  output logic [BUF0_SEG_NUM_LOG2-1:0]                          buf02_pop_seg,
  output logic [BUF0_DATA_DEP_LOG2:0]                           buf02_pop_ptr,
  output logic                                                  buf02_pop_ord_sel,
  input                                                         buf02_pop_ord_empty,
  input                                                         buf02_pop_dvld,
  input        [NVMC_DWID-1:0]                                  buf02_pop_data,
  input        [1:0]                                            buf02_pop_eccsts,
  output logic                                                  buf02_seg_rls_en,
  output logic [BUF1_SEG_NUM_LOG2-1:0]                          buf02_seg_rls_idx,
  output                                                        buf03_pop_en,
  output logic [BUF0_SEG_NUM_LOG2-1:0]                          buf03_pop_seg,
  output logic [BUF0_DATA_DEP_LOG2:0]                           buf03_pop_ptr,
  output logic                                                  buf03_pop_ord_sel,
  input                                                         buf03_pop_ord_empty,
  input                                                         buf03_pop_dvld,
  input        [NVMC_DWID-1:0]                                  buf03_pop_data,
  input        [1:0]                                            buf03_pop_eccsts,
  output logic                                                  buf03_seg_rls_en,
  output logic [BUF1_SEG_NUM_LOG2-1:0]                          buf03_seg_rls_idx,
  input                                                         buf00_seg_rsv_queue_empty,
  output logic                                                  buf00_seg_rsv_queue_pop,
  input        [BUF0_SEG_NUM_LOG2+7-1:0]                        buf00_seg_rsv_queue_dout,
  input                                                         buf01_seg_rsv_queue_empty,
  output logic                                                  buf01_seg_rsv_queue_pop,
  input        [BUF0_SEG_NUM_LOG2+7-1:0]                        buf01_seg_rsv_queue_dout,
  input                                                         buf02_seg_rsv_queue_empty,
  output logic                                                  buf02_seg_rsv_queue_pop,
  input        [BUF0_SEG_NUM_LOG2+7-1:0]                        buf02_seg_rsv_queue_dout,
  input                                                         buf03_seg_rsv_queue_empty,
  output logic                                                  buf03_seg_rsv_queue_pop,
  input        [BUF0_SEG_NUM_LOG2+7-1:0]                        buf03_seg_rsv_queue_dout,

  output logic                                                  decry_arb_req,
  input                                                         decry_arb_ack,
  output logic                                                  decry_req,
  input                                                         decry_ack,
  output logic [DECRY_INFO_DWID-1:0]                            decry_req_info,
  output logic [NVMC_DWID-1:0]                                  decry_din,
  output logic                                                  decry_din_vld,
  input                                                         decry_din_rdy,
  input        [NVMC_DWID-1:0]                                  decry_dout,
  input                                                         decry_dout_vld,
  output logic                                                  decry_dout_rdy,
  output logic [127:0]                                          decry_xts_tw_data,
  output logic [2:0]                                            decry_xts_tw_mem_id,
  output logic                                                  decry_xts_tw_algo,
  output logic [3:0]                                            decry_xts_tw_key_id,
  output logic                                                  decry_xts_tw_push,

  output logic                                                  pi_req,
  input                                                         pi_ack,
  output logic [216-1:0]                                        pi_req_info,
  output logic [NVMC_DWID-1:0]                                  pi_din,
  output logic                                                  pi_din_vld,
  input                                                         pi_din_rdy,
  input        [NVMC_DWID-1:0]                                  pi_dout,
  input                                                         pi_dout_vld,
  output logic                                                  pi_dout_rdy,
  input        [4:0]                                            pichk_sts_data,
  input                                                         pichk_sts_vld,
  output logic                                                  pichk_sts_rdy,

  input                                                         buf1_seg_aval_ok,
  input        [BUF1_SEG_NUM_LOG2-1:0]                          buf1_seg_aval_idx,
  output logic                                                  buf1_seg_aval_cnsm,
  input        [BUF1_SEG_NUM_LOG2:0]                            buf1_seg_aval_cnt,
  output logic                                                  buf1_push_en,
  output logic [BUF1_SEG_NUM_LOG2-1:0]                          buf1_push_seg,
  output logic [BUF1_DATA_DEP_LOG2:0]                           buf1_push_ptr,
  output logic [NVMC_DWID-1:0]                                  buf1_push_data,
  output logic                                                  buf1_push_ord_sel,
  input                                                         buf1_push_ord_full,

  input                                                         buf1_seg_rsv_queue_full,
  input                                                         buf1_seg_rsv_queue_empty,
  output logic                                                  buf1_seg_rsv_queue_push,
  output logic [BUF1_SEG_NUM_LOG2+$clog2(CHN_REQID_MAX)+36-1:0] buf1_seg_rsv_queue_din,

  input                                                         buf1_rsv_keyid_queue_full,
  output logic                                                  buf1_rsv_keyid_queue_push,
  output logic [$clog2(CHN_REQID_MAX)+32-1:0]                   buf1_rsv_keyid_queue_din,

  input                                                         be_ccen_err_cnsm,
  output logic                                                  be_ccen_err_vld,
  output logic [2:0]                                            be_ccen_err_data,
  output logic [3:0]                                            be_ccen_err_chid,
  output logic [$clog2(`CHN_REQID_MAX)-1:0]                     be_ccen_err_reqid,
  input                                                         pichk_err_cnsm,
  output logic                                                  pichk_err_vld,
  output logic [4:0]                                            pichk_err_data,
  output logic [3:0]                                            pichk_err_chid,
  output logic [$clog2(`CHN_REQID_MAX)-1:0]                     pichk_err_reqid,
  output logic [10:0]                                           pichk_err_uid,
  output logic                                                  pi_job_idle,
  input                                                         b0_sram_err_cnsm,
  output logic                                                  b0_sram_err_vld,
  output logic [3:0]                                            b0_sram_err_chid,
  output logic [$clog2(`CHN_REQID_MAX)-1:0]                     b0_sram_err_reqid,

  input        [2048-1:0]                                       uid_exec_err_avail,
  input        [CHN_REQID_MAX-1:0]                              req_id_exec_err_avail[CHNUM-1:0],
  input        [11:0]                                             chn_errsts[15:0][CHN_REQID_MAX-1:0],
  input        [CTRL_NUM-1:0]                                   csr_ctrlx_en,

  input                                                         clk,
  input                                                         rst_n
);

`define NVMC_DRBB_DEF_STRUCT
`include "nvmc_drbb_def.svh"
`undef NVMC_DRBB_DEF_STRUCT
localparam LBA_DWID                    = 13;
localparam META_DWID                   = 8;
localparam NVMC_DBYTE                  = (NVMC_DWID/8);
localparam BYTE_ADDR_INDW              = $clog2(NVMC_DBYTE);
localparam BYTE_ADDR_INSEG             = BUF0_DATA_DEP_LOG2+1+BYTE_ADDR_INDW;
localparam ALIGN_MD_FIFO_DWID          = NVMC_DWID+1;
localparam ALIGN_MD_FIFO_DEPTHLOG2     = 3;
localparam ALIGN_MD_FIFO_DEPTH         = 2**ALIGN_MD_FIFO_DEPTHLOG2;
localparam BUF0_MIDFIFO_DEPTHLOG2      = 2;
localparam BUF0_MIDFIFO_DEPTH          = (2**BUF0_MIDFIFO_DEPTHLOG2);
localparam BUF0_MIDFIFO_DWID           = NVMC_DWID+1+1;
localparam DEC_CTRL_FIFO_DWID          = 2+4+3+1+DECRY_INFO_DWID+1+1+1;
localparam DECO_CTRL_FIFO_DEPTHLOG2    = 2;
localparam DECO_CTRL_FIFO_DEPTH        = (2**DECO_CTRL_FIFO_DEPTHLOG2);
localparam DEC_CTRL_FIFO_DEPTHLOG2     = 1;
localparam DEC_CTRL_FIFO_DEPTH         = (2**DEC_CTRL_FIFO_DEPTHLOG2);
localparam PI_CTRL_FIFO_DWID           = 10+216+2+4+4+11+1+$clog2(CHN_REQID_MAX);
localparam PI_CTRL_FIFO_DEPTHLOG2      = 2;
localparam PI_CTRL_FIFO_DEPTH          = (2**PI_CTRL_FIFO_DEPTHLOG2);
localparam BUF1_CTRL_FIFO_DWID         = 52+$clog2(CHN_REQID_MAX);
localparam BUF1_CTRL_FIFO_DEPTHLOG2    = 2;
localparam BUF1_CTRL_FIFO_DEPTH        = (2**BUF1_CTRL_FIFO_DEPTHLOG2);
localparam BUF0_ACMP_MIDFIFO_DWID      = 3+8+BYTE_ADDR_INDW;
localparam BUF0_ACMP_MIDFIFO_DEPTHLOG2 = 3;
localparam BUF0_ACMP_MIDFIFO_DEPTH     = (2**BUF0_ACMP_MIDFIFO_DEPTHLOG2);

typedef struct packed {
  logic [16:00]                       rsv;
  logic [00:00]                       xts_tw_en;
  logic [02:00]                       xts_t1_memid;
  logic [00:00]                       is_decrpt_mode;
  logic [00:00]                       is_sm4;
  logic [00:00]                       key_expansion_redo;
  logic [01:00]                       dec_mode;
  logic [01:00]                       dec_type;
  logic [03:00]                       key_id;
} dec_info_s;

typedef struct packed {
  logic [01:00]                       dpkg_id;
  logic [00:00]                       dpkg_err;
  logic [03:00]                       dpkg_nlb;
  logic [02:00]                       md_size;
  logic [00:00]                       lba_size;
  dec_info_s    dec_info;
  logic [00:00]                       pi_en;
  logic [00:00]                       dec_en;
} dec_crtl_s;

typedef struct packed {
  logic [08:00]                       req_nlb;
  logic [01:00]                       dpkg_id;
  logic [00:00]                       dpkg_err;
  logic [$clog2(`CHN_REQID_MAX)-1:00] req_id;
  logic [10:00]                       uid;
  pi_info_s      pi_info;
  logic [03:00]                       dpkg_nlb;
  logic [00:00]                       dec_en;
  logic [03:00]                       chid;
} pi_ctrl_s;

typedef struct packed {
  logic [00:00]                       fst_lba;
  logic [00:00]                       rtry_lst;
  logic [08:00]                       req_nlb;
  logic [$clog2(`CHN_REQID_MAX)-1:00] req_id;
  logic [01:00]                       dpkg_id;
  logic [00:00]                       pi_en;
  logic [00:00]                       dec_en;
  logic [00:00]                       req_id_err;
  logic [00:00]                       uid_err;
  logic [00:00]                       strip_mode;
  logic [03:00]                       dpkg_nlb;
  logic [06:00]                       ctrl_id;
  logic [00:00]                       port_id;
  logic [00:00]                       md_ptr_true;
  logic [00:00]                       md_tr_mode;
  logic [00:00]                       lba_tr_mode;
  logic [02:00]                       md_size;
  logic [00:00]                       lba_size;
  logic [10:00]                       uid;
  logic [03:00]                       chid;
} buf1_ctrl_s;

typedef struct packed {
  logic [02:00]                       md_cnt;
  logic [07:00]                       ud_cnt;
  logic [BYTE_ADDR_INDW-1:00]         btaddr;
} buf0_acmp_mid_fifo_s;

ctrl_link_s                           chn_curr_ctrllk_reg[CHNUM-1:0];
pi_link_f_s                           chn_curr_piflk_reg[CHNUM-1:0];
pi_link_s_s                           chn_curr_pislk_reg[CHNUM-1:0];

logic                              sec_chk_st;
logic                              sec_chk_st_d1;
logic                              sec_chk_st_d2;
logic                              curr_dec_en;
logic                              curr_pi_en;
logic [LBA_DWID-1:0]               curr_ud_size;
logic [META_DWID-1:0]              curr_md_size;
logic                              curr_meta_true;
logic [1:0]                        curr_e2e_prot_type;
logic [1:0]                        curr_e2e_prot_format;
logic                              is_e2e_write;
logic                              curr_e2e_pract;
logic [10:0]                       curr_uid;
logic [3:0]                        chid_sel;
logic [`CTRL_NUM_LOG2-1:0]         curr_ctrl_id;

logic                              buf00_pop_req;
logic                              buf01_pop_req;
logic                              buf02_pop_req;
logic                              buf03_pop_req;
logic                              buf0_pop_req_true;
logic                              buf0_pop_req_arb_en;
logic                              buf0_pop_req_arb_done;
logic [3:0]                        buf0_pop_req_arb_sel;
buf0_seg_rsv_queue_s                  buf0_seg_rsv_queue_dout;
logic                              buf0_rem_pop_trigger;
logic                              buf0_pop_en;
logic [7:0]                        buf0_pop_cnt;
logic [7:0]                        buf0_pop_cnt_d1;
logic [7:0]                        buf0_pop_cnt_d2;
logic [7:0]                        buf0_total_udo_pop_cnt;
logic [2:0]                        buf0_total_mdo_pop_cnt;
logic                              buf0_pop_dvld;
logic [NVMC_DWID-1:0]              buf0_pop_data;
logic [1:0]                        buf0_pop_eccsts;
logic                              buf0_last_lba;
logic                              buf0_last_lba_d1;
logic                              buf0_last_lba_d2;
logic                              buf0_ud_pop_done;
logic                              buf0_ud_pop_done_d;
logic                              buf0_ud_pop_done_indr;
logic                              buf0_lba_pop_done;
logic                              buf0_lba_pop_done_d1;
logic                              buf0_lba_pop_done_d2;
logic                              buf0_pop_all_done;
logic                              buf0_pop_all_done_d;
logic                              buf0_seg_rsv_queue_pop;
logic [3:0]                        buf00_dpkg_nlb;
logic [3:0]                        buf01_dpkg_nlb;
logic [3:0]                        buf02_dpkg_nlb;
logic [3:0]                        buf03_dpkg_nlb;
logic [2:0]                        buf0_curr_lba_cnt;
logic [3:0]                        buf0_dpkg_nlb;
logic                              buf0_seg_rls_en;
buf0_seg_rsv_queue_s                  buf00_seg_rsv_queue_dout_st;
buf0_seg_rsv_queue_s                  buf01_seg_rsv_queue_dout_st;
buf0_seg_rsv_queue_s                  buf02_seg_rsv_queue_dout_st;
buf0_seg_rsv_queue_s                  buf03_seg_rsv_queue_dout_st;
logic [1:0]                        dpkg_id_b0stg;

logic [BYTE_ADDR_INSEG-1:0]        buf0_curr_btaddr;
logic [BYTE_ADDR_INDW-1:0]         buf0_curr_btaddr_ofs_d1;
logic [BYTE_ADDR_INDW-1:0]         buf0_curr_btaddr_ofs_d2;
logic [BYTE_ADDR_INSEG-1:0]        buf0_curr_meta_start_btaddr;
logic [BYTE_ADDR_INSEG-1:0]        buf0_curr_meta_stop_btaddr;
logic [BUF0_DATA_DEP_LOG2:0]       buf0_pop_ptr;
logic [7:0]                        buf0_total_ud_pop_cnt_d1;
logic [2:0]                        buf0_total_md_pop_cnt_d1;
logic [7:0]                        buf0_total_ud_pop_cnt_d2;
logic [2:0]                        buf0_total_md_pop_cnt_d2;

logic [7:0]                        buf0_midfifo_total_ud_pop_cnt;
logic [2:0]                        buf0_midfifo_total_md_pop_cnt;
logic                              buf0_midfifo_md_stg;
logic                              buf0_midfifo_ud_done;
logic                              buf0_midfifo_md_done;
logic                              buf0_midfifo_ud_done_d;
logic                              buf0_midfifo_md_done_d;

logic [NVMC_DWID-1:0]              buf0_align_data;
logic [NVMC_DWID-1:0]              buf0_align_data_d;
logic [BYTE_ADDR_INSEG-1:0]        buf0_curr_lba_start_btaddr;
logic [BYTE_ADDR_INSEG-1:0]        buf0_next_lba_start_btaddr;
logic                              is_buf0_pop_lba_stage;
logic                              is_buf0_pop_lba_stage_d1;
logic                              is_buf0_pop_lba_stage_d2;
logic                              is_buf0_pop_meta_stage;
logic                              is_buf0_pop_meta_stage_d1;
logic                              is_buf0_pop_meta_stage_d2;

logic                              buf0_acmp_mid_fifo_empty;
logic                              buf0_acmp_mid_fifo_full;
logic                              buf0_acmp_mid_fifo_push;
logic                              buf0_acmp_mid_fifo_pop;
buf0_acmp_mid_fifo_s                  buf0_acmp_mid_fifo_din;
buf0_acmp_mid_fifo_s                  buf0_acmp_mid_fifo_dout;
logic [7:0]                        buf0_midfifo_cnt;
logic [BYTE_ADDR_INDW-1:0]         buf0_midfifo_addr;
logic [BYTE_ADDR_INDW-1:0]         buf0_align_addr;
logic                              buf0_midfifo_lba_done;
logic                              buf0_midfifo_pop_invld;
logic                              buf0_midfifo_md_ture;

logic                              align_md_fifo_push;
logic                              align_md_fifo_pop;
logic                              align_md_fifo_pop_d;
logic                              align_md_fifo_empty;
logic                              align_md_fifo_full;
logic [ALIGN_MD_FIFO_DWID-1:0]     align_md_fifo_din;
logic [ALIGN_MD_FIFO_DWID-1:0]     align_md_fifo_dout;
logic                              align_md_fifo_pien;
logic                              align_md_fifo_pop_req;
logic [CHNUM-1:0]                  chn_buf0_last_lba_ture;
logic [8:0]                        chn_buf0_curr_lba_ofs[CHNUM-1:0];
logic [8:0]                        chn_pi_curr_lba_ofs[CHNUM-1:0];
logic [CHNUM-1:0]                  chn_buf1_last_lba_ture;
logic [8:0]                        chn_buf1_curr_lba_ofs[CHNUM-1:0];

logic [CHNUM-1:0]                  chn_curr_baselk_vld;
logic [7:0]                        chn_curr_req_nlb_reg[CHNUM-1:0];
logic                              chn_curr_rtry_lst[CHNUM-1:0];
logic [8:0]                        chn_curr_req_nlb_e[CHNUM-1:0];
logic [8:0]                        chn_req_nlb_e_pstg[CHNUM-1:0];
logic [8:0]                        chn_req_nlb_e_b1stg[CHNUM-1:0];
pi_info_s                             chn_pi_req_info[CHNUM-1:0];
logic [CHNUM-1:0]                  chn_meta_ture;
logic [LBA_DWID-1:0]               chn_ud_size[CHNUM-1:0];
logic [META_DWID-1:0]              chn_md_size[CHNUM-1:0];
logic [CHNUM-1:0]                  chn_decy_en;
logic [CHNUM-1:0]                  chn_pi_en;
logic [1:0]                        chn_e2e_prot_type[CHNUM-1:0];
logic [1:0]                        chn_e2e_prot_format[CHNUM-1:0];
logic [CHNUM-1:0]                  chn_e2e_prot_loc;
logic [CHNUM-1:0]                  chn_e2e_pract;
logic [10:0]                       chn_uid[CHNUM-1:0];
logic [CHNUM-1:0]                  chn_lba_trans_mode;
logic [CHNUM-1:0]                  chn_meta_trans_mode;
logic [CHNUM-1:0]                  chn_rlx_order;
logic [6:0]                        chn_ctrl_id[CHNUM-1:0];
logic [CHNUM-1:0]                  chn_port_id;
logic [CHNUM-1:0]                  chn_meta_ptr_true;
logic [1:0]                        be_err_int;
genvar                                chi;
logic                              uid_err_true;
logic                              req_id_err_true;
logic                              reqsts_err_ture;
logic                              uid_err_read_en;
logic [10:0]                       uid_err_read_value;
logic                              uid_err_read_done;
logic                              uid_err_read_data;
logic [$clog2(CHN_REQID_MAX)-1:0]  chn_req_id_reg[CHNUM-1:0];
logic [$clog2(CHN_REQID_MAX)-1:0]  chn_req_cnt[CHNUM-1:0];

logic                              buf0_is_busy;
logic                              buf0_pop_busy;
logic                              buf0_midfifo_push;
logic                              buf0_midfifo_pop;
logic                              buf0_midfifo_full;
logic                              buf0_midfifo_empty;
logic [BUF0_MIDFIFO_DWID-1:0]      buf0_midfifo_din;
logic [BUF0_MIDFIFO_DWID-1:0]      buf0_midfifo_dout;
logic [BUF0_MIDFIFO_DWID-1:0]      buf0_midfifo_dout_t;
logic [BUF0_MIDFIFO_DEPTHLOG2-1:0] buf0_midfifo_avail;
logic                              buf0_midfifo_pop_d;
logic [BUF0_MIDFIFO_DWID-1:0]      buf0_midfifo_dout_d;
logic                              dec_en_astg;
logic                              pi_en_astg;
logic [LBA_DWID-1:0]               ud_size_astg;
logic [META_DWID-1:0]              md_size_astg;
logic [LBA_DWID-1:0]               lba_size_astg;
logic [3:0]                        dpkg_nlb_astg;
logic                              buf0_is_algn;
logic                              buf0_is_algn_d;
logic [7:0]                        total_ud_bcnt_astg;
logic [2:0]                        total_md_bcnt_astg;
logic [7:0]                        total_lba_bcnt_astg;
logic [1:0]                        dpkg_id_astg;
logic [3:0]                        chid_astg;
logic [$clog2(`CHN_REQID_MAX)-1:0] reqid_astg;
logic [7:0]                        buf0_align_cnt;
logic                              buf0_align_vld;
logic                              buf0_align_rdy;
logic                              buf0_align_vld_reg;
logic                              buf0_align_hdshk;
logic                              buf0_align_vld_e;
logic                              buf0_align_ud_done;
logic                              buf0_align_ud_done_d;
logic                              buf0_align_md_done;
logic                              buf0_align_lba_done;
logic                              buf0_align_lba_done_d;
logic                              buf0_align_ud_done_indr;
logic [2:0]                        buf0_align_lba_cnt;
logic                              buf0_align_last_lba_ture;

logic                              dec_ctrl_fifo_push;
logic                              dec_ctrl_fifo_pop;
logic                              dec_ctrl_fifo_empty;
logic                              dec_ctrl_fifo_full;
dec_crtl_s                            dec_ctrl_fifo_din;
dec_crtl_s                            dec_ctrl_fifo_dout;
logic                              dec_ctrl_fifo_push_req;
logic                              dec_ctrl_fifo_pop_req;
logic [7:0]                        total_ud_bcnt_dstg;
logic [7:0]                        total_ud_bcnt_dostg;
logic [3:0]                        rem_lba_num_distg;
logic [3:0]                        rem_lba_num_dostg;
logic [3:0]                        dpkg_nlb_dstg;
logic [3:0]                        dpkg_nlb_dostg;
logic [LBA_DWID-1:0]               ud_size_dstg;
logic [LBA_DWID-1:0]               ud_size_dostg;
logic                              is_decrpt_mode;
logic                              key_expansion_redo;
logic                              decry_req_int;
logic                              dec_get_ack;
logic                              dec_get_ack_comb;
logic                              dec_din_hdshk;
logic                              dec_dout_hdshk;
logic [7:0]                        dec_din_bcnt;
logic [7:0]                        dec_dout_bcnt;
logic                              dec_din_ud_done;
logic [2:0]                        dec_din_lba_cnt;
logic                              dec_dout_ud_done;
logic                              dec_dout_ud_done_d;
logic                              dec_dout_last_lba;
logic [2:0]                        dec_dout_lba_cnt;

logic                              deco_ctrl_fifo_push;
logic                              deco_ctrl_fifo_pop;
logic                              deco_ctrl_fifo_empty;
logic                              deco_ctrl_fifo_full;
dec_crtl_s                            deco_ctrl_fifo_din;
dec_crtl_s                            deco_ctrl_fifo_dout;
logic                              deco_ctrl_fifo_push_req;
logic                              deco_ctrl_fifo_pop_req;
logic                              pi_en_dostg;
logic [1:0]                        dpkg_id_dostg;
logic [1:0]                        dpkg_id_pstg;
logic [1:0]                        dpkg_id_b1stg;
logic                              dpkgid_eq_dostg;
logic                              dpkgid_eq_dostg_api;

logic                              pi_ctrl_fifo_push;
logic                              pi_ctrl_fifo_pop;
logic                              pi_ctrl_fifo_empty;
logic                              pi_ctrl_fifo_full;
pi_ctrl_s                             pi_ctrl_fifo_din;
pi_ctrl_s                             pi_ctrl_fifo_dout;
logic                              pi_ctrl_fifo_push_req;
logic                              pi_ctrl_fifo_pop_req;

logic [7:0]                        total_ud_bcnt_pstg;
logic [7:0]                        total_lba_bcnt_pstg;
logic                              dec_en_pstg;
logic [META_DWID-1:0]              md_size_pstg;
logic [LBA_DWID-1:0]               ud_size_pstg;
logic [LBA_DWID-1:0]               lba_size_pstg;
logic                              strip_mode_pstg;
logic [10:0]                       uid_pstg;
logic                              pi_req_d;
logic                              pi_req_int;
logic                              pi_get_ack;
logic                              pi_get_ack_comb;
logic                              pi_din_hdshk;
logic                              pi_dout_hdshk;
logic [7:0]                        pi_din_bcnt;
logic [7:0]                        pi_dout_bcnt;
logic                              pi_din_vld_cond;
logic                              pi_din_ud_done;
logic                              pi_din_lba_done;
logic                              pi_dout_lba_done;
logic                              pi_all_done;
logic                              pi_din_lba_done_indr;
logic [7:0]                        total_dout_bcnt_pstg;
logic [3:0]                        rem_lba_num_pstg;
logic [4:0]                        pichk_sts_data_d;
pichk_err_s                           pichk_err_data_st;

logic                              buf1_seg_rsv_queue_push_req;
logic                              buf0_seg_rsv_queue_empty;
logic                              buf1_seg_req;
logic                              buf1_seg_occd;
logic                              buf1_seg_sw_nalw;
logic                              buf1_seg_rdy;
logic                              buf1_ctrl_fifo_push_req;
logic                              buf1_ctrl_fifo_pop_req;
logic                              buf1_ctrl_fifo_push;
logic                              buf1_ctrl_fifo_pop;
logic                              buf1_ctrl_fifo_full;
logic                              buf1_ctrl_fifo_empty;
buf1_ctrl_s                           buf1_ctrl_fifo_din;
buf1_ctrl_s                           buf1_ctrl_fifo_dout;
logic [LBA_DWID-1:0]               lba_size_b1stg;
logic [LBA_DWID-1:0]               ud_size_b1stg;
logic [META_DWID-1:0]              md_size_b1stg;
logic [7:0]                        total_ud_bcnt_b1stg;
logic [7:0]                        total_lba_bcnt_b1stg;
logic [7:0]                        buf1_push_cnt;
logic [7:0]                        total_push_cnt_b1stg;
logic                              buf1_ud_push_done;
logic                              buf1_lba_push_done;
logic                              buf1_seg_rsv_queue_push_next;
logic                              buf1_rsv_keyid_queue_push_next;
logic [3:0]                        buf1_dpkg_nlb;
logic [3:0]                        buf1_curr_lba_cnt;
logic                              buf1_all_done;
buf1_seg_rsv_queue_s                  buf1_seg_rsv_queue_din_st;
buf1_rsv_keyid_queue_s                buf1_rsv_keyid_queue_din_st;
logic                              ctrlen_err_int;
logic                              be_ccen_err_int;
logic                              b0_sram_err;
logic [1:0]                        buf0_sram_eccsts_agg;
logic [4:0]                        pichk_sts_data_agg;
logic                              pichk_sts_err;
logic [3:0]                        chid_pstg;
logic [$clog2(`CHN_REQID_MAX)-1:0] reqid_pstg;


assign decry_xts_tw_data   = 128'h0;
assign decry_xts_tw_mem_id = 3'h0;
assign decry_xts_tw_algo   = 1'b0;
assign decry_xts_tw_key_id = 4'h0;
assign decry_xts_tw_push   = 1'b0;



assign buf00_seg_rsv_queue_dout_st = buf00_seg_rsv_queue_dout;
assign buf01_seg_rsv_queue_dout_st = buf01_seg_rsv_queue_dout;
assign buf02_seg_rsv_queue_dout_st = buf02_seg_rsv_queue_dout;
assign buf03_seg_rsv_queue_dout_st = buf03_seg_rsv_queue_dout;
assign buf00_pop_req               = (((buf00_seg_rsv_queue_dout_st.din_chid==2'b00) &&(chn_baselk_reg_vld[0] ||chn_curr_baselk_vld[0] ))||
                                      ((buf00_seg_rsv_queue_dout_st.din_chid==2'b01) &&(chn_baselk_reg_vld[1] ||chn_curr_baselk_vld[1] ))||
                                      ((buf00_seg_rsv_queue_dout_st.din_chid==2'b10) &&(chn_baselk_reg_vld[2] ||chn_curr_baselk_vld[2] ))||
                                      ((buf00_seg_rsv_queue_dout_st.din_chid==2'b11) &&(chn_baselk_reg_vld[3] ||chn_curr_baselk_vld[3] ))) &&~buf00_seg_rsv_queue_empty;
assign buf01_pop_req               = (((buf01_seg_rsv_queue_dout_st.din_chid==2'b00) &&(chn_baselk_reg_vld[4] ||chn_curr_baselk_vld[4] ))||
                                      ((buf01_seg_rsv_queue_dout_st.din_chid==2'b01) &&(chn_baselk_reg_vld[5] ||chn_curr_baselk_vld[5] ))||
                                      ((buf01_seg_rsv_queue_dout_st.din_chid==2'b10) &&(chn_baselk_reg_vld[6] ||chn_curr_baselk_vld[6] ))||
                                      ((buf01_seg_rsv_queue_dout_st.din_chid==2'b11) &&(chn_baselk_reg_vld[7] ||chn_curr_baselk_vld[7] ))) &&~buf01_seg_rsv_queue_empty;
assign buf02_pop_req               = (((buf02_seg_rsv_queue_dout_st.din_chid==2'b00) &&(chn_baselk_reg_vld[8] ||chn_curr_baselk_vld[8] ))||
                                      ((buf02_seg_rsv_queue_dout_st.din_chid==2'b01) &&(chn_baselk_reg_vld[9] ||chn_curr_baselk_vld[9] ))||
                                      ((buf02_seg_rsv_queue_dout_st.din_chid==2'b10) &&(chn_baselk_reg_vld[10]||chn_curr_baselk_vld[10]))||
                                      ((buf02_seg_rsv_queue_dout_st.din_chid==2'b11) &&(chn_baselk_reg_vld[11]||chn_curr_baselk_vld[11]))) &&~buf02_seg_rsv_queue_empty;
assign buf03_pop_req               = (((buf03_seg_rsv_queue_dout_st.din_chid==2'b00) &&(chn_baselk_reg_vld[12]||chn_curr_baselk_vld[12]))||
                                      ((buf03_seg_rsv_queue_dout_st.din_chid==2'b01) &&(chn_baselk_reg_vld[13]||chn_curr_baselk_vld[13]))||
                                      ((buf03_seg_rsv_queue_dout_st.din_chid==2'b10) &&(chn_baselk_reg_vld[14]||chn_curr_baselk_vld[14]))||
                                      ((buf03_seg_rsv_queue_dout_st.din_chid==2'b11) &&(chn_baselk_reg_vld[15]||chn_curr_baselk_vld[15]))) &&~buf03_seg_rsv_queue_empty;
assign buf0_pop_req_true       = buf00_pop_req|buf01_pop_req|buf02_pop_req|buf03_pop_req;
assign buf0_pop_req_arb_en     = buf0_pop_req_true &&~buf0_is_busy &&~buf0_pop_dvld &&~be_ccen_err_vld;
assign buf00_seg_rsv_queue_pop = (buf0_pop_req_arb_sel[0]) &&buf0_seg_rsv_queue_pop &&~buf00_seg_rsv_queue_empty;
assign buf01_seg_rsv_queue_pop = (buf0_pop_req_arb_sel[1]) &&buf0_seg_rsv_queue_pop &&~buf01_seg_rsv_queue_empty;
assign buf02_seg_rsv_queue_pop = (buf0_pop_req_arb_sel[2]) &&buf0_seg_rsv_queue_pop &&~buf02_seg_rsv_queue_empty;
assign buf03_seg_rsv_queue_pop = (buf0_pop_req_arb_sel[3]) &&buf0_seg_rsv_queue_pop &&~buf03_seg_rsv_queue_empty;
assign buf0_seg_rsv_queue_dout     = (({(BUF0_SEG_NUM_LOG2+7){buf0_pop_req_arb_sel[0]}} &buf00_seg_rsv_queue_dout_st)|
                                      ({(BUF0_SEG_NUM_LOG2+7){buf0_pop_req_arb_sel[1]}} &buf01_seg_rsv_queue_dout_st)|
                                      ({(BUF0_SEG_NUM_LOG2+7){buf0_pop_req_arb_sel[2]}} &buf02_seg_rsv_queue_dout_st)|
                                      ({(BUF0_SEG_NUM_LOG2+7){buf0_pop_req_arb_sel[3]}} &buf03_seg_rsv_queue_dout_st));
assign key_expansion_redo = 1'b0;
assign is_decrpt_mode     = 1'b1;
assign is_e2e_write       = 1'b0;
assign chid_sel                    = ({4{buf0_pop_req_arb_sel[0]}} &({2'b00,buf00_seg_rsv_queue_dout_st.din_chid} &{4{~buf00_seg_rsv_queue_empty}}))|
                                     ({4{buf0_pop_req_arb_sel[1]}} &({2'b01,buf01_seg_rsv_queue_dout_st.din_chid} &{4{~buf01_seg_rsv_queue_empty}}))|
                                     ({4{buf0_pop_req_arb_sel[2]}} &({2'b10,buf02_seg_rsv_queue_dout_st.din_chid} &{4{~buf02_seg_rsv_queue_empty}}))|
                                     ({4{buf0_pop_req_arb_sel[3]}} &({2'b11,buf03_seg_rsv_queue_dout_st.din_chid} &{4{~buf03_seg_rsv_queue_empty}}));
assign curr_meta_true = chn_meta_ture[chid_sel];
assign curr_ud_size   = chn_ud_size[chid_sel];
assign curr_md_size   = chn_md_size[chid_sel];
assign curr_dec_en                 = chn_decy_en[chid_sel] &&~uid_err_true &&~req_id_err_true
                                     &&~be_ccen_err_int &&~reqsts_err_ture;
assign curr_pi_en                  = chn_pi_en[chid_sel] &&~uid_err_true &&~req_id_err_true
                                     &&~be_ccen_err_int &&~reqsts_err_ture;
assign curr_e2e_prot_type   = chn_e2e_prot_type[chid_sel];
assign curr_e2e_prot_format = chn_e2e_prot_format[chid_sel];
assign curr_e2e_pract       = chn_e2e_pract[chid_sel];
assign curr_uid             = chn_uid[chid_sel];
assign curr_ctrl_id         = chn_ctrl_id[chid_sel];

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    dpkg_id_b0stg <= 2'b0;
  end else if(sec_chk_st) begin
    dpkg_id_b0stg <= dpkg_id_b0stg+1'b1;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf0_is_busy <= 1'b0;
  end else if(buf0_pop_req_arb_en) begin
    buf0_is_busy <= 1'b1;
  end else if(buf0_last_lba_d2 &&buf0_lba_pop_done_d2) begin
    buf0_is_busy <= 1'b0;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf0_last_lba_d1 <= 1'b0;
    buf0_last_lba_d2 <= 1'b0;
  end else begin
    buf0_last_lba_d1 <= buf0_last_lba;
    buf0_last_lba_d2 <= buf0_last_lba_d1;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf0_lba_pop_done_d1 <= 1'b0;
    buf0_lba_pop_done_d2 <= 1'b0;
  end else begin
    buf0_lba_pop_done_d1 <= buf0_lba_pop_done;
    buf0_lba_pop_done_d2 <= buf0_lba_pop_done_d1;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf0_pop_busy <= 1'b0;
  end else if(sec_chk_st) begin
    buf0_pop_busy <= 1'b1;
  end else if(buf0_last_lba &&buf0_lba_pop_done) begin
    buf0_pop_busy <= 1'b0;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf0_pop_req_arb_done <= 1'b0;
  end else begin
    buf0_pop_req_arb_done <= buf0_pop_req_arb_en;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    sec_chk_st <= 1'b0;
    sec_chk_st_d1 <= 1'b0;
    sec_chk_st_d2 <= 1'b0;
  end else begin
    sec_chk_st <= buf0_pop_req_arb_done;
    sec_chk_st_d1 <= sec_chk_st;
    sec_chk_st_d2 <= sec_chk_st_d1;
  end
end

generate for(chi=0;chi<16;chi++) begin: chn_sig
  assign chn_meta_ture[chi] = |chn_curr_ctrllk_reg[chi].dw1.md_size;
  assign chn_ud_size[chi]   = chn_curr_ctrllk_reg[chi].dw1.lba_size? {{(LBA_DWID-1){1'b0}},1'b1}<<9: {{(LBA_DWID-1){1'b0}},1'b1}<<12;
  assign chn_md_size[chi]         = chn_meta_ture[chi]? ((chn_curr_ctrllk_reg[chi].dw1.md_size==3'b001)? {{(META_DWID-1){1'b0}},1'b1}<<3:
                                                         (chn_curr_ctrllk_reg[chi].dw1.md_size==3'b010)? {{(META_DWID-1){1'b0}},1'b1}<<4:
                                                         (chn_curr_ctrllk_reg[chi].dw1.md_size==3'b011)? {{(META_DWID-1){1'b0}},1'b1}<<6:

                                                         {{(META_DWID-1){1'b0}},1'b1}<<3):
                                                         {META_DWID{1'b0}};
  assign chn_decy_en[chi] = |chn_curr_ctrllk_reg[chi].dw0.dec_type;
  assign chn_pi_en[chi]           = chn_curr_ctrllk_reg[chi].dw0.pi_en &&chn_meta_ture[chi]
                                    &|chn_curr_pislk_reg[chi].dw0.e2e_pt_type;
  assign chn_e2e_prot_type[chi]   = chn_curr_pislk_reg[chi].dw0.e2e_pt_type;
  assign chn_e2e_prot_format[chi] = chn_curr_piflk_reg[chi].dw0.e2e_pt_fmt;
  assign chn_e2e_prot_loc[chi]    = chn_curr_piflk_reg[chi].dw0.e2e_pt_loc;
  assign chn_e2e_pract[chi]       = chn_curr_piflk_reg[chi].dw0.pract;
  assign chn_uid[chi]             = chn_curr_ctrllk_reg[chi].dw1.uid;
  assign chn_lba_trans_mode[chi]  = chn_curr_ctrllk_reg[chi].dw1.lba_tr_mode;
  assign chn_meta_trans_mode[chi] = chn_curr_ctrllk_reg[chi].dw1.md_tr_mode;
  assign chn_ctrl_id[chi]         = chn_curr_ctrllk_reg[chi].dw1.ctrl_id;
  assign chn_port_id[chi]         = chn_curr_ctrllk_reg[chi].dw1.port_id;
  assign chn_meta_ptr_true[chi]   = chn_curr_ctrllk_reg[chi].dw1.md_ptr_true;
  assign chn_pi_req_info[chi]     = {chn_curr_piflk_reg[chi].dw0.ivld_pi_err_pchk,
                                     {7'h0,chn_buf0_curr_lba_ofs[chi]},
                                     chn_curr_piflk_reg[chi].dw2.lbstm_h,chn_curr_piflk_reg[chi].dw1.lbstm_l,
                                     chn_curr_pislk_reg[chi].dw0.sts,
                                     chn_curr_pislk_reg[chi].dw0.lbst_lbrt_l2,chn_curr_pislk_reg[chi].dw2.lbst_lbrt_l1,chn_curr_pislk_reg[chi].dw1.lbst_lbrt_l0,
                                     chn_curr_pislk_reg[chi].dw3.app_tag_mask,
                                     chn_curr_pislk_reg[chi].dw3.app_tag,
                                     chn_curr_pislk_reg[chi].dw0.stc,
                                     chn_curr_pislk_reg[chi].dw0.grdchk,
                                     chn_curr_pislk_reg[chi].dw0.atchk,
                                     chn_curr_pislk_reg[chi].dw0.rtchk,
                                     chn_curr_ctrllk_reg[chi].dw1.md_size,
                                     chn_curr_ctrllk_reg[chi].dw1.lba_size,
                                     chn_curr_piflk_reg[chi].dw0.pract,
                                     chn_curr_pislk_reg[chi].dw0.e2e_pt_type,
                                     chn_curr_piflk_reg[chi].dw0.e2e_pt_fmt,
                                     chn_curr_piflk_reg[chi].dw0.e2e_pt_loc,
                                     is_e2e_write,
                                     chn_curr_ctrllk_reg[chi].dw0.pi_en};

  always_ff @(posedge clk or negedge rst_n) begin
    if(~rst_n) begin
      chn_buf0_curr_lba_ofs[chi] <= 9'h0;
    end else if(buf0_lba_pop_done &(chid_sel==chi[3:0])) begin
      if(chn_buf0_curr_lba_ofs[chi][8:0]==chn_curr_req_nlb_e[chi]-1'b1)begin
        chn_buf0_curr_lba_ofs[chi] <= 9'h0;
      end else begin
        chn_buf0_curr_lba_ofs[chi] <= chn_buf0_curr_lba_ofs[chi]+1'b1;
      end
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(~rst_n) begin
      chn_pi_curr_lba_ofs[chi] <= 9'h0;
    end else if((pi_ctrl_fifo_dout.chid==chi[3:0]) &&~pi_ctrl_fifo_empty
                 &&pi_ctrl_fifo_dout.dpkg_err) begin
        chn_pi_curr_lba_ofs[chi] <= 9'h0;
    end else if((pi_ctrl_fifo_dout.chid==chi[3:0]) &&~pi_ctrl_fifo_empty
                 &&pichk_sts_vld &&pichk_sts_rdy) begin
      if(chn_pi_curr_lba_ofs[chi][8:0]==(chn_req_nlb_e_pstg[chi]-1'b1)) begin
        chn_pi_curr_lba_ofs[chi] <= 9'h0;
      end else begin
        chn_pi_curr_lba_ofs[chi] <= chn_pi_curr_lba_ofs[chi]+1'b1;
      end
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(~rst_n) begin
      chn_buf1_curr_lba_ofs[chi] <= 9'h0;
    end else if(buf1_lba_push_done &(buf1_ctrl_fifo_dout.chid==chi[3:0])) begin
      if(chn_buf1_curr_lba_ofs[chi][8:0]==chn_req_nlb_e_b1stg[chi]-1'b1) begin
        chn_buf1_curr_lba_ofs[chi] <= 9'h0;
      end else begin
        chn_buf1_curr_lba_ofs[chi] <= chn_buf1_curr_lba_ofs[chi]+1'b1;
      end
    end
  end


  always_ff @(posedge clk or negedge rst_n) begin
    if(~rst_n) begin
      chn_baselk_reg_cnsm[chi] <= 1'b0;
    end else begin
      chn_baselk_reg_cnsm[chi] <= chn_baselk_reg_vld[chi] &&buf0_pop_req_arb_done
                                  &&(chid_sel==chi[3:0]) &&(~|chn_buf0_curr_lba_ofs[chi]);
    end
  end


  always_ff @(posedge clk or negedge rst_n) begin
    if(~rst_n) begin
      chn_req_nlb_reg_cnsm[chi] <= 1'b0;
    end else begin
      chn_req_nlb_reg_cnsm[chi] <= chn_req_nlb_reg_vld[chi] &buf0_pop_req_arb_done
                                   &(chid_sel==chi[3:0]) &(~|chn_buf0_curr_lba_ofs[chi]);
    end
  end

  assign chn_curr_req_nlb_e[chi]     = {~|chn_curr_req_nlb_reg[chi], chn_curr_req_nlb_reg[chi][7:0]};
  assign chn_buf0_last_lba_ture[chi] = chn_buf0_curr_lba_ofs[chi]==(chn_curr_req_nlb_e[chi]-1'b1);
  assign chn_buf1_last_lba_ture[chi] = chn_buf1_curr_lba_ofs[chi]==(chn_req_nlb_e_b1stg[chi]-1'b1);

  always_ff @(posedge clk or negedge rst_n) begin
    if(~rst_n) begin
      chn_curr_req_nlb_reg[chi] <= 8'h0;
    end else if(chn_req_nlb_reg_vld[chi] &&chn_req_nlb_reg_cnsm[chi]) begin
      chn_curr_req_nlb_reg[chi] <= chn_req_nlb_reg[chi];
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(~rst_n) begin
      chn_curr_rtry_lst[chi] <= 1'h0;
    end else if(chn_req_nlb_reg_vld[chi] &&chn_req_nlb_reg_cnsm[chi]) begin
      chn_curr_rtry_lst[chi] <= chn_rtry_lst_reg[chi];
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(~rst_n) begin
      chn_req_nlb_e_pstg[chi] <= 9'h0;
    end else if(~pi_ctrl_fifo_empty) begin
      chn_req_nlb_e_pstg[chi] <= pi_ctrl_fifo_dout.req_nlb;
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(~rst_n) begin
      chn_req_nlb_e_b1stg[chi] <= 9'h0;
    end else if(~buf1_ctrl_fifo_empty)  begin
      chn_req_nlb_e_b1stg[chi] <= buf1_ctrl_fifo_dout.req_nlb;
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(~rst_n) begin
      chn_req_id_reg[chi] <= {($clog2(CHN_REQID_MAX)){1'b0}};
    end else if(chn_req_nlb_reg_vld[chi] &&chn_req_nlb_reg_cnsm[chi]) begin
      if(chn_req_id_reg[chi]==(CHN_REQID_MAX-1'b1)) begin
        chn_req_id_reg[chi] <= {($clog2(CHN_REQID_MAX)){1'b0}};
      end else begin
        chn_req_id_reg[chi] <= chn_req_id_reg[chi]+1'b1;
      end
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(~rst_n) begin
      chn_curr_baselk_vld[chi] <= 1'b0;
    end else if(chn_baselk_reg_vld[chi] &&chn_baselk_reg_cnsm[chi]) begin
      chn_curr_baselk_vld[chi] <= 1'b1;
    end else if(chn_buf0_last_lba_ture[chi] &&(chid_sel==chi[3:0])
                &&buf0_last_lba &&buf0_lba_pop_done) begin
      chn_curr_baselk_vld[chi] <= 1'b0;
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(~rst_n) begin
      chn_curr_ctrllk_reg[chi] <= {LKFIFO_ODWID{1'b0}};
    end else if(chn_baselk_reg_vld[chi] &chn_baselk_reg_cnsm[chi]) begin
      chn_curr_ctrllk_reg[chi] <= chn_ctrllk_reg[chi];
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(~rst_n) begin
      chn_curr_piflk_reg[chi] <= {LKFIFO_ODWID{1'b0}};
    end else if(chn_baselk_reg_vld[chi] &chn_baselk_reg_cnsm[chi]) begin
      chn_curr_piflk_reg[chi] <= chn_piflk_reg[chi];
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(~rst_n) begin
      chn_curr_pislk_reg[chi] <= {LKFIFO_ODWID{1'b0}};
    end else if(chn_baselk_reg_vld[chi] &chn_baselk_reg_cnsm[chi]) begin
      chn_curr_pislk_reg[chi] <= chn_pislk_reg[chi];
    end
  end
end endgenerate


assign buf0_pop_en        = buf0_pop_busy &&((buf0_midfifo_avail>2)||((buf0_midfifo_avail==2'd2) &&buf0_align_hdshk))
                            &&~buf0_ud_pop_done_d &&~buf0_lba_pop_done_d1;
assign buf0_pop_ptr = buf0_curr_btaddr[BYTE_ADDR_INSEG-1:BYTE_ADDR_INDW];
assign buf0_pop_dvld      = (buf00_pop_dvld &buf0_pop_req_arb_sel[0])|
                            (buf01_pop_dvld &buf0_pop_req_arb_sel[1])|
                            (buf02_pop_dvld &buf0_pop_req_arb_sel[2])|
                            (buf03_pop_dvld &buf0_pop_req_arb_sel[3]);
assign buf00_seg_rls_en  = buf0_pop_req_arb_sel[0] &buf0_seg_rls_en;
assign buf01_seg_rls_en  = buf0_pop_req_arb_sel[1] &buf0_seg_rls_en;
assign buf02_seg_rls_en  = buf0_pop_req_arb_sel[2] &buf0_seg_rls_en;
assign buf03_seg_rls_en  = buf0_pop_req_arb_sel[3] &buf0_seg_rls_en;
assign buf00_seg_rls_idx = buf00_pop_seg;
assign buf01_seg_rls_idx = buf01_pop_seg;
assign buf02_seg_rls_idx = buf02_pop_seg;
assign buf03_seg_rls_idx = buf03_pop_seg;
assign buf00_pop_ord_sel = 1'b0;
assign buf01_pop_ord_sel = 1'b0;
assign buf02_pop_ord_sel = 1'b0;
assign buf03_pop_ord_sel = 1'b0;
assign buf00_pop_en      = buf0_pop_en &buf0_pop_req_arb_sel[0];
assign buf01_pop_en      = buf0_pop_en &buf0_pop_req_arb_sel[1];
assign buf02_pop_en      = buf0_pop_en &buf0_pop_req_arb_sel[2];
assign buf03_pop_en      = buf0_pop_en &buf0_pop_req_arb_sel[3];
assign buf00_pop_ptr     = {(BUF0_DATA_DEP_LOG2+1){buf0_pop_req_arb_sel[0]}} &buf0_pop_ptr;
assign buf01_pop_ptr     = {(BUF0_DATA_DEP_LOG2+1){buf0_pop_req_arb_sel[1]}} &buf0_pop_ptr;
assign buf02_pop_ptr     = {(BUF0_DATA_DEP_LOG2+1){buf0_pop_req_arb_sel[2]}} &buf0_pop_ptr;
assign buf03_pop_ptr     = {(BUF0_DATA_DEP_LOG2+1){buf0_pop_req_arb_sel[3]}} &buf0_pop_ptr;
assign buf0_pop_data      = ({NVMC_DWID{buf0_pop_req_arb_sel[0]}}&buf00_pop_data)|
                            ({NVMC_DWID{buf0_pop_req_arb_sel[1]}}&buf01_pop_data)|
                            ({NVMC_DWID{buf0_pop_req_arb_sel[2]}}&buf02_pop_data)|
                            ({NVMC_DWID{buf0_pop_req_arb_sel[3]}}&buf03_pop_data);
assign buf0_pop_eccsts    = ({2{buf0_pop_req_arb_sel[0]}}&buf00_pop_eccsts)|
                            ({2{buf0_pop_req_arb_sel[1]}}&buf01_pop_eccsts)|
                            ({2{buf0_pop_req_arb_sel[2]}}&buf02_pop_eccsts)|
                            ({2{buf0_pop_req_arb_sel[3]}}&buf03_pop_eccsts);
assign buf00_dpkg_nlb = {(~|buf00_seg_rsv_queue_dout_st.din_nlb),buf00_seg_rsv_queue_dout_st.din_nlb};
assign buf01_dpkg_nlb = {(~|buf01_seg_rsv_queue_dout_st.din_nlb),buf01_seg_rsv_queue_dout_st.din_nlb};
assign buf02_dpkg_nlb = {(~|buf02_seg_rsv_queue_dout_st.din_nlb),buf02_seg_rsv_queue_dout_st.din_nlb};
assign buf03_dpkg_nlb = {(~|buf03_seg_rsv_queue_dout_st.din_nlb),buf03_seg_rsv_queue_dout_st.din_nlb};
assign buf0_dpkg_nlb      = (({4{buf0_pop_req_arb_sel[0]}} &buf00_dpkg_nlb)|
                             ({4{buf0_pop_req_arb_sel[1]}} &buf01_dpkg_nlb)|
                             ({4{buf0_pop_req_arb_sel[2]}} &buf02_dpkg_nlb)|
                             ({4{buf0_pop_req_arb_sel[3]}} &buf03_dpkg_nlb));
assign buf0_pop_all_done      = buf0_lba_pop_done_d2 &&buf0_last_lba_d2;
assign buf0_seg_rsv_queue_pop = buf0_pop_all_done;

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf0_pop_all_done_d <= 1'b0;
  end else begin
    buf0_pop_all_done_d <= buf0_pop_all_done;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf00_pop_seg <= {BUF0_SEG_NUM_LOG2{1'b0}};
  end else if(buf0_pop_req_arb_done &buf0_pop_req_arb_sel[0]) begin
    buf00_pop_seg <= buf00_seg_rsv_queue_dout_st.seg_num;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf01_pop_seg <= {BUF0_SEG_NUM_LOG2{1'b0}};
  end else if(buf0_pop_req_arb_done &buf0_pop_req_arb_sel[1]) begin
    buf01_pop_seg <= buf01_seg_rsv_queue_dout_st.seg_num;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf02_pop_seg <= {BUF0_SEG_NUM_LOG2{1'b0}};
  end else if(buf0_pop_req_arb_done &buf0_pop_req_arb_sel[2]) begin
    buf02_pop_seg <= buf02_seg_rsv_queue_dout_st.seg_num;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf03_pop_seg <= {BUF0_SEG_NUM_LOG2{1'b0}};
  end else if(buf0_pop_req_arb_done &buf0_pop_req_arb_sel[3]) begin
    buf03_pop_seg <= buf03_seg_rsv_queue_dout_st.seg_num;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf0_seg_rls_en <= 1'b0;
  end else begin
    buf0_seg_rls_en <= buf0_lba_pop_done &&buf0_last_lba;
  end
end


assign buf0_curr_meta_start_btaddr = BYTE_ADDR_INSEG'(buf0_curr_lba_start_btaddr+curr_ud_size);
assign buf0_curr_meta_stop_btaddr  = BYTE_ADDR_INSEG'(buf0_curr_meta_start_btaddr+curr_md_size);
assign buf0_total_udo_pop_cnt      = 8'(buf0_curr_meta_start_btaddr[BYTE_ADDR_INSEG-1:BYTE_ADDR_INDW]-
                                        buf0_curr_lba_start_btaddr[BYTE_ADDR_INSEG-1:BYTE_ADDR_INDW]+
                                        {{(BYTE_ADDR_INSEG-BYTE_ADDR_INDW-1){1'b0}},|buf0_curr_meta_start_btaddr[BYTE_ADDR_INDW-1:0]});
assign buf0_total_mdo_pop_cnt      = 3'(buf0_curr_meta_stop_btaddr[BYTE_ADDR_INSEG-1:BYTE_ADDR_INDW]-
                                        buf0_curr_meta_start_btaddr[BYTE_ADDR_INSEG-1:BYTE_ADDR_INDW]+
                                        {{(BYTE_ADDR_INSEG-BYTE_ADDR_INDW-1){1'b0}},|buf0_curr_meta_stop_btaddr[BYTE_ADDR_INDW-1:0]});
assign buf0_next_lba_start_btaddr = BYTE_ADDR_INSEG'(buf0_curr_lba_start_btaddr+curr_ud_size+curr_md_size);
assign buf0_ud_pop_done           = buf0_pop_en &&(buf0_pop_cnt==buf0_total_udo_pop_cnt-1'b1);
assign buf0_lba_pop_done           = curr_meta_true? (buf0_pop_en &(buf0_pop_cnt=={5'h0,buf0_total_mdo_pop_cnt}-1'b1) &buf0_ud_pop_done_indr):
                                                      buf0_ud_pop_done;
assign buf0_last_lba = buf0_is_busy &&({1'b0,buf0_curr_lba_cnt}==(buf0_dpkg_nlb-1'b1));

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf0_ud_pop_done_indr <= 1'b0;
  end else if(buf0_lba_pop_done) begin
    buf0_ud_pop_done_indr <= 1'b0;
  end else if(buf0_ud_pop_done) begin
    buf0_ud_pop_done_indr <= 1'b1;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf0_curr_lba_cnt <= 3'b0;
  end else if(buf0_lba_pop_done) begin
    if({1'b0,buf0_curr_lba_cnt}==(buf0_dpkg_nlb-1'b1)) begin
      buf0_curr_lba_cnt <= 3'b0;
    end else begin
      buf0_curr_lba_cnt <= buf0_curr_lba_cnt+1'b1;
    end
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf0_rem_pop_trigger <= 1'b0;
  end else if(buf0_lba_pop_done &~buf0_last_lba) begin
    buf0_rem_pop_trigger <= 1'b1;
  end else begin
    buf0_rem_pop_trigger <= 1'b0;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf0_pop_cnt <= 8'b0;
  end else if(buf0_pop_en) begin
    if((is_buf0_pop_lba_stage &(buf0_pop_cnt==(buf0_total_udo_pop_cnt-1'b1)))|
       (is_buf0_pop_meta_stage &(buf0_pop_cnt==({5'h0,buf0_total_mdo_pop_cnt}-1'b1)))) begin
      buf0_pop_cnt <= 8'b0;
    end else begin
      buf0_pop_cnt <= buf0_pop_cnt + 1'b1;
    end
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    is_buf0_pop_lba_stage <= 1'b0;
  end else if(sec_chk_st|buf0_rem_pop_trigger) begin
    is_buf0_pop_lba_stage <= 1'b1;
  end else if(buf0_pop_en &(buf0_pop_cnt==(buf0_total_udo_pop_cnt-1'b1))) begin
    is_buf0_pop_lba_stage <= 1'b0;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    is_buf0_pop_meta_stage <= 1'b0;
  end else if(curr_meta_true &buf0_pop_en) begin
    if(buf0_pop_cnt==(buf0_total_udo_pop_cnt-1'b1)) begin
      is_buf0_pop_meta_stage <= 1'b1;
    end else if(buf0_pop_cnt==({5'h0,buf0_total_mdo_pop_cnt}-1'b1)) begin
      is_buf0_pop_meta_stage <= 1'b0;
    end
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf0_ud_pop_done_d <= 1'b0;
  end else begin
    buf0_ud_pop_done_d <= buf0_ud_pop_done;
  end
end


assign buf0_midfifo_push = buf0_pop_dvld &&~buf0_midfifo_full;
assign buf0_midfifo_din              = {is_buf0_pop_lba_stage_d2,
                                        is_buf0_pop_meta_stage_d2,
                                        buf0_pop_data};
assign buf0_midfifo_pop              = ~buf0_midfifo_empty
                                        &&(~buf0_align_vld_e||(buf0_align_vld_e &&buf0_align_rdy))
                                        &&~buf0_midfifo_md_done_d &&~buf0_midfifo_ud_done_d;
assign buf0_midfifo_total_ud_pop_cnt = buf0_acmp_mid_fifo_dout.ud_cnt &{8{~buf0_acmp_mid_fifo_empty}};
assign buf0_midfifo_total_md_pop_cnt = buf0_acmp_mid_fifo_dout.md_cnt &{3{~buf0_acmp_mid_fifo_empty}};
assign buf0_midfifo_addr             = buf0_acmp_mid_fifo_dout.btaddr &{BYTE_ADDR_INDW{~buf0_acmp_mid_fifo_empty}};
assign buf0_midfifo_ud_done          = buf0_midfifo_pop &&(buf0_midfifo_cnt==(buf0_midfifo_total_ud_pop_cnt-1'b1));
assign buf0_midfifo_md_done          = buf0_midfifo_md_stg &&buf0_midfifo_pop &&(buf0_midfifo_cnt==({5'h0,buf0_midfifo_total_md_pop_cnt}-1'b1));
assign buf0_midfifo_lba_done         = buf0_midfifo_md_ture? buf0_midfifo_md_done: buf0_midfifo_ud_done;
assign buf0_midfifo_md_ture          = (|buf0_acmp_mid_fifo_dout.md_cnt &&~buf0_acmp_mid_fifo_empty);
assign buf0_acmp_mid_fifo_push       = ~buf0_acmp_mid_fifo_full
                                       &&buf0_pop_dvld &&is_buf0_pop_lba_stage_d2 &&(~|buf0_pop_cnt_d2);
assign buf0_acmp_mid_fifo_din.md_cnt = buf0_total_md_pop_cnt_d2;
assign buf0_acmp_mid_fifo_din.ud_cnt = buf0_total_ud_pop_cnt_d2;
assign buf0_acmp_mid_fifo_din.btaddr = buf0_curr_btaddr_ofs_d2;
assign buf0_acmp_mid_fifo_pop        = buf0_midfifo_lba_done;

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf0_midfifo_pop_invld <= 1'b0;
  end else begin
    buf0_midfifo_pop_invld <= buf0_midfifo_dout_t[NVMC_DWID+1] &&buf0_align_ud_done;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf0_pop_cnt_d1 <= 8'h0;
    buf0_pop_cnt_d2 <= 8'h0;
    buf0_total_ud_pop_cnt_d1 <= 8'h0;
    buf0_total_ud_pop_cnt_d2 <= 8'h0;
    buf0_total_md_pop_cnt_d1 <= 3'h0;
    buf0_total_md_pop_cnt_d2 <= 3'h0;
  end else begin
    buf0_pop_cnt_d1 <= buf0_pop_cnt;
    buf0_pop_cnt_d2 <= buf0_pop_cnt_d1;
    buf0_total_ud_pop_cnt_d1 <= buf0_total_udo_pop_cnt;
    buf0_total_ud_pop_cnt_d2 <= buf0_total_ud_pop_cnt_d1;
    buf0_total_md_pop_cnt_d1 <= buf0_total_mdo_pop_cnt;
    buf0_total_md_pop_cnt_d2 <= buf0_total_md_pop_cnt_d1;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf0_midfifo_ud_done_d <= 1'b0;
    buf0_midfifo_md_done_d <= 1'b0;
  end else begin
    buf0_midfifo_ud_done_d <= buf0_midfifo_ud_done;
    buf0_midfifo_md_done_d <= buf0_midfifo_md_done;
  end
end
always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf0_midfifo_md_stg <= 1'b0;
  end else if(buf0_midfifo_pop &&buf0_midfifo_md_ture) begin
    if(buf0_midfifo_cnt==(buf0_midfifo_total_ud_pop_cnt-1'b1)) begin
      buf0_midfifo_md_stg <= 1'b1;
    end else if(buf0_midfifo_cnt==({5'h0,buf0_midfifo_total_md_pop_cnt}-1'b1)) begin
      buf0_midfifo_md_stg <= 1'b0;
    end
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf0_midfifo_cnt <= 8'b0;
  end else if(buf0_midfifo_pop) begin
    if(((buf0_midfifo_cnt==(buf0_midfifo_total_ud_pop_cnt-1'b1)))|
       (buf0_midfifo_md_stg &(buf0_midfifo_cnt==({5'h0,buf0_midfifo_total_md_pop_cnt}-1'b1)))) begin
      buf0_midfifo_cnt <= 8'b0;
    end else begin
      buf0_midfifo_cnt <= buf0_midfifo_cnt + 1'b1;
    end
  end
end


assign buf0_align_vld = buf0_align_vld_e;

assign buf0_align_rdy            = dec_en_astg? ((dec_get_ack_comb &&(~decry_din_vld||dec_din_hdshk) &&~dec_din_ud_done)||align_md_fifo_push):
                                   pi_en_astg? (pi_get_ack_comb &&(~pi_din_vld||pi_din_hdshk)):
                                   buf1_seg_occd &&(dpkg_id_astg==buf1_ctrl_fifo_dout.dpkg_id);
assign buf0_align_hdshk = buf0_align_vld &&buf0_align_rdy;
assign lba_size_astg    = LBA_DWID'(ud_size_astg + md_size_astg);
assign total_lba_bcnt_astg       = 8'(lba_size_astg[LBA_DWID-1:BYTE_ADDR_INDW]
                                          +{{(LBA_DWID-BYTE_ADDR_INDW-1){1'b0}},|lba_size_astg[BYTE_ADDR_INDW-1:0]});
assign total_ud_bcnt_astg        = 8'(ud_size_astg[LBA_DWID-1:BYTE_ADDR_INDW]
                                         +{{(LBA_DWID-BYTE_ADDR_INDW-1){1'b0}},|ud_size_astg[BYTE_ADDR_INDW-1:0]});
assign total_md_bcnt_astg        = 3'(md_size_astg[META_DWID-1:BYTE_ADDR_INDW]
                                         +{{(META_DWID-BYTE_ADDR_INDW-1){1'b0}},|md_size_astg[BYTE_ADDR_INDW-1:0]});
assign buf0_align_ud_done = buf0_align_hdshk&&(buf0_align_cnt==total_ud_bcnt_astg-1'b1);
assign buf0_align_md_done        = buf0_align_ud_done_indr && buf0_align_hdshk
                                   &&(buf0_align_cnt=={5'h0,(total_md_bcnt_astg-1'b1)});
assign buf0_align_lba_done      = (|md_size_astg)? buf0_align_md_done: buf0_align_ud_done;
assign buf0_align_last_lba_ture = buf0_is_algn &&({1'b0,buf0_align_lba_cnt}==(dpkg_nlb_astg-1'b1));

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf0_align_lba_done_d <= 1'b0;
  end else begin
    buf0_align_lba_done_d <= buf0_align_lba_done;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf0_align_ud_done_d <= 1'b0;
  end else begin
    buf0_align_ud_done_d <= buf0_align_ud_done;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf0_align_lba_cnt <= 3'b0;
  end else if(buf0_align_lba_done) begin
    if({1'b0,buf0_align_lba_cnt}==(dpkg_nlb_astg-1'b1)) begin
      buf0_align_lba_cnt <= 3'b0;
    end else begin
      buf0_align_lba_cnt <= buf0_align_lba_cnt+1'b1;
    end
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf0_is_algn <= 1'b0;
  end else if(buf0_midfifo_pop &&~buf0_is_algn) begin
    buf0_is_algn <= 1'b1;
  end else if(buf0_align_last_lba_ture &&buf0_align_lba_done) begin
    buf0_is_algn <= 1'b0;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf0_is_algn_d <= 1'b0;
  end else begin
    buf0_is_algn_d <= buf0_is_algn;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    ud_size_astg   <= {LBA_DWID{1'b0}};
    md_size_astg   <= {META_DWID{1'b0}};
    dpkg_nlb_astg  <= 4'h0;
    dec_en_astg    <= 1'b0;
    pi_en_astg     <= 1'b0;
    dpkg_id_astg   <= 2'b0;
    chid_astg      <= 4'h0;
    reqid_astg     <= {($clog2(`CHN_REQID_MAX)){1'b0}};
  end else if(buf0_is_algn &&~buf0_is_algn_d) begin
    md_size_astg   <= curr_md_size;
    ud_size_astg   <= curr_ud_size;
    dpkg_nlb_astg  <= buf0_dpkg_nlb;
    dec_en_astg    <= curr_dec_en;
    pi_en_astg     <= curr_pi_en;
    dpkg_id_astg   <= dpkg_id_b0stg;
    chid_astg      <= chid_sel;
    reqid_astg     <= chn_req_id_reg[chid_sel];
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf0_align_ud_done_indr <= 1'b0;
  end else if(buf0_align_lba_done) begin
    buf0_align_ud_done_indr <= 1'b0;
  end else if(buf0_align_ud_done) begin
    buf0_align_ud_done_indr <= 1'b1;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf0_align_cnt <= 8'b0;
  end else if(buf0_align_ud_done) begin
    buf0_align_cnt <= 8'b0;
  end else if(buf0_align_ud_done_indr &&buf0_align_md_done) begin
    buf0_align_cnt <= 8'b0;
  end else if(buf0_align_vld &&buf0_align_rdy) begin
    buf0_align_cnt <= buf0_align_cnt+1'b1;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf0_curr_lba_start_btaddr <= {BYTE_ADDR_INSEG{1'b0}};
  end else if(buf0_pop_req_arb_done) begin
    buf0_curr_lba_start_btaddr <= {BYTE_ADDR_INSEG{1'b0}};
  end else if(buf0_lba_pop_done) begin
    buf0_curr_lba_start_btaddr <= buf0_next_lba_start_btaddr;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf0_curr_btaddr <= {BYTE_ADDR_INSEG{1'b0}};
  end else if(buf0_pop_req_arb_done) begin
    buf0_curr_btaddr <= {BYTE_ADDR_INSEG{1'b0}};
  end else if(buf0_lba_pop_done) begin
    buf0_curr_btaddr <= buf0_next_lba_start_btaddr;
  end else if(buf0_ud_pop_done &(|buf0_curr_btaddr[BYTE_ADDR_INDW-1:0])) begin
    buf0_curr_btaddr <= buf0_curr_btaddr;
  end else if(buf0_pop_en) begin
    buf0_curr_btaddr <= buf0_curr_btaddr+13'($unsigned(NVMC_DBYTE));
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf0_curr_btaddr_ofs_d1 <= {BYTE_ADDR_INDW{1'b0}};
    buf0_curr_btaddr_ofs_d2 <= {BYTE_ADDR_INDW{1'b0}};
    is_buf0_pop_lba_stage_d1 <= 1'b0;
    is_buf0_pop_lba_stage_d2 <= 1'b0;
    is_buf0_pop_meta_stage_d1 <= 1'b0;
    is_buf0_pop_meta_stage_d2 <= 1'b0;
  end else begin
    buf0_curr_btaddr_ofs_d1 <= buf0_curr_btaddr[BYTE_ADDR_INDW-1:0];
    buf0_curr_btaddr_ofs_d2 <= buf0_curr_btaddr_ofs_d1;
    is_buf0_pop_lba_stage_d1 <= is_buf0_pop_lba_stage;
    is_buf0_pop_lba_stage_d2 <= is_buf0_pop_lba_stage_d1;
    is_buf0_pop_meta_stage_d1 <= is_buf0_pop_meta_stage;
    is_buf0_pop_meta_stage_d2 <= is_buf0_pop_meta_stage_d1;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf0_align_vld_e <= 1'b0;
  end else if(buf0_midfifo_pop &&(~buf0_align_ud_done||buf0_midfifo_md_done)) begin
    buf0_align_vld_e <= 1'b1;
  end else if(buf0_align_vld_e &&buf0_align_rdy) begin
    buf0_align_vld_e <= 1'b0;
  end
end


assign align_md_fifo_push = ~align_md_fifo_full &&dec_en_astg
                              &&buf0_midfifo_md_done_d &&buf0_align_vld;
assign align_md_fifo_din  = {pi_en_astg,buf0_align_data};
assign align_md_fifo_pien = ~align_md_fifo_empty &&align_md_fifo_dout[NVMC_DWID];
assign align_md_fifo_pop  = ~align_md_fifo_empty
                            &&~deco_ctrl_fifo_empty && |deco_ctrl_fifo_dout.md_size
                            &&(align_md_fifo_pien? pi_din_ud_done: buf1_ud_push_done);
always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf0_midfifo_pop_d <= 1'b0;
    align_md_fifo_pop_d <= 1'b0;
  end else begin
    buf0_midfifo_pop_d <= buf0_midfifo_pop;
    align_md_fifo_pop_d <= align_md_fifo_pop;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf0_midfifo_dout_d <= {BUF0_MIDFIFO_DWID{1'b0}};
  end else if(buf0_midfifo_pop) begin
    buf0_midfifo_dout_d <= buf0_midfifo_dout;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf0_align_data_d <= {NVMC_DWID{1'b0}};
  end else begin
    buf0_align_data_d <= buf0_align_data;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf0_align_addr <= {BYTE_ADDR_INDW{1'b0}};
  end else if(buf0_midfifo_pop) begin
    buf0_align_addr <= buf0_midfifo_addr;
  end
end

assign buf0_midfifo_dout_t = buf0_midfifo_dout &{BUF0_MIDFIFO_DWID{~buf0_midfifo_empty}};
generate if(NVMC_DWID==512) begin: buf0_align_data512
  always_comb begin
    buf0_align_data = buf0_align_data_d;
    if(buf0_midfifo_pop_d) begin
      case(buf0_align_addr)
      6'd0 : buf0_align_data = buf0_midfifo_dout_d[512-1:0];
      6'd1 : buf0_align_data = {buf0_midfifo_dout_t[1*8-1:0] , buf0_midfifo_dout_d[512-1:1*8]};
      6'd2 : buf0_align_data = {buf0_midfifo_dout_t[2*8-1:0] , buf0_midfifo_dout_d[512-1:2*8]};
      6'd3 : buf0_align_data = {buf0_midfifo_dout_t[3*8-1:0] , buf0_midfifo_dout_d[512-1:3*8]};
      6'd4 : buf0_align_data = {buf0_midfifo_dout_t[4*8-1:0] , buf0_midfifo_dout_d[512-1:4*8]};
      6'd5 : buf0_align_data = {buf0_midfifo_dout_t[5*8-1:0] , buf0_midfifo_dout_d[512-1:5*8]};
      6'd6 : buf0_align_data = {buf0_midfifo_dout_t[6*8-1:0] , buf0_midfifo_dout_d[512-1:6*8]};
      6'd7 : buf0_align_data = {buf0_midfifo_dout_t[7*8-1:0] , buf0_midfifo_dout_d[512-1:7*8]};
      6'd8 : buf0_align_data = {buf0_midfifo_dout_t[8*8-1:0] , buf0_midfifo_dout_d[512-1:8*8]};
      6'd9 : buf0_align_data = {buf0_midfifo_dout_t[9*8-1:0] , buf0_midfifo_dout_d[512-1:9*8]};
      6'd10: buf0_align_data = {buf0_midfifo_dout_t[10*8-1:0], buf0_midfifo_dout_d[512-1:10*8]};
      6'd11: buf0_align_data = {buf0_midfifo_dout_t[11*8-1:0], buf0_midfifo_dout_d[512-1:11*8]};
      6'd12: buf0_align_data = {buf0_midfifo_dout_t[12*8-1:0], buf0_midfifo_dout_d[512-1:12*8]};
      6'd13: buf0_align_data = {buf0_midfifo_dout_t[13*8-1:0], buf0_midfifo_dout_d[512-1:13*8]};
      6'd14: buf0_align_data = {buf0_midfifo_dout_t[14*8-1:0], buf0_midfifo_dout_d[512-1:14*8]};
      6'd15: buf0_align_data = {buf0_midfifo_dout_t[15*8-1:0], buf0_midfifo_dout_d[512-1:15*8]};
      6'd16: buf0_align_data = {buf0_midfifo_dout_t[16*8-1:0], buf0_midfifo_dout_d[512-1:16*8]};
      6'd17: buf0_align_data = {buf0_midfifo_dout_t[17*8-1:0], buf0_midfifo_dout_d[512-1:17*8]};
      6'd18: buf0_align_data = {buf0_midfifo_dout_t[18*8-1:0], buf0_midfifo_dout_d[512-1:18*8]};
      6'd19: buf0_align_data = {buf0_midfifo_dout_t[19*8-1:0], buf0_midfifo_dout_d[512-1:19*8]};
      6'd20: buf0_align_data = {buf0_midfifo_dout_t[20*8-1:0], buf0_midfifo_dout_d[512-1:20*8]};
      6'd21: buf0_align_data = {buf0_midfifo_dout_t[21*8-1:0], buf0_midfifo_dout_d[512-1:21*8]};
      6'd22: buf0_align_data = {buf0_midfifo_dout_t[22*8-1:0], buf0_midfifo_dout_d[512-1:22*8]};
      6'd23: buf0_align_data = {buf0_midfifo_dout_t[23*8-1:0], buf0_midfifo_dout_d[512-1:23*8]};
      6'd24: buf0_align_data = {buf0_midfifo_dout_t[24*8-1:0], buf0_midfifo_dout_d[512-1:24*8]};
      6'd25: buf0_align_data = {buf0_midfifo_dout_t[25*8-1:0], buf0_midfifo_dout_d[512-1:25*8]};
      6'd26: buf0_align_data = {buf0_midfifo_dout_t[26*8-1:0], buf0_midfifo_dout_d[512-1:26*8]};
      6'd27: buf0_align_data = {buf0_midfifo_dout_t[27*8-1:0], buf0_midfifo_dout_d[512-1:27*8]};
      6'd28: buf0_align_data = {buf0_midfifo_dout_t[28*8-1:0], buf0_midfifo_dout_d[512-1:28*8]};
      6'd29: buf0_align_data = {buf0_midfifo_dout_t[29*8-1:0], buf0_midfifo_dout_d[512-1:29*8]};
      6'd30: buf0_align_data = {buf0_midfifo_dout_t[30*8-1:0], buf0_midfifo_dout_d[512-1:30*8]};
      6'd31: buf0_align_data = {buf0_midfifo_dout_t[31*8-1:0], buf0_midfifo_dout_d[512-1:31*8]};
      6'd32: buf0_align_data = {buf0_midfifo_dout_t[32*8-1:0], buf0_midfifo_dout_d[512-1:32*8]};
      6'd33: buf0_align_data = {buf0_midfifo_dout_t[33*8-1:0], buf0_midfifo_dout_d[512-1:33*8]};
      6'd34: buf0_align_data = {buf0_midfifo_dout_t[34*8-1:0], buf0_midfifo_dout_d[512-1:34*8]};
      6'd35: buf0_align_data = {buf0_midfifo_dout_t[35*8-1:0], buf0_midfifo_dout_d[512-1:35*8]};
      6'd36: buf0_align_data = {buf0_midfifo_dout_t[36*8-1:0], buf0_midfifo_dout_d[512-1:36*8]};
      6'd37: buf0_align_data = {buf0_midfifo_dout_t[37*8-1:0], buf0_midfifo_dout_d[512-1:37*8]};
      6'd38: buf0_align_data = {buf0_midfifo_dout_t[38*8-1:0], buf0_midfifo_dout_d[512-1:38*8]};
      6'd39: buf0_align_data = {buf0_midfifo_dout_t[39*8-1:0], buf0_midfifo_dout_d[512-1:39*8]};
      6'd40: buf0_align_data = {buf0_midfifo_dout_t[40*8-1:0], buf0_midfifo_dout_d[512-1:40*8]};
      6'd41: buf0_align_data = {buf0_midfifo_dout_t[41*8-1:0], buf0_midfifo_dout_d[512-1:41*8]};
      6'd42: buf0_align_data = {buf0_midfifo_dout_t[42*8-1:0], buf0_midfifo_dout_d[512-1:42*8]};
      6'd43: buf0_align_data = {buf0_midfifo_dout_t[43*8-1:0], buf0_midfifo_dout_d[512-1:43*8]};
      6'd44: buf0_align_data = {buf0_midfifo_dout_t[44*8-1:0], buf0_midfifo_dout_d[512-1:44*8]};
      6'd45: buf0_align_data = {buf0_midfifo_dout_t[45*8-1:0], buf0_midfifo_dout_d[512-1:45*8]};
      6'd46: buf0_align_data = {buf0_midfifo_dout_t[46*8-1:0], buf0_midfifo_dout_d[512-1:46*8]};
      6'd47: buf0_align_data = {buf0_midfifo_dout_t[47*8-1:0], buf0_midfifo_dout_d[512-1:47*8]};
      6'd48: buf0_align_data = {buf0_midfifo_dout_t[48*8-1:0], buf0_midfifo_dout_d[512-1:48*8]};
      6'd49: buf0_align_data = {buf0_midfifo_dout_t[49*8-1:0], buf0_midfifo_dout_d[512-1:49*8]};
      6'd50: buf0_align_data = {buf0_midfifo_dout_t[50*8-1:0], buf0_midfifo_dout_d[512-1:50*8]};
      6'd51: buf0_align_data = {buf0_midfifo_dout_t[51*8-1:0], buf0_midfifo_dout_d[512-1:51*8]};
      6'd52: buf0_align_data = {buf0_midfifo_dout_t[52*8-1:0], buf0_midfifo_dout_d[512-1:52*8]};
      6'd53: buf0_align_data = {buf0_midfifo_dout_t[53*8-1:0], buf0_midfifo_dout_d[512-1:53*8]};
      6'd54: buf0_align_data = {buf0_midfifo_dout_t[54*8-1:0], buf0_midfifo_dout_d[512-1:54*8]};
      6'd55: buf0_align_data = {buf0_midfifo_dout_t[55*8-1:0], buf0_midfifo_dout_d[512-1:55*8]};
      6'd56: buf0_align_data = {buf0_midfifo_dout_t[56*8-1:0], buf0_midfifo_dout_d[512-1:56*8]};
      6'd57: buf0_align_data = {buf0_midfifo_dout_t[57*8-1:0], buf0_midfifo_dout_d[512-1:57*8]};
      6'd58: buf0_align_data = {buf0_midfifo_dout_t[58*8-1:0], buf0_midfifo_dout_d[512-1:58*8]};
      6'd59: buf0_align_data = {buf0_midfifo_dout_t[59*8-1:0], buf0_midfifo_dout_d[512-1:59*8]};
      6'd60: buf0_align_data = {buf0_midfifo_dout_t[60*8-1:0], buf0_midfifo_dout_d[512-1:60*8]};
      6'd61: buf0_align_data = {buf0_midfifo_dout_t[61*8-1:0], buf0_midfifo_dout_d[512-1:61*8]};
      6'd62: buf0_align_data = {buf0_midfifo_dout_t[62*8-1:0], buf0_midfifo_dout_d[512-1:62*8]};
      6'd63: buf0_align_data = {buf0_midfifo_dout_t[63*8-1:0], buf0_midfifo_dout_d[512-1:63*8]};
      default: buf0_align_data = 512'h0;
      endcase
    end
  end
end else if(NVMC_DWID==256) begin: buf0_align_data256
  always_comb begin
    buf0_align_data = 256'h0;
    if(buf0_midfifo_pop_d) begin
      case(buf0_align_addr)
      5'd0 : buf0_align_data = buf0_midfifo_dout_d[256-1:0];
      5'd1 : buf0_align_data = {buf0_midfifo_dout_t[1*8-1:0] , buf0_midfifo_dout_d[256-1:1*8]};
      5'd2 : buf0_align_data = {buf0_midfifo_dout_t[2*8-1:0] , buf0_midfifo_dout_d[256-1:2*8]};
      5'd3 : buf0_align_data = {buf0_midfifo_dout_t[3*8-1:0] , buf0_midfifo_dout_d[256-1:3*8]};
      5'd4 : buf0_align_data = {buf0_midfifo_dout_t[4*8-1:0] , buf0_midfifo_dout_d[256-1:4*8]};
      5'd5 : buf0_align_data = {buf0_midfifo_dout_t[5*8-1:0] , buf0_midfifo_dout_d[256-1:5*8]};
      5'd6 : buf0_align_data = {buf0_midfifo_dout_t[6*8-1:0] , buf0_midfifo_dout_d[256-1:6*8]};
      5'd7 : buf0_align_data = {buf0_midfifo_dout_t[7*8-1:0] , buf0_midfifo_dout_d[256-1:7*8]};
      5'd8 : buf0_align_data = {buf0_midfifo_dout_t[8*8-1:0] , buf0_midfifo_dout_d[256-1:8*8]};
      5'd9 : buf0_align_data = {buf0_midfifo_dout_t[9*8-1:0] , buf0_midfifo_dout_d[256-1:9*8]};
      5'd10: buf0_align_data = {buf0_midfifo_dout_t[10*8-1:0], buf0_midfifo_dout_d[256-1:10*8]};
      5'd11: buf0_align_data = {buf0_midfifo_dout_t[11*8-1:0], buf0_midfifo_dout_d[256-1:11*8]};
      5'd12: buf0_align_data = {buf0_midfifo_dout_t[12*8-1:0], buf0_midfifo_dout_d[256-1:12*8]};
      5'd13: buf0_align_data = {buf0_midfifo_dout_t[13*8-1:0], buf0_midfifo_dout_d[256-1:13*8]};
      5'd14: buf0_align_data = {buf0_midfifo_dout_t[14*8-1:0], buf0_midfifo_dout_d[256-1:14*8]};
      5'd15: buf0_align_data = {buf0_midfifo_dout_t[15*8-1:0], buf0_midfifo_dout_d[256-1:15*8]};
      5'd16: buf0_align_data = {buf0_midfifo_dout_t[16*8-1:0], buf0_midfifo_dout_d[256-1:16*8]};
      5'd17: buf0_align_data = {buf0_midfifo_dout_t[17*8-1:0], buf0_midfifo_dout_d[256-1:17*8]};
      5'd18: buf0_align_data = {buf0_midfifo_dout_t[18*8-1:0], buf0_midfifo_dout_d[256-1:18*8]};
      5'd19: buf0_align_data = {buf0_midfifo_dout_t[19*8-1:0], buf0_midfifo_dout_d[256-1:19*8]};
      5'd20: buf0_align_data = {buf0_midfifo_dout_t[20*8-1:0], buf0_midfifo_dout_d[256-1:20*8]};
      5'd21: buf0_align_data = {buf0_midfifo_dout_t[21*8-1:0], buf0_midfifo_dout_d[256-1:21*8]};
      5'd22: buf0_align_data = {buf0_midfifo_dout_t[22*8-1:0], buf0_midfifo_dout_d[256-1:22*8]};
      5'd23: buf0_align_data = {buf0_midfifo_dout_t[23*8-1:0], buf0_midfifo_dout_d[256-1:23*8]};
      5'd24: buf0_align_data = {buf0_midfifo_dout_t[24*8-1:0], buf0_midfifo_dout_d[256-1:24*8]};
      5'd25: buf0_align_data = {buf0_midfifo_dout_t[25*8-1:0], buf0_midfifo_dout_d[256-1:25*8]};
      5'd26: buf0_align_data = {buf0_midfifo_dout_t[26*8-1:0], buf0_midfifo_dout_d[256-1:26*8]};
      5'd27: buf0_align_data = {buf0_midfifo_dout_t[27*8-1:0], buf0_midfifo_dout_d[256-1:27*8]};
      5'd28: buf0_align_data = {buf0_midfifo_dout_t[28*8-1:0], buf0_midfifo_dout_d[256-1:28*8]};
      5'd29: buf0_align_data = {buf0_midfifo_dout_t[29*8-1:0], buf0_midfifo_dout_d[256-1:29*8]};
      5'd30: buf0_align_data = {buf0_midfifo_dout_t[30*8-1:0], buf0_midfifo_dout_d[256-1:30*8]};
      5'd31: buf0_align_data = {buf0_midfifo_dout_t[31*8-1:0], buf0_midfifo_dout_d[256-1:31*8]};
      default: buf0_align_data = 256'h0;
      endcase
    end
  end
end endgenerate




assign dec_ctrl_fifo_push        = dec_ctrl_fifo_push_req &&~dec_ctrl_fifo_full &&~deco_ctrl_fifo_full;
assign dec_ctrl_fifo_pop         = dec_ctrl_fifo_pop_req &&~dec_ctrl_fifo_empty;
assign dec_ctrl_fifo_din.dpkg_id = dpkg_id_b0stg;
assign dec_ctrl_fifo_din.dpkg_err                    = uid_err_true ||req_id_err_true ||be_ccen_err_int
                                                       ||reqsts_err_ture;
assign dec_ctrl_fifo_din.dpkg_nlb                    = buf0_dpkg_nlb;
assign dec_ctrl_fifo_din.lba_size                    = chn_curr_ctrllk_reg[chid_sel].dw1.lba_size;
assign dec_ctrl_fifo_din.md_size                     = chn_curr_ctrllk_reg[chid_sel].dw1.md_size;
assign dec_ctrl_fifo_din.pi_en                       = curr_pi_en;
assign dec_ctrl_fifo_din.dec_en                      = curr_dec_en;
assign dec_ctrl_fifo_din.dec_info.rsv                = 17'h0;
assign dec_ctrl_fifo_din.dec_info.xts_tw_en          = 1'b0;
assign dec_ctrl_fifo_din.dec_info.xts_t1_memid       = 3'h0;
assign dec_ctrl_fifo_din.dec_info.is_decrpt_mode     = 1'b1;
assign dec_ctrl_fifo_din.dec_info.is_sm4             = chn_curr_ctrllk_reg[chid_sel].dw0.sm4_sel;
assign dec_ctrl_fifo_din.dec_info.key_expansion_redo = 1'b0;
assign dec_ctrl_fifo_din.dec_info.dec_mode           = (chn_curr_ctrllk_reg[chid_sel].dw0.dec_mode==2'b11)? 2'b0: chn_curr_ctrllk_reg[chid_sel].dw0.dec_mode;
assign dec_ctrl_fifo_din.dec_info.dec_type           = chn_curr_ctrllk_reg[chid_sel].dw0.dec_type;
assign dec_ctrl_fifo_din.dec_info.key_id             = chn_curr_ctrllk_reg[chid_sel].dw0.key_id[3:0];

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    dec_ctrl_fifo_push_req <= 1'b0;
  end else if(dec_ctrl_fifo_push) begin
    dec_ctrl_fifo_push_req <= 1'b0;
  end else if(sec_chk_st_d2 &&chn_decy_en[chid_sel]) begin
    dec_ctrl_fifo_push_req <= 1'b1;
  end
end

always_ff @(posedge clk or negedge rst_n)  begin
  if(~rst_n) begin
    dec_ctrl_fifo_pop_req <= 1'b0;
  end else if(dec_ctrl_fifo_pop) begin
    dec_ctrl_fifo_pop_req <= 1'b0;
  end else if(~dec_ctrl_fifo_empty &&dec_ctrl_fifo_dout.dpkg_err) begin
    dec_ctrl_fifo_pop_req <= 1'b1;
  end else if(dec_din_ud_done &&(rem_lba_num_distg==4'h1)) begin
    dec_ctrl_fifo_pop_req <= 1'b1;
  end
end


assign deco_ctrl_fifo_push                            = deco_ctrl_fifo_push_req &&~deco_ctrl_fifo_full &&~dec_ctrl_fifo_full;
assign deco_ctrl_fifo_pop                             = deco_ctrl_fifo_pop_req &&~deco_ctrl_fifo_empty;
assign deco_ctrl_fifo_din.dpkg_id                     = dpkg_id_b0stg;
assign deco_ctrl_fifo_din.dpkg_err                    = uid_err_true ||req_id_err_true ||be_ccen_err_int ||reqsts_err_ture;
assign deco_ctrl_fifo_din.dpkg_nlb                    = buf0_dpkg_nlb;
assign deco_ctrl_fifo_din.lba_size                    = chn_curr_ctrllk_reg[chid_sel].dw1.lba_size;
assign deco_ctrl_fifo_din.md_size                     = chn_curr_ctrllk_reg[chid_sel].dw1.md_size;
assign deco_ctrl_fifo_din.pi_en                       = curr_pi_en;
assign deco_ctrl_fifo_din.dec_en                      = curr_dec_en;
assign deco_ctrl_fifo_din.dec_info.rsv                = 17'h0;
assign deco_ctrl_fifo_din.dec_info.xts_tw_en          = 1'b0;
assign deco_ctrl_fifo_din.dec_info.xts_t1_memid       = 3'h0;
assign deco_ctrl_fifo_din.dec_info.is_decrpt_mode     = 1'b1;
assign deco_ctrl_fifo_din.dec_info.is_sm4             = chn_curr_ctrllk_reg[chid_sel].dw0.sm4_sel;
assign deco_ctrl_fifo_din.dec_info.key_expansion_redo = 1'b0;
assign deco_ctrl_fifo_din.dec_info.dec_mode           = (chn_curr_ctrllk_reg[chid_sel].dw0.dec_mode==2'b11)? 2'b0: chn_curr_ctrllk_reg[chid_sel].dw0.dec_mode;
assign deco_ctrl_fifo_din.dec_info.dec_type           = chn_curr_ctrllk_reg[chid_sel].dw0.dec_type;
assign deco_ctrl_fifo_din.dec_info.key_id             = chn_curr_ctrllk_reg[chid_sel].dw0.key_id[3:0];
assign dpkg_nlb_dostg                                 = deco_ctrl_fifo_dout.dpkg_nlb &{4{~deco_ctrl_fifo_empty}};
assign dpkg_id_dostg                                  = deco_ctrl_fifo_dout.dpkg_id &{2{~deco_ctrl_fifo_empty}};
assign pi_en_dostg                                    = deco_ctrl_fifo_dout.pi_en &&~deco_ctrl_fifo_empty;
assign dpkg_id_pstg                                   = pi_ctrl_fifo_dout.dpkg_id &{2{~pi_ctrl_fifo_empty}};
assign dpkg_id_b1stg                                  = buf1_ctrl_fifo_dout.dpkg_id &{2{~buf1_ctrl_fifo_empty}};
assign dpkgid_eq_dostg                                = (dpkg_id_dostg==dpkg_id_b1stg);
assign dpkgid_eq_dostg_api                            = (dpkg_id_dostg==dpkg_id_pstg);

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    deco_ctrl_fifo_push_req <= 1'b0;
  end else if(deco_ctrl_fifo_push) begin
    deco_ctrl_fifo_push_req <= 1'b0;
  end else if(sec_chk_st_d2 &&chn_decy_en[chid_sel]) begin
    deco_ctrl_fifo_push_req <= 1'b1;
  end
end

always_ff @(posedge clk or negedge rst_n)  begin
  if(~rst_n) begin
    deco_ctrl_fifo_pop_req <= 1'b0;
  end else if(deco_ctrl_fifo_pop) begin
    deco_ctrl_fifo_pop_req <= 1'b0;
  end else if(~deco_ctrl_fifo_empty &&deco_ctrl_fifo_dout.dpkg_err) begin
    deco_ctrl_fifo_pop_req <= 1'b1;
  end else if(dec_dout_ud_done &&(rem_lba_num_dostg==4'h1)) begin
    deco_ctrl_fifo_pop_req <= 1'b1;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rem_lba_num_dostg <= 4'h0;
  end else if(~deco_ctrl_fifo_empty &&(~|dec_dout_lba_cnt)
              &&~(decry_dout_rdy &&decry_dout_vld)) begin
    rem_lba_num_dostg <= dpkg_nlb_dostg;
  end else if(dec_dout_ud_done && |rem_lba_num_dostg) begin
    rem_lba_num_dostg <= rem_lba_num_dostg-1'b1;
  end
end


always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    decry_arb_req <= 1'b0;
  end else if(dec_din_ud_done) begin
    decry_arb_req <= 1'b0;
  end else if(~decry_arb_req &&~dec_ctrl_fifo_empty &&~dec_ctrl_fifo_pop
              &&~dec_ctrl_fifo_dout.dpkg_err) begin
    decry_arb_req <= 1'b1;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rem_lba_num_distg <= 4'h0;
  end else if(~dec_ctrl_fifo_empty &&~decry_arb_req &&(~|dec_din_lba_cnt)) begin
    rem_lba_num_distg <= dpkg_nlb_dstg;
  end else if(dec_din_ud_done) begin
    rem_lba_num_distg <= rem_lba_num_distg-1'b1;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    decry_req <= 1'b0;
  end else if(decry_req &&decry_ack) begin
    decry_req <= 1'b0;
  end else if(~decry_req &&~decry_req_int &&(|rem_lba_num_distg)
              &&~dec_ctrl_fifo_empty &&~dec_ctrl_fifo_pop
              &&~dec_ctrl_fifo_dout.dpkg_err) begin
    decry_req <= 1'b1;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    decry_req_info <= {DECRY_INFO_DWID{1'b0}};
  end else if(~decry_req &&~decry_req_int &&(|rem_lba_num_distg)
              &&~dec_ctrl_fifo_empty &&~dec_ctrl_fifo_pop
              &&~dec_ctrl_fifo_dout.dpkg_err) begin
    decry_req_info <= {DECRY_INFO_DWID{~dec_ctrl_fifo_empty}} &dec_ctrl_fifo_dout.dec_info;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    decry_req_int <= 1'b0;
  end else if(dec_din_ud_done) begin
    decry_req_int <= 1'b0;
  end else if(~decry_req_int &&(|rem_lba_num_distg)
              &&~dec_ctrl_fifo_empty &&~dec_ctrl_fifo_pop
              &&~dec_ctrl_fifo_dout.dpkg_err) begin
    decry_req_int <= 1'b1;
  end
end


assign dec_get_ack_comb = (decry_req &&decry_ack)||dec_get_ack;
assign ud_size_dstg        = ~dec_ctrl_fifo_empty?
                             (dec_ctrl_fifo_dout.lba_size? {{(LBA_DWID-1){1'b0}},1'b1}<<9: {{(LBA_DWID-1){1'b0}},1'b1}<<12):
                             {LBA_DWID{1'b0}};
assign dec_din_hdshk  = decry_din_vld &&decry_din_rdy;
assign dec_dout_hdshk = decry_dout_vld &&decry_dout_rdy;
assign total_ud_bcnt_dstg  = 8'(ud_size_dstg[LBA_DWID-1:BYTE_ADDR_INDW]
                               +{{(LBA_DWID-BYTE_ADDR_INDW-1){1'b0}}, |ud_size_dstg[BYTE_ADDR_INDW-1:0]});
assign dec_din_ud_done = dec_din_hdshk &&(dec_din_bcnt==(total_ud_bcnt_dstg-1'b1));
assign ud_size_dostg       = ~deco_ctrl_fifo_empty?
                             (deco_ctrl_fifo_dout.lba_size? {{(LBA_DWID-1){1'b0}},1'b1}<<9: {{(LBA_DWID-1){1'b0}},1'b1}<<12):
                             {LBA_DWID{1'b0}};
assign total_ud_bcnt_dostg = 8'(ud_size_dostg[LBA_DWID-1:BYTE_ADDR_INDW]
                             +{{(LBA_DWID-BYTE_ADDR_INDW-1){1'b0}}, |ud_size_dostg[BYTE_ADDR_INDW-1:0]});
assign dec_dout_ud_done  = dec_dout_hdshk &&(dec_dout_bcnt==(total_ud_bcnt_dostg-1'b1));
assign dec_dout_last_lba = |dpkg_nlb_dostg &&({1'b0,dec_dout_lba_cnt}==dpkg_nlb_dostg-1'b1);
assign dpkg_nlb_dstg     = dec_ctrl_fifo_dout.dpkg_nlb &{4{~dec_ctrl_fifo_empty}};
assign decry_dout_rdy      = pi_en_dostg?
                            (pi_get_ack_comb &&dpkgid_eq_dostg_api &&(~pi_din_vld||pi_din_rdy)
                             &&~align_md_fifo_pop_d &&~dec_dout_ud_done_d):
                            (dpkgid_eq_dostg &&buf1_seg_rdy &&~dec_dout_ud_done_d) ;

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    dec_dout_ud_done_d <= 1'b0;
  end else begin
    dec_dout_ud_done_d <= dec_dout_ud_done;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    dec_get_ack <= 1'b0;
  end else if(dec_din_ud_done) begin
    dec_get_ack <= 1'b0;
  end else if(decry_req &&decry_ack) begin
    dec_get_ack <= 1'b1;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    decry_din_vld <= 1'b0;
  end else if(dec_get_ack_comb &&buf0_align_hdshk &&~dec_din_ud_done)begin
    decry_din_vld <= 1'b1;
  end else if(dec_din_hdshk) begin
    decry_din_vld <= 1'b0;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    decry_din <= {NVMC_DWID{1'b0}};
  end else if(dec_get_ack_comb &&buf0_align_hdshk)begin
    decry_din <= buf0_align_data;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    dec_din_bcnt <= 8'b0;
  end else if(dec_din_hdshk) begin
    if(dec_din_bcnt==(total_ud_bcnt_dstg-1'b1)) begin
      dec_din_bcnt <= 8'b0;
    end else begin
      dec_din_bcnt <= dec_din_bcnt + 1'b1;
    end
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    dec_dout_bcnt <= 8'b0;
  end else if(dec_dout_hdshk) begin
    if(dec_dout_bcnt==(total_ud_bcnt_dostg-1'b1)) begin
      dec_dout_bcnt <= 8'b0;
    end else begin
      dec_dout_bcnt <= dec_dout_bcnt + 1'b1;
    end
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    dec_din_lba_cnt <= 3'h0;
  end else if(dec_din_ud_done) begin
    if({1'b0,dec_din_lba_cnt}==(dec_ctrl_fifo_dout.dpkg_nlb-1'b1)) begin
      dec_din_lba_cnt <= 3'h0;
    end else begin
      dec_din_lba_cnt <= dec_din_lba_cnt + 1'b1;
    end
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    dec_dout_lba_cnt <= 3'h0;
  end else if(dec_dout_ud_done) begin
    if({1'b0,dec_dout_lba_cnt}==(dpkg_nlb_dostg-1'b1)) begin
      dec_dout_lba_cnt <= 3'h0;
    end else begin
      dec_dout_lba_cnt <= dec_dout_lba_cnt + 1'b1;
    end
  end
end



assign pi_din_hdshk              = pi_din_vld &pi_din_rdy;
assign pi_dout_hdshk             = pi_dout_vld &pi_dout_rdy;
assign pi_ctrl_fifo_din.req_nlb  = chn_curr_req_nlb_e[chid_sel];
assign pi_ctrl_fifo_din.dpkg_id  = dpkg_id_b0stg;
assign pi_ctrl_fifo_din.dpkg_err = uid_err_true ||req_id_err_true ||be_ccen_err_int ||reqsts_err_ture;
assign pi_ctrl_fifo_din.req_id   = chn_req_id_reg[chid_sel];
assign pi_ctrl_fifo_din.uid      = curr_uid;
assign pi_ctrl_fifo_din.pi_info  = chn_pi_req_info[chid_sel];
assign pi_ctrl_fifo_din.dpkg_nlb = buf0_dpkg_nlb;
assign pi_ctrl_fifo_din.dec_en   = curr_dec_en;
assign pi_ctrl_fifo_din.chid     = chid_sel;
assign pi_ctrl_fifo_push         = pi_ctrl_fifo_push_req &&~pi_ctrl_fifo_full;
assign pi_ctrl_fifo_pop          = pi_ctrl_fifo_pop_req &&~pi_ctrl_fifo_empty;

assign dec_en_pstg = pi_ctrl_fifo_dout.dec_en &&~pi_ctrl_fifo_empty;
assign md_size_pstg              = (|pi_ctrl_fifo_dout.pi_info.md_size)?
                                   ((pi_ctrl_fifo_dout.pi_info.md_size==3'b001)? {{(META_DWID-1){1'b0}},1'b1}<<3:
                                    (pi_ctrl_fifo_dout.pi_info.md_size==3'b010)? {{(META_DWID-1){1'b0}},1'b1}<<4:
                                    (pi_ctrl_fifo_dout.pi_info.md_size==3'b011)? {{(META_DWID-1){1'b0}},1'b1}<<6:

                                    {{(META_DWID-1){1'b0}},1'b1}<<3):
                                    {META_DWID{1'b0}};
assign ud_size_pstg              =  pi_ctrl_fifo_dout.pi_info.lba_size?
                                    {{(LBA_DWID-1){1'b0}},1'b1}<<9: {{(LBA_DWID-1){1'b0}},1'b1}<<12;
assign lba_size_pstg = LBA_DWID'(ud_size_pstg+md_size_pstg);
assign total_ud_bcnt_pstg        =  8'(ud_size_pstg[LBA_DWID-1:BYTE_ADDR_INDW]
                                     +{{(LBA_DWID-BYTE_ADDR_INDW-1){1'b0}},
                                        |ud_size_pstg[BYTE_ADDR_INDW-1:0]});
assign total_lba_bcnt_pstg       =  8'(lba_size_pstg[LBA_DWID-1:BYTE_ADDR_INDW]
                                     +{{(LBA_DWID-BYTE_ADDR_INDW-1){1'b0}},|lba_size_pstg[BYTE_ADDR_INDW-1:0]});
assign strip_mode_pstg           =  ~pi_ctrl_fifo_empty
                                    &&(|pi_ctrl_fifo_dout.pi_info.e2e_pt_type) &&pi_ctrl_fifo_dout.pi_info.pract
                                    &&((((pi_ctrl_fifo_dout.pi_info.e2e_pt_fmt==2'b00)||(pi_ctrl_fifo_dout.pi_info.e2e_pt_fmt==2'b11)) &&md_size_pstg[3])
                                    || (((pi_ctrl_fifo_dout.pi_info.e2e_pt_fmt==2'b01)||(pi_ctrl_fifo_dout.pi_info.e2e_pt_fmt==2'b10)) &&md_size_pstg[4]));
assign total_dout_bcnt_pstg = strip_mode_pstg? total_ud_bcnt_pstg: total_lba_bcnt_pstg;
assign pi_get_ack_comb      = (~pi_get_ack &&pi_req_int &&pi_ack)||pi_get_ack;
assign pi_din_ud_done       = pi_din_hdshk &&(pi_din_bcnt==(total_ud_bcnt_pstg-1'b1));
assign pi_din_lba_done      = pi_din_hdshk &&(pi_din_bcnt==(total_lba_bcnt_b1stg-1'b1));
assign pi_dout_lba_done     = pi_dout_hdshk &&(pi_dout_bcnt==(total_dout_bcnt_pstg-1'b1));
assign pi_all_done          = pichk_sts_vld &&pichk_sts_rdy &&(rem_lba_num_pstg==4'b1);
assign pi_din_vld_cond           =  pi_get_ack_comb?
                                    (pi_ctrl_fifo_dout.dec_en?
                                    (dec_dout_hdshk|align_md_fifo_pop):
                                    (buf0_align_hdshk)):1'b0;

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    pi_ctrl_fifo_push_req <= 1'b0;
  end else if(pi_ctrl_fifo_push) begin
    pi_ctrl_fifo_push_req <= 1'b0;
  end else if(sec_chk_st_d2 &&chn_pi_en[chid_sel]) begin
    pi_ctrl_fifo_push_req <= 1'b1;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    pi_ctrl_fifo_pop_req <= 1'b0;
  end else if(pi_ctrl_fifo_pop) begin
    pi_ctrl_fifo_pop_req <= 1'b0;
  end else if(~pi_ctrl_fifo_empty &&pi_ctrl_fifo_dout.dpkg_err) begin
    pi_ctrl_fifo_pop_req <= 1'b1;
  end else if((rem_lba_num_pstg==4'h1) &&pichk_sts_vld &&pichk_sts_rdy) begin
    pi_ctrl_fifo_pop_req <= 1'b1;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    pi_req <= 1'b0;
  end else if(pichk_sts_vld &&pichk_sts_rdy &&(rem_lba_num_pstg==4'h1)) begin
    pi_req <= 1'b0;
  end else if(~pi_req &&(~pi_ctrl_fifo_empty &&~pi_ctrl_fifo_pop
              &&~pi_ctrl_fifo_dout.dpkg_err)) begin
    pi_req <= 1'b1;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    pi_req_info <= 216'h0;
  end else if(~pi_ctrl_fifo_empty)begin
    pi_req_info <= {pi_ctrl_fifo_dout[224],
                    7'h0,chn_pi_curr_lba_ofs[pi_ctrl_fifo_dout.chid][8:0],
                    pi_ctrl_fifo_dout[207:9]};
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    rem_lba_num_pstg <= 4'h0;
  end else if(~pi_ctrl_fifo_empty &&~pi_req) begin
    rem_lba_num_pstg <= pi_ctrl_fifo_dout.dpkg_nlb;
  end else if(pichk_sts_vld &&pichk_sts_rdy) begin
    rem_lba_num_pstg <= rem_lba_num_pstg-1'b1;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    pi_req_int <= 1'b0;
  end else if(pi_din_lba_done) begin
    pi_req_int <= 1'b0;
  end else if(~pi_req_int &&~pi_din_lba_done_indr &&(|rem_lba_num_pstg)
              &&~pi_ctrl_fifo_empty &&~pi_ctrl_fifo_dout.dpkg_err
              &&~pi_ctrl_fifo_pop) begin
    pi_req_int <= 1'b1;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    pi_din_lba_done_indr <= 1'b0;
  end else if(pichk_sts_vld &&pichk_sts_rdy) begin
    pi_din_lba_done_indr <= 1'b0;
  end else if(pi_din_lba_done) begin
    pi_din_lba_done_indr <= 1'b1;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    pi_get_ack <= 1'b0;
  end else if(pi_din_lba_done) begin
    pi_get_ack <= 1'b0;
  end else if(pi_req_int &&pi_ack) begin
    pi_get_ack <= 1'b1;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    pi_din_vld <= 1'b0;
  end else if(pi_din_hdshk) begin
    pi_din_vld <= pi_din_vld_cond;
  end else if(~pi_din_vld) begin
    pi_din_vld <= pi_din_vld_cond;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    pi_din <= {NVMC_DWID{1'b0}};
  end else if(pi_get_ack_comb &&dec_en_pstg)begin
    if(dec_dout_hdshk) begin
      pi_din <= decry_dout;
    end else if(align_md_fifo_pop) begin
      pi_din <=align_md_fifo_dout[NVMC_DWID-1:0];
    end
  end else if(pi_get_ack_comb &&buf0_align_hdshk) begin
    pi_din <= buf0_align_data;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    pi_dout_rdy <= 1'b0;
  end else begin
    pi_dout_rdy <= buf1_seg_rdy;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    pi_din_bcnt <= 8'b0;
  end else if(pi_din_hdshk) begin
    if(pi_din_bcnt==(total_lba_bcnt_pstg-1'b1)) begin
      pi_din_bcnt <= 8'b0;
    end else begin
      pi_din_bcnt <= pi_din_bcnt + 1'b1;
    end
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    pi_dout_bcnt <= 8'b0;
  end else if(pi_dout_hdshk) begin
    if(pi_dout_bcnt==(total_dout_bcnt_pstg-1'b1)) begin
      pi_dout_bcnt <= 8'b0;
    end else begin
      pi_dout_bcnt <= pi_dout_bcnt + 1'b1;
    end
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    pichk_sts_rdy <= 1'b0;
  end else begin
    pichk_sts_rdy <= buf1_seg_rdy;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    pichk_sts_data_d <= 5'h0;
  end else if(pichk_sts_vld &pichk_sts_rdy) begin
    pichk_sts_data_d <= pichk_sts_data;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    pi_req_d <= 1'b0;
  end else begin
    pi_req_d <= pi_req;
  end
end


assign b0_sram_err       = &buf0_sram_eccsts_agg &&buf0_pop_all_done_d;
assign b0_sram_err_chid  = chid_astg;
assign b0_sram_err_reqid = reqid_astg;

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf0_sram_eccsts_agg <= 2'h0;
  end else if(b0_sram_err_vld &&b0_sram_err_cnsm) begin
    buf0_sram_eccsts_agg <= 2'h0;
  end else if(buf0_pop_dvld) begin
    buf0_sram_eccsts_agg <= buf0_sram_eccsts_agg |buf0_pop_eccsts;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    b0_sram_err_vld <= 1'b0;
  end else if(b0_sram_err_vld &&b0_sram_err_cnsm) begin
    b0_sram_err_vld <= 1'b0;
  end else if(b0_sram_err) begin
    b0_sram_err_vld <= 1'b1;
  end
end


assign pichk_err_data  = pichk_sts_data_agg;
assign pichk_err_chid  = chid_pstg;
assign pichk_err_reqid = reqid_pstg;
assign pichk_sts_err   = (|pichk_sts_data_agg) || (|pichk_sts_data);
assign pi_job_idle     = ~(pi_req ||pi_req_int ||pi_din_vld ||pi_dout_vld
                          ||pichk_err_vld ||~pi_ctrl_fifo_empty);

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    pichk_sts_data_agg <= 5'h0;
  end else if(pichk_err_vld &&pichk_err_cnsm) begin
    pichk_sts_data_agg <= 5'b0;
  end else if(pichk_sts_vld &&pichk_sts_rdy) begin
    pichk_sts_data_agg <= pichk_sts_data_agg|pichk_sts_data;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    pichk_err_vld <= 1'b0;
  end else if(pichk_err_vld &&pichk_err_cnsm) begin
    pichk_err_vld <= 1'b0;
  end else if(pichk_sts_vld &&pichk_sts_rdy
              &&pichk_sts_err &&(rem_lba_num_pstg==4'b1)) begin
    pichk_err_vld <= 1'b1;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    pichk_err_uid <= 11'h0;
  end else if(pichk_sts_vld &&pichk_sts_rdy
              &&pichk_sts_err &&(rem_lba_num_pstg==4'b1)) begin
    pichk_err_uid <= uid_pstg;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    uid_pstg <= 11'h0;
  end else if(pi_req &&~pi_req_d &&~pi_ctrl_fifo_empty) begin
    uid_pstg <= pi_ctrl_fifo_dout.uid;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    chid_pstg <= 4'h0;
  end else if(pi_req &&~pi_req_d &&~pi_ctrl_fifo_empty) begin
    chid_pstg <= pi_ctrl_fifo_dout.chid;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    reqid_pstg <= {($clog2(`CHN_REQID_MAX)){1'b0}};
  end else if(pi_req &&~pi_req_d &&~pi_ctrl_fifo_empty) begin
    reqid_pstg <= pi_ctrl_fifo_dout.req_id;
  end
end




assign buf1_ctrl_fifo_push           = buf1_ctrl_fifo_push_req &&~buf1_ctrl_fifo_full;
assign buf1_ctrl_fifo_pop            = buf1_ctrl_fifo_pop_req &&~buf1_ctrl_fifo_empty;
assign buf1_ctrl_fifo_din.fst_lba    = ~|chn_buf0_curr_lba_ofs[chid_sel];
assign buf1_ctrl_fifo_din.rtry_lst   = chn_curr_rtry_lst[chid_sel];
assign buf1_ctrl_fifo_din.req_nlb    = chn_curr_req_nlb_e[chid_sel];
assign buf1_ctrl_fifo_din.dpkg_id    = dpkg_id_b0stg;
assign buf1_ctrl_fifo_din.uid_err    = uid_err_true ||reqsts_err_ture;
assign buf1_ctrl_fifo_din.pi_en      = curr_pi_en;
assign buf1_ctrl_fifo_din.dec_en     = curr_dec_en;
assign buf1_ctrl_fifo_din.req_id_err = req_id_err_true;
assign buf1_ctrl_fifo_din.req_id     = chn_req_id_reg[chid_sel];
assign buf1_ctrl_fifo_din.strip_mode      = chn_pi_en[chid_sel] &&(|curr_e2e_prot_type) &&curr_e2e_pract
                                            &&((((curr_e2e_prot_format==2'b00)||(curr_e2e_prot_format==2'b11)) &&curr_md_size[3])
                                            ||(((curr_e2e_prot_format==2'b01)||(curr_e2e_prot_format==2'b10)) &&curr_md_size[4]));
assign buf1_ctrl_fifo_din.dpkg_nlb        = ({4{buf0_pop_req_arb_sel[0]}} &buf00_dpkg_nlb)|
                                            ({4{buf0_pop_req_arb_sel[1]}} &buf01_dpkg_nlb)|
                                            ({4{buf0_pop_req_arb_sel[2]}} &buf02_dpkg_nlb)|
                                            ({4{buf0_pop_req_arb_sel[3]}} &buf03_dpkg_nlb);
assign buf1_ctrl_fifo_din.ctrl_id     = chn_ctrl_id[chid_sel];
assign buf1_ctrl_fifo_din.port_id     = chn_port_id[chid_sel];
assign buf1_ctrl_fifo_din.md_ptr_true = chn_meta_ptr_true[chid_sel];
assign buf1_ctrl_fifo_din.md_tr_mode  = chn_meta_trans_mode[chid_sel];
assign buf1_ctrl_fifo_din.lba_tr_mode = chn_lba_trans_mode[chid_sel];
assign buf1_ctrl_fifo_din.md_size     = chn_curr_ctrllk_reg[chid_sel].dw1.md_size;
assign buf1_ctrl_fifo_din.lba_size    = chn_curr_ctrllk_reg[chid_sel].dw1.lba_size;
assign buf1_ctrl_fifo_din.uid         = chn_uid[chid_sel];
assign buf1_ctrl_fifo_din.chid        = chid_sel;
assign ud_size_b1stg                  = buf1_ctrl_fifo_dout.lba_size? {{(LBA_DWID-1){1'b0}},1'b1}<<9: {{(LBA_DWID-1){1'b0}},1'b1}<<12;
assign md_size_b1stg                      = (|buf1_ctrl_fifo_dout.md_size)?
                                            ((buf1_ctrl_fifo_dout.md_size==3'b001)? {{(META_DWID-1){1'b0}},1'b1}<<3:
                                             (buf1_ctrl_fifo_dout.md_size==3'b010)? {{(META_DWID-1){1'b0}},1'b1}<<4:
                                             (buf1_ctrl_fifo_dout.md_size==3'b011)? {{(META_DWID-1){1'b0}},1'b1}<<6:

                                             {{(META_DWID-1){1'b0}},1'b1}<<3):
                                             {META_DWID{1'b0}};
assign lba_size_b1stg = LBA_DWID'(ud_size_b1stg+md_size_b1stg);
assign total_ud_bcnt_b1stg                = 8'(ud_size_b1stg[LBA_DWID-1:BYTE_ADDR_INDW]
                                             +{{(LBA_DWID-BYTE_ADDR_INDW-1){1'b0}},|ud_size_b1stg[BYTE_ADDR_INDW-1:0]});
assign total_lba_bcnt_b1stg               = 8'(lba_size_b1stg[LBA_DWID-1:BYTE_ADDR_INDW]
                                             +{{(LBA_DWID-BYTE_ADDR_INDW-1){1'b0}},|lba_size_b1stg[BYTE_ADDR_INDW-1:0]});
assign buf0_seg_rsv_queue_empty           = buf00_seg_rsv_queue_empty &&buf01_seg_rsv_queue_empty
                                            &&buf02_seg_rsv_queue_empty &&buf03_seg_rsv_queue_empty;
assign total_push_cnt_b1stg = buf1_ctrl_fifo_dout.pi_en &&~buf1_ctrl_fifo_dout.uid_err? total_dout_bcnt_pstg:total_lba_bcnt_b1stg;
assign buf1_lba_push_done   = buf1_push_en &(buf1_push_cnt==(total_push_cnt_b1stg-1'b1));
assign buf1_ud_push_done    = buf1_push_en &&(buf1_push_cnt==total_ud_bcnt_b1stg-1'b1);

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf1_ctrl_fifo_push_req <= 1'b0;
  end else if(buf1_ctrl_fifo_push) begin
    buf1_ctrl_fifo_push_req <= 1'b0;
  end else if(sec_chk_st_d2) begin
    buf1_ctrl_fifo_push_req <= 1'b1;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf1_ctrl_fifo_pop_req <= 1'b0;
  end else if(buf1_ctrl_fifo_pop) begin
    buf1_ctrl_fifo_pop_req <= 1'b0;
  end else if(buf1_ctrl_fifo_dout.pi_en &&pi_all_done) begin
    buf1_ctrl_fifo_pop_req <= 1'b1;
  end else if(~buf1_ctrl_fifo_dout.pi_en &&buf1_all_done) begin
    buf1_ctrl_fifo_pop_req <= 1'b1;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf1_seg_sw_nalw <= 1'b0;
  end else if(buf1_seg_aval_ok &&buf1_seg_aval_cnsm) begin
    buf1_seg_sw_nalw <= 1'b1;
  end else if(buf1_ctrl_fifo_dout.pi_en &&pi_all_done) begin
    buf1_seg_sw_nalw <= 1'b0;
  end else if(~buf1_ctrl_fifo_dout.pi_en &&buf1_all_done) begin
    buf1_seg_sw_nalw <= 1'b0;
  end
end




always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf1_seg_req <= 1'b0;
  end else if(buf1_seg_aval_ok &&buf1_seg_aval_cnsm) begin
    buf1_seg_req <= 1'b0;
  end else if(~buf1_seg_req
              &&(~buf1_ctrl_fifo_empty &&~buf1_ctrl_fifo_pop)
              &&~buf1_seg_sw_nalw) begin
    buf1_seg_req <= 1'b1;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf1_seg_occd <= 1'b0;
  end else if(buf1_seg_aval_ok &&buf1_seg_aval_cnsm) begin
    buf1_seg_occd <= 1'b1;
  end else if(buf1_all_done) begin
    buf1_seg_occd <= 1'b0;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf1_seg_rdy <= 1'b0;
  end else if(buf1_seg_aval_cnsm &&buf1_seg_aval_ok) begin
    buf1_seg_rdy <= 1'b1;
  end else if(buf1_ctrl_fifo_dout.pi_en &&pi_all_done) begin
    buf1_seg_rdy <= 1'b0;
  end else if(~buf1_ctrl_fifo_dout.pi_en &&buf1_ctrl_fifo_dout.dec_en
              &&dec_dout_ud_done &&dec_dout_last_lba) begin
    buf1_seg_rdy <= 1'b0;
  end else if(~buf1_ctrl_fifo_dout.pi_en &&~buf1_ctrl_fifo_dout.dec_en
              &&buf0_align_last_lba_ture &&buf0_align_lba_done) begin
    buf1_seg_rdy <= 1'b0;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf1_seg_aval_cnsm <= 1'b0;
  end else begin
    buf1_seg_aval_cnsm <= buf1_seg_req &&buf1_seg_aval_ok
                          &&~buf1_seg_aval_cnsm &&~buf1_seg_occd;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf1_push_ord_sel <= 1'b0;
  end else begin
    buf1_push_ord_sel <= buf1_seg_aval_cnsm &&buf1_seg_aval_ok;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf1_push_seg <= {BUF1_SEG_NUM_LOG2{1'b0}};
  end else if(buf1_seg_aval_cnsm &&buf1_seg_aval_ok) begin
    buf1_push_seg <= buf1_seg_aval_idx;
  end
end


assign buf1_push_ptr = {(BUF0_DATA_DEP_LOG2+1){1'b0}};
assign buf1_dpkg_nlb = buf1_ctrl_fifo_dout.dpkg_nlb;
assign buf1_all_done = buf1_lba_push_done &&(buf1_curr_lba_cnt==(buf1_dpkg_nlb-1'b1));

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf1_curr_lba_cnt <= 4'b0;
  end else if(buf1_lba_push_done) begin
    if(buf1_curr_lba_cnt==(buf1_dpkg_nlb-1'b1)) begin
      buf1_curr_lba_cnt <=4'b0;
    end else begin
      buf1_curr_lba_cnt <= buf1_curr_lba_cnt+1'b1;
    end
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf1_push_data <= {NVMC_DWID{1'b0}};
  end else begin
    buf1_push_data <= buf1_ctrl_fifo_dout.pi_en? pi_dout:
                      buf1_ctrl_fifo_dout.dec_en? (({NVMC_DWID{dec_dout_hdshk}} & decry_dout)|
                                                  ({NVMC_DWID{align_md_fifo_pop}} &align_md_fifo_dout[NVMC_DWID-1:0])):
                      {NVMC_DWID{buf0_align_vld}} &buf0_align_data &{NVMC_DWID{buf1_seg_rdy}};
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf1_push_en <= 1'b0;
  end else begin
    buf1_push_en <= ~buf1_ctrl_fifo_empty &
                    (buf1_ctrl_fifo_dout.pi_en? pi_dout_hdshk:
                    buf1_ctrl_fifo_dout.dec_en? (dec_dout_hdshk|align_md_fifo_pop):
                    buf1_seg_rdy &&buf0_align_vld);
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf1_push_cnt <= 8'b0;
  end else if(buf1_push_en) begin
    if(buf1_push_cnt==(total_push_cnt_b1stg-1'b1)) begin
      buf1_push_cnt <= 8'b0;
    end else begin
      buf1_push_cnt <= buf1_push_cnt + 1'b1;
    end
  end
end


assign buf1_seg_rsv_queue_din                 = buf1_seg_rsv_queue_din_st;
assign buf1_seg_rsv_queue_push                = buf1_seg_rsv_queue_push_req &&~buf1_seg_rsv_queue_full;
assign buf1_seg_rsv_queue_din_st.seg_num      = buf1_push_seg;
assign buf1_seg_rsv_queue_din_st.req_id       = buf1_ctrl_fifo_dout.req_id;
assign buf1_seg_rsv_queue_din_st.req_id_err   = buf1_ctrl_fifo_dout.req_id_err;
assign buf1_seg_rsv_queue_din_st.strip_mode   = buf1_ctrl_fifo_dout.strip_mode;
assign buf1_seg_rsv_queue_din_st.dpkg_nlb     = buf1_ctrl_fifo_dout.dpkg_nlb;
assign buf1_seg_rsv_queue_din_st.ctrl_id      = buf1_ctrl_fifo_dout.ctrl_id;
assign buf1_seg_rsv_queue_din_st.port_id      = buf1_ctrl_fifo_dout.port_id;
assign buf1_seg_rsv_queue_din_st.md_ptr_true  = buf1_ctrl_fifo_dout.md_ptr_true;
assign buf1_seg_rsv_queue_din_st.md_tr_mode   = buf1_ctrl_fifo_dout.md_tr_mode;
assign buf1_seg_rsv_queue_din_st.lba_tr_mode  = buf1_ctrl_fifo_dout.lba_tr_mode;
assign buf1_seg_rsv_queue_din_st.md_size      = buf1_ctrl_fifo_dout.md_size;
assign buf1_seg_rsv_queue_din_st.lba_size     = buf1_ctrl_fifo_dout.lba_size;
assign buf1_seg_rsv_queue_din_st.uid          = buf1_ctrl_fifo_dout.uid;
assign buf1_seg_rsv_queue_din_st.chid         = buf1_ctrl_fifo_dout.chid;
assign buf1_rsv_keyid_queue_push              = buf1_seg_rsv_queue_push;
assign buf1_rsv_keyid_queue_din               = buf1_rsv_keyid_queue_din_st;
assign buf1_rsv_keyid_queue_din_st.fst_lba    = buf1_ctrl_fifo_dout.fst_lba;
assign buf1_rsv_keyid_queue_din_st.rtry_lst   = buf1_ctrl_fifo_dout.rtry_lst;
assign buf1_rsv_keyid_queue_din_st.req_nlb    = buf1_ctrl_fifo_dout.req_nlb;
assign buf1_rsv_keyid_queue_din_st.req_id_err = buf1_ctrl_fifo_dout.req_id_err;
assign buf1_rsv_keyid_queue_din_st.uid_err    = buf1_ctrl_fifo_dout.uid_err;
assign buf1_rsv_keyid_queue_din_st.dpkg_nlb   = buf1_ctrl_fifo_dout.dpkg_nlb;
assign buf1_rsv_keyid_queue_din_st.uid        = buf1_ctrl_fifo_dout.uid;
assign buf1_rsv_keyid_queue_din_st.req_id     = buf1_ctrl_fifo_dout.req_id;
assign buf1_rsv_keyid_queue_din_st.chid       = buf1_ctrl_fifo_dout.chid;

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    buf1_seg_rsv_queue_push_req <= 1'b0;
  end else if(buf1_seg_rsv_queue_push) begin
    buf1_seg_rsv_queue_push_req <= 1'b0;
  end else if(buf1_seg_aval_cnsm &&buf1_seg_aval_ok) begin
    buf1_seg_rsv_queue_push_req <= 1'b1;
  end
end



assign be_err_int       = ({2{buf0_pop_req_arb_sel[0]}}  &{2{~buf00_seg_rsv_queue_empty}} &buf00_seg_rsv_queue_dout_st.be_err_sts)
                          |({2{buf0_pop_req_arb_sel[1]}} &{2{~buf01_seg_rsv_queue_empty}} &buf01_seg_rsv_queue_dout_st.be_err_sts)
                          |({2{buf0_pop_req_arb_sel[2]}} &{2{~buf02_seg_rsv_queue_empty}} &buf02_seg_rsv_queue_dout_st.be_err_sts)
                          |({2{buf0_pop_req_arb_sel[3]}} &{2{~buf03_seg_rsv_queue_empty}} &buf03_seg_rsv_queue_dout_st.be_err_sts);

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    uid_err_true <= 1'b0;
  end else if(buf0_seg_rsv_queue_pop) begin
    uid_err_true <= 1'b0;
  end else if(sec_chk_st_d1) begin
    uid_err_true <= uid_exec_err_avail[curr_uid];
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    reqsts_err_ture <= 1'b0;
  end else if(buf0_seg_rsv_queue_pop) begin
    reqsts_err_ture <= 1'b0;
  end else if(sec_chk_st_d1) begin
    reqsts_err_ture <= |chn_errsts[chid_sel][chn_req_id_reg[chid_sel]];
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    req_id_err_true <= 1'b0;
  end else if(buf0_seg_rsv_queue_pop) begin
    req_id_err_true <= 1'b0;
  end else if(sec_chk_st_d1) begin
    req_id_err_true <= req_id_exec_err_avail[chid_sel][chn_req_id_reg[chid_sel]];
  end
end

assign ctrlen_err_int  = ~csr_ctrlx_en[curr_ctrl_id];
assign be_ccen_err_int = |be_err_int ||ctrlen_err_int;

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    be_ccen_err_vld <= 1'b0;
  end else if(be_ccen_err_vld &&be_ccen_err_cnsm) begin
    be_ccen_err_vld <= 1'b0;
  end else if(sec_chk_st_d1) begin
    be_ccen_err_vld <= be_ccen_err_int;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    be_ccen_err_data <= 3'b0;
  end else if(be_ccen_err_vld &&be_ccen_err_cnsm) begin
    be_ccen_err_data <= 3'b0;
  end else if(sec_chk_st_d1) begin
    be_ccen_err_data <= {ctrlen_err_int, be_err_int};
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    be_ccen_err_chid <= 4'h0;
  end else if(sec_chk_st_d1) begin
    be_ccen_err_chid <= chid_sel;
  end
end

always_ff @(posedge clk or negedge rst_n) begin
  if(~rst_n) begin
    be_ccen_err_reqid <={($clog2(`CHN_REQID_MAX)){1'b0}};
  end else if(sec_chk_st_d1) begin
    be_ccen_err_reqid <= chn_req_id_reg[chid_sel];
  end
end


nvmc_drbb_arb4 u_buf0_pop_arb (
  .clk     (clk                 ),
  .rst_n   (rst_n               ),
  .req_sel (buf0_pop_req_arb_sel),
  .a_req   (buf00_pop_req       ),
  .b_req   (buf01_pop_req       ),
  .c_req   (buf02_pop_req       ),
  .d_req   (buf03_pop_req       ),
  .arb_en  (buf0_pop_req_arb_en )
);

nvmc_sync_fifo #(
  .WIDTH    (DEC_CTRL_FIFO_DWID     ),
  .DEPTH    (DEC_CTRL_FIFO_DEPTH    ),
  .DEPTHLOG (DEC_CTRL_FIFO_DEPTHLOG2)
) u_dec_ctrl_fifo (
  .clk      (clk                ),
  .rst_n    (rst_n              ),
  .push     (dec_ctrl_fifo_push ),
  .pop      (dec_ctrl_fifo_pop  ),
  .flush    (1'b0               ),
  .data_in  (dec_ctrl_fifo_din  ),
  .data_out (dec_ctrl_fifo_dout ),
  .empty    (dec_ctrl_fifo_empty),
  .full     (dec_ctrl_fifo_full ),
  .avail    ()
);

nvmc_sync_fifo #(
  .WIDTH    (DEC_CTRL_FIFO_DWID      ),
  .DEPTH    (DECO_CTRL_FIFO_DEPTH    ),
  .DEPTHLOG (DECO_CTRL_FIFO_DEPTHLOG2)
) u_deco_ctrl_fifo (
  .clk      (clk                 ),
  .rst_n    (rst_n               ),
  .push     (deco_ctrl_fifo_push ),
  .pop      (deco_ctrl_fifo_pop  ),
  .flush    (1'b0                ),
  .data_in  (deco_ctrl_fifo_din  ),
  .data_out (deco_ctrl_fifo_dout ),
  .empty    (deco_ctrl_fifo_empty),
  .full     (deco_ctrl_fifo_full ),
  .avail    ()
);

nvmc_sync_fifo #(
  .WIDTH    (PI_CTRL_FIFO_DWID     ),
  .DEPTH    (PI_CTRL_FIFO_DEPTH    ),
  .DEPTHLOG (PI_CTRL_FIFO_DEPTHLOG2)
) u_pi_ctrl_fifo (
  .clk      (clk               ),
  .rst_n    (rst_n             ),
  .push     (pi_ctrl_fifo_push ),
  .pop      (pi_ctrl_fifo_pop  ),
  .flush    (1'b0              ),
  .data_in  (pi_ctrl_fifo_din  ),
  .data_out (pi_ctrl_fifo_dout ),
  .empty    (pi_ctrl_fifo_empty),
  .full     (pi_ctrl_fifo_full ),
  .avail    ()
);
nvmc_sync_fifo #(
  .WIDTH    (BUF1_CTRL_FIFO_DWID     ),
  .DEPTH    (BUF1_CTRL_FIFO_DEPTH    ),
  .DEPTHLOG (BUF1_CTRL_FIFO_DEPTHLOG2)
) u_buf1_ctrl_fifo (
  .clk      (clk                 ),
  .rst_n    (rst_n               ),
  .push     (buf1_ctrl_fifo_push ),
  .pop      (buf1_ctrl_fifo_pop  ),
  .flush    (1'b0                ),
  .data_in  (buf1_ctrl_fifo_din  ),
  .data_out (buf1_ctrl_fifo_dout ),
  .empty    (buf1_ctrl_fifo_empty),
  .full     (buf1_ctrl_fifo_full ),
  .avail    ()
);
nvmc_sync_fifo #(
  .WIDTH    (ALIGN_MD_FIFO_DWID     ),
  .DEPTH    (ALIGN_MD_FIFO_DEPTH    ),
  .DEPTHLOG (ALIGN_MD_FIFO_DEPTHLOG2)
) u_align_md_fifo (
  .clk      (clk                ),
  .rst_n    (rst_n              ),
  .push     (align_md_fifo_push ),
  .pop      (align_md_fifo_pop  ),
  .flush    (1'b0               ),
  .data_in  (align_md_fifo_din  ),
  .data_out (align_md_fifo_dout ),
  .empty    (align_md_fifo_empty),
  .full     (align_md_fifo_full ),
  .avail    ()
);

nvmc_sync_fifo #(
  .WIDTH    (BUF0_MIDFIFO_DWID     ),
  .DEPTH    (BUF0_MIDFIFO_DEPTH    ),
  .DEPTHLOG (BUF0_MIDFIFO_DEPTHLOG2)
) u_buf0_midfifo (
  .clk      (clk               ),
  .rst_n    (rst_n             ),
  .push     (buf0_midfifo_push ),
  .pop      (buf0_midfifo_pop  ),
  .flush    (1'b0              ),
  .data_in  (buf0_midfifo_din  ),
  .data_out (buf0_midfifo_dout ),
  .empty    (buf0_midfifo_empty),
  .full     (buf0_midfifo_full ),
  .avail    (buf0_midfifo_avail)
);

nvmc_sync_fifo #(
  .WIDTH    (BUF0_ACMP_MIDFIFO_DWID     ),
  .DEPTH    (BUF0_ACMP_MIDFIFO_DEPTH    ),
  .DEPTHLOG (BUF0_ACMP_MIDFIFO_DEPTHLOG2)
) u_buf0_acmp_mid_fifo (
  .clk      (clk                     ),
  .rst_n    (rst_n                   ),
  .push     (buf0_acmp_mid_fifo_push ),
  .pop      (buf0_acmp_mid_fifo_pop  ),
  .flush    (1'b0                    ),
  .data_in  (buf0_acmp_mid_fifo_din  ),
  .data_out (buf0_acmp_mid_fifo_dout ),
  .empty    (buf0_acmp_mid_fifo_empty),
  .full     (buf0_acmp_mid_fifo_full ),
  .avail    ()
);

endmodule
