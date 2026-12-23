`include "nvmc_drbb_def.svh"

module nvmc_drbb_xfer_ctrl #(
  parameter CHNUM               = 16,
  parameter CHN_REQID_MAX       = 20,
  parameter AXIM_H_WR_AID       = 13,
  parameter AXIM_H_WR_AWID      = 64,
  parameter AXIM_H_WR_SIZE      = 13,
  parameter AXIM_H_WR_USER_DWID = 10,
  parameter NVMC_DWID           = 512,
  parameter BUF1_SEG_NUM_LOG2   = 4,
  parameter BUF1_DATA_DEP_LOG2  = 6,
  parameter BUF1_META_DEP_LOG2  = 12
)(
  input                                       trans_push_req,
  output                                trans_push_ack,
  input        [AXIM_H_WR_AWID-1:0]           trans_addr,
  input        [31:0]                         trans_size,
  input        [10:0]                         trans_uid,
  input        [BUF1_SEG_NUM_LOG2-1:0]        trans_seg_num,
  input        [3:0]                          trans_chid,
  input                                       trans_lba_last_tr,
  input        [6:0]                          trans_ctrl_id,
  input                                       trans_port_id,
  input        [$clog2(CHN_REQID_MAX)-1:0]    trans_req_id,
  input        [3:0]                          trans_dpkg_nlb,
  input                                       trans_last_lba,

  output                                      buf1_pop_en,
  output [BUF1_SEG_NUM_LOG2-1:0]        buf1_pop_seg,
  output [BUF1_DATA_DEP_LOG2:0]         buf1_pop_ptr,
  output                                buf1_pop_ord_sel,
  input                                       buf1_pop_ord_empty,
  input                                       buf1_pop_dvld,
  input        [NVMC_DWID-1:0]                buf1_pop_data,
  input        [1:0]                          buf1_pop_eccsts,
  output                                buf1_seg_rls_en,
  output                                buf1_seg_rls_idx,

  output                                buf1_rsv_keyid_queue_pop,
  input        [$clog2(CHN_REQID_MAX)+32-1:0] buf1_rsv_keyid_queue_dout,
  input                                       buf1_rsv_keyid_queue_empty,

  output                                amst_h_wr_req,
  input                                       amst_h_wr_ack,
  output [AXIM_H_WR_AID-1:0]            amst_h_wr_intid,
  output [AXIM_H_WR_AWID-1:0]           amst_h_wr_addr,
  output [AXIM_H_WR_USER_DWID-1:0]      amst_h_wr_user,
  output [AXIM_H_WR_SIZE-1:0]           amst_h_wr_size,
  output [NVMC_DWID-1:0]                amst_h_wr_data,
  input        [1:0]                          amst_h_wr_bresp,
  input        [AXIM_H_WR_AID-1:0]            amst_h_wr_bretnid,
  input                                       amst_h_wr_bvalid,
  output                                amst_h_wr_bready,

  input                                       amst_h_err_cnsm,
  output                                amst_h_err_vld,
  output [3:0]                          amst_h_err_chid,
  output [$clog2(CHN_REQID_MAX)-1:0]    amst_h_err_reqid,
  input                                       amst_cmb_err_cnsm,
  output                                amst_cmb_err_vld,
  output [3:0]                          amst_cmb_err_chid,
  output [$clog2(CHN_REQID_MAX)-1:0]    amst_cmb_err_reqid,

  input                                       b1_sram_err_cnsm,
  output                                b1_sram_err_vld,
  output [3:0]                          b1_sram_err_chid,
  output [$clog2(`CHN_REQID_MAX)-1:0]   b1_sram_err_reqid,

  input                                       pichk_err_vld,
  input        [10:0]                         pichk_err_uid,
  input        [4:0]                          pichk_err_data,
  input                                       pi_job_idle,
  output                                errsts_clr,
  output [3:0]                          errsts_clr_chid,
  output [$clog2(CHN_REQID_MAX)-1:0]    errsts_clr_reqid,
  output                                errsts_rpt_vld,
  input                                       errsts_rpt_cnsm,
  output [10:0]                         errsts_rpt_uid,
  output [10:0]                         errsts_rpt_data,

  output                                cq_req,
  output [10:0]                         cq_req_uid,
  output [8:0]                          cq_req_len,
  input                                cq_ack,

  input        [2:0]                          cfg_max_burst_size,
  input                                       ctrl0_cmb_en,
  input        [63:0]                         ctrl0_cmb_start_addr,
  input        [63:0]                         ctrl0_cmb_end_addr,
  input                                       ctrl64_cmb_en,
  input        [63:0]                         ctrl64_cmb_start_addr,
  input        [63:0]                         ctrl64_cmb_end_addr,
  input                                       ctrl0_pmr_en,
  input        [63:0]                         ctrl0_pmr_start_addr,
  input        [63:0]                         ctrl0_pmr_end_addr,
  input                                       ctrl64_pmr_en,
  input        [63:0]                         ctrl64_pmr_start_addr,
  input        [63:0]                         ctrl64_pmr_end_addr,

  input        [2048-1:0]                     uid_exec_err_avail,
  input        [CHN_REQID_MAX-1:0]            req_id_exec_err_avail[CHNUM-1:0],
  input        [11:0]                                 chn_errsts[15:0][CHN_REQID_MAX-1:0],

  input                                       clk,
  input                                       rst_n
);

localparam AW          = AXIM_H_WR_AWID;
localparam AIDW        = AXIM_H_WR_AID;
localparam UDW         = AXIM_H_WR_USER_DWID;
localparam SIZEW       = AXIM_H_WR_SIZE;
localparam DW          = NVMC_DWID;
localparam SEGW        = BUF1_SEG_NUM_LOG2;
localparam DPTRW       = BUF1_DATA_DEP_LOG2 + 1;
localparam RIDW        = $clog2(CHN_REQID_MAX);
localparam AWID_LSB    = $clog2(NVMC_DWID/8);
localparam SBW         = 22 + AW;
localparam LKW         = 42 + SEGW + RIDW + AW;
localparam LKD         = 8;
localparam BCW         = AWID_LSB + 14 + SBW;
localparam BCD         = 16;
localparam ARW         = 32 + RIDW;
localparam ARD         = 8;
localparam RSW         = 11;
localparam RSD         = 8;
localparam ERRW        = 15 + RIDW;

