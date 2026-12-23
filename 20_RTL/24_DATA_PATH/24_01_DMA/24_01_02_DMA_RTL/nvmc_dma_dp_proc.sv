`include "nvmc_dma_def.svh"

module nvmc_dma_dp_proc #(
  parameter CRYP_DECODE   = 0,
  parameter IBUF_TSEQ_DEP = 8,
  parameter IBUF_TSEQW    = `D_NVMC_DMA_RBUF_TSEQW,
  parameter SECU_TSEQ_DEP = 32,
  parameter SECU_TSEQW    = `D_NVMC_DMA_SECU_TSEQW,
  parameter CRYP_TSEQ_DEP = 8,
  parameter CRYP_TSEQW    = `D_NVMC_DMA_CRYP_TSEQW,
  parameter OBUF_TSEQW    = `D_NVMC_DMA_WBUF_TSEQW,
  parameter PIERR_TSEQW   = `D_NVMC_DMA_PIERR_TSEQW,
  parameter ABDN_TSEQW    = `D_NVMC_DMA_ABDN_TSEQW,
  parameter WDUP_TSEQW    = `D_NVMC_DMA_WDUP_TSEQW,
  parameter CID_W         = `D_NVMC_DMA_CID_W,
  parameter CRYP_CFGW     = `D_NVMC_DMA_CRYP_CFG_IFOW,
  parameter PICHK_CFGW    = `D_NVMC_DMA_PICHK_CFG_IFOW,
  parameter DATAW         = `D_NVMC_DMA_DATA_BUS_DW,
  parameter ISEG_NUM_LOG2 = `D_NVMC_DMA_RBUF_SEG_NUM_LOG2,
  parameter OSEG_NUM_LOG2 = `D_NVMC_DMA_WBUF_SEG_NUM_LOG2,
  parameter SEG_DDEP_LOG2 = `D_NVMC_DMA_BUF_SEG_DDEP_LOG2
)(
  output logic                     src_pop_arb_req,
  input                            src_pop_arb_ack,
  output logic                     src_pop_arb_sel,
  output logic [ISEG_NUM_LOG2-1:0] src_pop_seg,
  output logic [SEG_DDEP_LOG2:0]   src_pop_ptr,
  output logic                     src_pop_en,
  input        [DATAW-1:0]         src_pop_data,
  input        [DATAW/8-1:0]       src_pop_parity,
  input        [1:0]               src_pop_eccsts,
  input                            src_pop_dvld,
  output logic                     src_seg_rls_bsel,
  output logic [ISEG_NUM_LOG2-1:0] src_seg_rls_idx,
  output logic                     src_seg_rls_en,
  input        [OSEG_NUM_LOG2-1:0] dst_seg_aval_idx,
  input        [OSEG_NUM_LOG2:0]   dst_seg_aval_cnt,
  input                            dst_seg_aval_ok,
  output logic                     dst_seg_aval_cnsm,
  output logic [OSEG_NUM_LOG2-1:0] dst_push_seg,
  output logic [SEG_DDEP_LOG2:0]   dst_push_ptr,
  output logic [DATAW-1:0]         dst_push_data,
  output logic [DATAW/8-1:0]       dst_push_parity,
  output logic                     dst_push_en,
  output logic                     dst_push_ord_sel,
  input                            dst_push_ord_full,
  output logic                     dst_push_done,

  output logic                     cryp_arb_req,
  input                            cryp_arb_ack,
  output logic [CRYP_CFGW-1:0]     cryp_hwcfg_data,
  output logic                     cryp_hwcfg_req,
  input                            cryp_hwcfg_ack,
  output logic [DATAW-1:0]         cryp_drv_data,
  output logic                     cryp_drv_vld,
  input                            cryp_drv_rdy,
  input        [DATAW-1:0]         cryp_load_data,
  input                            cryp_load_vld,
  output logic                     cryp_load_rdy,
  output logic [127:0]             cryp_tw_data,
  output logic [2:0]               cryp_tw_mem_id,
  output logic                     cryp_tw_algo,
  output logic [3:0]               cryp_tw_key_id,
  output logic                     cryp_tw_push,

  output logic                     pichk_arb_req,
  input                            pichk_arb_ack,
  output logic [PICHK_CFGW-1:0]    pichk_cfg_data,
  output logic                     pichk_cfg_req,
  input                            pichk_cfg_ack,
  output logic [DATAW-1:0]         pichk_drv_data,
  output logic                     pichk_drv_ismt,
  output logic                     pichk_drv_vld,
  input                            pichk_drv_rdy,
  input        [DATAW-1:0]         pichk_load_data,
  input                            pichk_load_ismt,
  input                            pichk_load_vld,
  output logic                     pichk_load_rdy,
  input        [4:0]               pichk_stat_data,
  input                            pichk_stat_vld,
  output logic                     pichk_stat_rdy,

  output logic                     ibuf_tseq_full,
  input        [IBUF_TSEQW-1:0]    ibuf_tseq_din,
  input                            ibuf_tseq_push,
  output logic                     secu_tseq_full,
  input        [SECU_TSEQW-1:0]    secu_tseq_din,
  input                            secu_tseq_push,
  output logic                     cryp_tseq_full,
  input        [CRYP_TSEQW-1:0]    cryp_tseq_din,
  input                            cryp_tseq_push,
  input                            obuf_tseq_full_p0,
  input                            obuf_tseq_full_p1,
  input                            obuf_tseq_full_p2,
  output logic [OBUF_TSEQW-1:0]    obuf_tseq_din,
  output logic [15:0]              obuf_tseq_lbaidx,
  output logic [12:0]              obuf_tseq_lbasz,
  output logic                     obuf_tseq_push_p0,
  output logic                     obuf_tseq_push_p1,
  output logic                     obuf_tseq_push_p2,
  output logic                     abdn_tseq_full,
  input        [ABDN_TSEQW-1:0]    abdn_tseq_din,
  input                            abdn_tseq_push,
  input                            pierr_tseq_full,
  output logic [PIERR_TSEQW-1:0]   pierr_tseq_din,
  output logic                     pierr_tseq_push,
  input                            bfecc_tseq_full,
  output logic [CID_W-1:0]         bfecc_tseq_din,
  output logic                     bfecc_tseq_push,
  input                            flow_tseq_suspd,

  input                            clk,
  input                            rst_n
);
  localparam SECU_TNUM      = `D_NVMC_DMA_SECU_TNUM;
  localparam CLR_TSEQW      = `D_NVMC_DMA_CLR_TSEQW;

  localparam DBN            = (DATAW/8);
  localparam ADDR_LSB       = $clog2(DATAW/8);
  `define NVMC_DMA_DEF_STRUCT
