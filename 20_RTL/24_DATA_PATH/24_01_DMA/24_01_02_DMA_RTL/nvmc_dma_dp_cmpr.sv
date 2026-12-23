`include "nvmc_dma_def.svh"

module nvmc_dma_dp_cmpr #(
  parameter IBUF_TSEQ_DEP = 8, parameter IBUF_TSEQW    = `D_NVMC_DMA_WBUF_TSEQW,
  parameter CMPR_TSEQW    = `D_NVMC_DMA_CMPR_TSEQW, parameter ABDN_TSEQW    = `D_NVMC_DMA_ABDN_TSEQW,
  parameter CID_W         = `D_NVMC_DMA_CID_W, parameter IBUF_SEG_NUMW = `D_NVMC_DMA_WBUF_SEG_NUM_LOG2,
  parameter BUF_SEG_DEPW  = `D_NVMC_DMA_BUF_SEG_DDEP_LOG2, parameter DATAW         = `D_NVMC_DMA_DATA_BUS_DW
) (
  output logic                     ibuf0_pop_arb_req, input                            ibuf0_pop_arb_ack,
  output logic [IBUF_SEG_NUMW-1:0] ibuf0_pop_seg, output logic                     ibuf0_pop_en,
  input        [DATAW-1:0]         ibuf0_pop_data, input        [DATAW/8-1:0]       ibuf0_pop_parity,
  input        [1:0]               ibuf0_pop_eccsts, input                            ibuf0_pop_dvld,
  output logic                     ibuf0_pop_ord_sel, input                            ibuf0_pop_ord_empty,
  output logic [IBUF_SEG_NUMW-1:0] ibuf0_seg_rls_idx, output logic                     ibuf0_seg_rls_en,
  output logic                     ibuf1_pop_arb_req, input                            ibuf1_pop_arb_ack,
  output logic [IBUF_SEG_NUMW-1:0] ibuf1_pop_seg, output logic                     ibuf1_pop_en,
  input        [DATAW-1:0]         ibuf1_pop_data, input        [DATAW/8-1:0]       ibuf1_pop_parity,
  input        [1:0]               ibuf1_pop_eccsts, input                            ibuf1_pop_dvld,
  output logic                     ibuf1_pop_ord_sel, input                            ibuf1_pop_ord_empty,
  output logic [IBUF_SEG_NUMW-1:0] ibuf1_seg_rls_idx, output logic                     ibuf1_seg_rls_en,
  output logic                     ibuf0_tseq_full, input        [IBUF_TSEQW-1:0]    ibuf0_tseq_din,
  input        [15:0]              ibuf0_tseq_lbaidx, input        [12:0]              ibuf0_tseq_lbasz,
  input                            ibuf0_tseq_push, input                            ibuf0_tseq_cnfm,
  output logic                     ibuf1_tseq_full, input        [IBUF_TSEQW-1:0]    ibuf1_tseq_din,
  input        [15:0]              ibuf1_tseq_lbaidx, input        [12:0]              ibuf1_tseq_lbasz,
  input                            ibuf1_tseq_push, input                            ibuf1_tseq_cnfm,
  input                            sm0ecc_tseq_full, output logic [CID_W-1:0]         sm0ecc_tseq_din,
  output logic                     sm0ecc_tseq_push, input                            sm1ecc_tseq_full,
  output logic [CID_W-1:0]         sm1ecc_tseq_din, output logic                     sm1ecc_tseq_push,
  input                            cmpr_tseq_full, output logic [CMPR_TSEQW-1:0]    cmpr_tseq_din,
  output logic                     cmpr_tseq_push, output logic                     abdn_tseq_full,
  input        [ABDN_TSEQW-1:0]    abdn_tseq_din, input                            abdn_tseq_push,
  input                            clk, input                            rst_n
);
  `define NVMC_DMA_DEF_STRUCT
  `include "nvmc_dma_def.svh"
  `undef NVMC_DMA_DEF_STRUCT
  localparam logic [1:0] DPC_ST_IDLE = 2'b11, DPC_ST_IBUF0 = 2'b10, DPC_ST_IBUF1 = 2'b00, DPC_ST_QLB = 2'b01;
  localparam DPC_DBN = (DATAW/8); localparam DPC_ALSB = $clog2(DATAW/8);
  localparam DPC_OTSEQ_SEL_ACTV = 2'h0; localparam DPC_OTSEQ_SEL_WDUP0 = {1'b1, 1'b0};
  localparam DPC_OTSEQ_SEL_WDUP1 = {1'b1, 1'b1}; localparam DPC_BSRC_TSEQW = (13+16+IBUF_TSEQW);
  typedef struct packed { logic [12:0] umdata_sz; logic [15:0] lba_ofst; wbuf_tseq_head_t info ; } dc_bsrc_head_t;
  dc_bsrc_head_t dc_bsrc0_tseq_din ; dc_bsrc_head_t dc_bsrc1_tseq_din ;
  dc_bsrc_head_t dc_expr_bsrc0_tseq_head ; dc_bsrc_head_t dc_expr_bsrc1_tseq_head ;
  dc_bsrc_head_t dc_cur_bsrc0_tseq_head ; dc_bsrc_head_t dc_cur_bsrc1_tseq_head ;
  cmpr_tseq_head_t dc_cmpr_tseq_actv_head ; cmpr_tseq_head_t dc_cmpr_tseq_head ;
  logic dc_actv_bsrc1_tseq_rdy; logic dc_actv_bsrc1_tseq_rdy_nxt;
  logic dc_bsrc0_etr_busy; logic dc_bsrc0_etr_cnfmd;
  logic [DATAW-1:0] dc_bsrc0_rtn_data; logic dc_bsrc0_rtn_dvld;
  logic dc_bsrc0_rtn_ecc_failed; logic dc_bsrc0_tseq_full;
  logic dc_bsrc0_tseq_push; logic dc_bsrc1_etr_busy;
  logic dc_bsrc1_etr_cnfmd; logic [DATAW-1:0] dc_bsrc1_rtn_data;
  logic dc_bsrc1_rtn_dvld; logic dc_bsrc1_rtn_ecc_failed;
  logic dc_bsrc1_tseq_full; logic dc_bsrc1_tseq_push;
  logic dc_bsrc_cmpr_done; logic dc_bsrc_cmpr_err_hit;
  logic dc_bsrc_cmpr_err_lch; logic dc_bsrc_cmpr_last;
  logic dc_bsrc_cmpr_last_d; logic dc_bsrc_cmpr_ongo;
  logic dc_bsrc_cmpr_start; logic [13-DPC_ALSB-1:0] dc_bsrc_fch_cyc_cnt;
  logic [13-DPC_ALSB-1:0] dc_bsrc_fch_cyc_max; logic [13-DPC_ALSB:0] dc_bsrc_fch_cyc_max_m1;
  logic [13-DPC_ALSB:0] dc_bsrc_fch_cyc_max_nxt; logic dc_bsrc_fch_last;
  logic dc_bsrc_fch_ongo; logic dc_bsrc_fch_start;
  logic dc_bsrc_fch_start_req; logic [DATAW-1:0] dc_bsrc_tail_mask;
  logic [DPC_DBN-1:0] dc_bsrc_tail_strb; logic [DPC_DBN-1:0] dc_bsrc_tail_strb_nxt;
  genvar dc_bti; logic dc_cmpr_fail_push_ris;
  logic dc_cmpr_succ_push_ris; logic dc_cmpr_tseq_actv_req;
  logic dc_cmpr_tseq_any_req; logic dc_cmpr_tseq_push_nxt;
  logic [1:0] dc_cmpr_tseq_src_sel; logic [1:0] dc_cmpr_tseq_src_sel_nxt;
  logic [CID_W-1:0] dc_cmpr_tseq_wdup0_dmacid; logic dc_cmpr_tseq_wdup0_req;
  logic [CID_W-1:0] dc_cmpr_tseq_wdup1_dmacid; logic dc_cmpr_tseq_wdup1_req;
  logic dc_cmpr_wdup0_push_ris; logic dc_cmpr_wdup1_push_ris;
  logic [CID_W-1:0] dc_cur_ongo_dmacid; logic [DPC_BSRC_TSEQW-1:0] dc_expr_bsrc0_tseq_data;
  logic dc_expr_bsrc0_tseq_inatv; logic dc_expr_bsrc0_tseq_isclr;
  logic dc_expr_bsrc0_tseq_iswdup; logic dc_expr_bsrc0_tseq_rdy;
  logic dc_expr_bsrc0_tseq_rdy_nxt; logic dc_expr_bsrc0_tseq_vld;
  logic [DPC_BSRC_TSEQW-1:0] dc_expr_bsrc1_tseq_data; logic dc_expr_bsrc1_tseq_inatv;
  logic dc_expr_bsrc1_tseq_isclr; logic dc_expr_bsrc1_tseq_iswdup;
  logic dc_expr_bsrc1_tseq_rdy; logic dc_expr_bsrc1_tseq_vld;
  logic [1:0] dc_fsm_cur, dc_fsm_nxt; logic dc_ibuf0_pop_arb_req_nxt;
  logic dc_ibuf0_pop_ord_sel_nxt; logic dc_ibuf0_pop_seg_dtct;
  logic [IBUF_SEG_NUMW-1:0] dc_ibuf0_pop_seg_nxt; logic dc_ibuf0_seg_rls_en_nxt;
  logic dc_ibuf1_pop_arb_req_nxt; logic dc_ibuf1_pop_ord_sel_nxt;
  logic dc_ibuf1_pop_seg_dtct; logic [IBUF_SEG_NUMW-1:0] dc_ibuf1_pop_seg_nxt;
  logic dc_ibuf1_seg_rls_en_nxt; logic dc_inatv_bsrc0_mismch;
  logic dc_inatv_bsrc1_clring; logic dc_inatv_bsrc1_early;
  logic dc_inatv_bsrc1_mismch; logic dc_inatv_bsrc1_tseq_rdy;
  logic dc_inatv_bsrc1_tseq_rdy_nxt; logic [CID_W-1:0] dc_inatv_flow_dmacid;
  logic dc_inatv_flow_fade; logic dc_inatv_flow_ongo;
  logic dc_inatv_flow_set; logic dc_req_bsrc0_cmd_done;
  logic [CID_W-1:0] dc_req_bsrc0_dmacid; logic dc_skip_ibuf1_seg_rls_en;
  logic [2:0] dc_skip_ibuf1_seg_rls_idx;
  assign cmpr_tseq_din = dc_cmpr_tseq_head; assign dc_bsrc0_tseq_push = dc_bsrc0_etr_cnfmd &~dc_bsrc0_tseq_full;
  assign dc_bsrc1_tseq_push = dc_bsrc1_etr_cnfmd &~dc_bsrc1_tseq_full; assign dc_bsrc_cmpr_err_hit = (|((dc_bsrc0_rtn_data ^dc_bsrc1_rtn_data) &dc_bsrc_tail_mask)) &dc_bsrc0_rtn_dvld &dc_bsrc1_rtn_dvld;
  assign dc_bsrc_cmpr_last = dc_bsrc0_rtn_dvld &~ibuf0_pop_dvld; assign dc_bsrc_cmpr_start = ~dc_bsrc_cmpr_ongo &dc_bsrc_fch_ongo &ibuf0_pop_dvld;
  assign dc_bsrc_fch_cyc_max_m1 = {1'b0,dc_bsrc_fch_cyc_max_nxt[13-DPC_ALSB-1:0]} -1'b1; assign dc_bsrc_fch_cyc_max_nxt = {1'b0,dc_cur_bsrc0_tseq_head.umdata_sz[12:DPC_ALSB]} +{{(13-DPC_ALSB){1'b0}},(|dc_cur_bsrc0_tseq_head.umdata_sz[DPC_ALSB-1:0])};
  assign dc_bsrc_fch_last = dc_bsrc_fch_ongo &(dc_bsrc_fch_cyc_cnt==dc_bsrc_fch_cyc_max_m1[13-DPC_ALSB-1:0]); assign dc_bsrc_fch_start = dc_bsrc_fch_start_req &~ibuf0_pop_ord_empty &~ibuf1_pop_ord_empty;
  assign dc_cmpr_fail_push_ris = (dc_bsrc_cmpr_last_d &dc_bsrc_cmpr_err_lch); assign dc_cmpr_succ_push_ris = (dc_bsrc_cmpr_last_d &dc_cur_bsrc0_tseq_head.info.last_lba);
  assign dc_cmpr_tseq_any_req = dc_cmpr_tseq_actv_req | dc_cmpr_tseq_wdup0_req | dc_cmpr_tseq_wdup1_req; assign dc_cmpr_tseq_push_nxt = ~cmpr_tseq_full &~cmpr_tseq_push &dc_cmpr_tseq_any_req;
  assign dc_cmpr_tseq_src_sel_nxt = dc_cmpr_tseq_actv_req? DPC_OTSEQ_SEL_ACTV: dc_cmpr_tseq_wdup0_req? DPC_OTSEQ_SEL_WDUP0: dc_cmpr_tseq_wdup1_req? DPC_OTSEQ_SEL_WDUP1: dc_cmpr_tseq_src_sel; assign dc_cmpr_wdup0_push_ris = (dc_expr_bsrc0_tseq_iswdup &(dc_expr_bsrc0_tseq_vld &dc_expr_bsrc0_tseq_rdy));
  assign dc_cmpr_wdup1_push_ris = (dc_expr_bsrc1_tseq_iswdup &(dc_expr_bsrc1_tseq_vld &dc_expr_bsrc1_tseq_rdy)); assign dc_cur_ongo_dmacid = dc_cur_bsrc0_tseq_head.info.dmacid;
  assign dc_expr_bsrc0_tseq_head = dc_expr_bsrc0_tseq_data; assign dc_expr_bsrc1_tseq_head = dc_expr_bsrc1_tseq_data;
  assign dc_expr_bsrc1_tseq_rdy = (dc_actv_bsrc1_tseq_rdy |dc_inatv_bsrc1_tseq_rdy); assign dc_ibuf1_seg_rls_en_nxt = dc_bsrc_cmpr_last_d |dc_skip_ibuf1_seg_rls_en;
  assign dc_inatv_bsrc0_mismch = (|(dc_expr_bsrc0_tseq_head[CID_W-1:0]^dc_inatv_flow_dmacid)) &~dc_expr_bsrc0_tseq_iswdup; assign dc_inatv_bsrc1_mismch = (|(dc_expr_bsrc1_tseq_head[CID_W-1:0]^dc_inatv_flow_dmacid)) &~dc_expr_bsrc1_tseq_iswdup;
  assign dc_inatv_bsrc1_tseq_rdy_nxt = (~dc_inatv_bsrc1_tseq_rdy &dc_expr_bsrc1_tseq_vld &( (dc_inatv_bsrc1_clring &~dc_expr_bsrc1_tseq_iswdup &~dc_inatv_bsrc1_mismch) |(dc_expr_bsrc1_tseq_iswdup &~dc_cmpr_tseq_wdup1_req)) ); assign dc_inatv_flow_fade = dc_inatv_flow_ongo &(dc_fsm_cur==DPC_ST_IDLE);
  assign dc_inatv_flow_set = (dc_expr_bsrc0_tseq_vld &dc_expr_bsrc0_tseq_rdy_nxt &(dc_expr_bsrc0_tseq_inatv |(dc_expr_bsrc0_tseq_head.info.seqt==`D_NVMC_DMA_COMNT_CLR)) &(|(dc_expr_bsrc0_tseq_head[CID_W-1:0]^dc_inatv_flow_dmacid))); assign dc_req_bsrc0_dmacid = dc_cur_bsrc0_tseq_head.info.dmacid;
  assign dc_skip_ibuf1_seg_rls_en = (dc_expr_bsrc1_tseq_vld &dc_inatv_bsrc1_tseq_rdy) &~(dc_expr_bsrc1_tseq_isclr |dc_expr_bsrc1_tseq_iswdup); assign dc_skip_ibuf1_seg_rls_idx = (dc_expr_bsrc1_tseq_head.info.umdata_seg);
  assign ibuf0_pop_en = dc_bsrc_fch_ongo; assign ibuf0_seg_rls_idx = ibuf0_pop_seg;
  assign ibuf0_tseq_full = dc_bsrc0_etr_busy; assign ibuf1_pop_en = dc_bsrc_fch_ongo;
  assign ibuf1_tseq_full = dc_bsrc1_etr_busy; assign sm0ecc_tseq_din = dc_cur_bsrc0_tseq_head.info.dmacid;
  assign sm1ecc_tseq_din = dc_cur_bsrc1_tseq_head.info.dmacid;

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n) cmpr_tseq_push <= 1'b0; else cmpr_tseq_push <= dc_cmpr_tseq_push_nxt;
    if(!rst_n) dc_bsrc0_etr_busy <= 1'b0; else if(ibuf0_tseq_push |dc_bsrc0_tseq_push) dc_bsrc0_etr_busy <= ibuf0_tseq_push;
    if(!rst_n) dc_bsrc0_etr_cnfmd <= 1'b0; else if((dc_bsrc0_etr_busy &ibuf0_tseq_cnfm) |dc_bsrc0_tseq_push) dc_bsrc0_etr_cnfmd <= (dc_bsrc0_etr_busy &ibuf0_tseq_cnfm);
    if(!rst_n) dc_bsrc0_rtn_data <= {DATAW{1'b0}}; else if(ibuf0_pop_dvld) dc_bsrc0_rtn_data <= ibuf0_pop_data;
    if(!rst_n) dc_bsrc0_rtn_dvld <= 1'b0; else dc_bsrc0_rtn_dvld <= ibuf0_pop_dvld;
    if(!rst_n) dc_bsrc0_rtn_ecc_failed <= 1'b0; else if(dc_bsrc_fch_start) dc_bsrc0_rtn_ecc_failed <= 1'b0; else if(ibuf0_pop_dvld &ibuf0_pop_eccsts[1]) dc_bsrc0_rtn_ecc_failed <= 1'b1;
    if(!rst_n) dc_bsrc0_tseq_din <= {DPC_BSRC_TSEQW{1'b0}}; else if(ibuf0_tseq_push) begin dc_bsrc0_tseq_din.info <= ibuf0_tseq_din; dc_bsrc0_tseq_din.lba_ofst <= ibuf0_tseq_lbaidx; dc_bsrc0_tseq_din.umdata_sz <= ibuf0_tseq_lbasz; end
    if(!rst_n) dc_bsrc1_etr_busy <= 1'b0; else if(ibuf1_tseq_push |dc_bsrc1_tseq_push) dc_bsrc1_etr_busy <= ibuf1_tseq_push;
    if(!rst_n) dc_bsrc1_etr_cnfmd <= 1'b0; else if((dc_bsrc1_etr_busy &ibuf1_tseq_cnfm) |dc_bsrc1_tseq_push) dc_bsrc1_etr_cnfmd <= (dc_bsrc1_etr_busy &ibuf1_tseq_cnfm);
    if(!rst_n) dc_bsrc1_rtn_data <= {DATAW{1'b0}}; else if(ibuf1_pop_dvld) dc_bsrc1_rtn_data <= ibuf1_pop_data;
    if(!rst_n) dc_bsrc1_rtn_dvld <= 1'b0; else dc_bsrc1_rtn_dvld <= ibuf1_pop_dvld;
    if(!rst_n) dc_bsrc1_rtn_ecc_failed <= 1'b0; else if(dc_bsrc_fch_start) dc_bsrc1_rtn_ecc_failed <= 1'b0; else if(ibuf1_pop_dvld &ibuf1_pop_eccsts[1]) dc_bsrc1_rtn_ecc_failed <= 1'b1;
    if(!rst_n) dc_bsrc1_tseq_din <= {DPC_BSRC_TSEQW{1'b0}}; else if(ibuf1_tseq_push) begin dc_bsrc1_tseq_din.info <= ibuf1_tseq_din; dc_bsrc1_tseq_din.lba_ofst <= ibuf1_tseq_lbaidx; dc_bsrc1_tseq_din.umdata_sz <= ibuf1_tseq_lbasz; end
    if(!rst_n) dc_bsrc_cmpr_done <= 1'b0; else if(dc_bsrc_fch_start) dc_bsrc_cmpr_done <= 1'b0; else if(dc_bsrc_cmpr_last) dc_bsrc_cmpr_done <= 1'b1;
    if(!rst_n) dc_bsrc_cmpr_err_lch <= 1'b0; else if(dc_bsrc_cmpr_start) dc_bsrc_cmpr_err_lch <= 1'b0; else if(dc_bsrc_cmpr_ongo &dc_bsrc_cmpr_err_hit) dc_bsrc_cmpr_err_lch <= 1'b1;
    if(!rst_n) dc_bsrc_cmpr_last_d <= 1'b0; else dc_bsrc_cmpr_last_d <= dc_bsrc_cmpr_last;
    if(!rst_n) dc_bsrc_cmpr_ongo <= 1'b0; else if(dc_bsrc_cmpr_start &~ibuf0_pop_ord_empty &~ibuf1_pop_ord_empty) dc_bsrc_cmpr_ongo <= 1'b1; else if(dc_bsrc_cmpr_last) dc_bsrc_cmpr_ongo <= 1'b0;
    if(!rst_n) dc_bsrc_fch_cyc_cnt <= {(13-DPC_ALSB){1'b0}}; else if(dc_bsrc_fch_start) dc_bsrc_fch_cyc_cnt <= {(13-DPC_ALSB){1'b0}}; else if(dc_bsrc_fch_ongo) dc_bsrc_fch_cyc_cnt <= dc_bsrc_fch_cyc_cnt +1'b1;
    if(!rst_n) dc_bsrc_fch_cyc_max <= {(13-DPC_ALSB){1'b0}}; else if(dc_bsrc_fch_start) dc_bsrc_fch_cyc_max <= dc_bsrc_fch_cyc_max_nxt[13-DPC_ALSB-1:0];
    if(!rst_n) dc_bsrc_fch_ongo <= 1'b0; else if(dc_bsrc_fch_start) dc_bsrc_fch_ongo <= 1'b1; else if(dc_bsrc_fch_last) dc_bsrc_fch_ongo <= 1'b0;
    if(!rst_n) dc_bsrc_fch_start_req <= 1'b0; else if(ibuf1_pop_ord_sel &~dc_inatv_bsrc1_clring) dc_bsrc_fch_start_req <= 1'b1; else if(dc_bsrc_fch_start) dc_bsrc_fch_start_req <= 1'b0;
    if(!rst_n) dc_bsrc_tail_strb <= {DPC_DBN{1'b0}}; else if(dc_bsrc_fch_start) begin dc_bsrc_tail_strb <= dc_bsrc_tail_strb_nxt; end
    if(!rst_n) dc_cmpr_tseq_actv_head <= {CMPR_TSEQW{1'b0}}; else if(dc_cmpr_succ_push_ris |dc_cmpr_fail_push_ris) begin dc_cmpr_tseq_actv_head.bsrc1_done <= ~dc_bsrc_cmpr_err_lch; dc_cmpr_tseq_actv_head.bsrc0_done <= ~dc_bsrc_cmpr_err_lch; dc_cmpr_tseq_actv_head.failed <= dc_bsrc_cmpr_err_lch; dc_cmpr_tseq_actv_head.dmacid <= dc_req_bsrc0_dmacid; end
    if(!rst_n) dc_cmpr_tseq_actv_req <= 1'b0; else if(dc_cmpr_succ_push_ris |dc_cmpr_fail_push_ris) dc_cmpr_tseq_actv_req <= 1'b1; else if(cmpr_tseq_push &(dc_cmpr_tseq_src_sel==DPC_OTSEQ_SEL_ACTV)) dc_cmpr_tseq_actv_req <= 1'b0;
    if(!rst_n) dc_cmpr_tseq_head <= {CMPR_TSEQW{1'b0}}; else if(dc_cmpr_tseq_push_nxt) begin case(dc_cmpr_tseq_src_sel_nxt) DPC_OTSEQ_SEL_ACTV: dc_cmpr_tseq_head <= dc_cmpr_tseq_actv_head; DPC_OTSEQ_SEL_WDUP0: begin dc_cmpr_tseq_head.failed <= 1'b0; dc_cmpr_tseq_head.bsrc1_done <= 1'b0; dc_cmpr_tseq_head.bsrc0_done <= 1'b1; dc_cmpr_tseq_head.dmacid <= dc_cmpr_tseq_wdup0_dmacid; end DPC_OTSEQ_SEL_WDUP1: begin dc_cmpr_tseq_head.failed <= 1'b0; dc_cmpr_tseq_head.bsrc1_done <= 1'b1; dc_cmpr_tseq_head.bsrc0_done <= 1'b0; dc_cmpr_tseq_head.dmacid <= dc_cmpr_tseq_wdup1_dmacid; end default: dc_cmpr_tseq_head <= {CMPR_TSEQW{1'b0}}; endcase end
    if(!rst_n) dc_cmpr_tseq_src_sel <= 2'h0; else dc_cmpr_tseq_src_sel <= dc_cmpr_tseq_src_sel_nxt;
    if(!rst_n) dc_cmpr_tseq_wdup0_dmacid <= {CID_W{1'b0}}; else if(dc_cmpr_wdup0_push_ris) dc_cmpr_tseq_wdup0_dmacid <= dc_expr_bsrc0_tseq_head.info.dmacid;
    if(!rst_n) dc_cmpr_tseq_wdup0_req <= 1'b0; else if(dc_cmpr_wdup0_push_ris) dc_cmpr_tseq_wdup0_req <= 1'b1; else if(cmpr_tseq_push &(dc_cmpr_tseq_src_sel==DPC_OTSEQ_SEL_WDUP0)) dc_cmpr_tseq_wdup0_req <= 1'b0;
    if(!rst_n) dc_cmpr_tseq_wdup1_dmacid <= {CID_W{1'b0}}; else if(dc_cmpr_wdup1_push_ris) dc_cmpr_tseq_wdup1_dmacid <= dc_expr_bsrc1_tseq_head.info.dmacid;
    if(!rst_n) dc_cmpr_tseq_wdup1_req <= 1'b0; else if(dc_cmpr_wdup1_push_ris) dc_cmpr_tseq_wdup1_req <= 1'b1; else if(cmpr_tseq_push &(dc_cmpr_tseq_src_sel==DPC_OTSEQ_SEL_WDUP1)) dc_cmpr_tseq_wdup1_req <= 1'b0;
    if(!rst_n) dc_cur_bsrc0_tseq_head <= {DPC_BSRC_TSEQW{1'b0}}; else if(dc_expr_bsrc0_tseq_vld &dc_expr_bsrc0_tseq_rdy &~(dc_expr_bsrc0_tseq_isclr |dc_expr_bsrc0_tseq_iswdup)) dc_cur_bsrc0_tseq_head <= dc_expr_bsrc0_tseq_data;
    if(!rst_n) dc_cur_bsrc1_tseq_head <= {DPC_BSRC_TSEQW{1'b0}}; else if(dc_expr_bsrc1_tseq_vld &dc_expr_bsrc1_tseq_rdy &~(dc_expr_bsrc1_tseq_isclr |dc_expr_bsrc1_tseq_iswdup)) dc_cur_bsrc1_tseq_head <= dc_expr_bsrc1_tseq_data;
    if(!rst_n) begin dc_fsm_cur <= DPC_ST_IDLE; dc_expr_bsrc0_tseq_rdy <= 1'b0; dc_actv_bsrc1_tseq_rdy <= 1'b0; ibuf0_pop_arb_req <= 1'b0; ibuf1_pop_arb_req <= 1'b0; ibuf0_pop_seg <= {IBUF_SEG_NUMW{1'b0}}; ibuf1_pop_seg <= {IBUF_SEG_NUMW{1'b0}}; ibuf0_seg_rls_en <= 1'b0; ibuf0_pop_ord_sel <= 1'b0; ibuf1_pop_ord_sel <= 1'b0; end else begin dc_fsm_cur <= dc_fsm_nxt; dc_expr_bsrc0_tseq_rdy <= dc_expr_bsrc0_tseq_rdy_nxt; dc_actv_bsrc1_tseq_rdy <= dc_actv_bsrc1_tseq_rdy_nxt; ibuf0_pop_arb_req <= dc_ibuf0_pop_arb_req_nxt; ibuf1_pop_arb_req <= dc_ibuf1_pop_arb_req_nxt; ibuf0_pop_seg <= dc_ibuf0_pop_seg_nxt; ibuf1_pop_seg <= dc_ibuf1_pop_seg_nxt; ibuf0_seg_rls_en <= dc_ibuf0_seg_rls_en_nxt; ibuf0_pop_ord_sel <= dc_ibuf0_pop_ord_sel_nxt; ibuf1_pop_ord_sel <= dc_ibuf1_pop_ord_sel_nxt; end
    if(!rst_n) dc_ibuf0_pop_seg_dtct <= 1'b0; else if(dc_ibuf0_seg_rls_en_nxt) dc_ibuf0_pop_seg_dtct <= 1'b0; else if(dc_expr_bsrc0_tseq_vld &dc_expr_bsrc0_tseq_rdy_nxt &~(dc_expr_bsrc0_tseq_isclr |dc_expr_bsrc0_tseq_iswdup)) dc_ibuf0_pop_seg_dtct <= 1'b1;
    if(!rst_n) dc_ibuf1_pop_seg_dtct <= 1'b0; else if(dc_ibuf1_seg_rls_en_nxt) dc_ibuf1_pop_seg_dtct <= 1'b0; else if(dc_expr_bsrc1_tseq_vld &(dc_actv_bsrc1_tseq_rdy_nxt |dc_inatv_bsrc1_tseq_rdy_nxt) &~(dc_expr_bsrc1_tseq_isclr |dc_expr_bsrc1_tseq_iswdup)) dc_ibuf1_pop_seg_dtct <= 1'b1;
    if(!rst_n) dc_inatv_bsrc1_clring <= 1'b0; else if(dc_inatv_flow_set) dc_inatv_bsrc1_clring <= 1'b1; else if(dc_expr_bsrc1_tseq_vld &(dc_inatv_bsrc1_mismch |dc_expr_bsrc1_tseq_isclr)) dc_inatv_bsrc1_clring <= 1'b0;
    if(!rst_n) dc_inatv_bsrc1_early <= 1'b0; else if(dc_inatv_flow_set |dc_req_bsrc0_cmd_done) dc_inatv_bsrc1_early <= 1'b0; else if(~dc_inatv_flow_ongo &~dc_req_bsrc0_cmd_done &dc_expr_bsrc1_tseq_vld &dc_expr_bsrc1_tseq_rdy &dc_expr_bsrc1_tseq_isclr &(~|(dc_expr_bsrc1_tseq_head.info.dmacid^dc_req_bsrc0_dmacid)) ) dc_inatv_bsrc1_early <= 1'b1;
    if(!rst_n) dc_inatv_bsrc1_tseq_rdy <= 1'b0; else dc_inatv_bsrc1_tseq_rdy <= dc_inatv_bsrc1_tseq_rdy_nxt;
    if(!rst_n) dc_inatv_flow_dmacid <= {CID_W{1'b0}}; else if(dc_inatv_flow_set) dc_inatv_flow_dmacid <= dc_expr_bsrc0_tseq_head.info.dmacid;
    if(!rst_n) dc_inatv_flow_ongo <= 1'b0; else if(dc_inatv_flow_set) dc_inatv_flow_ongo <= 1'b1; else if(dc_inatv_flow_fade) dc_inatv_flow_ongo <= 1'b0;
    if(!rst_n) dc_req_bsrc0_cmd_done <= 1'b0; else if( dc_expr_bsrc0_tseq_vld &dc_expr_bsrc0_tseq_rdy &~dc_expr_bsrc0_tseq_iswdup ) dc_req_bsrc0_cmd_done <= dc_expr_bsrc0_tseq_isclr | (~dc_expr_bsrc0_tseq_isclr &dc_expr_bsrc0_tseq_head.info.last_lba) ;
    if(!rst_n) ibuf1_seg_rls_en <= 1'b0; else ibuf1_seg_rls_en <= dc_ibuf1_seg_rls_en_nxt;
    if(!rst_n) ibuf1_seg_rls_idx <= {IBUF_SEG_NUMW{1'b0}}; else if(dc_bsrc_cmpr_last_d) ibuf1_seg_rls_idx <= dc_cur_bsrc1_tseq_head.info.umdata_seg[IBUF_SEG_NUMW-1:0]; else if(dc_skip_ibuf1_seg_rls_en) ibuf1_seg_rls_idx <= dc_skip_ibuf1_seg_rls_idx[IBUF_SEG_NUMW-1:0];
    if(!rst_n) sm0ecc_tseq_push <= 1'b0; else if(dc_fsm_cur==DPC_ST_QLB) sm0ecc_tseq_push <= ~dc_bsrc0_rtn_ecc_failed &(ibuf0_pop_dvld &ibuf0_pop_eccsts[1]);
    if(!rst_n) sm1ecc_tseq_push <= 1'b0; else if(dc_fsm_cur==DPC_ST_QLB) sm1ecc_tseq_push <= ~dc_bsrc1_rtn_ecc_failed &(ibuf1_pop_dvld &ibuf1_pop_eccsts[1]);
  end

  always_comb begin dc_fsm_nxt = dc_fsm_cur; dc_expr_bsrc0_tseq_rdy_nxt = 1'b0; dc_actv_bsrc1_tseq_rdy_nxt = 1'b0; dc_ibuf0_pop_arb_req_nxt = ibuf0_pop_arb_req;
  dc_ibuf1_pop_arb_req_nxt = ibuf1_pop_arb_req; dc_ibuf0_pop_seg_nxt = ibuf0_pop_seg; dc_ibuf1_pop_seg_nxt = ibuf1_pop_seg; dc_ibuf0_seg_rls_en_nxt = 1'b0;
  dc_ibuf0_pop_ord_sel_nxt = 1'b0; dc_ibuf1_pop_ord_sel_nxt = 1'b0; case(dc_fsm_cur) DPC_ST_IDLE: begin if(dc_expr_bsrc0_tseq_vld &~dc_expr_bsrc0_tseq_rdy
  &~dc_inatv_bsrc1_clring &~dc_expr_bsrc0_tseq_iswdup) begin dc_fsm_nxt = DPC_ST_IBUF0; dc_expr_bsrc0_tseq_rdy_nxt = 1'b1; dc_ibuf0_pop_arb_req_nxt = 1'b1;
  dc_ibuf0_pop_seg_nxt = dc_expr_bsrc0_tseq_head.info.umdata_seg[IBUF_SEG_NUMW-1:0]; dc_ibuf1_pop_arb_req_nxt = 1'b0; end else begin dc_expr_bsrc0_tseq_rdy_nxt =
  ~dc_expr_bsrc0_tseq_rdy &dc_expr_bsrc0_tseq_vld &(dc_expr_bsrc0_tseq_iswdup &~dc_cmpr_tseq_wdup0_req); dc_ibuf0_pop_arb_req_nxt = 1'b0; dc_ibuf1_pop_arb_req_nxt =
  1'b0; end end DPC_ST_IBUF0: begin if(~dc_inatv_flow_ongo &ibuf0_pop_arb_ack) begin if(dc_inatv_bsrc1_early) begin dc_fsm_nxt = DPC_ST_IDLE;
  dc_ibuf0_seg_rls_en_nxt = 1'b1; dc_ibuf0_pop_ord_sel_nxt = 1'b0; dc_ibuf1_pop_arb_req_nxt = 1'b0; end else begin dc_fsm_nxt = DPC_ST_IBUF1;
  dc_ibuf0_seg_rls_en_nxt = 1'b0; dc_ibuf0_pop_ord_sel_nxt = 1'b1; dc_ibuf1_pop_arb_req_nxt = dc_expr_bsrc1_tseq_vld; end dc_ibuf0_pop_seg_nxt = ibuf0_pop_seg;
  dc_expr_bsrc0_tseq_rdy_nxt = 1'b0; end else if(dc_inatv_flow_ongo) begin if(dc_expr_bsrc0_tseq_vld) begin if(dc_inatv_bsrc0_mismch) begin dc_fsm_nxt =
  DPC_ST_IDLE; dc_expr_bsrc0_tseq_rdy_nxt = 1'b0; end else if(~dc_expr_bsrc0_tseq_rdy) begin dc_fsm_nxt = dc_expr_bsrc0_tseq_isclr? DPC_ST_IDLE: DPC_ST_IBUF0;
  dc_expr_bsrc0_tseq_rdy_nxt = ~(dc_expr_bsrc0_tseq_iswdup &dc_cmpr_tseq_wdup0_req); dc_ibuf0_pop_seg_nxt =
  dc_expr_bsrc0_tseq_head.info.umdata_seg[IBUF_SEG_NUMW-1:0]; dc_ibuf0_seg_rls_en_nxt = ~(dc_expr_bsrc0_tseq_isclr |dc_expr_bsrc0_tseq_iswdup); end else begin
  dc_expr_bsrc0_tseq_rdy_nxt = 1'b0; dc_ibuf0_seg_rls_en_nxt = dc_ibuf0_pop_seg_dtct; end dc_ibuf0_pop_arb_req_nxt = 1'b0; end else begin dc_expr_bsrc0_tseq_rdy_nxt
  = 1'b0; dc_ibuf0_seg_rls_en_nxt = dc_ibuf0_pop_seg_dtct; dc_ibuf0_pop_arb_req_nxt = 1'b0; end end end DPC_ST_IBUF1: begin if(dc_expr_bsrc1_tseq_vld
  &ibuf1_pop_arb_ack &(~dc_expr_bsrc1_tseq_rdy) &(~dc_expr_bsrc0_tseq_rdy)) begin if(~|(dc_expr_bsrc1_tseq_head.info.dmacid^dc_req_bsrc0_dmacid)) begin
  if(dc_expr_bsrc1_tseq_isclr) begin dc_fsm_nxt = DPC_ST_IDLE; dc_ibuf1_pop_ord_sel_nxt = 1'b0; dc_ibuf0_seg_rls_en_nxt = 1'b1; dc_ibuf1_pop_arb_req_nxt = 1'b0; end
  else begin dc_fsm_nxt = DPC_ST_QLB; dc_ibuf1_pop_ord_sel_nxt = 1'b1; dc_ibuf0_seg_rls_en_nxt = 1'b0; dc_ibuf1_pop_arb_req_nxt = 1'b1; end end
  dc_actv_bsrc1_tseq_rdy_nxt = ~(dc_expr_bsrc1_tseq_iswdup &dc_cmpr_tseq_wdup1_req); dc_ibuf1_pop_seg_nxt =
  dc_expr_bsrc1_tseq_head.info.umdata_seg[IBUF_SEG_NUMW-1:0]; end else begin dc_actv_bsrc1_tseq_rdy_nxt = 1'b0; dc_ibuf1_pop_seg_nxt = ibuf1_pop_seg;
  dc_ibuf1_pop_arb_req_nxt = dc_expr_bsrc1_tseq_vld; end end DPC_ST_QLB: begin if(dc_bsrc_cmpr_last_d) begin dc_fsm_nxt = DPC_ST_IDLE; dc_ibuf0_seg_rls_en_nxt =
  1'b1; end else begin dc_fsm_nxt = DPC_ST_QLB; dc_ibuf0_seg_rls_en_nxt = 1'b0; end end default: dc_fsm_nxt = dc_fsm_cur; endcase end

  nvmc_dma_cmn_tseq_loader #(
    .ABDN_TSEQW(ABDN_TSEQW ), .CID_W(CID_W ),
    .PAYLD_DEPTH(IBUF_TSEQ_DEP ), .PAYLD_TSEQW(DPC_BSRC_TSEQW ),
    .TYPE_HEAD(`D_NVMC_DMA_COMNT_HEAD), .TYPE_SIZE(4 ),
    .TYPE_WDUP(`D_NVMC_DMA_COMNT_WDUP)
  ) u_dpc_b0_ldr (
    .abdn_flush_en(1'b0 ), .abdn_tseq_din(abdn_tseq_din ), .abdn_tseq_full(abdn_tseq_full ),
    .abdn_tseq_push(abdn_tseq_push ), .chker_alive(), .clk(clk ),
    .expr_tseq_data(dc_expr_bsrc0_tseq_data ), .expr_tseq_inatv(dc_expr_bsrc0_tseq_inatv ), .expr_tseq_isclr(dc_expr_bsrc0_tseq_isclr ),
    .expr_tseq_iswdup(dc_expr_bsrc0_tseq_iswdup), .expr_tseq_rdy(dc_expr_bsrc0_tseq_rdy ), .expr_tseq_vld(dc_expr_bsrc0_tseq_vld ),
    .payld_alive(), .payld_suspend(1'b0 ), .payld_tseq_din(dc_bsrc0_tseq_din ),
    .payld_tseq_full(dc_bsrc0_tseq_full ), .payld_tseq_push(dc_bsrc0_tseq_push ), .rst_n(rst_n )
  );
  nvmc_dma_cmn_tseq_loader #(
    .ABDN_TSEQW(ABDN_TSEQW ), .CID_W(CID_W ),
    .PAYLD_DEPTH(IBUF_TSEQ_DEP ), .PAYLD_TSEQW(DPC_BSRC_TSEQW ),
    .TYPE_HEAD(`D_NVMC_DMA_COMNT_HEAD), .TYPE_SIZE(4 ),
    .TYPE_WDUP(`D_NVMC_DMA_COMNT_WDUP)
  ) u_dpc_b1_ldr (
    .abdn_flush_en(1'b0 ), .abdn_tseq_din(abdn_tseq_din ), .abdn_tseq_full(),
    .abdn_tseq_push(abdn_tseq_push ), .chker_alive(), .clk(clk ),
    .expr_tseq_data(dc_expr_bsrc1_tseq_data ), .expr_tseq_inatv(dc_expr_bsrc1_tseq_inatv ), .expr_tseq_isclr(dc_expr_bsrc1_tseq_isclr ),
    .expr_tseq_iswdup(dc_expr_bsrc1_tseq_iswdup), .expr_tseq_rdy(dc_expr_bsrc1_tseq_rdy ), .expr_tseq_vld(dc_expr_bsrc1_tseq_vld ),
    .payld_alive(), .payld_suspend(1'b0 ), .payld_tseq_din(dc_bsrc1_tseq_din ),
    .payld_tseq_full(dc_bsrc1_tseq_full ), .payld_tseq_push(dc_bsrc1_tseq_push ), .rst_n(rst_n )
  );

generate
  if(DATAW[8:0]==9'd256) begin: G_T256
    always_comb begin
      if(dc_cur_bsrc0_tseq_head.umdata_sz[4:0] == 5'd0)
        dc_bsrc_tail_strb_nxt = {{(DPC_DBN-32){1'b0}}, 32'hffff_ffff};
      else
        dc_bsrc_tail_strb_nxt = {{(DPC_DBN-32){1'b0}}, (32'hffff_ffff >> (32 - dc_cur_bsrc0_tseq_head.umdata_sz[4:0]))};
    end
    for(dc_bti=0; dc_bti<32; dc_bti=dc_bti+1) begin: G_M256
      assign dc_bsrc_tail_mask[dc_bti*8+:8] = dc_bsrc_cmpr_last ? {8{dc_bsrc_tail_strb[dc_bti]}} : 8'hff;
    end
  end else if(DATAW[9:0]==10'd512) begin: G_T512
    always_comb begin
      if(dc_cur_bsrc0_tseq_head.umdata_sz[5:0] == 6'd0)
        dc_bsrc_tail_strb_nxt = {{(DPC_DBN-64){1'b0}}, 64'hffff_ffff_ffff_ffff};
      else
        dc_bsrc_tail_strb_nxt = {{(DPC_DBN-64){1'b0}}, (64'hffff_ffff_ffff_ffff >> (64 - dc_cur_bsrc0_tseq_head.umdata_sz[5:0]))};
    end
    for(dc_bti=0; dc_bti<64; dc_bti=dc_bti+1) begin: G_M512
      assign dc_bsrc_tail_mask[dc_bti*8+:8] = dc_bsrc_cmpr_last ? {8{dc_bsrc_tail_strb[dc_bti]}} : 8'hff;
    end
  end
endgenerate

endmodule