localparam LK_LAST_LSB = 0;
localparam LK_DPKG_LSB = 1;
localparam LK_SEG_LSB  = 5;
localparam LK_RID_LSB  = 5 + SEGW;
localparam LK_PORT_LSB = 5 + SEGW + RIDW;
localparam LK_CTRL_LSB = 6 + SEGW + RIDW;
localparam LK_LBAL_LSB = 13 + SEGW + RIDW;
localparam LK_CHID_LSB = 14 + SEGW + RIDW;
localparam LK_UID_LSB  = 18 + SEGW + RIDW;
localparam LK_SIZE_LSB = 29 + SEGW + RIDW;
localparam LK_ADDR_LSB = 42 + SEGW + RIDW;

localparam KEY_CHID_LSB  = 0;
localparam KEY_RID_LSB   = 4;
localparam KEY_UID_LSB   = 4 + RIDW;
localparam KEY_DPKG_LSB  = 15 + RIDW;
localparam KEY_UIDERR_B  = 19 + RIDW;
localparam KEY_RIDERR_B  = 20 + RIDW;
localparam KEY_NLB_LSB   = 21 + RIDW;
localparam KEY_RTRY_B    = 30 + RIDW;
localparam KEY_FST_B     = 31 + RIDW;

localparam SB_LBA_BIT  = 0;
localparam SB_INT_LSB  = 1;
localparam SB_ADDR_LSB = 12;
localparam SB_CTRL_LSB = 12 + AW;
localparam SB_CMB_BIT  = 19 + AW;
localparam SB_PMR_BIT  = 20 + AW;
localparam SB_PORT_BIT = 21 + AW;

localparam BC_STAGE_BIT  = 0;
localparam BC_SB_LSB     = 1;
localparam BC_BYTES_LSB  = 1 + SBW;
localparam BC_ADDR_LSB   = 14 + SBW;

localparam AR_LASTDLB_B  = 0;
localparam AR_FIN_LSB    = 1;
localparam AR_ERR_B      = 5;
localparam AR_UID_LSB    = 6;
localparam AR_CHID_LSB   = 17;
localparam AR_RID_LSB    = 21;
localparam AR_NLB_LSB    = 21 + RIDW;
localparam AR_RTRY_B     = 30 + RIDW;
localparam AR_FST_B      = 31 + RIDW;

localparam [2:0] S_IDLE = 3'd0;
localparam [2:0] S_PRE  = 3'd1;
localparam [2:0] S_MUL  = 3'd2;
localparam [2:0] S_REQ  = 3'd3;
localparam [2:0] S_STG  = 3'd4;
localparam [2:0] S_CMP  = 3'd5;
localparam [2:0] S_ERR  = 3'd6;
localparam [2:0] S_DONE = 3'd7;

reg  [2:0]  fsm;
reg  [2:0]  stage_sh;
reg         ibnd_v;
reg  [AW-1:0] ibnd_addr;
reg  [16:0] ibnd_size;
reg  [9:0]  obnd_cnt;
reg  [SEGW-1:0] pop_seg;
reg         pop_ord;
reg         rls_en_r;
reg         rls_idx_r;
reg  [6:0]  lk_ctrl_d;
reg         lk_port_d;
reg  [10:0] lk_uid_d;
reg         lk_lbal_d;
reg  [3:0]  lk_dpkg_d;
reg         bc_lbal_d;
reg  [12:0] cfg_burst;
reg  [AW-1:0] mid_burst;
reg         last_dst;
reg         job_push_r;
reg  [2:0]  lba_cnt;

reg  [AIDW-1:0] bretnid_d;
reg         bvalid_d;
reg         bready_d;
reg         rs_push_req;
reg         hwr_cmb_seen;
reg         cmb_err_seen;
reg  [10:0] ar_hist_uid;
reg  [8:0]  ar_hist_tnlb;
reg         ar_pop_req;
reg         h_err_indr;
reg         h_rpt_d;
reg         c_rpt_d;
reg  [ERRW-1:0] h_err0;
reg  [ERRW-1:0] h_err1;
reg  [ERRW-1:0] c_err0;
reg  [ERRW-1:0] c_err1;
reg  [1:0]  h_err_vld;
reg  [1:0]  c_err_vld;
reg  [2:0]  otsd_cnt;
reg  [10:0] err_uid_cap;
reg  [10:0] err_amst_reg;
reg  [11:0] err_chn_reg;
reg         late_pi_pend;
reg  [10:0] late_pi_uid;
reg  [10:0] late_pi_data;
reg  [3:0]  hwr_otd_cnt;
reg         esp_vld;
reg         esp_pend;
reg         cq_wait;
reg         cq_req_r;
reg  [1:0]  ecc_agg;
reg         b1_err_vld;
reg  [3:0]  b1_err_chid;
reg  [RIDW-1:0] b1_err_reqid;

reg  [8:0]  ch_nlb [CHNUM-1:0];
reg  [8:0]  ch_lba [CHNUM-1:0];

wire [LKW-1:0] lkq_din;
wire [LKW-1:0] lkq_dout;
wire           lkq_push;
wire           lkq_pop;
wire           lkq_full;
wire           lkq_empty;
wire [AW-1:0]  lk_d_addr;
wire [12:0]    lk_d_size;
wire [10:0]    lk_d_uid;
wire [3:0]     lk_d_chid;
wire           lk_d_lbal;
wire [6:0]     lk_d_ctrl;
wire           lk_d_port;
wire [RIDW-1:0] lk_d_rid;
wire [SEGW-1:0] lk_d_seg;
wire [3:0]     lk_d_dpkg;
wire           lk_d_last;

wire [3:0]     key_chid;
wire [RIDW-1:0] key_rid;
wire [10:0]    key_uid;
wire [3:0]     key_dpkg;
wire           key_uerr;
wire           key_rerr;
wire [8:0]     key_nlb;
wire           key_rtry;
wire           key_fst;
wire           key_bad_uid;
wire           key_bad_rid;
wire           rt_rid_err;

wire [AW-1:0]  sb_addr;
wire [10:0]    sb_int;
wire [6:0]     sb_ctrl;
wire           sb_lbal;
wire           sb_cmb;
wire           sb_pmr;
wire           sb_port;