`include "nvmc_dma_def.svh"
`undef NVMC_DMA_DEF_STRUCT
  localparam OTSEQ_SEL_ACTV = 2'h0;
  localparam OTSEQ_SEL_OBIT = 2'h1;
  localparam OTSEQ_SEL_ABOR = 2'h2;
  localparam OTSEQ_SEL_WDUP = 2'h3;

  localparam SRC_OTSD_W     = 6+ADDR_LSB-3+ADDR_LSB-3;
  typedef struct packed {
    logic                  dixmt_last;
    logic                  dixmt_en;
    logic                  md_true;
    logic                  meta_end;
    logic                  lba_end;
    logic                  meta_stg;
    logic [ADDR_LSB-3-1:0] ofst;
    logic [ADDR_LSB-3-1:0] size;
  } src_otsd_rcd_t;

  `ifdef D_NVMC_DMA_VZ_PARITY
  localparam SEG_RDT_W      = (SRC_OTSD_W+DBN+DATAW);
  typedef struct packed {
    src_otsd_rcd_t      sdbd;
    logic [DBN-1:0]        parity;
    logic [DATAW-1:0]      tdata;
  } seg_rdata_t;
  `else
  localparam SEG_RDT_W      = (SRC_OTSD_W+DATAW);
  typedef struct packed {
    src_otsd_rcd_t      sdbd;
    logic [DATAW-1:0]      tdata;
  } seg_rdata_t;
  `endif

  localparam WRPK_SDBDW     = 6;
  typedef struct packed {
    logic                  dixmt_last;
    logic                  dixmt_en;
    logic                  md_true;
    logic                  meta_end;
    logic                  lba_end;
    logic                  meta_stg;
  } wrpk_sdbd_t;

  localparam KPR_OBUF_CFGW  = (CID_W+4+3+1+3+1+2);
  typedef struct packed {
    logic                  is_cmpr;
    logic                  is_copy;
    logic                  md_true;
    logic [2:0]            md_size;
    logic                  last_lba;
    logic [2:0]            lbas_log2;
    logic [3:0]            seqt;
    logic [CID_W-1:0]      dmacid;
  } kpr_obuf_cfg_t;

  typedef struct packed {
    logic                  invld_pi_err;
    logic                  st_tag_err;
    logic                  ref_tag_err;
    logic                  app_tag_err;
    logic                  guard_err;
  } pichk_stat_info_t;

  enum logic [2:0]  {
    S_PROC_IDLE     ,
    S_PROC_PICHK_CFG,
    S_PROC_CRYP_CFG ,
    S_PROC_IBUF_CFG ,
    S_PROC_BUF_RSV  ,
    S_PROC_LOAD_DATA,
    S_PROC_SECU_GO
  } proc_cur_state, proc_nxt_state;
  logic [CID_W-1:0]         cur_ongo_dmacid;

  pierr_tseq_t            pierr_tseq_din_s;
  pichk_cfg_info_t        pichk_cfg_data_s;

  logic                     expr_ibuf_tseq_inatv;
  logic                     expr_ibuf_tseq_isclr;
  logic                     expr_ibuf_tseq_iswdup;
  logic [IBUF_TSEQW-1:0]    expr_ibuf_tseq_data;
  logic                     expr_ibuf_tseq_vld;
  logic                     expr_ibuf_tseq_rdy;
  logic                     actv_ibuf_tseq_vld;
  logic                     expr_ibuf_tseq_rdy_nxt;
  rbuf_tseq_head_t        expr_ibuf_tseq_head   ;
  wdup_tseq_head_t        expr_ibuf_tseq_wdup   ;
  logic [SECU_TSEQW-1:0]    expr_secu_tseq_data;
  logic                     expr_secu_tseq_vld;
  logic                     expr_secu_tseq_rdy;
  logic                     actv_secu_tseq_rdy;
  secu_tseq_head_t        expr_secu_tseq_head   ;
  logic                     actv_secu_tseq_vld;
  logic                     actv_secu_tseq_rdy_nxt;
  logic                     expr_cryp_tseq_isclr;
  logic                     expr_cryp_tseq_iswdup;
  logic [CRYP_TSEQW-1:0]    expr_cryp_tseq_data;
  logic                     expr_cryp_tseq_vld;
  logic                     expr_cryp_tseq_rdy;
  logic                     actv_cryp_tseq_rdy;
  logic                     inatv_cryp_tseq_rdy;
  logic                     actv_cryp_tseq_vld;
  logic                     actv_cryp_tseq_rdy_nxt;
  cryp_tseq_head_t        expr_cryp_tseq_head   ;

  secu_tseq_head_t        cur_secu_head       ;
  secu_tseq_slba_t        cur_secu_slba       ;
  secu_tseq_e2ec_t        cur_secu_e2ec       ;
  secu_tseq_lbstm_t       cur_secu_lbstm      ;
  secu_tseq_lbt_t         cur_secu_lbt        ;
  secu_tseq_elbt_t        cur_secu_elbt       ;
  secu_tseq_elbat_t       cur_secu_elbat      ;
  logic [6:0]               cur_secu_info_vlds;
  logic [6:0]               cur_secu_info_set;
  logic                     secu_info_dcd;
  logic                     secu_info_dcd_nxt;
  logic                     secu_info_fade;
  logic                     secu_info_fade_nxt;
  logic [CID_W-1:0]         cur_secu_dmacid;
  logic                     cur_pichk_turn_on;
  logic                     cur_pichk_insert;
  logic                     cur_pichk_strip;
  logic                     cur_pichk_cp_read;
  logic                     cur_pichk_cp_write;

  cryp_tseq_head_t        cur_cryp_head     ;
  logic                     cur_cryp_info_vld;
  logic                     cur_cryp_info_set;
  logic                     cryp_info_fade;
  logic                     cur_cryp_turn_on;
  logic                     cmpr_cryp_skip_en;
  logic                     cmpr_cryp_dmy;
  logic                     cmpr_cryp_dmy_nxt;

  rbuf_tseq_head_t        cur_ibuf_head       ;
  logic                     cur_ibuf_info_vld;
  logic                     cur_ibuf_info_set;
  logic                     ibuf_info_dcd;
  logic                     ibuf_info_dcd_nxt;
  logic                     ibuf_info_fade;
  logic                     ibuf_info_fade_nxt;
  logic [CID_W-1:0]         cur_ibuf_dmacid;

  logic [12:0]              cur_ibuf_lba_bytes;
  logic [7:0]               cur_ibuf_meta_bytes;
  logic [13:0]              cur_ibuf_elba_bytes;
  logic [ADDR_LSB+1:0]      cur_ibuf_1stcyc_ms;
  logic [SEG_DDEP_LOG2+1:0] cur_ibuf_lba_max_ptr;

  logic                     inatv_flow_ongo;
  logic                     inatv_flow_set;
  logic                     inatv_flow_set0;
  logic                     inatv_flow_set1;
  logic                     inatv_flow_set_d;
  logic                     inatv_flow_fade;
  logic                     inatv_flow_fade_nxt;
  logic [CID_W-1:0]         inatv_flow_dmacid;
  logic [CID_W-1:0]         inatv_flow_dmacid_nxt;
  logic                     inatv_ibuf_mismch;
  logic                     inatv_cryp_mismch;
  logic                     inatv_cryp_clring;
  logic                     inatv_cryp_gmover;
  logic                     skip_data_seg_rls_en0;
  logic                     skip_data_seg_rls_en1;
  logic                     skip_data_seg_rls_en;
  logic [1:0]               skip_data_seg_rls_idx;
  logic                     skip_meta_seg_rls_nxt0;
  logic                     skip_meta_seg_rls_nxt1;
  logic                     skip_meta_seg_rls_en;
  logic [1:0]               skip_meta_seg_rls_idx;
  logic                     skip_meta_seg_rls_bsel;
  logic                     skip_meta_seg_pre_set;
  logic                     skip_meta_seg_pre_en;
  logic [1:0]               skip_meta_seg_pre_idx;
  logic                     skip_meta_seg_pre_bsel;

  logic                     src_pop_stage;
  logic                     src_pop_arb_ack_d;
  logic                     src_pop_lba_start;
  logic                     src_pop_permit;
  logic                     src_pop_lba_en;
  logic                     src_pop_meta_en;
  logic [SEG_DDEP_LOG2:0]   src_pop_ptr_nxt;
  logic [SEG_DDEP_LOG2:0]   src_pop_ptr_a1;
  logic                     src_pop_lba_ongo;
  logic                     src_pop_lba_al_done;
  logic                     src_pop_lba_done;
  logic                     src_pop_meta_ongo;
  logic                     src_pop_meta_al_done;
  logic                     src_pop_meta_done;
  logic                     src_pop_meta_start;
  logic                     src_pop_meta_start_d;
  logic [8:0]               src_pop_meta_remn;
  logic [ADDR_LSB:0]        src_pop_datln_size;
  logic [ADDR_LSB-3:0]      src_pop_datln_usize;

  logic                     src_pop_ecc_failed;
  src_otsd_rcd_t    src_pop_otsd_rcd      ;
  logic [2:0]               src_pop_otsd_cnt;
  src_otsd_rcd_t    src_otsd_rcd_va [3:0] ;
  logic [2:0]               src_otsd_rcd_ptr;
  logic                     src_otsd_rcd_vld;
  logic                     src_pop_rtn_last_d_c0;
  logic                     src_pop_rtn_last_d_c1;
  logic                     src_pop_rtn_last_d_c2;
  seg_rdata_t       seg_rdatas_arr[1:0]   ;
  logic [1:0]               seg_rdatas_vlds;
  logic [1:0]               seg_rdatas_updt;
  logic [1:0]               seg_rdatas_fade;
  logic [DATAW-1:0]         seg_rdatas_algn;
  src_otsd_rcd_t    src_rdatas_sdbd       ;
  logic                     seg_rdatas_full;
  logic                     seg_rdatas_empty;
  logic                     seg_rdatas_push;
  logic                     seg_rdatas_pop;
  seg_rdata_t       seg_rdatas_din        ;
  seg_rdata_t       seg_rdatas_dout       ;
  logic                     seg_rdatas_flush;

  logic                     wrpk_src_aval;
  logic                     wrpk_src_cnsm;
  logic [ADDR_LSB-3-1:0]    wrpk_src_uaddr;
  logic [ADDR_LSB-3-1:0]    wrpk_src_usize;
  logic [DATAW-1:0]         wrpk_src_data;
  logic [DATAW/8-1:0]       wrpk_src_parity;
  wrpk_sdbd_t             wrpk_src_sdbd   ;
  logic                     wrpk_dst_aval;
  logic                     wrpk_dst_cnsm;
  logic [DATAW-1:0]         wrpk_dst_data;
  logic [DATAW/8-1:0]       wrpk_dst_parity;
  wrpk_sdbd_t             wrpk_dst_sdbd   ;
  logic                     wrpk_glb_en;

  logic [DATAW-1:0]         src_got_data;
  logic [DBN-1:0]           src_got_parity;
  src_otsd_rcd_t      src_got_sdbd        ;
  logic                     src_got_aval;
  logic                     src_got_cnsm;
  logic                     src_got_ismt;
  logic                     src_got_done;







  logic                     kpr_job_raise_nxt;
  logic                     kpr_job_raise;
  logic [2:0]               kpr_job_push_done;
  logic                     kpr_pichk_job_push_r;
  logic                     kpr_pichk_job_push;
  logic                     kpr_pichk_job_full;
  pichk_cfg_info_t    kpr_pichk_job_ecfg  ;
  logic [1:0]               kpr_pichk_job_dsel;
  logic                     kpr_pichk_job_flush;
  logic                     kpr_cryp_job_push;
  logic                     kpr_cryp_job_push_r;
  logic                     kpr_cryp_job_full;
  cryp_cfg_info_t     kpr_cryp_job_ecfg   ;
  logic [63:0]              kpr_cryp_tw_lba;
  logic [2:0]               kpr_cryp_tw_mem_id;
  logic                     kpr_cryp_tw_algo;
  logic [3:0]               kpr_cryp_tw_key_id;
  logic                     kpr_cryp_tw_en;
  logic [1:0]               kpr_cryp_job_dsel;
  logic                     kpr_cryp_job_flush;
  logic                     kpr_obuf_job_push_r;
  logic                     kpr_obuf_job_push;
  logic                     kpr_obuf_job_full;
  kpr_obuf_cfg_t      kpr_obuf_job_ecfg   ;
  logic [1:0]               kpr_obuf_job_dsel;
  logic                     kpr_obuf_job_flush;













  logic                     kpr_pichk_src0_aval;
  logic                     kpr_pichk_src0_cnsm;
  logic                     kpr_pichk_src0_ismt;
  logic                     kpr_pichk_src0_last;
  logic [DATAW-1:0]         kpr_pichk_src0_data;
  logic                     kpr_pichk_src1_aval;
  logic                     kpr_pichk_src1_cnsm;
  logic                     kpr_pichk_src1_ismt;
  logic                     kpr_pichk_src1_last;
  logic [DATAW-1:0]         kpr_pichk_src1_data;
  logic                     kpr_pichk_dst_aval;
  logic                     kpr_pichk_dst_cnsm;
  logic                     kpr_pichk_dst_ismt;
  logic                     kpr_pichk_dst_last;
  logic [DATAW-1:0]         kpr_pichk_dst_data;
  logic                     kpr_pichk_err_aval;
  logic                     kpr_pichk_err_cnsm;
  pichk_stat_info_t kpr_pichk_err_info  ;

  logic                     kpr_cryp_src0_aval;
  logic                     kpr_cryp_src0_cnsm;
  logic                     kpr_cryp_src0_ismt;
  logic                     kpr_cryp_src0_last;
  logic [DATAW-1:0]         kpr_cryp_src0_data;
  logic                     kpr_cryp_src1_aval;
  logic                     kpr_cryp_src1_cnsm;
  logic                     kpr_cryp_src1_ismt;
  logic                     kpr_cryp_src1_last;
  logic [DATAW-1:0]         kpr_cryp_src1_data;
  logic                     kpr_cryp_dst_aval;
  logic                     kpr_cryp_dst_cnsm;
  logic                     kpr_cryp_dst_ismt;
  logic                     kpr_cryp_dst_last;
  logic [DATAW-1:0]         kpr_cryp_dst_data;

  logic                     kpr_obuf_src0_aval;
  logic                     kpr_obuf_src0_cnsm;
  logic                     kpr_obuf_src0_ismt;
  logic                     kpr_obuf_src0_last;
  logic [DATAW-1:0]         kpr_obuf_src0_data;
  logic                     kpr_obuf_src1_aval;
  logic                     kpr_obuf_src1_cnsm;
  logic                     kpr_obuf_src1_ismt;
  logic                     kpr_obuf_src1_last;
  logic                     kpr_obuf_src2_aval;
  logic                     kpr_obuf_src2_cnsm;
  logic                     kpr_obuf_src2_ismt;
  logic                     kpr_obuf_src2_last;
  logic [DATAW-1:0]         kpr_obuf_src2_data;
  logic [DATAW-1:0]         kpr_obuf_src1_data;
  logic                     kpr_obuf_dst_aval;
  logic                     kpr_obuf_dst_cnsm;
  logic                     kpr_obuf_dst_ismt;
  logic                     kpr_obuf_dst_last;
  logic [DATAW-1:0]         kpr_obuf_dst_data;

  logic                     kpr_obuf_arb_req;
  logic                     kpr_obuf_arb_ack;
  logic                     kpr_obuf_cfg_req;
  logic                     kpr_obuf_cfg_ack;
  kpr_obuf_cfg_t    kpr_obuf_cfg_data ;
  logic                     kpr_obuf_drv_vld;
  logic                     kpr_obuf_drv_rdy;
  logic                     kpr_obuf_drv_ismt;
  logic                     kpr_obuf_drv_last;
  logic [DATAW-1:0]         kpr_obuf_drv_data;
  logic                     kpr_obuf_load_vld;
  logic                     kpr_obuf_load_rdy;
  logic                     kpr_obuf_load_ismt;
  logic                     kpr_obuf_load_last;
  logic [DATAW-1:0]         kpr_obuf_load_data;
  logic                     kpr_obuf_seg_cnfmd;

  logic                     pichk_drv_last;
  logic                     pichk_load_last;
  logic                     cryp_drv_last;
  logic                     cryp_load_last;

  logic                     dst_push_en_d;
  logic                     dst_push_en_neg;
  logic                     dst_push_done_latch;
  logic [CID_W-1:0]         dst_push_dmacid;

  logic                     pierr_tseq_push_req;
  wbuf_tseq_head_t  obuf_tseq_actv_head   ;
  logic                     obuf_tseq_actv_req;
  logic [2:0]               obuf_tseq_actv_dst_cs;
  logic                     obuf_tseq_abor_raise;
  logic                     obuf_tseq_abor_req;
  clr_tseq_head_t   obuf_tseq_abor_part   ;
  logic [2:0]               obuf_tseq_abor_dst_cs;
  logic                     obuf_tseq_abor_full;
  logic                     obuf_tseq_push;
  logic                     obuf_tseq_push_nxt;
  logic                     obuf_tseq_full;
  logic [2:0]               obuf_tseq_dst_cs;
  logic [1:0]               obuf_tseq_src_sel;
  logic [1:0]               obuf_tseq_src_sel_nxt;
  logic                     obuf_tseq_wdup_raise;
  logic                     obuf_tseq_wdup_req;
  wdup_tseq_head_t  obuf_tseq_wdup_part   ;
  logic [2:0]               obuf_tseq_wdup_dst_cs;
  logic                     obuf_tseq_wdup_full;




  always_ff @(posedge clk or negedge rst_n) begin: FSM_CUR_BLK
    if(!rst_n) begin
      proc_cur_state      <= S_PROC_IDLE;
      actv_secu_tseq_rdy  <= 1'b0;
      actv_cryp_tseq_rdy  <= 1'b0;
      expr_ibuf_tseq_rdy  <= 1'b0;
      secu_info_fade      <= 1'b0;
      secu_info_dcd       <= 1'b0;
      cmpr_cryp_dmy       <= 1'b0;
      ibuf_info_dcd       <= 1'b0;
      ibuf_info_fade      <= 1'b0;
      kpr_job_raise       <= 1'b0;
      inatv_flow_fade     <= 1'b0;
    end else begin
      proc_cur_state      <= proc_nxt_state;
      actv_secu_tseq_rdy  <= actv_secu_tseq_rdy_nxt;
      actv_cryp_tseq_rdy  <= actv_cryp_tseq_rdy_nxt;
      expr_ibuf_tseq_rdy  <= expr_ibuf_tseq_rdy_nxt;
      secu_info_fade      <= secu_info_fade_nxt;
      secu_info_dcd       <= secu_info_dcd_nxt;
      cmpr_cryp_dmy       <= cmpr_cryp_dmy_nxt;
      ibuf_info_dcd       <= ibuf_info_dcd_nxt;
      ibuf_info_fade      <= ibuf_info_fade_nxt;
      kpr_job_raise       <= kpr_job_raise_nxt;
      inatv_flow_fade     <= inatv_flow_fade_nxt;
    end
  end

  always_comb begin: FSM_NXT_BLK
    proc_nxt_state          = proc_cur_state;
    actv_secu_tseq_rdy_nxt  = 1'b0;
    actv_cryp_tseq_rdy_nxt  = 1'b0;
    expr_ibuf_tseq_rdy_nxt  = 1'b0;
    secu_info_fade_nxt      = secu_info_fade;
    secu_info_dcd_nxt       = secu_info_dcd;
    cmpr_cryp_dmy_nxt       = cmpr_cryp_dmy;
    ibuf_info_dcd_nxt       = ibuf_info_dcd;
    ibuf_info_fade_nxt      = ibuf_info_fade;
    kpr_job_raise_nxt       = kpr_job_raise;
    inatv_flow_fade_nxt     = inatv_flow_fade;
    case(proc_cur_state)
      S_PROC_IDLE: begin
        if(~cur_secu_info_vlds[0] &expr_secu_tseq_vld
            &~(obuf_tseq_abor_req |obuf_tseq_wdup_req)
            &((~inatv_cryp_clring) |expr_secu_tseq_head.is_cmpr)) begin
          proc_nxt_state = S_PROC_PICHK_CFG;
          expr_ibuf_tseq_rdy_nxt = 1'b0;
        end else begin

          expr_ibuf_tseq_rdy_nxt = (~expr_ibuf_tseq_rdy &expr_ibuf_tseq_vld
                                        &expr_ibuf_tseq_iswdup &~obuf_tseq_wdup_req);
        end
        secu_info_fade_nxt = 1'b0;
        ibuf_info_fade_nxt = 1'b0;
        inatv_flow_fade_nxt = 1'b0;
      end
      S_PROC_PICHK_CFG: begin
        if( (&cur_secu_info_vlds[SECU_TNUM-2:0])
            &expr_secu_tseq_vld) begin
          proc_nxt_state = S_PROC_CRYP_CFG;
          cmpr_cryp_dmy_nxt = cmpr_cryp_skip_en;
          actv_secu_tseq_rdy_nxt = 1'b0;
          secu_info_dcd_nxt = 1'b1;
        end else begin
          actv_secu_tseq_rdy_nxt = ~cur_secu_info_set[SECU_TNUM-1];
        end
      end
      S_PROC_CRYP_CFG: begin
        if(cur_cryp_info_set |cmpr_cryp_skip_en) begin
          proc_nxt_state = S_PROC_IBUF_CFG;
          actv_cryp_tseq_rdy_nxt = 1'b0;
        end else begin
          actv_cryp_tseq_rdy_nxt = expr_cryp_tseq_vld &~actv_cryp_tseq_rdy;
          if(expr_cryp_tseq_vld &expr_cryp_tseq_isclr
              &expr_cryp_tseq_rdy
              &(expr_cryp_tseq_head.dmacid==cur_secu_dmacid))
            proc_nxt_state = S_PROC_IBUF_CFG;
          else
            proc_nxt_state = proc_cur_state;
        end
        cmpr_cryp_dmy_nxt = 1'b0;
        secu_info_dcd_nxt = 1'b0;
        ibuf_info_fade_nxt = 1'b0;
      end
      S_PROC_IBUF_CFG: begin
        if(~inatv_flow_ongo) begin
          if(cur_ibuf_info_set |cur_ibuf_info_vld) begin
            proc_nxt_state = S_PROC_BUF_RSV;
            kpr_job_raise_nxt = 1'b1;
            expr_ibuf_tseq_rdy_nxt = 1'b0;
            ibuf_info_dcd_nxt = 1'b1;
          end else begin
            expr_ibuf_tseq_rdy_nxt = expr_ibuf_tseq_vld &
                                      ~(expr_ibuf_tseq_rdy |cur_ibuf_info_vld

                                        |(expr_ibuf_tseq_iswdup &obuf_tseq_wdup_req) );
          end
        end else if(expr_ibuf_tseq_rdy &expr_ibuf_tseq_isclr) begin
          proc_nxt_state = S_PROC_IDLE;
          expr_ibuf_tseq_rdy_nxt = 1'b0;
          secu_info_fade_nxt = 1'b1;
          ibuf_info_fade_nxt = 1'b1;
          inatv_flow_fade_nxt = 1'b1;
        end else if(expr_ibuf_tseq_vld) begin
          if(inatv_ibuf_mismch) begin
            proc_nxt_state = S_PROC_IDLE;
            expr_ibuf_tseq_rdy_nxt = 1'b0;
            secu_info_fade_nxt = 1'b1;
            ibuf_info_fade_nxt = 1'b1;
            inatv_flow_fade_nxt = 1'b1;
          end else begin
            expr_ibuf_tseq_rdy_nxt = ~(expr_ibuf_tseq_rdy

                                      |(expr_ibuf_tseq_iswdup &obuf_tseq_wdup_req) );
            secu_info_fade_nxt = 1'b0;
            ibuf_info_fade_nxt = 1'b0;
            inatv_flow_fade_nxt = 1'b0;
          end
        end else begin
          expr_ibuf_tseq_rdy_nxt = 1'b0;
        end
      end
      S_PROC_BUF_RSV: begin
        if(   ~kpr_job_raise &src_pop_arb_ack
            & ~(kpr_obuf_job_push_r &kpr_obuf_job_full)
            & ~(kpr_pichk_job_push_r &kpr_pichk_job_full)
            & ~(kpr_cryp_job_push_r &kpr_cryp_job_full) ) begin
          proc_nxt_state = S_PROC_LOAD_DATA;
        end else begin
          proc_nxt_state = S_PROC_BUF_RSV;
        end
        kpr_job_raise_nxt = 1'b0;
        ibuf_info_dcd_nxt = 1'b0;
      end
      S_PROC_LOAD_DATA: begin
        if(src_got_done)
          proc_nxt_state = S_PROC_SECU_GO;
      end
      S_PROC_SECU_GO: begin
        if(dst_push_done) begin
          proc_nxt_state = cur_ibuf_head.last_lba? S_PROC_IDLE: S_PROC_CRYP_CFG;
          ibuf_info_fade_nxt = 1'b1;
          secu_info_fade_nxt = cur_ibuf_head.last_lba;
        end
      end
      default: proc_nxt_state = S_PROC_IDLE;
    endcase
  end

  assign cryp_info_fade      = ibuf_info_fade;
  assign expr_ibuf_tseq_head = expr_ibuf_tseq_data;
  assign expr_ibuf_tseq_wdup = expr_ibuf_tseq_data[WDUP_TSEQW-1:0];
  assign expr_cryp_tseq_head = expr_cryp_tseq_data;
  assign expr_secu_tseq_head = expr_secu_tseq_data;




  assign actv_secu_tseq_vld = expr_secu_tseq_vld;
  assign actv_cryp_tseq_vld = expr_cryp_tseq_vld &~expr_cryp_tseq_isclr;
  assign actv_ibuf_tseq_vld = expr_ibuf_tseq_vld &~expr_ibuf_tseq_inatv;
  assign expr_secu_tseq_rdy = (actv_secu_tseq_rdy);
  assign expr_cryp_tseq_rdy = (actv_cryp_tseq_rdy |inatv_cryp_tseq_rdy);

  assign cur_secu_info_set[0] = (~cur_secu_info_vlds[0]
              &(actv_secu_tseq_vld &actv_secu_tseq_rdy)
              &(expr_secu_tseq_data[CID_W+:4]==`D_NVMC_DMA_COMNT_HEAD) );
  assign cur_secu_info_set[1] = (~cur_secu_info_vlds[1]
              &(actv_secu_tseq_vld &actv_secu_tseq_rdy)
              &(expr_secu_tseq_data[CID_W+:4]==`D_NVMC_DMA_SECUT_SLBA) );
  assign cur_secu_info_set[2] = (~cur_secu_info_vlds[2]
              &(actv_secu_tseq_vld &actv_secu_tseq_rdy)
              &(expr_secu_tseq_data[CID_W+:4]==`D_NVMC_DMA_SECUT_E2EC) );
  assign cur_secu_info_set[3] = (~cur_secu_info_vlds[3]
              &(actv_secu_tseq_vld &actv_secu_tseq_rdy)
              &(expr_secu_tseq_data[CID_W+:4]==`D_NVMC_DMA_SECUT_LBSTM) );
  assign cur_secu_info_set[4] = (~cur_secu_info_vlds[4]
              &(actv_secu_tseq_vld &actv_secu_tseq_rdy)
              &(expr_secu_tseq_data[CID_W+:4]==`D_NVMC_DMA_SECUT_LBT) );
  assign cur_secu_info_set[5] = (~cur_secu_info_vlds[5]
              &(actv_secu_tseq_vld &actv_secu_tseq_rdy)
              &(expr_secu_tseq_data[CID_W+:4]==`D_NVMC_DMA_SECUT_ELBT) );
  assign cur_secu_info_set[6] = (~cur_secu_info_vlds[6]
              &(actv_secu_tseq_vld &actv_secu_tseq_rdy)
              &(expr_secu_tseq_data[CID_W+:4]==`D_NVMC_DMA_SECUT_ELBAT) );

  assign cur_cryp_info_set    = ~cur_cryp_info_vld
              &(actv_cryp_tseq_vld &actv_cryp_tseq_rdy)
              &(expr_cryp_tseq_head[CID_W-1:0]==cur_secu_dmacid);

  assign cur_ibuf_info_set = (~cur_ibuf_info_vld
              &(actv_ibuf_tseq_vld &expr_ibuf_tseq_rdy)
              &(expr_ibuf_tseq_data[CID_W+3:0]==
                  {`D_NVMC_DMA_COMNT_HEAD,cur_secu_dmacid}) );

  assign cur_secu_dmacid = cur_secu_head.dmacid;
  assign cur_ibuf_dmacid = cur_ibuf_head.dmacid;
  assign cur_ongo_dmacid = cur_ibuf_head.dmacid;

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      cur_secu_head <= {SECU_TSEQW{1'b0}};
    else if(cur_secu_info_set[0])
      cur_secu_head <= expr_secu_tseq_data;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      cur_secu_slba <= {SECU_TSEQW{1'b0}};
    else if(cur_secu_info_set[1])
      cur_secu_slba <= expr_secu_tseq_data;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      cur_secu_e2ec <= {SECU_TSEQW{1'b0}};
    else if(cur_secu_info_set[2])
      cur_secu_e2ec <= expr_secu_tseq_data;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      cur_secu_lbstm <= {SECU_TSEQW{1'b0}};
    else if(cur_secu_info_set[3])
      cur_secu_lbstm <= expr_secu_tseq_data;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      cur_secu_lbt <= {SECU_TSEQW{1'b0}};
    else if(cur_secu_info_set[4])
      cur_secu_lbt <= expr_secu_tseq_data;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      cur_secu_elbt <= {SECU_TSEQW{1'b0}};
    else if(cur_secu_info_set[5])
      cur_secu_elbt <= expr_secu_tseq_data;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      cur_secu_elbat <= {SECU_TSEQW{1'b0}};
    else if(cur_secu_info_set[6])
      cur_secu_elbat <= expr_secu_tseq_data;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      cur_cryp_head <= {CRYP_TSEQW{1'b0}};
    else if(cmpr_cryp_dmy)
      cur_cryp_head <= {CRYP_TSEQW{1'b0}};
    else if(cur_cryp_info_set )
      cur_cryp_head <= expr_cryp_tseq_head;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      cur_ibuf_head <= {IBUF_TSEQW{1'b0}};
    else if(cur_ibuf_info_set)
      cur_ibuf_head <= expr_ibuf_tseq_data;
  end




  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      cur_secu_info_vlds[0] <= 1'b0;
    else if(secu_info_fade)
      cur_secu_info_vlds[0] <= 1'b0;
    else if(cur_secu_info_set[0])
      cur_secu_info_vlds[0] <= 1'b1;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      cur_secu_info_vlds[1] <= 1'b0;
    else if(secu_info_fade)
      cur_secu_info_vlds[1] <= 1'b0;
    else if(cur_secu_info_set[1])
      cur_secu_info_vlds[1] <= 1'b1;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      cur_secu_info_vlds[2] <= 1'b0;
    else if(secu_info_fade)
      cur_secu_info_vlds[2] <= 1'b0;
    else if(cur_secu_info_set[2])
      cur_secu_info_vlds[2] <= 1'b1;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      cur_secu_info_vlds[3] <= 1'b0;
    else if(secu_info_fade)
      cur_secu_info_vlds[3] <= 1'b0;
    else if(cur_secu_info_set[3])
      cur_secu_info_vlds[3] <= 1'b1;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      cur_secu_info_vlds[4] <= 1'b0;
    else if(secu_info_fade)
      cur_secu_info_vlds[4] <= 1'b0;
    else if(cur_secu_info_set[4])
      cur_secu_info_vlds[4] <= 1'b1;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      cur_secu_info_vlds[5] <= 1'b0;
    else if(secu_info_fade)
      cur_secu_info_vlds[5] <= 1'b0;
    else if(cur_secu_info_set[5])
      cur_secu_info_vlds[5] <= 1'b1;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      cur_secu_info_vlds[6] <= 1'b0;
    else if(secu_info_fade)
      cur_secu_info_vlds[6] <= 1'b0;
    else if(cur_secu_info_set[6])
      cur_secu_info_vlds[6] <= 1'b1;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      cur_cryp_info_vld     <= 1'b0;
    else if(cryp_info_fade)
      cur_cryp_info_vld     <= 1'b0;
    else if(cur_cryp_info_set |cmpr_cryp_dmy)
      cur_cryp_info_vld     <= 1'b1;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      cur_ibuf_info_vld <= 1'b0;
    else if(ibuf_info_fade)
      cur_ibuf_info_vld <= 1'b0;
    else if(cur_ibuf_info_set)
      cur_ibuf_info_vld <= 1'b1;
  end




  assign cur_ibuf_lba_max_ptr = {1'b0,cur_ibuf_lba_bytes[ADDR_LSB+:(SEG_DDEP_LOG2+1)]}
                          +{1'b0,{SEG_DDEP_LOG2{1'b0}},(|cur_ibuf_lba_bytes[ADDR_LSB-1:0])};
  assign cur_ibuf_elba_bytes = {1'b0,cur_ibuf_lba_bytes} +{6'h0,cur_ibuf_meta_bytes};
  assign cur_pichk_turn_on   = (|cur_secu_head.pi_type);
  assign cur_cryp_turn_on    = (|cur_cryp_head.ctrl.cryp_type);

  always_comb begin
    if(~cur_ibuf_head.md_true)
      cur_ibuf_lba_bytes = cur_ibuf_head.udata_size;
    else
      case(cur_ibuf_head.lbas_log2)
        3'h0: cur_ibuf_lba_bytes = (13'd1<<0) *13'd512;
        3'h1: cur_ibuf_lba_bytes = (13'd1<<1) *13'd512;
        3'h2: cur_ibuf_lba_bytes = (13'd1<<2) *13'd512;
        3'h3: cur_ibuf_lba_bytes = (13'd1<<3) *13'd512;
        default:
              cur_ibuf_lba_bytes = (13'd1<<0) *13'd512;
      endcase
  end

  always_comb begin
    if(~cur_ibuf_head.md_true)
      cur_ibuf_meta_bytes = 8'h0;
    else
      case(cur_ibuf_head.md_size)
        3'h0: cur_ibuf_meta_bytes = (8'd1<<0) *8'd8;
        3'h1: cur_ibuf_meta_bytes = (8'd1<<1) *8'd8;
        3'h2: cur_ibuf_meta_bytes = (8'd1<<2) *8'd8;
        3'h3: cur_ibuf_meta_bytes = (8'd1<<3) *8'd8;
        3'h4: cur_ibuf_meta_bytes = (8'd1<<4) *8'd8;
        default:
              cur_ibuf_meta_bytes = (8'd1<<0) *8'd8;
      endcase
  end







  assign inatv_flow_set = (inatv_flow_set0 |inatv_flow_set1);
  assign inatv_flow_set0  = (expr_ibuf_tseq_vld &expr_ibuf_tseq_rdy_nxt &~expr_ibuf_tseq_iswdup
                              &(expr_ibuf_tseq_inatv
                                |expr_ibuf_tseq_isclr
                                |expr_ibuf_tseq_head.is_obit)
                              &(~inatv_flow_ongo |inatv_flow_fade) &~obuf_tseq_abor_req);
  assign inatv_flow_set1  = ~inatv_cryp_clring
                &(expr_cryp_tseq_vld &expr_cryp_tseq_rdy &expr_cryp_tseq_isclr)
                &(expr_cryp_tseq_head.dmacid==cur_secu_dmacid);
  assign inatv_cryp_mismch = (|(expr_cryp_tseq_data[CID_W-1:0]^inatv_flow_dmacid));
  assign inatv_ibuf_mismch = (|(expr_ibuf_tseq_data[CID_W-1:0]^inatv_flow_dmacid)) &~expr_ibuf_tseq_iswdup;

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      inatv_flow_set_d <= 1'b0;
    else
      inatv_flow_set_d <= inatv_flow_set;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      inatv_flow_ongo <= 1'b0;
    else if(inatv_flow_set)
      inatv_flow_ongo <= 1'b1;
    else if(inatv_flow_fade)
      inatv_flow_ongo <= 1'b0;
  end

  assign inatv_flow_dmacid_nxt = inatv_flow_set1? expr_cryp_tseq_head.dmacid:
                                    expr_ibuf_tseq_head.dmacid;
  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      inatv_flow_dmacid <= {CID_W{1'b0}};
    else if(inatv_flow_set)
      inatv_flow_dmacid <= inatv_flow_dmacid_nxt;
  end


  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      inatv_cryp_clring <= 1'b0;
    else if(inatv_flow_set0 &~cmpr_cryp_skip_en)
      inatv_cryp_clring <= 1'b1;
    else if(expr_cryp_tseq_vld &(
                inatv_cryp_mismch
              |(expr_cryp_tseq_rdy &expr_cryp_tseq_isclr)
              |(expr_cryp_tseq_rdy &expr_cryp_tseq_head.last_lba)
          ))
      inatv_cryp_clring <= 1'b0;
    else if(cur_secu_info_set[0] &expr_secu_tseq_head.is_cmpr)
      inatv_cryp_clring <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      inatv_cryp_gmover <= 1'b0;
    else if(expr_cryp_tseq_vld &(inatv_cryp_mismch
            |(expr_cryp_tseq_rdy &expr_cryp_tseq_isclr)))
      inatv_cryp_gmover <= 1'b1;
    else if(secu_info_fade)
      inatv_cryp_gmover <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      inatv_cryp_tseq_rdy <= 1'b0;
    else
      inatv_cryp_tseq_rdy <= (~inatv_cryp_tseq_rdy &inatv_cryp_clring
                              &expr_cryp_tseq_vld &~inatv_cryp_mismch);
  end






  assign kpr_obuf_job_push   = kpr_obuf_job_push_r  &~kpr_obuf_job_full;
  assign kpr_pichk_job_push  = kpr_pichk_job_push_r &~kpr_pichk_job_full;
  assign kpr_cryp_job_push   = kpr_cryp_job_push_r  &~kpr_cryp_job_full;
  assign kpr_obuf_job_flush  = 1'b0;
  assign kpr_pichk_job_flush = 1'b0;
  assign kpr_cryp_job_flush  = 1'b0;

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      kpr_obuf_job_push_r <= 1'b0;
    else if(kpr_job_raise)
      kpr_obuf_job_push_r <= 1'b1;
    else if(kpr_obuf_job_push)
      kpr_obuf_job_push_r <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      kpr_obuf_job_ecfg <= {KPR_OBUF_CFGW{1'b0}};
    else if(kpr_job_raise) begin
      kpr_obuf_job_ecfg.is_cmpr   <= cur_secu_head.is_cmpr;
      kpr_obuf_job_ecfg.is_copy   <= cur_secu_head.is_copy;
      kpr_obuf_job_ecfg.md_true   <= ((cur_ibuf_head.md_true &~cur_pichk_strip)
                                      |cur_pichk_insert);
      kpr_obuf_job_ecfg.md_size   <= cur_ibuf_head.md_size;
      kpr_obuf_job_ecfg.last_lba  <= cur_ibuf_head.last_lba;
      kpr_obuf_job_ecfg.lbas_log2 <= cur_ibuf_head.lbas_log2;
      kpr_obuf_job_ecfg.seqt      <= `D_NVMC_DMA_COMNT_HEAD;
      kpr_obuf_job_ecfg.dmacid    <= cur_ibuf_head.dmacid;
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      kpr_pichk_job_push_r <= 1'b0;
    else if(kpr_job_raise)
      kpr_pichk_job_push_r <= cur_pichk_turn_on;
    else if(kpr_pichk_job_push)
      kpr_pichk_job_push_r <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      kpr_pichk_job_ecfg <= {PICHK_CFGW{1'b0}};
    else if(kpr_job_raise) begin
      kpr_pichk_job_ecfg.mis_slba_ilbrt   <= cur_secu_head.mis_slba_ilbrt;
      kpr_pichk_job_ecfg.lba_ofst         <= cur_ibuf_head.lba_ofst;
      kpr_pichk_job_ecfg.lbstm            <= {cur_secu_lbstm.pi_dw17,cur_secu_lbstm.pi_dw16};
      kpr_pichk_job_ecfg.sts              <= cur_secu_e2ec.pi_dw13.sts;
      kpr_pichk_job_ecfg.lbt              <= cur_pichk_cp_read?
                                              { cur_secu_elbat.pi_dw22.copy_elbt_2,
                                                cur_secu_elbt.pi_dw21,
                                                cur_secu_elbt.pi_dw20 }:
                                              { cur_secu_elbat.pi_dw22.lbt_2,
                                                cur_secu_lbt.pi_dw19,
                                                cur_secu_lbt.pi_dw18 };
      kpr_pichk_job_ecfg.lbatm            <= cur_pichk_cp_read?
                                                cur_secu_e2ec.copy_elbatm:
                                                cur_secu_elbat.pi_dw23.lbatm;
      kpr_pichk_job_ecfg.lbat             <= cur_pichk_cp_read?
                                                cur_secu_e2ec.pi_dw13.copy_elbat:
                                                cur_secu_elbat.pi_dw23.lbat;
      kpr_pichk_job_ecfg.stc              <= cur_pichk_cp_write? 1'b0:
                                                cur_secu_e2ec.pi_dw13.stc;
      kpr_pichk_job_ecfg.grdchk           <= cur_pichk_cp_write? 1'b0:
                                                cur_secu_e2ec.pi_dw13.prinfo[2];
      kpr_pichk_job_ecfg.atchk            <= cur_pichk_cp_write? 1'b0:
                                                cur_secu_e2ec.pi_dw13.prinfo[1];
      kpr_pichk_job_ecfg.rtchk            <= cur_pichk_cp_write? 1'b0:
                                                cur_secu_e2ec.pi_dw13.prinfo[0];
      kpr_pichk_job_ecfg.md_size_pichk    <= (cur_ibuf_head.md_true |cur_pichk_insert)? (
                                                (cur_ibuf_head.md_size==3'h0)? 3'h1:
                                                (cur_ibuf_head.md_size==3'h1)? 3'h2:
                                                (cur_ibuf_head.md_size==3'h3)? 3'h3:
                                                3'h1 ): 3'h0;
      kpr_pichk_job_ecfg.lba_size_pichk   <= (~|cur_ibuf_head.lbas_log2);
      kpr_pichk_job_ecfg.pract            <= cur_pichk_cp_write?
                                                cur_secu_e2ec.pi_dw13.copyw_pract:
                                                cur_secu_e2ec.pi_dw13.prinfo[3];
      kpr_pichk_job_ecfg.e2e_prot_fmt     <= cur_secu_head.pi_fmt;
      kpr_pichk_job_ecfg.e2e_prot_type    <= cur_secu_head.pi_type;
      kpr_pichk_job_ecfg.e2e_prot_loc     <= cur_secu_head.pi_loc;
      kpr_pichk_job_ecfg.is_nvmrd_n       <= ~CRYP_DECODE[0];
      kpr_pichk_job_ecfg.pi_en            <= (|cur_secu_head.pi_type)
                                              &(cur_ibuf_head.md_true
                                                |cur_pichk_insert |cur_pichk_strip);
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      kpr_cryp_job_push_r <= 1'b0;
    else if(kpr_job_raise)
      kpr_cryp_job_push_r <= cur_cryp_turn_on;
    else if(kpr_cryp_job_push)
      kpr_cryp_job_push_r <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      kpr_cryp_job_ecfg <= {CRYP_CFGW{1'b0}};
    else if(kpr_job_raise) begin
      kpr_cryp_job_ecfg.rsv_a17     <= 17'h0;
      kpr_cryp_job_ecfg.hw_tw_expn  <= 1'b0;
      kpr_cryp_job_ecfg.t1_mem_id   <= 3'h0;
      kpr_cryp_job_ecfg.is_dec      <= CRYP_DECODE[0];
      kpr_cryp_job_ecfg.algo_sel    <= cur_cryp_head.ctrl.cryp_sm4;
      kpr_cryp_job_ecfg.key_expn    <= 1'b0;
      kpr_cryp_job_ecfg.cryp_mode   <= (&cur_cryp_head.ctrl.cryp_mode)? 2'h0:
                                        cur_cryp_head.ctrl.cryp_mode;
      kpr_cryp_job_ecfg.cryp_type   <= cur_cryp_head.ctrl.cryp_type;
      kpr_cryp_job_ecfg.key_sel     <= cur_cryp_head.ctrl.cryp_key[3:0];
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
      kpr_cryp_tw_lba    <= 64'h0;
      kpr_cryp_tw_mem_id <= 3'h0;
      kpr_cryp_tw_algo   <= 1'b0;
      kpr_cryp_tw_key_id <= 4'h0;
      kpr_cryp_tw_en     <= 1'b0;
    end
    else if(kpr_job_raise) begin
      kpr_cryp_tw_lba    <= cur_secu_slba.slba + cur_cryp_head.lba_ofst;
      kpr_cryp_tw_mem_id <= 3'h0;
      kpr_cryp_tw_algo   <= cur_cryp_head.ctrl.cryp_sm4;
      kpr_cryp_tw_key_id <= cur_cryp_head.ctrl.cryp_key[3:0];
      kpr_cryp_tw_en     <= cur_cryp_turn_on &
                            (cur_cryp_head.ctrl.cryp_mode == 2'b10);
    end
  end

generate if(CRYP_DECODE[0]) begin: WHEN_CRYP_THEN_PICHK

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      kpr_obuf_job_dsel <= 2'h0;
    else if(kpr_job_raise)
      kpr_obuf_job_dsel <=
          (cur_cryp_turn_on &~cur_pichk_turn_on)? 2'h2:
            cur_pichk_turn_on? 2'h1: 2'h0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      kpr_pichk_job_dsel <= 2'h0;
    else if(kpr_job_raise)
      kpr_pichk_job_dsel <= cur_cryp_turn_on? 2'h1: 2'h0;
  end

  assign kpr_cryp_job_dsel = 2'h0;
  assign cur_pichk_insert  = 1'b0;
  assign cur_pichk_strip  = cur_secu_head.pract_ms_chg
                              &(cur_secu_e2ec.pi_dw13.prinfo[3]);
  assign cmpr_cryp_skip_en  = 1'b0;
  assign cur_pichk_cp_read  = cur_secu_head.is_copy;
  assign cur_pichk_cp_write = 1'b0;
  assign obuf_tseq_lbasz   = cur_pichk_strip?
                                cur_ibuf_lba_bytes:
                                cur_ibuf_head.udata_size;

end else begin: WHEN_PICHK_THEN_CRYP

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      kpr_obuf_job_dsel <= 2'h0;
    else if(kpr_job_raise)
      kpr_obuf_job_dsel <=
          (cur_pichk_turn_on &~cur_cryp_turn_on)? 2'h1:
            cur_cryp_turn_on? 2'h2: 2'h0;
  end

  assign kpr_pichk_job_dsel = 2'h0;

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      kpr_cryp_job_dsel <= 2'h0;
    else if(kpr_job_raise)
      kpr_cryp_job_dsel <= cur_pichk_turn_on? 2'h1: 2'h0;
  end

  assign cur_pichk_insert = cur_secu_head.pract_ms_chg
                  &( (~cur_secu_head.is_copy &cur_secu_e2ec.pi_dw13.prinfo[3])
                    |( cur_secu_head.is_copy &cur_secu_e2ec.pi_dw13.copyw_pract) );
  assign cur_pichk_strip    = 1'b0;
  assign cmpr_cryp_skip_en  = cur_secu_head.is_cmpr;
  assign cur_pichk_cp_read  = 1'b0;
  assign cur_pichk_cp_write = cur_secu_head.is_copy;
  assign obuf_tseq_lbasz   = (cur_pichk_insert |cur_ibuf_head.md_dix)?
                                cur_ibuf_elba_bytes[12:0]:
                                cur_ibuf_head.udata_size;

end
endgenerate

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      kpr_job_push_done[0] <= 1'b0;
    else if(kpr_job_raise |(kpr_obuf_job_push_r &~kpr_job_push_done[0]))
      kpr_job_push_done[0] <= ~kpr_obuf_job_full;
    else if(&kpr_job_push_done)
      kpr_job_push_done[0] <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      kpr_job_push_done[1] <= 1'b0;
    else if(kpr_job_raise |(kpr_pichk_job_push_r &~kpr_job_push_done[1]))
      kpr_job_push_done[1] <= ~(cur_pichk_turn_on &kpr_pichk_job_full);
    else if(&kpr_job_push_done)
      kpr_job_push_done[1] <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      kpr_job_push_done[2] <= 1'b0;
    else if(kpr_job_raise |(kpr_cryp_job_push_r &~kpr_job_push_done[2]))
      kpr_job_push_done[2] <= ~(cur_cryp_turn_on &kpr_cryp_job_full);
    else if(&kpr_job_push_done)
      kpr_job_push_done[2] <= 1'b0;
  end


  assign dst_seg_aval_cnsm  = kpr_obuf_arb_req &~kpr_obuf_seg_cnfmd;
  assign kpr_obuf_arb_ack   = (dst_seg_aval_ok |kpr_obuf_seg_cnfmd);
  assign kpr_obuf_cfg_ack   = (kpr_obuf_cfg_req &kpr_obuf_seg_cnfmd &~obuf_tseq_full);
  assign kpr_obuf_load_vld  = kpr_obuf_drv_vld;
  assign kpr_obuf_load_ismt = 1'b0;
  assign kpr_obuf_load_last = 1'b0;
  assign kpr_obuf_load_data = {DATAW{1'b0}};

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      kpr_obuf_seg_cnfmd <= 1'b0;
    else if(~kpr_obuf_arb_req)
      kpr_obuf_seg_cnfmd <= 1'b0;
    else if(kpr_obuf_arb_req &dst_seg_aval_ok)
      kpr_obuf_seg_cnfmd <= 1'b1;
  end








  assign src_pop_stage       = (proc_cur_state==S_PROC_LOAD_DATA);
  assign src_pop_lba_start   = (&kpr_job_push_done);
  assign src_pop_permit      = src_pop_arb_ack_d &(~seg_rdatas_vlds[0] |src_got_cnsm);
  assign src_pop_en          = src_pop_permit &(src_pop_lba_ongo |src_pop_meta_ongo);
  assign src_pop_lba_en      = (src_pop_permit &src_pop_lba_ongo);
  assign src_pop_meta_en     = (src_pop_permit &src_pop_meta_ongo);
  assign src_pop_ptr_a1      = src_pop_ptr +1'b1;
  assign src_pop_lba_al_done = (src_pop_ptr_a1 == cur_ibuf_lba_max_ptr[SEG_DDEP_LOG2:0]) &src_pop_lba_ongo;
  assign src_pop_lba_done    = src_pop_lba_al_done &src_pop_lba_en;
  assign src_pop_ptr_nxt  = src_pop_lba_done?
                    (cur_ibuf_head.md_true?
                        (cur_ibuf_head.md_dix?
                          {1'b0,cur_ibuf_head.meta_ofst[(ADDR_LSB-3)+:SEG_DDEP_LOG2]}:
                          (src_pop_ptr +1'b1) ):
                        {(SEG_DDEP_LOG2+1){1'b0}}):
                    ((cur_ibuf_head.md_true &src_pop_meta_done)?
                        {(SEG_DDEP_LOG2+1){1'b0}}:
                        src_pop_ptr +1'b1);
  assign src_pop_meta_start   = ~src_pop_meta_ongo &cur_ibuf_head.md_true &src_pop_lba_done;
  assign src_pop_meta_al_done = (src_pop_meta_remn[7:0] <= {{(8-ADDR_LSB-1){1'b0}},src_pop_datln_size}) &src_pop_meta_ongo;
  assign src_pop_meta_done    = src_pop_meta_al_done &src_pop_meta_en;
  assign cur_ibuf_1stcyc_ms =
        ({1'b0,DBN[ADDR_LSB:0]} -{2'b0,cur_ibuf_head.meta_ofst[ADDR_LSB-3-1:0],3'b0});


  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      src_pop_arb_req <= 1'b0;
    else if(ibuf_info_dcd)
      src_pop_arb_req <= 1'b1;
    else if(src_seg_rls_en)
      src_pop_arb_req <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      src_pop_arb_ack_d <= 1'b0;
    else if(src_pop_arb_req)
      src_pop_arb_ack_d <= src_pop_arb_ack;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      src_pop_arb_sel <= 1'b0;
    else if(expr_secu_tseq_vld &expr_secu_tseq_rdy
            &(expr_secu_tseq_head.seqt==`D_NVMC_DMA_COMNT_HEAD))
      src_pop_arb_sel <= expr_secu_tseq_head.is_copy;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      src_pop_ptr <= {(SEG_DDEP_LOG2+1){1'b0}};
    else if(ibuf_info_dcd)
      src_pop_ptr <= {(SEG_DDEP_LOG2+1){1'b0}};
    else if(src_pop_en)
      src_pop_ptr <= src_pop_ptr_nxt;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      src_pop_seg <= {ISEG_NUM_LOG2{1'b0}};
    else if(ibuf_info_dcd)
      src_pop_seg <= cur_ibuf_head.udata_seg[ISEG_NUM_LOG2-1:0];
    else if(src_pop_meta_start)
      src_pop_seg <= cur_ibuf_head.meta_seg[ISEG_NUM_LOG2-1:0];
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      src_pop_lba_ongo <= 1'b0;
    else if(src_pop_lba_start)
      src_pop_lba_ongo <= 1'b1;
    else if(src_pop_lba_done)
      src_pop_lba_ongo <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      src_pop_meta_ongo <= 1'b0;
    else if(src_pop_meta_start)
      src_pop_meta_ongo <= 1'b1;
    else if(src_pop_meta_done)
      src_pop_meta_ongo <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      src_pop_meta_start_d <= 1'b0;
    else
      src_pop_meta_start_d <= src_pop_meta_start;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      src_pop_meta_remn <= 9'h0;
    else if(ibuf_info_dcd)
      src_pop_meta_remn <= {1'b0,cur_ibuf_meta_bytes};
    else if(src_pop_meta_en)
      src_pop_meta_remn <= ({1'b0,src_pop_meta_remn[7:0]}
                            -{1'b0,{(8-ADDR_LSB-1){1'b0}},src_pop_datln_size});
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      src_pop_datln_size <= {(ADDR_LSB+1){1'b0}};
    else if(src_pop_meta_start)
      src_pop_datln_size <=
          (cur_ibuf_1stcyc_ms[ADDR_LSB:0] < cur_ibuf_meta_bytes[ADDR_LSB:0])?
            cur_ibuf_1stcyc_ms[ADDR_LSB:0]: cur_ibuf_meta_bytes[ADDR_LSB:0];
    else if(src_pop_lba_en)
      src_pop_datln_size <= DBN[ADDR_LSB:0];
    else if(src_pop_meta_en)
      src_pop_datln_size <= (src_pop_meta_remn[7:0] <DBN[7:0])?
                                src_pop_meta_remn[ADDR_LSB:0]: DBN[ADDR_LSB:0];
  end
  `ifdef D_NVMC_DMA_SVA
  ast_size_algn_8byte: assert property ( @(posedge clk)
    (src_pop_datln_size[2:0]==0)
  );
  `endif




  assign src_pop_datln_usize         = src_pop_datln_size[ADDR_LSB:3] -1'b1;
  assign src_pop_otsd_rcd.dixmt_last = cur_ibuf_head.meta_last;
  assign src_pop_otsd_rcd.md_true    = cur_ibuf_head.md_true;
  assign src_pop_otsd_rcd.dixmt_en   = cur_ibuf_head.md_dix;
  assign src_pop_otsd_rcd.meta_end  = src_pop_meta_en &(src_pop_meta_al_done
                                    |(~cur_ibuf_head.md_true &src_pop_lba_al_done));
  assign src_pop_otsd_rcd.lba_end  = src_pop_lba_al_done;
  assign src_pop_otsd_rcd.meta_stg = src_pop_meta_en;
  assign src_pop_otsd_rcd.ofst      = src_pop_meta_start_d?
                                        cur_ibuf_head.meta_ofst[ADDR_LSB-3-1:0]:
                                        {(ADDR_LSB-3){1'b0}};
  assign src_pop_otsd_rcd.size = src_pop_datln_usize[ADDR_LSB-3-1:0];
  assign src_otsd_rcd_ptr      = (src_pop_dvld &|src_pop_otsd_cnt)? (src_pop_otsd_cnt-1'b1): src_pop_otsd_cnt;
  assign src_otsd_rcd_vld      = |src_pop_otsd_cnt;
  `ifdef D_NVMC_DMA_SVA
  ast_fullwidth_ofst0: assert property ( @(posedge)
    (src_pop_en &&(src_pop_otsd_rcd.size==0)) |-> (src_pop_otsd_rcd.ofst==0)
  );
  `endif

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      src_pop_otsd_cnt <= 3'h0;
    else if(src_pop_en &src_pop_dvld)
      src_pop_otsd_cnt <= src_pop_otsd_cnt;
    else if(src_pop_en)
      src_pop_otsd_cnt <= src_pop_otsd_cnt +1'b1;
    else if(src_pop_dvld)
      src_pop_otsd_cnt <= src_pop_otsd_cnt -1'b1;
  end
  `ifdef D_NVMC_DMA_SVA
  ast_otsd_not_3: assert property ( @(posedge clk)
    src_pop_otsd_cnt != 3
  );
  `endif

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      src_otsd_rcd_va[0] <= {SRC_OTSD_W{1'b0}};
    else if((src_otsd_rcd_ptr==3'h0) &src_pop_en) begin
      src_otsd_rcd_va[0] <= src_pop_otsd_rcd;
    end else if(src_pop_dvld) begin
      src_otsd_rcd_va[0] <= src_otsd_rcd_va[1];
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      src_otsd_rcd_va[1] <= {SRC_OTSD_W{1'b0}};
    else if((src_otsd_rcd_ptr==3'h1) &src_pop_en) begin
      src_otsd_rcd_va[1] <= src_pop_otsd_rcd;
    end else if(src_pop_dvld) begin
      src_otsd_rcd_va[1] <= src_otsd_rcd_va[2];
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      src_otsd_rcd_va[2] <= {SRC_OTSD_W{1'b0}};
    else if((src_otsd_rcd_ptr==3'h2) &src_pop_en) begin
      src_otsd_rcd_va[2] <= src_pop_otsd_rcd;
    end else if(src_pop_dvld) begin
      src_otsd_rcd_va[2] <= src_otsd_rcd_va[3];
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      src_otsd_rcd_va[3] <= {SRC_OTSD_W{1'b0}};
    else if((src_otsd_rcd_ptr==3'h3) &src_pop_en) begin
      src_otsd_rcd_va[3] <= src_pop_otsd_rcd;
    end else if(src_pop_dvld) begin
      src_otsd_rcd_va[3] <= {SRC_OTSD_W{1'b0}};
    end
  end








  assign seg_rdatas_updt[0] = (src_pop_dvld |seg_rdatas_vlds[1]) & (~seg_rdatas_vlds[0] |seg_rdatas_fade[0]);
  assign seg_rdatas_updt[1] = src_pop_dvld &~(~seg_rdatas_vlds[0] |seg_rdatas_fade[0]);
  assign seg_rdatas_fade[0] = (seg_rdatas_vlds[0] &src_got_cnsm);
  assign seg_rdatas_fade[1] = seg_rdatas_fade[0];

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      seg_rdatas_arr[0] <= {SEG_RDT_W{1'b0}};
    else if(seg_rdatas_updt[0]) begin
      `ifdef D_NVMC_DMA_VZ_PARITY
      seg_rdatas_arr[0] <= seg_rdatas_vlds[1]? seg_rdatas_arr[1]:
                              {src_otsd_rcd_va[0],src_pop_parity,src_pop_data};
      `else
      seg_rdatas_arr[0] <= seg_rdatas_vlds[1]? seg_rdatas_arr[1]:
                              {src_otsd_rcd_va[0],src_pop_data};
      `endif
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      seg_rdatas_arr[1] <= {SEG_RDT_W{1'b0}};
    else if(seg_rdatas_updt[1]) begin
      `ifdef D_NVMC_DMA_VZ_PARITY
      seg_rdatas_arr[1] <= {src_otsd_rcd_va[0],src_pop_parity,src_pop_data};
      `else
      seg_rdatas_arr[1] <= {src_otsd_rcd_va[0],src_pop_data};
      `endif
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      seg_rdatas_vlds[0] <= 1'b0;
    else if(seg_rdatas_updt[0])
      seg_rdatas_vlds[0] <= 1'b1;
    else if(seg_rdatas_fade[0])
      seg_rdatas_vlds[0] <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      seg_rdatas_vlds[1] <= 1'b0;
    else if(seg_rdatas_updt[1])
      seg_rdatas_vlds[1] <= 1'b1;
    else if(seg_rdatas_fade[1])
      seg_rdatas_vlds[1] <= 1'b0;
  end


generate if(DATAW[9:0]==10'd512) begin: WHEN_D512

  always_comb begin
    case(seg_rdatas_arr[0].sdbd.ofst)
      3'd0: seg_rdatas_algn = seg_rdatas_arr[0].tdata;
      3'd1: seg_rdatas_algn = {{(1 *64){1'b0}},seg_rdatas_arr[0].tdata[DATAW-1:(1 *64)]};
      3'd2: seg_rdatas_algn = {{(2 *64){1'b0}},seg_rdatas_arr[0].tdata[DATAW-1:(2 *64)]};
      3'd3: seg_rdatas_algn = {{(3 *64){1'b0}},seg_rdatas_arr[0].tdata[DATAW-1:(3 *64)]};
      3'd4: seg_rdatas_algn = {{(4 *64){1'b0}},seg_rdatas_arr[0].tdata[DATAW-1:(4 *64)]};
      3'd5: seg_rdatas_algn = {{(5 *64){1'b0}},seg_rdatas_arr[0].tdata[DATAW-1:(5 *64)]};
      3'd6: seg_rdatas_algn = {{(6 *64){1'b0}},seg_rdatas_arr[0].tdata[DATAW-1:(6 *64)]};
      3'd7: seg_rdatas_algn = {{(7 *64){1'b0}},seg_rdatas_arr[0].tdata[DATAW-1:(7 *64)]};
      default:
            seg_rdatas_algn = seg_rdatas_arr[0].tdata;
    endcase
  end
end else begin: WHEN_D256

  always_comb begin
    case(seg_rdatas_arr[0].sdbd.ofst)
      2'd0: seg_rdatas_algn = seg_rdatas_arr[0].tdata;
      2'd1: seg_rdatas_algn = {{(1 *64){1'b0}},seg_rdatas_arr[0].tdata[DATAW-1:(1 *64)]};
      2'd2: seg_rdatas_algn = {{(2 *64){1'b0}},seg_rdatas_arr[0].tdata[DATAW-1:(2 *64)]};
      2'd3: seg_rdatas_algn = {{(3 *64){1'b0}},seg_rdatas_arr[0].tdata[DATAW-1:(3 *64)]};
      default:
            seg_rdatas_algn = seg_rdatas_arr[0].tdata;
    endcase
  end
end
endgenerate

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      src_pop_rtn_last_d_c0 <= 1'b0;
    else if(src_pop_arb_req)
      src_pop_rtn_last_d_c0 <= src_pop_dvld
                                  &( src_otsd_rcd_va[0].lba_end
                                      &(~src_otsd_rcd_va[0].md_true
                                        |src_otsd_rcd_va[0].dixmt_en) );
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      src_pop_rtn_last_d_c1 <= 1'b0;
    else if(src_pop_arb_req)
      src_pop_rtn_last_d_c1 <= src_pop_dvld
                                  &( src_otsd_rcd_va[0].meta_end
                                      &~src_otsd_rcd_va[0].dixmt_en);
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      src_pop_rtn_last_d_c2 <= 1'b0;
    else if(src_pop_arb_req)
      src_pop_rtn_last_d_c2 <= src_pop_dvld
                                  &( src_otsd_rcd_va[0].meta_end
                                      &(src_otsd_rcd_va[0].dixmt_en
                                        &src_otsd_rcd_va[0].dixmt_last) );
  end


  assign wrpk_glb_en   = cur_ibuf_info_vld;
  assign wrpk_src_aval = ~seg_rdatas_empty;
  assign wrpk_src_data = seg_rdatas_dout.tdata;
  `ifdef D_NVMC_DMA_VZ_PARITY
  assign wrpk_src_parity = seg_rdatas_dout.parity;
  `else
  assign wrpk_src_parity = {DBN{1'b0}};
  `endif
  assign wrpk_src_uaddr           = seg_rdatas_dout.sdbd.ofst;
  assign wrpk_src_usize           = seg_rdatas_dout.sdbd.size;
  assign wrpk_src_sdbd.dixmt_last = seg_rdatas_dout.sdbd.dixmt_last;
  assign wrpk_src_sdbd.dixmt_en   = seg_rdatas_dout.sdbd.dixmt_en;
  assign wrpk_src_sdbd.md_true    = seg_rdatas_dout.sdbd.md_true;
  assign wrpk_src_sdbd.meta_end   = seg_rdatas_dout.sdbd.meta_end;
  assign wrpk_src_sdbd.lba_end    = seg_rdatas_dout.sdbd.lba_end;
  assign wrpk_src_sdbd.meta_stg   = seg_rdatas_dout.sdbd.meta_stg;
  assign seg_rdatas_push          = src_pop_dvld;
  `ifdef D_NVMC_DMA_VZ_PARITY
  assign seg_rdatas_din = {src_otsd_rcd_va[0],src_pop_parity,src_pop_data};
  `else
  assign seg_rdatas_din = {src_otsd_rcd_va[0],src_pop_data};
  `endif
  assign seg_rdatas_pop   = (wrpk_src_cnsm &~seg_rdatas_empty);
  assign seg_rdatas_flush = 1'b0;

  assign src_got_aval     = seg_rdatas_vlds[0];
  assign src_got_data     = seg_rdatas_algn;
  assign src_got_sdbd     = seg_rdatas_arr[0].sdbd;
  assign wrpk_dst_cnsm    = src_got_cnsm;
  assign src_got_ismt     = seg_rdatas_arr[0].sdbd.meta_stg;
  assign src_got_done     = seg_rdatas_vlds[0]
                      &( ( seg_rdatas_arr[0].sdbd.md_true &seg_rdatas_arr[0].sdbd.meta_end)
                        |(~seg_rdatas_arr[0].sdbd.md_true &seg_rdatas_arr[0].sdbd.lba_end ) );

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      src_pop_ecc_failed <= 1'b0;
    else if(src_pop_lba_start)
      src_pop_ecc_failed <= 1'b0;
    else if(src_pop_dvld &src_pop_eccsts[1])
      src_pop_ecc_failed <= 1'b1;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      bfecc_tseq_push <= 1'b0;
    else if(src_pop_stage)
      bfecc_tseq_push <= ~src_pop_ecc_failed &(src_pop_dvld &src_pop_eccsts[1]);
  end

  assign bfecc_tseq_din = cur_secu_dmacid;









  assign skip_data_seg_rls_en0  = (expr_ibuf_tseq_vld &expr_ibuf_tseq_rdy)
                                    &( (expr_ibuf_tseq_head.seqt==`D_NVMC_DMA_COMNT_HEAD)
                                      &(expr_ibuf_tseq_inatv |inatv_flow_ongo
                                        |expr_ibuf_tseq_head.is_obit) );

  assign skip_data_seg_rls_en1 = 1'b0;
  assign skip_data_seg_rls_en  = skip_data_seg_rls_en0 |skip_data_seg_rls_en1;
  assign skip_data_seg_rls_idx = skip_data_seg_rls_en1? cur_ibuf_head.udata_seg: expr_ibuf_tseq_head.udata_seg;


  assign skip_meta_seg_pre_set  = (expr_ibuf_tseq_vld &expr_ibuf_tseq_rdy)
                                    &( (expr_ibuf_tseq_head.seqt==`D_NVMC_DMA_COMNT_HEAD)
                                      &((expr_ibuf_tseq_inatv |expr_ibuf_tseq_head.is_obit)
                                        &expr_ibuf_tseq_head.meta_vld &~expr_ibuf_tseq_head.meta_last) );



  assign skip_meta_seg_rls_nxt0 = (skip_data_seg_rls_en0
                                  &(expr_ibuf_tseq_head.meta_last));
  assign skip_meta_seg_rls_nxt1 = skip_meta_seg_pre_en &inatv_flow_fade;

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      skip_meta_seg_pre_en <= 1'b0;
    else if(skip_meta_seg_pre_set)
      skip_meta_seg_pre_en <= 1'b1;
    else if(skip_meta_seg_rls_nxt0 |skip_meta_seg_rls_nxt1)
      skip_meta_seg_pre_en <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      skip_meta_seg_pre_idx <= 2'h0;
    else if(skip_meta_seg_pre_set)
      skip_meta_seg_pre_idx <= expr_ibuf_tseq_head.meta_seg;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      skip_meta_seg_pre_bsel <= 1'b0;
    else if(skip_meta_seg_pre_set)
      skip_meta_seg_pre_bsel <= src_pop_arb_sel;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      skip_meta_seg_rls_en <= 1'b0;
    else
      skip_meta_seg_rls_en <= skip_meta_seg_rls_nxt0 |skip_meta_seg_rls_nxt1;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      skip_meta_seg_rls_idx <= 2'h0;
    else if(skip_meta_seg_rls_nxt0)
      skip_meta_seg_rls_idx <= expr_ibuf_tseq_head.meta_seg;
    else if(skip_meta_seg_rls_nxt1)
      skip_meta_seg_rls_idx <= skip_meta_seg_pre_idx;
    else
      skip_meta_seg_rls_idx <= skip_meta_seg_rls_idx;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      skip_meta_seg_rls_bsel <= 1'b0;
    else if(skip_meta_seg_rls_nxt0)
      skip_meta_seg_rls_bsel <= src_pop_arb_sel;
    else if(skip_meta_seg_rls_nxt1)
      skip_meta_seg_rls_bsel <= skip_meta_seg_pre_bsel;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      src_seg_rls_en <= 1'b0;
    else if(src_pop_rtn_last_d_c0 |src_pop_rtn_last_d_c1 |src_pop_rtn_last_d_c2)
      src_seg_rls_en <= 1'b1;
    else if(skip_data_seg_rls_en |skip_meta_seg_rls_en)
      src_seg_rls_en <= 1'b1;
    else
      src_seg_rls_en <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      src_seg_rls_idx <= {ISEG_NUM_LOG2{1'b0}};
    else if(src_pop_rtn_last_d_c0 |src_pop_rtn_last_d_c1)
      src_seg_rls_idx <= cur_ibuf_head.udata_seg[ISEG_NUM_LOG2-1:0];
    else if(src_pop_rtn_last_d_c2)
      src_seg_rls_idx <= cur_ibuf_head.meta_seg[ISEG_NUM_LOG2-1:0];
    else if(skip_data_seg_rls_en)
      src_seg_rls_idx <= skip_data_seg_rls_idx[ISEG_NUM_LOG2-1:0];
    else if(skip_meta_seg_rls_en)
      src_seg_rls_idx <= skip_meta_seg_rls_idx[ISEG_NUM_LOG2-1:0];
    else
      src_seg_rls_idx <= src_seg_rls_idx;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      src_seg_rls_bsel <= 1'b0;
    else if(src_pop_rtn_last_d_c0 |src_pop_rtn_last_d_c1 |src_pop_rtn_last_d_c2)
      src_seg_rls_bsel <= src_pop_arb_sel;
    else if(skip_data_seg_rls_en)
      src_seg_rls_bsel <= src_pop_arb_sel;
    else if(skip_meta_seg_rls_en)
      src_seg_rls_bsel <= skip_meta_seg_rls_bsel;
  end








  assign pichk_load_last                    = 1'b0;
  assign kpr_pichk_src0_aval                = src_got_aval;
  assign kpr_pichk_src0_ismt                = src_got_ismt;
  assign kpr_pichk_src0_last                = src_got_done;
  assign kpr_pichk_src0_data                = src_got_data;
  assign kpr_pichk_src1_aval                = kpr_cryp_dst_aval;
  assign kpr_pichk_src1_ismt                = kpr_cryp_dst_ismt;
  assign kpr_pichk_src1_last                = kpr_cryp_dst_last;
  assign kpr_pichk_src1_data                = kpr_cryp_dst_data;
  assign kpr_pichk_dst_cnsm                 = (kpr_cryp_src1_cnsm |kpr_obuf_src1_cnsm);
  assign kpr_pichk_err_cnsm                 = ~pierr_tseq_push_req;

  assign cryp_load_last                     = 1'b0;
  assign kpr_cryp_src0_aval                 = src_got_aval;
  assign kpr_cryp_src0_ismt                 = src_got_ismt;
  assign kpr_cryp_src0_last                 = src_got_done;
  assign kpr_cryp_src0_data                 = src_got_data;
  assign kpr_cryp_src1_aval                 = kpr_pichk_dst_aval;
  assign kpr_cryp_src1_ismt                 = kpr_pichk_dst_ismt;
  assign kpr_cryp_src1_last                 = kpr_pichk_dst_last;
  assign kpr_cryp_src1_data                 = kpr_pichk_dst_data;
  assign kpr_cryp_dst_cnsm                  = (kpr_pichk_src1_cnsm |kpr_obuf_src2_cnsm);

  assign kpr_obuf_src0_aval                 = src_got_aval;
  assign kpr_obuf_src0_ismt                 = src_got_ismt;
  assign kpr_obuf_src0_last                 = src_got_done;
  assign kpr_obuf_src0_data                 = src_got_data;
  assign kpr_obuf_src1_aval                 = kpr_pichk_dst_aval;
  assign kpr_obuf_src1_ismt                 = kpr_pichk_dst_ismt;
  assign kpr_obuf_src1_last                 = kpr_pichk_dst_last;
  assign kpr_obuf_src1_data                 = kpr_pichk_dst_data;
  assign kpr_obuf_src2_aval                 = kpr_cryp_dst_aval;
  assign kpr_obuf_src2_ismt                 = kpr_cryp_dst_ismt;
  assign kpr_obuf_src2_last                 = kpr_cryp_dst_last;
  assign kpr_obuf_src2_data                 = kpr_cryp_dst_data;
  assign kpr_obuf_dst_cnsm                  = 1'b1;

  assign src_got_cnsm                       = (kpr_pichk_src0_cnsm |kpr_cryp_src0_cnsm |kpr_obuf_src0_cnsm);
  assign pierr_tseq_push                    = pierr_tseq_push_req &~pierr_tseq_full;
  assign pierr_tseq_din_s.info.invld_pi_err = kpr_pichk_err_info.invld_pi_err;
  assign pierr_tseq_din_s.info.st_tag_err   = kpr_pichk_err_info.st_tag_err;
  assign pierr_tseq_din_s.info.ref_tag_err  = kpr_pichk_err_info.ref_tag_err;
  assign pierr_tseq_din_s.info.app_tag_err  = kpr_pichk_err_info.app_tag_err;
  assign pierr_tseq_din_s.info.guard_err    = kpr_pichk_err_info.guard_err;
  assign pierr_tseq_din_s.info.lba_ofst     = 16'h0;
  assign pierr_tseq_din_s.dmacid            = dst_push_dmacid;

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      pierr_tseq_push_req <= 1'b0;
    else if(pierr_tseq_push)
      pierr_tseq_push_req <= 1'b0;
    else if(kpr_pichk_err_aval &(|kpr_pichk_err_info))
      pierr_tseq_push_req <= 1'b1;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      pierr_tseq_din <= {PIERR_TSEQW{1'b0}};
    else if(kpr_pichk_err_aval &kpr_pichk_err_cnsm)
      pierr_tseq_din <= pierr_tseq_din_s;
  end








  assign dst_push_en      = kpr_obuf_drv_vld;
  assign kpr_obuf_drv_rdy = ~dst_push_ord_full;
  assign dst_push_ptr     = {(SEG_DDEP_LOG2+1){1'b0}};
  assign dst_push_data    = kpr_obuf_drv_data[DATAW-1:0];
  assign dst_push_parity  = {DBN{1'b0}};
  assign dst_push_en_neg  = (dst_push_en_d &~dst_push_en);
  assign dst_push_done    = (dst_push_en_neg |dst_push_done_latch) &(~obuf_tseq_actv_req);

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      dst_push_ord_sel <= 1'b0;
    else
      dst_push_ord_sel <= (dst_seg_aval_ok &dst_seg_aval_cnsm);
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      dst_push_seg <= {OSEG_NUM_LOG2{1'b0}};
    else if(dst_seg_aval_ok &dst_seg_aval_cnsm)
      dst_push_seg <= dst_seg_aval_idx;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      dst_push_en_d <= 1'b0;
    else
      dst_push_en_d <= dst_push_en;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      dst_push_done_latch <= 1'b0;
    else if(dst_push_en_neg &obuf_tseq_actv_req)
      dst_push_done_latch <= 1'b1;
    else if(dst_push_done)
      dst_push_done_latch <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      dst_push_dmacid <= {CID_W{1'b0}};
    else if(dst_seg_aval_ok &dst_seg_aval_cnsm)
      dst_push_dmacid <= cur_ibuf_dmacid;
  end







  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      obuf_tseq_actv_req <= 1'b0;
    else if(dst_seg_aval_ok &dst_seg_aval_cnsm)
      obuf_tseq_actv_req <= 1'b1;
    else if(obuf_tseq_push &(obuf_tseq_src_sel==OTSEQ_SEL_ACTV))
      obuf_tseq_actv_req <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      obuf_tseq_actv_dst_cs <= 3'h0;
    else if(cur_secu_info_vlds[0] &cur_ibuf_info_set) begin
      obuf_tseq_actv_dst_cs[2] <= cur_secu_head.is_copy;
      obuf_tseq_actv_dst_cs[1] <= cur_secu_head.is_cmpr;
      obuf_tseq_actv_dst_cs[0] <= ~(cur_secu_head.is_copy |cur_secu_head.is_cmpr);
    end
  end

  assign obuf_tseq_abor_raise = inatv_flow_set_d;
  assign obuf_tseq_abor_part  = obuf_tseq_actv_head[CLR_TSEQW-1:0];

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      obuf_tseq_abor_req <= 1'b0;
    else if(obuf_tseq_abor_raise)
      obuf_tseq_abor_req <= 1'b1;
    else if(obuf_tseq_push &(obuf_tseq_src_sel==OTSEQ_SEL_ABOR))
      obuf_tseq_abor_req <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      obuf_tseq_abor_dst_cs <= 3'h0;
    else if(obuf_tseq_abor_raise) begin
      obuf_tseq_abor_dst_cs[2] <= cur_secu_head.is_copy;
      obuf_tseq_abor_dst_cs[1] <= cur_secu_head.is_cmpr;
      obuf_tseq_abor_dst_cs[0] <= ~(cur_secu_head.is_cmpr |cur_secu_head.is_copy);
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      obuf_tseq_actv_head <= {OBUF_TSEQW{1'b0}};
    else if(dst_seg_aval_ok &dst_seg_aval_cnsm) begin
      obuf_tseq_actv_head.is_cmpr <= kpr_obuf_cfg_data.is_cmpr;
      obuf_tseq_actv_head.is_copy <= kpr_obuf_cfg_data.is_copy;
      obuf_tseq_actv_head.rsv_a1  <= 1'b0;
      obuf_tseq_actv_head.umdata_seg <= {{(3-OSEG_NUM_LOG2){1'b0}},dst_seg_aval_idx};
      obuf_tseq_actv_head.md_true <= kpr_obuf_cfg_data.md_true;
      obuf_tseq_actv_head.md_size <= kpr_obuf_cfg_data.md_size;
      obuf_tseq_actv_head.last_lba <= kpr_obuf_cfg_data.last_lba;
      obuf_tseq_actv_head.lbas_log2 <= kpr_obuf_cfg_data.lbas_log2;
      obuf_tseq_actv_head.seqt <= `D_NVMC_DMA_COMNT_HEAD;
      obuf_tseq_actv_head.dmacid <= kpr_obuf_cfg_data.dmacid;
    end else if(obuf_tseq_abor_raise) begin
      obuf_tseq_actv_head <= {{(OBUF_TSEQW-CID_W-4-2){1'b0}},
                          cur_secu_head.is_cmpr,
                          cur_secu_head.is_copy,
                          `D_NVMC_DMA_COMNT_CLR,inatv_flow_dmacid};
    end
  end

  assign obuf_tseq_wdup_raise = expr_ibuf_tseq_vld &expr_ibuf_tseq_rdy &expr_ibuf_tseq_iswdup;

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      obuf_tseq_wdup_req <= 1'b0;
    else if(obuf_tseq_wdup_raise)
      obuf_tseq_wdup_req <= 1'b1;
    else if(obuf_tseq_push &(obuf_tseq_src_sel==OTSEQ_SEL_WDUP))
      obuf_tseq_wdup_req <= 1'b0;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      obuf_tseq_wdup_part <= {WDUP_TSEQW{1'b0}};
    else if(obuf_tseq_wdup_raise)
      obuf_tseq_wdup_part <= expr_ibuf_tseq_wdup;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      obuf_tseq_wdup_dst_cs <= 3'h0;
    else if(obuf_tseq_wdup_raise) begin
      obuf_tseq_wdup_dst_cs[2] <= (expr_ibuf_tseq_wdup.opr_mode==2'h2);
      obuf_tseq_wdup_dst_cs[1] <= (expr_ibuf_tseq_wdup.opr_mode==2'h3);
      obuf_tseq_wdup_dst_cs[0] <= (~expr_ibuf_tseq_wdup.opr_mode[1]);
    end
  end


  assign obuf_tseq_lbaidx = cur_ibuf_head.lba_ofst;
  assign obuf_tseq_full = (obuf_tseq_full_p0 &obuf_tseq_dst_cs[0]) |
                          (obuf_tseq_full_p1 &obuf_tseq_dst_cs[1]) |
                          (obuf_tseq_full_p2 &obuf_tseq_dst_cs[2]) ;
  assign obuf_tseq_push = obuf_tseq_push_p0 |obuf_tseq_push_p1 |obuf_tseq_push_p2;
  assign obuf_tseq_push_nxt = ~obuf_tseq_push &~obuf_tseq_full &(
                                  obuf_tseq_actv_req |
                                  obuf_tseq_abor_req |
                                  obuf_tseq_wdup_req );
  assign obuf_tseq_src_sel_nxt  = obuf_tseq_actv_req? OTSEQ_SEL_ACTV:
                                  obuf_tseq_wdup_req? OTSEQ_SEL_WDUP:
                                  obuf_tseq_abor_req? OTSEQ_SEL_ABOR:
                                    obuf_tseq_src_sel;
  assign obuf_tseq_dst_cs       = obuf_tseq_actv_req? obuf_tseq_actv_dst_cs:
                                  obuf_tseq_wdup_req? obuf_tseq_wdup_dst_cs:
                                  obuf_tseq_abor_req? obuf_tseq_abor_dst_cs:
                                    3'h0;

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      obuf_tseq_push_p0 <= 1'b0;
    else
      obuf_tseq_push_p0 <= obuf_tseq_push_nxt &obuf_tseq_dst_cs[0];
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      obuf_tseq_push_p1 <= 1'b0;
    else
      obuf_tseq_push_p1 <= obuf_tseq_push_nxt &obuf_tseq_dst_cs[1];
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      obuf_tseq_push_p2 <= 1'b0;
    else
      obuf_tseq_push_p2 <= obuf_tseq_push_nxt &obuf_tseq_dst_cs[2];
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      obuf_tseq_din <= {OBUF_TSEQW{1'b0}};
    else if(obuf_tseq_push_nxt) begin
      case(obuf_tseq_src_sel_nxt)
        OTSEQ_SEL_ACTV: obuf_tseq_din <= obuf_tseq_actv_head;
        OTSEQ_SEL_WDUP: obuf_tseq_din <= { {(OBUF_TSEQW-WDUP_TSEQW){1'b0}},
                                          obuf_tseq_wdup_part };
        OTSEQ_SEL_ABOR: obuf_tseq_din <= { {(OBUF_TSEQW-CLR_TSEQW){1'b0}},
                                          obuf_tseq_abor_part };
        default: obuf_tseq_din <= {OBUF_TSEQW{1'b0}};
      endcase
    end else
      obuf_tseq_din <= obuf_tseq_din;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      obuf_tseq_src_sel <= 2'h0;
    else
      obuf_tseq_src_sel <= obuf_tseq_src_sel_nxt;
  end












nvmc_dma_cmn_tseq_loader #(
  .PAYLD_DEPTH (IBUF_TSEQ_DEP         ),
  .PAYLD_TSEQW (IBUF_TSEQW            ),
  .ABDN_TSEQW  (ABDN_TSEQW            ),
  .TYPE_SIZE   (4                     ),
  .TYPE_HEAD   (`D_NVMC_DMA_COMNT_HEAD),
  .TYPE_WDUP   (`D_NVMC_DMA_COMNT_WDUP),
  .CID_W       (CID_W                 )
) ibuf_tseq_loader (
  .abdn_tseq_full   (abdn_tseq_full       ),
  .abdn_tseq_din    (abdn_tseq_din        ),
  .abdn_tseq_push   (abdn_tseq_push       ),
  .abdn_flush_en    (1'b0                 ),
  .payld_tseq_full  (ibuf_tseq_full       ),
  .payld_tseq_din   (ibuf_tseq_din        ),
  .payld_tseq_push  (ibuf_tseq_push       ),
  .expr_tseq_inatv  (expr_ibuf_tseq_inatv ),
  .expr_tseq_isclr  (expr_ibuf_tseq_isclr ),
  .expr_tseq_iswdup (expr_ibuf_tseq_iswdup),
  .expr_tseq_data   (expr_ibuf_tseq_data  ),
  .expr_tseq_vld    (expr_ibuf_tseq_vld   ),
  .expr_tseq_rdy    (expr_ibuf_tseq_rdy   ),
  .payld_suspend    (flow_tseq_suspd      ),
  .payld_alive      (),
  .chker_alive      (),
  .clk              (clk                  ),
  .rst_n            (rst_n                )
);

nvmc_dma_cmn_tseq_loader #(
  .PAYLD_DEPTH (SECU_TSEQ_DEP         ),
  .PAYLD_TSEQW (SECU_TSEQW            ),
  .ABDN_TSEQW  (1                     ),
  .NO_CHKER    (1                     ),
  .TYPE_SIZE   (4                     ),
  .TYPE_HEAD   (`D_NVMC_DMA_COMNT_HEAD),
  .TYPE_WDUP   (`D_NVMC_DMA_COMNT_WDUP),
  .CID_W       (CID_W                 )
) secu_tseq_loader (
  .abdn_tseq_full   (),
  .abdn_tseq_din    (1'b0               ),
  .abdn_tseq_push   (1'b0               ),
  .abdn_flush_en    (1'b0               ),
  .payld_tseq_full  (secu_tseq_full     ),
  .payld_tseq_din   (secu_tseq_din      ),
  .payld_tseq_push  (secu_tseq_push     ),
  .expr_tseq_inatv  (),
  .expr_tseq_isclr  (),
  .expr_tseq_iswdup (),
  .expr_tseq_data   (expr_secu_tseq_data),
  .expr_tseq_vld    (expr_secu_tseq_vld ),
  .expr_tseq_rdy    (expr_secu_tseq_rdy ),
  .payld_suspend    (1'b0               ),
  .payld_alive      (),
  .chker_alive      (),
  .clk              (clk                ),
  .rst_n            (rst_n              )
);

nvmc_dma_cmn_tseq_loader #(
  .PAYLD_DEPTH (CRYP_TSEQ_DEP         ),
  .PAYLD_TSEQW (CRYP_TSEQW            ),
  .ABDN_TSEQW  (1                     ),
  .NO_CHKER    (1                     ),
  .TYPE_SIZE   (4                     ),
  .TYPE_HEAD   (`D_NVMC_DMA_COMNT_HEAD),
  .TYPE_WDUP   (`D_NVMC_DMA_COMNT_WDUP),
  .CID_W       (CID_W                 )
) cryp_tseq_loader (
  .abdn_tseq_full   (),
  .abdn_tseq_din    (1'b0                 ),
  .abdn_tseq_push   (1'b0                 ),
  .abdn_flush_en    (1'b0                 ),
  .payld_tseq_full  (cryp_tseq_full       ),
  .payld_tseq_din   (cryp_tseq_din        ),
  .payld_tseq_push  (cryp_tseq_push       ),
  .expr_tseq_inatv  (),
  .expr_tseq_isclr  (expr_cryp_tseq_isclr ),
  .expr_tseq_iswdup (expr_cryp_tseq_iswdup),
  .expr_tseq_data   (expr_cryp_tseq_data  ),
  .expr_tseq_vld    (expr_cryp_tseq_vld   ),
  .expr_tseq_rdy    (expr_cryp_tseq_rdy   ),
  .payld_suspend    (1'b0                 ),
  .payld_alive      (),
  .chker_alive      (),
  .clk              (clk                  ),
  .rst_n            (rst_n                )
);

nvmc_sync_fifo #(
  .WIDTH (SEG_RDT_W),
  .DEPTH (4        )
) seg_rdatas_fifo (
  .clk      (clk             ),
  .rst_n    (rst_n           ),
  .push     (seg_rdatas_push ),
  .pop      (seg_rdatas_pop  ),
  .flush    (seg_rdatas_flush),
  .data_in  (seg_rdatas_din  ),
  .data_out (seg_rdatas_dout ),
  .empty    (seg_rdatas_empty),
  .full     (seg_rdatas_full ),
  .avail    ()
);

nvmc_dma_dp_push_pick #(
  .UNIT_DW (64        ),
  .DATA_UN (DATAW/64  ),
  .SDBDW   (WRPK_SDBDW)
) write_picked (
  .src_aval   (wrpk_src_aval  ),
  .src_cnsm   (wrpk_src_cnsm  ),
  .src_uaddr  (wrpk_src_uaddr ),
  .src_usize  (wrpk_src_usize ),
  .src_data   (wrpk_src_data  ),
  .src_parity (wrpk_src_parity),
  .src_sdbd   (wrpk_src_sdbd  ),
  .dst_aval   (wrpk_dst_aval  ),
  .dst_cnsm   (wrpk_dst_cnsm  ),
  .dst_data   (wrpk_dst_data  ),
  .dst_parity (wrpk_dst_parity),
  .dst_sdbd   (wrpk_dst_sdbd  ),
  .glb_en     (wrpk_glb_en    ),
  .clk        (clk            ),
  .rst_n      (rst_n          )
);

nvmc_dma_dp_job_keeper #(
  .JOB_DEPTH (4         ),
  .ENG_SINGL (1         ),
  .ENG_CFGW  (PICHK_CFGW),
  .ENG_ERRW  (5         ),
  .META_BYPS (0         ),
  .DATAW     (DATAW     )
) keeper_pichk (
  .job_ecfg      (kpr_pichk_job_ecfg ),
  .job_dsel      (kpr_pichk_job_dsel ),
  .job_push      (kpr_pichk_job_push ),
  .job_full      (kpr_pichk_job_full ),
  .job_flush     (kpr_pichk_job_flush),
  .src0_data     (kpr_pichk_src0_data),
  .src0_ismt     (kpr_pichk_src0_ismt),
  .src0_last     (kpr_pichk_src0_last),
  .src0_aval     (kpr_pichk_src0_aval),
  .src0_cnsm     (kpr_pichk_src0_cnsm),
  .src1_data     (kpr_pichk_src1_data),
  .src1_ismt     (kpr_pichk_src1_ismt),
  .src1_last     (kpr_pichk_src1_last),
  .src1_aval     (kpr_pichk_src1_aval),
  .src1_cnsm     (kpr_pichk_src1_cnsm),
  .src2_data     ({DATAW{1'b0}}      ),
  .src2_ismt     (1'b0               ),
  .src2_last     (1'b0               ),
  .src2_aval     (1'b0               ),
  .src2_cnsm     (),
  .dst_data      (kpr_pichk_dst_data ),
  .dst_ismt      (kpr_pichk_dst_ismt ),
  .dst_last      (kpr_pichk_dst_last ),
  .dst_aval      (kpr_pichk_dst_aval ),
  .dst_cnsm      (kpr_pichk_dst_cnsm ),
  .err_info      (kpr_pichk_err_info ),
  .err_aval      (kpr_pichk_err_aval ),
  .err_cnsm      (kpr_pichk_err_cnsm ),
  .eng_arb_req   (pichk_arb_req      ),
  .eng_arb_ack   (pichk_arb_ack      ),
  .eng_cfg_data  (pichk_cfg_data_s   ),
  .eng_cfg_req   (pichk_cfg_req      ),
  .eng_cfg_ack   (pichk_cfg_ack      ),
  .eng_drv_data  (pichk_drv_data     ),
  .eng_drv_ismt  (pichk_drv_ismt     ),
  .eng_drv_last  (pichk_drv_last     ),
  .eng_drv_vld   (pichk_drv_vld      ),
  .eng_drv_rdy   (pichk_drv_rdy      ),
  .eng_load_data (pichk_load_data    ),
  .eng_load_ismt (pichk_load_ismt    ),
  .eng_load_last (pichk_load_last    ),
  .eng_load_vld  (pichk_load_vld     ),
  .eng_load_rdy  (pichk_load_rdy     ),
  .eng_err_info  (pichk_stat_data    ),
  .eng_err_vld   (pichk_stat_vld     ),
  .eng_err_rdy   (pichk_stat_rdy     ),
  .clk           (clk                ),
  .rst_n         (rst_n              )
);
  assign pichk_cfg_data = pichk_cfg_data_s;

nvmc_dma_dp_job_keeper #(
  .JOB_DEPTH (4        ),
  .ENG_SINGL (0        ),
  .ENG_CFGW  (CRYP_CFGW),
  .ENG_ERRW  (1        ),
  .META_BYPS (1        ),
  .DATAW     (DATAW    )
) keeper_cryp (
  .job_ecfg      (kpr_cryp_job_ecfg ),
  .job_dsel      (kpr_cryp_job_dsel ),
  .job_push      (kpr_cryp_job_push ),
  .job_full      (kpr_cryp_job_full ),
  .job_flush     (kpr_cryp_job_flush),
  .src0_data     (kpr_cryp_src0_data),
  .src0_ismt     (kpr_cryp_src0_ismt),
  .src0_last     (kpr_cryp_src0_last),
  .src0_aval     (kpr_cryp_src0_aval),
  .src0_cnsm     (kpr_cryp_src0_cnsm),
  .src1_data     (kpr_cryp_src1_data),
  .src1_ismt     (kpr_cryp_src1_ismt),
  .src1_last     (kpr_cryp_src1_last),
  .src1_aval     (kpr_cryp_src1_aval),
  .src1_cnsm     (kpr_cryp_src1_cnsm),
  .src2_data     ({DATAW{1'b0}}     ),
  .src2_ismt     (1'b0              ),
  .src2_last     (1'b0              ),
  .src2_aval     (1'b0              ),
  .src2_cnsm     (),
  .dst_data      (kpr_cryp_dst_data ),
  .dst_ismt      (kpr_cryp_dst_ismt ),
  .dst_last      (kpr_cryp_dst_last ),
  .dst_aval      (kpr_cryp_dst_aval ),
  .dst_cnsm      (kpr_cryp_dst_cnsm ),
  .err_info      (),
  .err_aval      (),
  .err_cnsm      (1'b0              ),
  .eng_arb_req   (cryp_arb_req      ),
  .eng_arb_ack   (cryp_arb_ack      ),
  .eng_cfg_data  (cryp_hwcfg_data   ),
  .eng_cfg_req   (cryp_hwcfg_req    ),
  .eng_cfg_ack   (cryp_hwcfg_ack    ),
  .eng_drv_data  (cryp_drv_data     ),
  .eng_drv_ismt  (),
  .eng_drv_last  (cryp_drv_last     ),
  .eng_drv_vld   (cryp_drv_vld      ),
  .eng_drv_rdy   (cryp_drv_rdy      ),
  .eng_load_data (cryp_load_data    ),
  .eng_load_ismt (1'b0              ),
  .eng_load_last (cryp_load_last    ),
  .eng_load_vld  (cryp_load_vld     ),
  .eng_load_rdy  (cryp_load_rdy     ),
  .eng_err_info  (1'b0              ),
  .eng_err_vld   (1'b0              ),
  .eng_err_rdy   (),
  .clk           (clk               ),
  .rst_n         (rst_n             )
);
  assign cryp_tw_data   = {64'h0, kpr_cryp_tw_lba};
  assign cryp_tw_mem_id = kpr_cryp_tw_mem_id;
  assign cryp_tw_algo   = kpr_cryp_tw_algo;
  assign cryp_tw_key_id = kpr_cryp_tw_key_id;
  assign cryp_tw_push   = cryp_hwcfg_req & cryp_hwcfg_ack & kpr_cryp_tw_en;

nvmc_dma_dp_job_keeper #(
  .JOB_DEPTH (4            ),
  .ENG_SINGL (0            ),
  .ENG_CFGW  (KPR_OBUF_CFGW),
  .ENG_ERRW  (1            ),
  .META_BYPS (0            ),
  .DATAW     (DATAW        )
) keeper_obuf (
  .job_ecfg      (kpr_obuf_job_ecfg ),
  .job_dsel      (kpr_obuf_job_dsel ),
  .job_push      (kpr_obuf_job_push ),
  .job_full      (kpr_obuf_job_full ),
  .job_flush     (kpr_obuf_job_flush),
  .src0_data     (kpr_obuf_src0_data),
  .src0_ismt     (kpr_obuf_src0_ismt),
  .src0_last     (kpr_obuf_src0_last),
  .src0_aval     (kpr_obuf_src0_aval),
  .src0_cnsm     (kpr_obuf_src0_cnsm),
  .src1_data     (kpr_obuf_src1_data),
  .src1_ismt     (kpr_obuf_src1_ismt),
  .src1_last     (kpr_obuf_src1_last),
  .src1_aval     (kpr_obuf_src1_aval),
  .src1_cnsm     (kpr_obuf_src1_cnsm),
  .src2_data     (kpr_obuf_src2_data),
  .src2_ismt     (kpr_obuf_src2_ismt),
  .src2_last     (kpr_obuf_src2_last),
  .src2_aval     (kpr_obuf_src2_aval),
  .src2_cnsm     (kpr_obuf_src2_cnsm),
  .dst_data      (kpr_obuf_dst_data ),
  .dst_ismt      (kpr_obuf_dst_ismt ),
  .dst_last      (kpr_obuf_dst_last ),
  .dst_aval      (kpr_obuf_dst_aval ),
  .dst_cnsm      (kpr_obuf_dst_cnsm ),
  .err_info      (),
  .err_aval      (),
  .err_cnsm      (1'b0              ),
  .eng_arb_req   (kpr_obuf_arb_req  ),
  .eng_arb_ack   (kpr_obuf_arb_ack  ),
  .eng_cfg_data  (kpr_obuf_cfg_data ),
  .eng_cfg_req   (kpr_obuf_cfg_req  ),
  .eng_cfg_ack   (kpr_obuf_cfg_ack  ),
  .eng_drv_data  (kpr_obuf_drv_data ),
  .eng_drv_ismt  (kpr_obuf_drv_ismt ),
  .eng_drv_last  (kpr_obuf_drv_last ),
  .eng_drv_vld   (kpr_obuf_drv_vld  ),
  .eng_drv_rdy   (kpr_obuf_drv_rdy  ),
  .eng_load_data (kpr_obuf_load_data),
  .eng_load_ismt (kpr_obuf_load_ismt),
  .eng_load_last (kpr_obuf_load_last),
  .eng_load_vld  (kpr_obuf_load_vld ),
  .eng_load_rdy  (kpr_obuf_load_rdy ),
  .eng_err_info  (1'b0              ),
  .eng_err_vld   (1'b0              ),
  .eng_err_rdy   (),
  .clk           (clk               ),
  .rst_n         (rst_n             )
);


endmodule