wire [BCW-1:0] bc_din;
wire [BCW-1:0] bc_dout;
wire           bc_push;
wire           bc_pop;
wire           bc_full;
wire           bc_empty;
wire [AWID_LSB-1:0] bc_d_addr;
wire [12:0]    bc_d_bytes;
wire [SBW-1:0] bc_d_sb;
wire           bc_d_stage;
wire           bc_d_cmb;
wire           bc_d_pmr;
wire           bc_d_lbal;

wire [ARW-1:0] ar_din;
wire [ARW-1:0] ar_dout;
wire           ar_push_w;
wire           ar_pop;
wire           ar_full;
wire           ar_empty;
wire [10:0]    ar_uid;
wire [3:0]     ar_chid;
wire [RIDW-1:0] ar_rid;
wire [8:0]     ar_tnlb;
wire           ar_rtry;
wire           ar_last_dlb;
wire [3:0]     ar_fin;
wire           ar_fst;
wire           ar_dpkg_err;

wire           cmq_push;
wire           cmq_pop;
wire           cmq_dout;
wire           cmq_empty;

wire           rs_push_w;
wire           rs_pop;
wire [10:0]    rs_dout;
wire           rs_empty;
wire           rs_full;

wire           ibnd_rdy;
wire [3:0]     obnd_rslt_vld;
wire           obnd_rslt_done;
wire           obnd_rslt_rdy;
wire [12:0]    first_size;
wire [9:0]     mid_len;
wire [12:0]    last_size;
wire [AW-1:0]  mid_addr_out;
wire [AW-1:0]  last_addr_out;
wire [AW-1:0]  total_end_addr;
wire [AW-1:0]  obnd_burst_addr;
wire [12:0]    obnd_burst_size;
wire [9:0]     obnd_burst_len;

wire [DW-1:0]  algn_dout_data;
wire [DW/8-1:0] algn_par;
wire [DW/8-1:0] algn_dout_parity;
wire [SBW-1:0] algn_dout_sb;
wire           algn_dout_vld;
wire           algn_dout_last;
wire [12:0]    algn_dout_job_size;
wire           algn_dout_job_last;
wire           algn_pop;
wire           job_full;
wire           job_idle;
wire           job_last;
wire           job_flush;
wire [12:0]    job_byte_num;
wire [AWID_LSB-1:0] job_addr;
wire [SBW-1:0] job_sideband;
wire           next_dst;
wire           wr_dst_diff;
wire           job_stop;

wire           idle_go;
wire           pre_match;
wire           pre_bad;
wire           pre_err;
wire           st_idle;
wire           st_pre;
wire           st_mul;
wire           st_req;
wire           st_stg;
wire           st_cmp;
wire           st_err;
wire           st_done;
wire           req_go;
wire           load_lk;
wire           seg_load;
wire           ord_sel_d;
wire           ibnd_v_d;
wire [AW-1:0]  ibnd_addr_d;
wire [16:0]    ibnd_size_d;
wire [SEGW-1:0] pop_seg_d;
wire           rls_idx_d;
wire [2:0]     stage_d;
wire [9:0]     cnt_d;
wire [2:0]     fsm_d;
wire           stg_fire;
wire           len_end;
wire           mid_last;
wire           bc_stage_w;
wire           pmr_hit_w;
wire           cmb_hit_w;
wire           cmb0_sp;
wire           cmb64_sp;
wire           pmr0_sp;
wire           pmr64_sp;
wire           cmp_cond;
wire           cmp_done;
wire           key_pop_w;
wire           is_last_lba;
wire           is_last_dpkg;
wire [AIDW-1:0] intid_w;
wire [UDW-1:0] user_w;
wire           h_err_rpt;
wire           c_err_rpt;
wire           h_err_out;
wire           c_err_out;
wire           hotsd_ok;
wire           cotsd_ok;
wire           otsd_ok;
wire [2:0]     h_room;
wire [2:0]     c_room;
wire [10:0]    err_amst_w;
wire [10:0]    err_chn_mrg;
wire           chk_rtry_done;
wire           chk_no_rtry;
wire           req_last_trans;
wire           err_rpt_trig;
wire           err_rpt_imm;
wire           err_need_now;
wire           cq_trig;
wire           hwr_req_ack;
wire           hwr_b_hs;
wire           hwr_b_last;
wire           push_ok;
wire [10:0]    pichk_wbsts;
wire [11:0]    ar_errbits;
wire [CHNUM-1:0] ch_last_lba;

genvar par_i;
genvar ch_i;

assign st_idle = (fsm == S_IDLE);
assign st_pre  = (fsm == S_PRE);
assign st_mul  = (fsm == S_MUL);
assign st_req  = (fsm == S_REQ);
assign st_stg  = (fsm == S_STG);
assign st_cmp  = (fsm == S_CMP);
assign st_err  = (fsm == S_ERR);
assign st_done = (fsm == S_DONE);

assign lkq_din = {trans_addr, trans_size[12:0], trans_uid, trans_chid,
                  trans_lba_last_tr, trans_ctrl_id, trans_port_id,
                  trans_req_id, trans_seg_num, trans_dpkg_nlb, trans_last_lba};
assign lkq_push = ~lkq_full & trans_push_req;
assign trans_push_ack = ~lkq_full;

assign lk_d_addr = lkq_dout[LK_ADDR_LSB+AW-1:LK_ADDR_LSB];
assign lk_d_size = lkq_dout[LK_SIZE_LSB+12:LK_SIZE_LSB];
assign lk_d_uid  = lkq_dout[LK_UID_LSB+10:LK_UID_LSB];
assign lk_d_chid = lkq_dout[LK_CHID_LSB+3:LK_CHID_LSB];
assign lk_d_lbal = lkq_dout[LK_LBAL_LSB];
assign lk_d_ctrl = lkq_dout[LK_CTRL_LSB+6:LK_CTRL_LSB];
assign lk_d_port = lkq_dout[LK_PORT_LSB];
assign lk_d_rid  = lkq_dout[LK_RID_LSB+RIDW-1:LK_RID_LSB];
assign lk_d_seg  = lkq_dout[LK_SEG_LSB+SEGW-1:LK_SEG_LSB];
assign lk_d_dpkg = lkq_dout[LK_DPKG_LSB+3:LK_DPKG_LSB];
assign lk_d_last = lkq_dout[LK_LAST_LSB];

assign key_chid = buf1_rsv_keyid_queue_dout[KEY_CHID_LSB+3:KEY_CHID_LSB];
assign key_rid  = buf1_rsv_keyid_queue_dout[KEY_RID_LSB+RIDW-1:KEY_RID_LSB];
assign key_uid  = buf1_rsv_keyid_queue_dout[KEY_UID_LSB+10:KEY_UID_LSB];
assign key_dpkg = buf1_rsv_keyid_queue_dout[KEY_DPKG_LSB+3:KEY_DPKG_LSB];
assign key_uerr = buf1_rsv_keyid_queue_dout[KEY_UIDERR_B];
assign key_rerr = buf1_rsv_keyid_queue_dout[KEY_RIDERR_B];
assign key_nlb  = buf1_rsv_keyid_queue_dout[KEY_NLB_LSB+8:KEY_NLB_LSB];
assign key_rtry = buf1_rsv_keyid_queue_dout[KEY_RTRY_B];
assign key_fst  = buf1_rsv_keyid_queue_dout[KEY_FST_B];
assign rt_rid_err = req_id_exec_err_avail[key_chid][key_rid];
assign key_bad_uid = key_uerr & ~buf1_rsv_keyid_queue_empty;
assign key_bad_rid = (key_rerr | rt_rid_err) & ~buf1_rsv_keyid_queue_empty;

assign sb_addr = algn_dout_sb[SB_ADDR_LSB+AW-1:SB_ADDR_LSB];
assign sb_int  = algn_dout_sb[SB_INT_LSB+10:SB_INT_LSB];
assign sb_ctrl = algn_dout_sb[SB_CTRL_LSB+6:SB_CTRL_LSB];
assign sb_lbal = algn_dout_sb[SB_LBA_BIT];
assign sb_cmb  = algn_dout_sb[SB_CMB_BIT];
assign sb_pmr  = algn_dout_sb[SB_PMR_BIT];
assign sb_port = algn_dout_sb[SB_PORT_BIT];

assign bc_d_addr  = bc_dout[BC_ADDR_LSB+AWID_LSB-1:BC_ADDR_LSB];
assign bc_d_bytes = bc_dout[BC_BYTES_LSB+12:BC_BYTES_LSB];
assign bc_d_sb    = bc_dout[BC_SB_LSB+SBW-1:BC_SB_LSB];
assign bc_d_stage = bc_dout[BC_STAGE_BIT];
assign bc_d_cmb   = bc_d_sb[SB_CMB_BIT];
assign bc_d_pmr   = bc_d_sb[SB_PMR_BIT];
assign bc_d_lbal  = bc_d_sb[SB_LBA_BIT];

assign ar_uid      = ar_dout[AR_UID_LSB+10:AR_UID_LSB];
assign ar_chid     = ar_dout[AR_CHID_LSB+3:AR_CHID_LSB];
assign ar_rid      = ar_dout[AR_RID_LSB+RIDW-1:AR_RID_LSB];
assign ar_tnlb     = ar_dout[AR_NLB_LSB+8:AR_NLB_LSB];
assign ar_rtry     = ar_dout[AR_RTRY_B];
assign ar_last_dlb = ar_dout[AR_LASTDLB_B];
assign ar_fin      = ar_dout[AR_FIN_LSB+3:AR_FIN_LSB];
assign ar_fst      = ar_dout[AR_FST_B];
assign ar_dpkg_err = ar_dout[AR_ERR_B];

assign req_last_trans = ch_last_lba[ar_chid] & ar_pop;
assign chk_rtry_done = req_last_trans;
assign chk_no_rtry = chk_rtry_done & (ar_rtry | ~chn_errsts[ar_chid][ar_rid][0]);
assign errsts_clr = chk_rtry_done;
assign errsts_clr_chid = ar_chid;
assign errsts_clr_reqid = ar_rid;

assign is_last_lba = ({1'b0, lba_cnt} == (lk_dpkg_d - 4'd1));
assign is_last_dpkg = is_last_lba & sb_lbal & algn_dout_job_last;
assign intid_w = {sb_pmr | sb_cmb, is_last_dpkg, sb_int};
assign user_w = {sb_port, sb_pmr, sb_cmb, sb_ctrl};

assign hwr_req_ack = amst_h_wr_req & amst_h_wr_ack;
assign hwr_b_hs = amst_h_wr_bvalid & amst_h_wr_bready;
assign hwr_b_last = hwr_b_hs & amst_h_wr_bretnid[11];
assign push_ok = ~key_bad_uid & ~key_bad_rid & ar_push_w;

assign h_room = 3'd6 - {2'b0, h_err_vld[0]} - {2'b0, h_err_vld[1]};
assign c_room = 3'd6 - {2'b0, c_err_vld[0]} - {2'b0, c_err_vld[1]};
assign hotsd_ok = otsd_cnt < h_room;
assign cotsd_ok = otsd_cnt < c_room;
assign otsd_ok = hotsd_ok & cotsd_ok;

assign h_err_out = h_err_vld[1] & ~chk_rtry_done;
assign c_err_out = c_err_vld[1];
assign h_err_rpt = bvalid_d & bready_d
                   & (bretnid_d == {1'b0, ar_last_dlb, ar_uid})
                   & ~ar_empty & h_err_indr;
assign c_err_rpt = amst_h_wr_bvalid & amst_h_wr_bready
                   & (amst_h_wr_bresp != 2'b00)
                   & (amst_h_wr_bretnid[11:0] == {ar_last_dlb, ar_uid})
                   & ~ar_empty & cmq_dout;

assign err_amst_w = {2'b0, (h_err_vld[0] | h_rpt_d),
                     (c_err_vld[0] | c_rpt_d), 7'b0};
assign err_chn_mrg = {err_chn_reg[11] | err_chn_reg[10], err_chn_reg[9:0]};
assign err_rpt_imm = c_rpt_d | (h_rpt_d & ~cmb_err_seen);
assign ar_errbits = chn_errsts[ar_chid][ar_rid];
assign err_need_now = h_err_vld[0] | c_err_vld[0] | (|ar_errbits);
assign err_rpt_trig = late_pi_pend
                      | (chk_no_rtry & (h_err_vld[0] | c_err_vld[0] | (|ar_errbits)))
                      | err_rpt_imm;

assign pichk_wbsts = {4'b0, pichk_err_data[3], pichk_err_data[2],
                      pichk_err_data[1], pichk_err_data[0],
                      pichk_err_data[4], 2'b0};

assign cq_trig = chk_no_rtry & ~err_need_now & ~esp_pend & ~err_rpt_trig
                 & pi_job_idle & ~late_pi_pend & (hwr_otd_cnt == 4'd0);

assign ar_push_w = (cmp_done & is_last_lba) | (st_err & ~key_bad_rid);
assign key_pop_w = (cmp_done & is_last_lba) | st_err;

assign pre_match = ~lkq_empty & (lk_d_chid == key_chid);
assign pre_bad = key_bad_uid | key_bad_rid;
assign pre_err = pre_bad & ((pre_match & lk_d_last & lk_d_lbal)
                            | (lkq_empty & key_bad_rid));
assign idle_go = job_idle & ~buf1_pop_ord_empty & ~buf1_rsv_keyid_queue_empty
                 & ~ar_full & otsd_ok & (key_bad_rid | ~lkq_empty);
assign lkq_pop = (st_pre & (pre_bad ? pre_match : ~lkq_empty))
                 | (st_mul & ~lkq_empty & job_idle);
assign load_lk = (st_pre & ~pre_bad & ~lkq_empty)
                 | (st_mul & ~lkq_empty & job_idle);
assign seg_load = (st_pre & pre_bad & pre_match)
                  | (st_pre & ~pre_bad & ~lkq_empty)
                  | (st_mul & ~lkq_empty & job_idle);
assign ord_sel_d = st_pre & ~pre_bad & ~lkq_empty;
assign ibnd_v_d = load_lk | (st_req & ~req_go);
assign req_go = st_req & ibnd_rdy & ibnd_v;
assign ibnd_addr_d = load_lk ? lk_d_addr
                    : ((stg_fire & stage_sh[2]) ? total_end_addr : ibnd_addr);
assign ibnd_size_d = load_lk ? {4'h0, lk_d_size} : ibnd_size;
assign pop_seg_d = seg_load ? lk_d_seg : pop_seg;
assign rls_idx_d = key_pop_w ? pop_seg[0] : 1'b0;

assign obnd_burst_size = ({13{stage_sh[0]}} & first_size)
                       | ({13{stage_sh[1]}} & cfg_burst)
                       | ({13{stage_sh[2]}} & last_size);
assign obnd_burst_addr = ({AW{stage_sh[0]}} & ibnd_addr)
                       | ({AW{stage_sh[1]}} & mid_burst)
                       | ({AW{stage_sh[2]}} & last_addr_out);
assign obnd_burst_len = ({10{stage_sh[0]}} & {9'b0, |first_size})
                      | ({10{stage_sh[1]}} & mid_len)
                      | ({10{stage_sh[2]}} & {9'b0, |last_size});

assign stg_fire = st_stg & obnd_rslt_done & ~bc_full
                  & ((obnd_rslt_vld[0] & stage_sh[0])
                     | (obnd_rslt_vld[1] & stage_sh[1])
                     | (obnd_rslt_vld[2] & stage_sh[2]));
assign len_end = (~|obnd_burst_len) | (obnd_cnt == (obnd_burst_len - 10'd1));
assign mid_last = (stage_sh[0] & (~|mid_len) & (~|last_size))
                  | (stage_sh[1] & (~|last_size));
assign bc_stage_w = stg_fire & (stage_sh[2] | (len_end & mid_last));
assign obnd_rslt_rdy = bc_stage_w;

assign pmr0_sp = (obnd_burst_addr >= ctrl0_pmr_start_addr)
                 & (obnd_burst_addr <= ctrl0_pmr_end_addr)
                 & (lk_ctrl_d == 7'h0);
assign pmr64_sp = (obnd_burst_addr >= ctrl64_pmr_start_addr)
                  & (obnd_burst_addr <= ctrl64_pmr_end_addr)
                  & (lk_ctrl_d == 7'd64);
assign cmb0_sp = (obnd_burst_addr >= ctrl0_cmb_start_addr)
                 & (obnd_burst_addr <= ctrl0_cmb_end_addr)
                 & (lk_ctrl_d == 7'h0);
assign cmb64_sp = (obnd_burst_addr >= ctrl64_cmb_start_addr)
                  & (obnd_burst_addr <= ctrl64_cmb_end_addr)
                  & (lk_ctrl_d == 7'd64);
assign pmr_hit_w = (ctrl0_pmr_en & pmr0_sp) | (ctrl64_pmr_en & pmr64_sp);
assign cmb_hit_w = (ctrl0_cmb_en & cmb0_sp) | (ctrl64_cmb_en & cmb64_sp);

assign bc_din = stg_fire
    ? {obnd_burst_addr[AWID_LSB-1:0],
       obnd_burst_size,
       {lk_port_d, pmr_hit_w, cmb_hit_w, lk_ctrl_d,
        obnd_burst_addr, lk_uid_d, lk_lbal_d},
       bc_stage_w}
    : {BCW{1'b0}};
assign bc_push = stg_fire & (|obnd_burst_len);
assign bc_pop = job_push_r;

assign stage_d = req_go ? 3'b001
               : stg_fire ? (stage_sh[2] ? 3'b000
                            : (len_end ? (bc_stage_w ? 3'b000 : {stage_sh[1:0], 1'b0})
                                       : stage_sh))
               : stage_sh;
assign cnt_d = stg_fire ? (len_end ? 10'd0
                                    : (obnd_cnt + {9'b0, |obnd_burst_len}))
                        : obnd_cnt;

assign cmp_cond = algn_dout_job_last & algn_dout_last & amst_h_wr_ack;
assign cmp_done = st_cmp & bc_lbal_d & cmp_cond;
assign fsm_d = st_idle ? (idle_go ? S_PRE : S_IDLE)
            : st_pre  ? (pre_bad ? (pre_err ? S_ERR : S_PRE)
                                 : (~lkq_empty ? S_REQ : S_PRE))
            : st_mul  ? ((~lkq_empty & job_idle) ? S_REQ : S_MUL)
            : st_req  ? (req_go ? S_STG : S_REQ)
            : st_stg  ? (bc_stage_w ? S_CMP : S_STG)
            : st_cmp  ? (bc_lbal_d ? (cmp_cond ? (is_last_lba ? S_DONE : S_MUL)
                                                : S_CMP)
                                   : S_MUL)
            : st_err  ? S_DONE
            : S_IDLE;

assign job_byte_num = bc_d_bytes;
assign job_addr = bc_d_addr;
assign job_sideband = bc_d_sb;
assign job_last = bc_d_stage & bc_d_lbal & ~bc_empty;
assign job_flush = 1'b0;
assign next_dst = (bc_d_pmr | bc_d_cmb) & ~bc_empty;
assign wr_dst_diff = last_dst != next_dst;
assign job_stop = wr_dst_diff & (|otsd_cnt);

assign ar_din = {key_fst, key_rtry, key_nlb, key_rid, key_chid, key_uid,
                 (key_bad_uid | key_bad_rid), key_dpkg, intid_w[11]};
assign ar_pop = ar_pop_req & ~ar_empty & ~cq_req_r & ~esp_vld;
assign cmq_push = ar_push_w & ~ar_full;
assign cmq_pop = ar_pop;
assign rs_push_w = rs_push_req & ~rs_full;
assign rs_pop = ~rs_empty & ar_pop & ~ar_dpkg_err;

assign buf1_pop_en = algn_pop;
assign buf1_pop_seg = pop_seg;
assign buf1_pop_ord_sel = pop_ord;
assign buf1_pop_ptr = {DPTRW{1'b0}};
assign buf1_seg_rls_en = rls_en_r;
assign buf1_seg_rls_idx = rls_idx_r;
assign buf1_rsv_keyid_queue_pop = key_pop_w;

assign amst_h_wr_req = algn_dout_vld;
assign amst_h_wr_intid = intid_w;
assign amst_h_wr_addr = sb_addr;
assign amst_h_wr_user = user_w;
assign amst_h_wr_size = algn_dout_job_size;
assign amst_h_wr_data = algn_dout_data;
assign amst_h_wr_bready = ~rs_full & ~rs_push_req;

assign amst_h_err_vld = h_err_out;
assign amst_h_err_chid = h_err1[14:11];
assign amst_h_err_reqid = h_err1[ERRW-1:15];
assign amst_cmb_err_vld = c_err_out;
assign amst_cmb_err_chid = c_err1[14:11];
assign amst_cmb_err_reqid = c_err1[ERRW-1:15];

assign b1_sram_err_vld = b1_err_vld;
assign b1_sram_err_chid = b1_err_chid;
assign b1_sram_err_reqid = b1_err_reqid;

assign errsts_rpt_vld = esp_vld;
assign errsts_rpt_uid = late_pi_pend ? late_pi_uid
                        : (err_rpt_imm ? err_uid_cap : ar_hist_uid);
assign errsts_rpt_data = late_pi_pend ? late_pi_data
                         : (err_chn_mrg | err_amst_reg
                            | (err_rpt_imm ? err_amst_w : 11'b0));

assign cq_req = cq_req_r;
assign cq_req_uid = ar_hist_uid;
assign cq_req_len = ar_hist_tnlb;


always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    fsm <= S_IDLE;
    stage_sh <= 3'b000;
    ibnd_v <= 1'b0;
    ibnd_addr <= {AW{1'b0}};
    ibnd_size <= 17'b0;
    obnd_cnt <= 10'b0;
    pop_seg <= {SEGW{1'b0}};
    pop_ord <= 1'b0;
    rls_en_r <= 1'b0;
    rls_idx_r <= 1'b0;
    lk_ctrl_d <= 7'b0;
    lk_port_d <= 1'b0;
    lk_uid_d <= 11'b0;
    lk_lbal_d <= 1'b0;
    lk_dpkg_d <= 4'b0;
    bc_lbal_d <= 1'b0;
    cfg_burst <= 13'b0;
    mid_burst <= {AW{1'b0}};
    last_dst <= 1'b0;
    job_push_r <= 1'b0;
    lba_cnt <= 3'b0;
  end else begin
    fsm <= fsm_d;
    stage_sh <= stage_d;
    ibnd_v <= ibnd_v_d;
    ibnd_addr <= ibnd_addr_d;
    ibnd_size <= ibnd_size_d;
    obnd_cnt <= cnt_d;
    pop_seg <= pop_seg_d;
    pop_ord <= ord_sel_d;
    rls_en_r <= key_pop_w;
    rls_idx_r <= rls_idx_d;

    if (lkq_pop) begin
      lk_ctrl_d <= lk_d_ctrl;
      lk_port_d <= lk_d_port;
      lk_uid_d <= lk_d_uid;
      lk_lbal_d <= lk_d_lbal;
      lk_dpkg_d <= lk_d_dpkg;
    end

    if (bc_push) begin
      bc_lbal_d <= lk_lbal_d;
    end

    if (ibnd_v & ibnd_rdy) begin
      case (cfg_max_burst_size)
        3'h0: cfg_burst <= 13'd128;
        3'h1: cfg_burst <= 13'd256;
        3'h2: cfg_burst <= 13'd512;
        3'h3: cfg_burst <= 13'd1024;
        3'h4: cfg_burst <= 13'd2048;
        3'h5: cfg_burst <= 13'd4096;
        default: cfg_burst <= 13'd128;
      endcase
    end

    if (obnd_rslt_vld[1] & ~obnd_rslt_vld[2]) begin
      mid_burst <= mid_addr_out;
    end else if (bc_push & ~bc_full & stage_sh[1]) begin
      mid_burst <= mid_burst + cfg_burst;
    end

    if (bc_pop) begin
      last_dst <= bc_d_pmr | bc_d_cmb;
    end

    if (~bc_empty & ~job_full & ~job_push_r & ~job_stop) begin
      job_push_r <= 1'b1;
    end else begin
      job_push_r <= 1'b0;
    end

    if (cmp_done) begin
      if ({1'b0, lba_cnt} == (lk_dpkg_d - 4'd1)) begin
        lba_cnt <= 3'b0;
      end else begin
        lba_cnt <= lba_cnt + 3'd1;
      end
    end
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    bretnid_d <= {AIDW{1'b0}};
    bvalid_d <= 1'b0;
    bready_d <= 1'b0;
    rs_push_req <= 1'b0;
    hwr_cmb_seen <= 1'b0;
    cmb_err_seen <= 1'b0;
    ar_hist_uid <= 11'b0;
    ar_hist_tnlb <= 9'b0;
    ar_pop_req <= 1'b0;
    h_err_indr <= 1'b0;
    h_rpt_d <= 1'b0;
    c_rpt_d <= 1'b0;
    h_err0 <= {ERRW{1'b0}};
    h_err1 <= {ERRW{1'b0}};
    c_err0 <= {ERRW{1'b0}};
    c_err1 <= {ERRW{1'b0}};
    h_err_vld <= 2'b0;
    c_err_vld <= 2'b0;
    otsd_cnt <= 3'b0;
    err_uid_cap <= 11'b0;
    err_amst_reg <= 11'b0;
    err_chn_reg <= 12'b0;
    late_pi_pend <= 1'b0;
    late_pi_uid <= 11'b0;
    late_pi_data <= 11'b0;
    hwr_otd_cnt <= 4'b0;
    esp_vld <= 1'b0;
    esp_pend <= 1'b0;
    cq_wait <= 1'b0;
    cq_req_r <= 1'b0;
  end else begin
    if (amst_h_wr_bvalid & amst_h_wr_bready) begin
      bretnid_d <= amst_h_wr_bretnid;
    end
    bvalid_d <= amst_h_wr_bvalid;
    bready_d <= amst_h_wr_bready;

    if (rs_push_w) begin
      rs_push_req <= 1'b0;
    end else if (amst_h_wr_bvalid & amst_h_wr_bready & amst_h_wr_bretnid[11]) begin
      rs_push_req <= 1'b1;
    end

    if (ar_push_w) begin
      hwr_cmb_seen <= 1'b0;
    end else if (amst_h_wr_req & amst_h_wr_ack & user_w[7]) begin
      hwr_cmb_seen <= 1'b1;
    end

    if (ar_pop) begin
      ar_hist_uid <= ar_uid;
      ar_hist_tnlb <= ar_tnlb;
      ar_pop_req <= 1'b0;
    end else if ((((~ar_dpkg_err & (ar_uid == rs_dout) & ~rs_empty)
                   | ar_dpkg_err)) & ~ar_empty) begin
      ar_pop_req <= 1'b1;
    end

    if (amst_h_wr_bvalid & amst_h_wr_bready & (amst_h_wr_bresp != 2'b00)) begin
      h_err_indr <= 1'b1;
    end else if (h_err_rpt) begin
      h_err_indr <= 1'b0;
    end
    h_rpt_d <= h_err_rpt;
    c_rpt_d <= c_err_rpt;

    if (h_rpt_d) begin
      h_err0 <= {ar_rid, ar_chid, ar_uid};
    end
    if (h_err_vld[0] | (h_err_out & amst_h_err_cnsm)) begin
      h_err1 <= h_err0;
    end
    if (h_rpt_d) begin
      h_err_vld <= {h_err_vld[0], 1'b1};
    end else if (chk_rtry_done) begin
      h_err_vld <= 2'b00;
    end else if (h_err_out & amst_h_err_cnsm) begin
      h_err_vld <= {h_err_vld[0], 1'b0};
    end else if (h_err_vld[0] & ~h_err_vld[1]) begin
      h_err_vld <= {h_err_vld[0], 1'b0};
    end

    if (c_rpt_d) begin
      c_err0 <= {ar_rid, ar_chid, ar_uid};
    end
    if (c_err_vld[0] | (c_err_out & amst_cmb_err_cnsm)) begin
      c_err1 <= c_err0;
    end
    if (c_rpt_d) begin
      c_err_vld <= {c_err_vld[0], 1'b1};
    end else if (chk_rtry_done) begin
      c_err_vld <= 2'b00;
    end else if (c_err_out & amst_cmb_err_cnsm) begin
      c_err_vld <= {c_err_vld[0], 1'b0};
    end else if (c_err_vld[0] & ~c_err_vld[1]) begin
      c_err_vld <= {c_err_vld[0], 1'b0};
    end

    if (push_ok & hwr_b_last) begin
      otsd_cnt <= otsd_cnt;
    end else if (push_ok) begin
      otsd_cnt <= otsd_cnt + 3'd1;
    end else if (hwr_b_last) begin
      otsd_cnt <= otsd_cnt - 3'd1;
    end

    if (c_err_rpt) begin
      cmb_err_seen <= 1'b1;
    end else if (esp_vld & errsts_rpt_cnsm) begin
      cmb_err_seen <= 1'b0;
    end

    if (h_err_rpt) begin
      err_uid_cap <= amst_h_wr_bretnid[10:0];
    end else if (c_err_rpt) begin
      err_uid_cap <= amst_h_wr_bretnid[10:0];
    end

    if (pichk_err_vld & ~late_pi_pend) begin
      late_pi_pend <= 1'b1;
      late_pi_uid <= pichk_err_uid;
      late_pi_data <= pichk_wbsts;
    end else if (esp_vld & errsts_rpt_cnsm) begin
      late_pi_pend <= 1'b0;
    end

    if (esp_vld & errsts_rpt_cnsm) begin
      esp_vld <= 1'b0;
      err_amst_reg <= 11'b0;
      err_chn_reg <= 12'b0;
    end else if (err_rpt_trig) begin
      esp_vld <= 1'b1;
      err_amst_reg <= err_amst_w;
      err_chn_reg <= ar_errbits;
    end

    if (hwr_req_ack & hwr_b_hs) begin
      hwr_otd_cnt <= hwr_otd_cnt;
    end else if (hwr_req_ack) begin
      hwr_otd_cnt <= hwr_otd_cnt + 4'd1;
    end else if (hwr_b_hs & (hwr_otd_cnt != 4'd0)) begin
      hwr_otd_cnt <= hwr_otd_cnt - 4'd1;
    end

    if (esp_vld & errsts_rpt_cnsm) begin
      esp_pend <= 1'b0;
    end else if (err_rpt_trig & ~esp_vld) begin
      esp_pend <= 1'b1;
    end

    if (cq_req_r) begin
      cq_wait <= 1'b0;
    end else if (chk_no_rtry) begin
      cq_wait <= 1'b1;
    end

    if (cq_trig) begin
      cq_req_r <= 1'b1;
    end else if (cq_wait & ~esp_pend & pi_job_idle
                 & ~late_pi_pend & (hwr_otd_cnt == 4'd0)) begin
      cq_req_r <= 1'b1;
    end else if (cq_req_r & cq_ack) begin
      cq_req_r <= 1'b0;
    end
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    ecc_agg <= 2'b0;
    b1_err_vld <= 1'b0;
    b1_err_chid <= 4'b0;
    b1_err_reqid <= {RIDW{1'b0}};
  end else begin
    if (b1_err_vld & b1_sram_err_cnsm) begin
      ecc_agg <= 2'b0;
    end else if (buf1_pop_dvld) begin
      ecc_agg <= ecc_agg | buf1_pop_eccsts;
    end

    if (b1_err_vld & b1_sram_err_cnsm) begin
      b1_err_vld <= 1'b1;
    end else if ((&ecc_agg) & key_pop_w) begin
      b1_err_vld <= 1'b1;
    end

    if (key_pop_w) begin
      b1_err_chid <= key_chid;
      b1_err_reqid <= key_rid;
    end
  end
end

generate for (ch_i = 0; ch_i < CHNUM; ch_i = ch_i + 1) begin: gen_ch_ctx
  assign ch_last_lba[ch_i] = ~ar_empty & (ar_chid == ch_i)
                             & (ch_lba[ch_i] == (ch_nlb[ch_i] - {5'b0, ar_fin}));
  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      ch_nlb[ch_i] <= 9'b0;
      ch_lba[ch_i] <= 9'b0;
    end else begin
      if (~ar_empty & ar_fst & (ar_chid == ch_i)) begin
        ch_nlb[ch_i] <= ar_tnlb;
      end
      if ((ar_chid == ch_i) & ar_pop) begin
        if (ch_lba[ch_i] == (ch_nlb[ch_i] - {5'b0, ar_fin})) begin
          ch_lba[ch_i] <= 9'b0;
        end else begin
          ch_lba[ch_i] <= ch_lba[ch_i] + {5'b0, ar_fin};
        end
      end
    end
  end
end endgenerate

generate for (par_i = 0; par_i < DW/8; par_i = par_i + 1) begin: gen_parity
  assign algn_par[par_i] = ^(buf1_pop_data[par_i*8+7:par_i*8]);
end endgenerate

nvmc_sync_fifo #(
  .WIDTH(LKW), .DEPTH(LKD), .DEPTHLOG($clog2(LKD))
) u_lkq (
  .clk(clk), .rst_n(rst_n), .push(lkq_push), .pop(lkq_pop), .flush(1'b0),
  .data_in(lkq_din), .data_out(lkq_dout), .empty(lkq_empty), .full(lkq_full), .avail()
);

nvmc_sync_fifo #(
  .WIDTH(BCW), .DEPTH(BCD), .DEPTHLOG($clog2(BCD))
) u_bcq (
  .clk(clk), .rst_n(rst_n), .push(bc_push), .pop(bc_pop), .flush(1'b0),
  .data_in(bc_din), .data_out(bc_dout), .empty(bc_empty), .full(bc_full), .avail()
);

nvmc_sync_fifo #(
  .WIDTH(ARW), .DEPTH(ARD), .DEPTHLOG($clog2(ARD))
) u_amq (
  .clk(clk), .rst_n(rst_n), .push(ar_push_w), .pop(ar_pop), .flush(1'b0),
  .data_in(ar_din), .data_out(ar_dout), .empty(ar_empty), .full(ar_full), .avail()
);

nvmc_sync_fifo #(
  .WIDTH(1), .DEPTH(ARD), .DEPTHLOG($clog2(ARD))
) u_cmq (
  .clk(clk), .rst_n(rst_n), .push(cmq_push), .pop(cmq_pop), .flush(1'b0),
  .data_in(hwr_cmb_seen), .data_out(cmq_dout), .empty(cmq_empty), .full(), .avail()
);

nvmc_sync_fifo #(
  .WIDTH(RSW), .DEPTH(RSD), .DEPTHLOG($clog2(RSD))
) u_rsq (
  .clk(clk), .rst_n(rst_n), .push(rs_push_w), .pop(rs_pop), .flush(1'b0),
  .data_in(bretnid_d[10:0]), .data_out(rs_dout), .empty(rs_empty), .full(rs_full), .avail()
);

nvmc_burst_cutter #(
  .DATAW(DW)
) u_bcut (
  .ibnd_vld(ibnd_v), .ibnd_rdy(ibnd_rdy),
  .ibnd_start_addr(ibnd_addr), .ibnd_total_size(ibnd_size),
  .obnd_rslt_vld(obnd_rslt_vld), .obnd_rslt_done(obnd_rslt_done),
  .obnd_rslt_rdy(obnd_rslt_rdy), .obnd_first_burst_size(first_size),
  .obnd_mid_burst_len(mid_len), .obnd_last_burst_size(last_size),
  .obnd_tail_single_size(), .obnd_mid_burst_addr(mid_addr_out),
  .obnd_last_burst_addr(last_addr_out), .obnd_tail_single_addr(),
  .obnd_total_end_addr(total_end_addr), .scfg_max_burst_size(cfg_max_burst_size),
  .clk(clk), .rst_n(rst_n)
);

nvmc_write_aligner #(
  .DATAW(DW), .SDBDW(SBW), .JOB_DEPTH(16)
) u_waln (
  .job_push(job_push_r), .job_full(job_full), .job_byte_num(job_byte_num),
  .job_addr(job_addr), .job_sideband(job_sideband), .job_last(job_last),
  .job_flush(job_flush), .job_empty(), .job_idle(job_idle),
  .algn_din_empty(buf1_pop_ord_empty), .algn_din_pop(algn_pop),
  .algn_din_vld(buf1_pop_dvld), .algn_din_data(buf1_pop_data),
  .algn_din_parity(algn_par), .ualgn_dout_vld(algn_dout_vld),
  .ualgn_dout_rdy(amst_h_wr_ack), .ualgn_dout_data(algn_dout_data),
  .ualgn_dout_parity(algn_dout_parity), .ualgn_dout_sideband(algn_dout_sb),
  .ualgn_dout_last(algn_dout_last), .ualgn_dout_job_size(algn_dout_job_size),
  .ualgn_dout_job_last(algn_dout_job_last), .clk(clk), .rst_n(rst_n)
);

endmodule
