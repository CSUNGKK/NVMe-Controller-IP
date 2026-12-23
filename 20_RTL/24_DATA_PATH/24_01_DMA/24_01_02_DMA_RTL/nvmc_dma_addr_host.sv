`include "nvmc_dma_def.svh"

module nvmc_dma_addr_host #(
  parameter DPTR_TSEQ_DEP = 4,
  parameter DPTR_TSEQW    = `D_NVMC_DMA_DPTR_TSEQW,
  parameter ADDR_TSEQW    = `D_NVMC_DMA_ADDR_TSEQW,
  parameter ABDN_TSEQW    = `D_NVMC_DMA_ABDN_TSEQW,
  parameter WDUP_TSEQW    = `D_NVMC_DMA_WDUP_TSEQW,
  parameter BUSERR_TSEQW  = `D_NVMC_DMA_BUSERR_TSEQW,
  parameter HPTRERR_TSEQW = `D_NVMC_DMA_HPTRERR_TSEQW,
  parameter CID_W         = `D_NVMC_DMA_CID_W,
  parameter CTRL_NUM_W    = `D_NVMC_DMA_MAX_CTRL_NUM_LOG2,
  parameter CMB_IFOW      = 7,
  parameter PMR_IFOW      = 3,
  parameter WR_HOST_MODE  = 0
)(
  output logic cmd_dptr_true, output logic [1:0] cmd_dptr_type,
  output logic [127:0] cmd_dptr_value, output logic [31:0] cmd_dptr_size,
  output logic cmd_mptr_true, output logic [63:0] cmd_mptr_value,
  output logic [31:0] cmd_mptr_size, output logic cmd_from_cmb,
  output logic cmd_port_id, output logic [CTRL_NUM_W-1:0] cmd_ctrl_id,
  output logic [CID_W-1:0] cmd_index, output logic cmd_valid,
  input cmd_ready, output logic cmd_discard,
  input cmd_rslt_done, input [63:0] rslt_dblk_addr,
  input [31:0] rslt_dblk_size, input [1:0] rslt_dblk_axcmb,
  input rslt_dblk_last, input rslt_dblk_vld,
  output logic rslt_dblk_rdy, input [63:0] rslt_mblk_addr,
  input [31:0] rslt_mblk_size, input [1:0] rslt_mblk_axcmb,
  input rslt_mblk_last, input rslt_mblk_vld,
  output logic rslt_mblk_rdy, input [28:0] rslt_err_info,
  input rslt_err_vld, output logic rslt_err_rdy,
  output logic [3:0] cmd_prop_mps, output logic [63:0] cmd_cmb_saddr,
  output logic [63:0] cmd_cmb_eaddr, output logic [6:0] cmd_cmb_info,
  output logic [63:0] cmd_pmr_saddr, output logic [63:0] cmd_pmr_eaddr,
  output logic [2:0] cmd_pmr_info, output logic [31:0] cmd_idntf_sgls,
  output logic dptr_tseq_full, input [DPTR_TSEQW-1:0] dptr_tseq_din,
  input dptr_tseq_push, input dptr_tseq_suspd,
  input addr_tseq_full, output logic [ADDR_TSEQW-1:0] addr_tseq_din,
  output logic addr_tseq_push, input buserr_tseq_full,
  output logic [BUSERR_TSEQW-1:0] buserr_tseq_din, output logic buserr_tseq_push,
  input ptrerr_tseq_full, output logic [HPTRERR_TSEQW-1:0] ptrerr_tseq_din,
  output logic ptrerr_tseq_push, output logic [CID_W-1:0] ptrdone_dmacid,
  output logic ptrdone_set, output logic abdn_tseq_full,
  input [ABDN_TSEQW-1:0] abdn_tseq_din, input abdn_tseq_push,
  output logic wdup_tseq_full, input [WDUP_TSEQW-1:0] wdup_tseq_din,
  input wdup_tseq_push, output logic [CTRL_NUM_W-1:0] scfg_lkup_addr,
  output logic scfg_lkup_req, input scfg_lkup_ack,
  input [3:0] scfg_lkup_mps, input [7:0] scfg_lkup_sgls8b,
  input [51:0] scfg_lkup_cmbsa, input [51:0] scfg_lkup_cmbea,
  input [CMB_IFOW-1:0] scfg_lkup_cmbifo, input [51:0] scfg_lkup_pmrsa,
  input [51:0] scfg_lkup_pmrea, input [PMR_IFOW-1:0] scfg_lkup_pmrifo,
  input clk, input rst_n
);
localparam LP_WR = WR_HOST_MODE;
  `define NVMC_DMA_DEF_STRUCT
`include "nvmc_dma_def.svh"
`undef NVMC_DMA_DEF_STRUCT
  localparam [1:0] LP_SEL_ACT = 2'h0, LP_SEL_OBIT = 2'h1,
                   LP_SEL_ABOR = 2'h2, LP_SEL_WDUP = 2'h3;
  localparam LP_HOST = 1;
  localparam LP_DPTR_SN = `D_NVMC_DMA_HDPTR_TNUM;
  localparam LP_LINT = 1'b0;
  localparam [2:0] ST_IDLE = 3'd6, ST_CMD = 3'd5, ST_HHEAD = 3'd2,
                   ST_RLOAD = 3'd1, ST_BPUSH = 3'd4, ST_DONE = 3'd0;

  logic [2:0] fsm_q, fsm_d;
  logic [CID_W-1:0] ah_cur_ongo_dmacid, ah_inatv_flow_dmacid, ah_addr_tseq_obit_dmacid, ah_impt_alms_obit_cid;
  buserr_tseq_t ah_buserr_tseq_din_s;
  hptrerr_tseq_t ah_ptrerr_tseq_din_s;
  dptr_tseq_head_t ah_extn_dptr_tseq_din, ah_expr_dptr_tseq_head, ah_cur_dptr_info_head;
  addr_tseq_head_t ah_addr_tseq_actv_head, ah_addr_tseq_actv_head_nxt;
  dptr_tseq_datal_t ah_expr_dptr_tseq_datal, ah_cur_dptr_info_datal;
  dptr_tseq_datah_t ah_expr_dptr_tseq_datah, ah_cur_dptr_info_datah;
  dptr_tseq_meta_t ah_expr_dptr_tseq_meta, ah_cur_dptr_info_meta;
  addr_tseq_body_t ah_addr_tseq_actv_body;
  wdup_tseq_head_t ah_wdup_tseq_head, ah_impt_wdup_tseq_head;
  logic [DPTR_TSEQW-1:0] ah_lc_dptr_tseq_din, ah_expr_dptr_tseq_data;
  logic [LP_DPTR_SN-1:0] ah_cur_dptr_info_vlds, ah_cur_dptr_info_set, ah_dptr_info_norm_set, ah_dptr_info_rapid_set;
  logic [ADDR_TSEQW-1:0] ah_addr_tseq_actv_din;
  logic [63:0] ah_addr_tseq_x_addr, ah_addr_tseq_x_addr_nxt, ah_pushed_dpart_stop_addr, ah_rslt_actv_blk_addr;
  logic [32:0] ah_cmd_umdat_req_remn, ah_cmd_dixmt_req_remn, ah_avl_rslt_umdat_size, ah_avl_rslt_umdat_size_nxa;
  logic [32:0] ah_avl_rslt_dixmt_size, ah_avl_rslt_dixmt_size_nxa;
  logic [31:0] ah_cur_dptr_info_ttl_us_bytes, ah_cur_dptr_info_ttl_mt_bytes, ah_avl_rslt_dpart_size, ah_rslt_actv_blk_size;
  logic [16:0] ah_cur_dptr_info_lba_num, ah_qlb_lba_ofst_a1;
  logic [15:0] ah_cur_dptr_info_dw2lba_num, ah_qlb_lba_ofst, ah_qlb_lba_ofst_nxt;
  logic [13:0] ah_qlb_umdat_req_max_nxt, ah_qlb_umdat_req_remn, ah_qlb_dixmt_req_remn;
  logic [12:0] ah_cur_dptr_info_lba_bytes, ah_addr_tseq_x_size, ah_addr_tseq_x_size_nxt, ah_qlb_dpart_req_remn;
  logic [12:0] ah_qlb_dixmt_req_max_nxt, ah_qlb_dixmt_req_max;
  logic [10:0] ah_dnstrm_dixmt_qwnum;
  logic [7:0] ah_cur_dptr_info_meta_bytes, ah_cmd_sgls_rdc;
  logic [64:0] ah_pushed_umdat_stop_addr, ah_pushed_dixmt_stop_addr;
  logic [WDUP_TSEQW-1:0] ah_addr_tseq_wdup_part, wdup_part_r;
  logic [1:0] ah_qlb_blk_type, ah_addr_tseq_src_sel_nxt, ah_addr_tseq_src_sel;
  logic [1:0] ah_addr_tseq_x_axcmb, ah_addr_tseq_x_axcmb_nxt, ah_rslt_actv_blk_axcmb;
  logic ah_extn_dptr_push_lock, ah_extn_dptr_tseq_push, ah_lc_dptr_tseq_push, ah_lc_dptr_tseq_full, ah_dptr_info_rapid_en;
  logic ah_expr_dptr_tseq_inatv, ah_expr_dptr_tseq_isclr, ah_expr_dptr_tseq_iswdup, ah_expr_dptr_tseq_vld;
  logic ah_expr_dptr_tseq_rdy, ah_actv_dptr_tseq_vld, ah_expr_dptr_tseq_rdy_nxt;
  logic ah_dptr_ldr_payld_alive, ah_dptr_ldr_chker_alive, ah_dptr_ldr_any_alive;
  logic ah_cur_dptr_head_set_d, ah_cur_dptr_pps_ud4k, ah_cur_dptr_pps_ud8k, ah_cur_dptr_spc_rapid_r, ah_cur_dptr_spc_rapid;
  logic ah_dptr_info_decode, ah_dptr_info_fade, ah_cur_dptr_info_dw2lba_tail;
  logic ah_inatv_flow_set, ah_inatv_flow_set_d, ah_inatv_flow_fade, ah_inatv_flow_ongo;
  logic ah_qlb_is_cmd_last, ah_qlb_tseq_done, ah_qlb_tseq_done_nxt, ah_cmd_last_lba_done, ah_cmd_last_lba_done_nxt;
  logic ah_addr_tseq_actv_req, ah_addr_tseq_actv_req_nxt, ah_addr_tseq_actv_sel, ah_addr_tseq_actv_sel_nxt;
  logic ah_addr_tseq_x_lba_end, ah_addr_tseq_x_lba_end_nxt, ah_addr_tseq_actv_push;
  logic ah_rslt_dpart_sel, ah_rslt_actv_blk_last, ah_rslt_actv_blk_vld, ah_rslt_actv_blk_rdy, ah_rslt_actv_blk_rdy_nxt;
  logic ah_qlb_umdat_prv_enough_al, ah_qlb_dpart_prv_enough_al, ah_qlb_umdat_prv_enough, ah_qlb_dpart_prv_enough;
  logic ah_pushed_qlb_head_ok, ah_qlb_dixmt_prv_enough_al, ah_qlb_dixmt_prv_enough;
  logic ah_addr_tseq_abor_raise, ah_addr_tseq_abor_req, ah_addr_tseq_obit_raise, ah_addr_tseq_obit_req;
  logic ah_addr_tseq_wdup_raise, ah_addr_tseq_wdup_req, wdup_req_r, ah_addr_tseq_push_nxt;
  logic ah_fcher_cmd_set, ah_fcher_cmd_set_nxt, ah_cmd_cfg_done, ah_cmd_discard_nxt, ah_cmd_cfg_done_nxt;
  logic ah_rslt_err_rdy_nxt, ah_cmd_rslt_done_lch, ah_scfg_lkup_done;
  logic ah_ptrdone_set_nxt0, ah_ptrdone_set_nxt1, ah_ptrdone_set_nxt2;
  logic ah_cmd_obit_clr, ah_cmd_obit_clr_nxt, ah_cmd_obit_raise, ah_cmd_obit_ocurd;
  logic ah_impt_alms_obit_hit, ah_impt_alms_obit_req, ah_impt_alms_obit_rls;
  logic ah_impt_cmd_obit_hit, ah_impt_cmd_obit_rls, ah_impt_cmd_obit_req;
  logic ah_impt_wdup_push_req, ah_impt_wdup_tseq_full, ah_impt_wdup_tseq_push;


  always_comb begin
    fsm_d = fsm_q;
    ah_expr_dptr_tseq_rdy_nxt = 1'b0;
    ah_fcher_cmd_set_nxt = 1'b0;
    ah_cmd_cfg_done_nxt = ah_cmd_cfg_done;
    ah_qlb_lba_ofst_nxt = ah_qlb_lba_ofst;
    ah_addr_tseq_actv_req_nxt = ah_addr_tseq_actv_req;
    ah_addr_tseq_actv_sel_nxt = ah_addr_tseq_actv_sel;
    ah_addr_tseq_actv_head_nxt = ah_addr_tseq_actv_head;
    ah_addr_tseq_x_addr_nxt = ah_addr_tseq_x_addr;
    ah_addr_tseq_x_size_nxt = ah_addr_tseq_x_size;
    ah_addr_tseq_x_lba_end_nxt = ah_addr_tseq_x_lba_end;
    ah_addr_tseq_x_axcmb_nxt = ah_addr_tseq_x_axcmb;
    ah_rslt_actv_blk_rdy_nxt = 1'b0;
    ah_qlb_tseq_done_nxt = 1'b0;
    ah_cmd_last_lba_done_nxt = ah_cmd_last_lba_done;
    ah_cmd_obit_clr_nxt = 1'b0;
    case (fsm_q)
      ST_IDLE: begin
        if ((ah_actv_dptr_tseq_vld | ah_cur_dptr_info_vlds[1]) & ~ah_inatv_flow_ongo
            & ~(ah_addr_tseq_abor_req | ah_addr_tseq_obit_req | ah_cmd_obit_clr)) begin
          fsm_d = ST_CMD;
          ah_expr_dptr_tseq_rdy_nxt = ah_expr_dptr_tseq_vld;
        end else if (ah_expr_dptr_tseq_vld & ~ah_expr_dptr_tseq_rdy) begin
          if (ah_expr_dptr_tseq_iswdup)
            ah_expr_dptr_tseq_rdy_nxt = ~ah_addr_tseq_wdup_req;
          else
            ah_expr_dptr_tseq_rdy_nxt = ah_inatv_flow_ongo
                                      & ~(|(ah_expr_dptr_tseq_head.dmacid ^ ah_inatv_flow_dmacid));
        end
        ah_cmd_cfg_done_nxt = 1'b0;
      end
      ST_CMD: begin
        if ((&ah_cur_dptr_info_vlds) & ah_scfg_lkup_done) begin
          if (ah_cmd_cfg_done | (ah_fcher_cmd_set & (cmd_ready | ah_cur_dptr_spc_rapid))) begin
            fsm_d = ah_cur_dptr_spc_rapid ? ST_RLOAD : ST_HHEAD;
            ah_qlb_lba_ofst_nxt = ah_fcher_cmd_set ? 16'h0 : ah_qlb_lba_ofst;
            ah_cmd_cfg_done_nxt = 1'b1;
            ah_addr_tseq_actv_sel_nxt = 1'b0;
            ah_addr_tseq_actv_head_nxt.ctrl_id  = ah_cur_dptr_info_head.ctrl_id;
            ah_addr_tseq_actv_head_nxt.port_id  = ah_cur_dptr_info_head.port_id;
            ah_addr_tseq_actv_head_nxt.last_lba = (
                (ah_fcher_cmd_set & (ah_cur_dptr_info_lba_num == 17'h1)) |
                (~ah_fcher_cmd_set & (ah_qlb_lba_ofst_a1 == ah_cur_dptr_info_lba_num))
              ) & (ah_qlb_blk_type != 2'h2);
            ah_addr_tseq_actv_head_nxt.md_dix    = ah_cur_dptr_info_head.md_true & ah_cur_dptr_info_head.mptr_true;
            ah_addr_tseq_actv_head_nxt.md_true   = ah_cur_dptr_info_head.md_true;
            ah_addr_tseq_actv_head_nxt.blk_type  = ah_qlb_blk_type;
            ah_addr_tseq_actv_head_nxt.md_size   = ah_cur_dptr_info_head.md_size;
            ah_addr_tseq_actv_head_nxt.lbas_log2 = ah_cur_dptr_info_head.lbas_log2;
            ah_addr_tseq_actv_head_nxt.lba_ofst  = ah_fcher_cmd_set ? 16'h0 : ah_qlb_lba_ofst;
            ah_addr_tseq_actv_head_nxt.seqt      = `D_NVMC_DMA_COMNT_HEAD;
            ah_addr_tseq_actv_head_nxt.dmacid    = ah_cur_dptr_info_head.dmacid;
            ah_addr_tseq_actv_req_nxt = 1'b1;
          end else if ((~ah_fcher_cmd_set & ah_impt_cmd_obit_req) | ah_impt_alms_obit_rls) begin
            fsm_d = ST_DONE;
            ah_cmd_cfg_done_nxt = 1'b0;
          end else begin
            ah_fcher_cmd_set_nxt = 1'b1;
          end
        end else if (ah_expr_dptr_tseq_vld) begin
          if (ah_expr_dptr_tseq_iswdup & ~ah_expr_dptr_tseq_rdy)
            ah_expr_dptr_tseq_rdy_nxt = ~ah_addr_tseq_wdup_req;
          else
            ah_expr_dptr_tseq_rdy_nxt = (~ah_cur_dptr_info_vlds[LP_DPTR_SN-1])
                                     & (~ah_dptr_info_norm_set[LP_DPTR_SN-1]);
        end
      end
      ST_HHEAD: begin
        if (ah_addr_tseq_actv_push & (~ah_addr_tseq_actv_sel)) begin
          fsm_d = ST_RLOAD;
          ah_addr_tseq_actv_req_nxt = 1'b0;
        end else begin
          ah_addr_tseq_actv_req_nxt = 1'b1;
        end
      end
      ST_RLOAD: begin
        if (|ah_avl_rslt_dpart_size) begin
          ah_addr_tseq_x_addr_nxt = (ah_cur_dptr_spc_rapid & (~|ah_avl_rslt_dpart_size[11:0])) ?
              ((ah_cur_dptr_pps_ud8k & ah_avl_rslt_dpart_size[12]) ? ah_cur_dptr_info_datah.ptr :
                                                              ah_cur_dptr_info_datal.ptr) :
              ah_pushed_dpart_stop_addr;
          ah_addr_tseq_x_axcmb_nxt = ah_addr_tseq_x_axcmb;
          if (ah_pushed_qlb_head_ok | (ah_addr_tseq_actv_push & (~ah_addr_tseq_actv_sel))) begin
            fsm_d = ST_BPUSH;
            ah_addr_tseq_actv_sel_nxt = 1'b1;
            ah_addr_tseq_actv_req_nxt = 1'b1;
          end else begin
            fsm_d = ST_RLOAD;
          end
          if (ah_qlb_dpart_prv_enough) begin
            ah_addr_tseq_x_size_nxt = ah_qlb_dpart_req_remn;
            ah_addr_tseq_x_lba_end_nxt = 1'b1;
          end else begin
            ah_addr_tseq_x_size_nxt = ah_avl_rslt_dpart_size[12:0];
            ah_addr_tseq_x_lba_end_nxt = 1'b0;
          end
        end else if (ah_rslt_actv_blk_vld & ah_rslt_actv_blk_rdy) begin
          fsm_d = ST_BPUSH;
          ah_addr_tseq_actv_sel_nxt = 1'b1;
          ah_addr_tseq_actv_req_nxt = 1'b1;
          ah_addr_tseq_x_addr_nxt = ah_rslt_actv_blk_addr;
          ah_addr_tseq_x_axcmb_nxt = ah_rslt_actv_blk_axcmb;
          if (ah_qlb_dpart_prv_enough_al) begin
            ah_addr_tseq_x_size_nxt = ah_qlb_dpart_req_remn;
            ah_addr_tseq_x_lba_end_nxt = 1'b1;
          end else begin
            ah_addr_tseq_x_size_nxt = ah_rslt_actv_blk_size[12:0];
            ah_addr_tseq_x_lba_end_nxt = 1'b0;
          end
        end else if (ah_cmd_obit_ocurd) begin
          fsm_d = ST_DONE;
          ah_rslt_actv_blk_rdy_nxt = 1'b1;
        end else begin
          ah_rslt_actv_blk_rdy_nxt = 1'b1;
        end
      end
      ST_BPUSH: begin
        if (ah_addr_tseq_actv_push) begin
          if (ah_addr_tseq_actv_sel) begin
            fsm_d = ah_addr_tseq_x_lba_end ? ST_DONE : ST_RLOAD;
            ah_addr_tseq_actv_req_nxt = 1'b0;
            ah_qlb_tseq_done_nxt = ah_addr_tseq_x_lba_end;
            ah_cmd_last_lba_done_nxt = ah_cmd_last_lba_done
                | (ah_addr_tseq_x_lba_end & ah_addr_tseq_actv_head.last_lba);
          end
        end else begin
          ah_addr_tseq_actv_req_nxt = 1'b1;
          ah_cmd_last_lba_done_nxt = ah_cmd_last_lba_done;
        end
      end
      ST_DONE: begin
        if (ah_cmd_obit_ocurd) begin
          fsm_d = ST_IDLE;
          ah_cmd_last_lba_done_nxt = 1'b0;
          ah_cmd_obit_clr_nxt = ah_cmd_obit_ocurd;
          ah_rslt_actv_blk_rdy_nxt = ah_cmd_obit_ocurd;
          ah_cmd_cfg_done_nxt = 1'b0;
        end else if (ah_qlb_is_cmd_last) begin
          fsm_d = ah_cmd_rslt_done_lch ? ST_IDLE : fsm_q;
          ah_cmd_last_lba_done_nxt = ah_cmd_rslt_done_lch ? 1'b0 : ah_cmd_last_lba_done;
          ah_rslt_actv_blk_rdy_nxt = ~ah_cmd_rslt_done_lch;
          ah_cmd_cfg_done_nxt = 1'b0;
        end else begin
          fsm_d = ST_CMD;
          ah_cmd_last_lba_done_nxt = ah_cmd_last_lba_done;
          ah_qlb_lba_ofst_nxt = (ah_addr_tseq_actv_head.blk_type != 2'h2) ?
                             ah_qlb_lba_ofst + 1'b1 : ah_qlb_lba_ofst;
        end
      end
      default: fsm_d = ST_IDLE;
    endcase
  end

  assign ah_expr_dptr_tseq_head = ah_expr_dptr_tseq_data, ah_expr_dptr_tseq_datal = ah_expr_dptr_tseq_data,
         ah_expr_dptr_tseq_datah = ah_expr_dptr_tseq_data, ah_expr_dptr_tseq_meta = ah_expr_dptr_tseq_data,
         ah_wdup_tseq_head = wdup_tseq_din;


  assign ah_actv_dptr_tseq_vld = ah_expr_dptr_tseq_vld
      & ~(ah_expr_dptr_tseq_inatv | ah_expr_dptr_tseq_isclr | ah_expr_dptr_tseq_iswdup);
  assign ah_dptr_ldr_any_alive = ah_dptr_ldr_payld_alive | ah_dptr_ldr_chker_alive;
  assign ah_dptr_info_norm_set = {4{ah_actv_dptr_tseq_vld & ah_expr_dptr_tseq_rdy}} & {
      ah_expr_dptr_tseq_meta.seqt == `D_NVMC_DMA_DPTRT_META,
      ah_expr_dptr_tseq_datah.seqt == `D_NVMC_DMA_DPTRT_DATAH,
      ah_expr_dptr_tseq_datal.seqt == `D_NVMC_DMA_DPTRT_DATAL,
      ah_expr_dptr_tseq_head.seqt == `D_NVMC_DMA_COMNT_HEAD};
  assign ah_dptr_info_rapid_set = {4{ah_dptr_info_rapid_en & ah_extn_dptr_tseq_push}} & {
      ah_extn_dptr_tseq_din.seqt == `D_NVMC_DMA_DPTRT_META,
      ah_extn_dptr_tseq_din.seqt == `D_NVMC_DMA_DPTRT_DATAH,
      ah_extn_dptr_tseq_din.seqt == `D_NVMC_DMA_DPTRT_DATAL,
      ah_extn_dptr_tseq_din.seqt == `D_NVMC_DMA_COMNT_HEAD};
  assign ah_cur_dptr_info_set = ~ah_cur_dptr_info_vlds & (ah_dptr_info_norm_set | ah_dptr_info_rapid_set);
  assign ah_dptr_info_fade = (fsm_q == ST_DONE) & (ah_qlb_is_cmd_last | ah_cmd_obit_ocurd);
  assign ah_cur_ongo_dmacid = ah_cur_dptr_info_head.dmacid;
  assign ah_cur_dptr_spc_rapid = ah_cur_dptr_spc_rapid_r & ~(cmd_cmb_info[0] | cmd_pmr_info[0]);

  assign ah_inatv_flow_set = ah_expr_dptr_tseq_vld & ah_expr_dptr_tseq_inatv
                          & (fsm_q == ST_IDLE) & ~ah_inatv_flow_ongo & ~ah_addr_tseq_abor_req;
  assign ah_inatv_flow_fade = ah_inatv_flow_ongo & ah_expr_dptr_tseq_vld
                           & (|(ah_expr_dptr_tseq_head.dmacid ^ ah_inatv_flow_dmacid));
  assign ah_addr_tseq_abor_raise = ah_inatv_flow_set_d;


  always_comb begin
    case (ah_cur_dptr_info_head.lbas_log2)
      3'h0: begin
        ah_cur_dptr_info_dw2lba_num = ah_cur_dptr_info_head.num[(9-2)+:16];
        ah_cur_dptr_info_dw2lba_tail = |ah_cur_dptr_info_head.num[(9-2)-1:0];
        ah_cur_dptr_info_lba_bytes = 13'd512;
      end
      3'h1: begin
        ah_cur_dptr_info_dw2lba_num = ah_cur_dptr_info_head.num[(10-2)+:16];
        ah_cur_dptr_info_dw2lba_tail = |ah_cur_dptr_info_head.num[(10-2)-1:0];
        ah_cur_dptr_info_lba_bytes = 13'd1024;
      end
      3'h2: begin
        ah_cur_dptr_info_dw2lba_num = ah_cur_dptr_info_head.num[(11-2)+:16];
        ah_cur_dptr_info_dw2lba_tail = |ah_cur_dptr_info_head.num[(11-2)-1:0];
        ah_cur_dptr_info_lba_bytes = 13'd2048;
      end
      3'h3: begin
        ah_cur_dptr_info_dw2lba_num = ah_cur_dptr_info_head.num[(12-2)+:16];
        ah_cur_dptr_info_dw2lba_tail = |ah_cur_dptr_info_head.num[(12-2)-1:0];
        ah_cur_dptr_info_lba_bytes = 13'd4096;
      end
      default: begin
        ah_cur_dptr_info_dw2lba_num = ah_cur_dptr_info_head.num[(12-2)+:16];
        ah_cur_dptr_info_dw2lba_tail = |ah_cur_dptr_info_head.num[(12-2)-1:0];
        ah_cur_dptr_info_lba_bytes = 13'd512;
      end
    endcase
  end
  always_comb begin
    case (ah_cur_dptr_info_head.md_size)
      3'h0: ah_cur_dptr_info_meta_bytes = 8'd8;
      3'h1: ah_cur_dptr_info_meta_bytes = 8'd16;
      3'h2: ah_cur_dptr_info_meta_bytes = 8'd32;
      3'h3: ah_cur_dptr_info_meta_bytes = 8'd64;
      3'h4: ah_cur_dptr_info_meta_bytes = 8'd128;
      default: ah_cur_dptr_info_meta_bytes = 8'd8;
    endcase
  end
  always_comb begin
    if (ah_cur_dptr_info_head.size_type) begin
      ah_cur_dptr_info_ttl_us_bytes = ah_cur_dptr_info_head.num << 2;
    end else begin
      case (ah_cur_dptr_info_head.lbas_log2)
        3'h0: ah_cur_dptr_info_ttl_us_bytes = ah_cur_dptr_info_head.num << 9;
        3'h1: ah_cur_dptr_info_ttl_us_bytes = ah_cur_dptr_info_head.num << 10;
        3'h2: ah_cur_dptr_info_ttl_us_bytes = ah_cur_dptr_info_head.num << 11;
        3'h3: ah_cur_dptr_info_ttl_us_bytes = ah_cur_dptr_info_head.num << 12;
        default: ah_cur_dptr_info_ttl_us_bytes = ah_cur_dptr_info_head.num << 9;
      endcase
    end
  end
  always_comb begin
    case (ah_cur_dptr_info_head.md_size)
      3'h0: ah_cur_dptr_info_ttl_mt_bytes = ah_cur_dptr_info_head.num << 3;
      3'h1: ah_cur_dptr_info_ttl_mt_bytes = ah_cur_dptr_info_head.num << 4;
      3'h2: ah_cur_dptr_info_ttl_mt_bytes = ah_cur_dptr_info_head.num << 5;
      3'h3: ah_cur_dptr_info_ttl_mt_bytes = ah_cur_dptr_info_head.num << 6;
      3'h4: ah_cur_dptr_info_ttl_mt_bytes = ah_cur_dptr_info_head.num << 7;
      default: ah_cur_dptr_info_ttl_mt_bytes = ah_cur_dptr_info_head.num << 3;
    endcase
  end


  assign ah_rslt_dpart_sel = ah_addr_tseq_actv_head.blk_type == 2'b10;
  assign ah_rslt_actv_blk_addr = ah_rslt_dpart_sel ? rslt_mblk_addr : rslt_dblk_addr,
         ah_rslt_actv_blk_size = ah_rslt_dpart_sel ? rslt_mblk_size : rslt_dblk_size,
         ah_rslt_actv_blk_last = ah_rslt_dpart_sel ? rslt_mblk_last : rslt_dblk_last,
         ah_rslt_actv_blk_axcmb = ah_rslt_dpart_sel ? rslt_mblk_axcmb : rslt_dblk_axcmb,
         ah_rslt_actv_blk_vld = ah_rslt_dpart_sel ? rslt_mblk_vld : rslt_dblk_vld;
  assign rslt_dblk_rdy = (~ah_rslt_dpart_sel & ah_rslt_actv_blk_rdy) | ah_cmd_obit_ocurd,
         rslt_mblk_rdy = (ah_rslt_dpart_sel & ah_rslt_actv_blk_rdy) | ah_cmd_obit_ocurd;
  assign ah_qlb_dpart_req_remn = ah_rslt_dpart_sel ? ah_qlb_dixmt_req_remn[12:0] : ah_qlb_umdat_req_remn[12:0];
  assign ah_avl_rslt_umdat_size_nxa = {LP_LINT, ah_avl_rslt_umdat_size[31:0]} + {LP_LINT, rslt_dblk_size},
         ah_avl_rslt_dixmt_size_nxa = {LP_LINT, ah_avl_rslt_dixmt_size[31:0]} + {LP_LINT, rslt_mblk_size},
         ah_avl_rslt_dpart_size = ah_rslt_dpart_sel ? ah_avl_rslt_dixmt_size[31:0] : ah_avl_rslt_umdat_size[31:0];
  assign ah_qlb_umdat_prv_enough_al = ah_avl_rslt_umdat_size_nxa[31:0] >= {19'h0, ah_qlb_umdat_req_remn[12:0]},
         ah_qlb_dixmt_prv_enough_al = ah_avl_rslt_dixmt_size_nxa[31:0] >= {19'h0, ah_qlb_dixmt_req_remn[12:0]},
         ah_qlb_dpart_prv_enough_al = ah_rslt_dpart_sel ? ah_qlb_dixmt_prv_enough_al : ah_qlb_umdat_prv_enough_al;
  assign ah_qlb_umdat_prv_enough = ah_avl_rslt_umdat_size[31:0] >= {19'h0, ah_qlb_umdat_req_remn[12:0]},
         ah_qlb_dixmt_prv_enough = ah_avl_rslt_dixmt_size[31:0] >= {19'h0, ah_qlb_dixmt_req_remn[12:0]},
         ah_qlb_dpart_prv_enough = ah_rslt_dpart_sel ? ah_qlb_dixmt_prv_enough : ah_qlb_umdat_prv_enough;
  assign ah_pushed_dpart_stop_addr = ah_rslt_dpart_sel ? ah_pushed_dixmt_stop_addr[63:0] : ah_pushed_umdat_stop_addr[63:0];
  assign ah_qlb_lba_ofst_a1 = {LP_LINT, ah_qlb_lba_ofst} + 1'b1;

  always_comb begin
    if (ah_addr_tseq_actv_head.md_true & ~(ah_addr_tseq_actv_head.md_dix & LP_HOST[0]))
      ah_qlb_umdat_req_max_nxt = {LP_LINT, ah_cur_dptr_info_lba_bytes} + {LP_LINT, 5'h0, ah_cur_dptr_info_meta_bytes};
    else if ({19'h0, ah_cur_dptr_info_lba_bytes} > ah_cmd_umdat_req_remn[31:0])
      ah_qlb_umdat_req_max_nxt = {1'b0, ah_cmd_umdat_req_remn[12:0]};
    else
      ah_qlb_umdat_req_max_nxt = {1'b0, ah_cur_dptr_info_lba_bytes};
  end
  assign ah_qlb_dixmt_req_max_nxt = ah_addr_tseq_actv_head.md_dix ?
      ((ah_cmd_dixmt_req_remn[31:0] < 32'd4096) ? ah_cmd_dixmt_req_remn[12:0] : 13'd4096) : 13'h0;

  assign ah_qlb_blk_type = ah_cur_dptr_info_head.md_true ?
      (~ah_cur_dptr_info_head.mptr_true ? 2'b11 :
       (LP_WR[0] ?
        (((|ah_qlb_dixmt_req_max) & (ah_dnstrm_dixmt_qwnum[9:0] >= ah_qlb_dixmt_req_max[12:3])) ? 2'b10 : 2'b01) :
        ((~|ah_dnstrm_dixmt_qwnum[9:0]) ? 2'b10 : 2'b01))) : 2'b01;
  assign ah_qlb_is_cmd_last = (~|ah_dnstrm_dixmt_qwnum[9:0]) &
      ((LP_WR[0] & ah_cur_dptr_info_head.md_true & ah_cur_dptr_info_head.mptr_true & ah_cmd_last_lba_done)
       | ah_addr_tseq_actv_head.last_lba);

  assign ah_addr_tseq_wdup_raise = LP_WR[0] ? 1'b0 :
      (ah_expr_dptr_tseq_vld & ah_expr_dptr_tseq_rdy
       & (ah_expr_dptr_tseq_head.seqt == `D_NVMC_DMA_COMNT_WDUP));
  assign ah_addr_tseq_wdup_req = LP_WR[0] ? 1'b0 : wdup_req_r;
  assign ah_addr_tseq_wdup_part = LP_WR[0] ? {WDUP_TSEQW{1'b0}} : wdup_part_r;


  assign cmd_dptr_true = ah_cur_dptr_info_head.dptr_true;
  assign cmd_dptr_type[0] = ah_cur_dptr_info_head.dptr_true & ah_cur_dptr_info_head.sgl_true,
         cmd_dptr_type[1] = ah_cur_dptr_info_head.mptr_true & ah_cur_dptr_info_head.mptr_sgl_true;
  assign cmd_dptr_value = {ah_cur_dptr_info_datah.ptr, ah_cur_dptr_info_datal.ptr},
         cmd_mptr_true = ah_cur_dptr_info_head.md_true & ah_cur_dptr_info_head.mptr_true,
         cmd_mptr_value = ah_cur_dptr_info_meta.ptr,
         cmd_mptr_size = ah_cmd_dixmt_req_remn[31:0],
         cmd_index = ah_cur_dptr_info_head.dmacid,
         cmd_from_cmb = ah_cur_dptr_info_head.from_cmb,
         cmd_port_id = ah_cur_dptr_info_head.port_id,
         cmd_ctrl_id = ah_cur_dptr_info_head.ctrl_id,
         cmd_dptr_size = ah_cmd_umdat_req_remn[31:0],
         cmd_valid = ah_fcher_cmd_set & ~ah_cur_dptr_spc_rapid;
  assign cmd_idntf_sgls = {10'h0, ah_cmd_sgls_rdc[7:2], 14'h0, ah_cmd_sgls_rdc[1:0]};


  assign ah_addr_tseq_actv_push = addr_tseq_push & (ah_addr_tseq_src_sel == LP_SEL_ACT);
  always_comb begin
    ah_addr_tseq_actv_body.axcmb = ah_addr_tseq_x_axcmb;
    ah_addr_tseq_actv_body.lba_end = ah_addr_tseq_x_lba_end;
    ah_addr_tseq_actv_body.size = ah_addr_tseq_x_size;
    ah_addr_tseq_actv_body.addr = ah_addr_tseq_x_addr;
    ah_addr_tseq_actv_body.seqt = `D_NVMC_DMA_ADDRT_BODY;
    ah_addr_tseq_actv_body.dmacid = ah_addr_tseq_actv_head.dmacid;
  end
  assign ah_addr_tseq_actv_din = ah_addr_tseq_actv_sel ? ah_addr_tseq_actv_body : ah_addr_tseq_actv_head;
  assign ah_addr_tseq_obit_raise = ah_cmd_obit_clr;
  assign ah_addr_tseq_push_nxt = ~addr_tseq_full & ~addr_tseq_push &
      (ah_addr_tseq_actv_req | ah_addr_tseq_obit_req | ah_addr_tseq_abor_req | ah_addr_tseq_wdup_req);
  assign ah_addr_tseq_src_sel_nxt = ah_addr_tseq_actv_req ? LP_SEL_ACT :
                                 ah_addr_tseq_obit_req ? LP_SEL_OBIT :
                                 ah_addr_tseq_abor_req ? LP_SEL_ABOR :
                                 ah_addr_tseq_wdup_req ? LP_SEL_WDUP : ah_addr_tseq_src_sel;


  assign ah_rslt_err_rdy_nxt = (~rslt_err_info[0] & ~ptrerr_tseq_full) |
                            (rslt_err_info[0] & ~buserr_tseq_full);
  assign buserr_tseq_push = rslt_err_vld & rslt_err_info[0];
  assign ah_buserr_tseq_din_s.dmacid = cmd_index;
  assign buserr_tseq_din = ah_buserr_tseq_din_s;
  assign ptrerr_tseq_push = rslt_err_vld & ~rslt_err_info[0];
  always_comb begin
    ah_ptrerr_tseq_din_s.info = rslt_err_info[25:1];
    ah_ptrerr_tseq_din_s.dmacid = cmd_index;
  end
  assign ptrerr_tseq_din = ah_ptrerr_tseq_din_s;

  assign ah_impt_cmd_obit_hit = ah_cur_dptr_info_vlds[LP_DPTR_SN-1] & ~ah_dptr_info_fade
      & wdup_tseq_push & (ah_cur_dptr_info_head.dmacid == ah_wdup_tseq_head.dmacid);
  assign ah_impt_cmd_obit_rls = ah_cur_dptr_info_vlds[LP_DPTR_SN-1] & ah_impt_cmd_obit_req
      & (~ah_fcher_cmd_set | ah_cmd_cfg_done);
  assign ah_impt_alms_obit_hit = wdup_tseq_push & (
      (ah_actv_dptr_tseq_vld & (ah_expr_dptr_tseq_head.dmacid == ah_wdup_tseq_head.dmacid)) |
      (~ah_cur_dptr_info_vlds[LP_DPTR_SN-1] & ah_cur_dptr_info_vlds[0]
       & (ah_cur_dptr_info_head.dmacid == ah_wdup_tseq_head.dmacid)));
  assign ah_impt_alms_obit_rls = ah_cur_dptr_info_vlds[LP_DPTR_SN-1] & ah_impt_alms_obit_req
      & (ah_cur_dptr_info_head.dmacid == ah_impt_alms_obit_cid);
  assign ah_cmd_obit_raise = (rslt_err_vld & rslt_err_rdy) | ah_impt_cmd_obit_rls | ah_impt_alms_obit_rls;
  assign ah_cmd_discard_nxt = ah_impt_cmd_obit_req & ah_cmd_cfg_done & ~ah_cur_dptr_spc_rapid;

  assign wdup_tseq_full = ah_impt_wdup_push_req | ah_impt_cmd_obit_req;
  assign ah_impt_wdup_tseq_full = ah_lc_dptr_tseq_full | ah_extn_dptr_tseq_push | ah_extn_dptr_push_lock;
  assign ah_impt_wdup_tseq_push = ~ah_impt_wdup_tseq_full & ah_impt_wdup_push_req;
  assign ah_extn_dptr_tseq_push = dptr_tseq_push;
  assign ah_extn_dptr_tseq_din = dptr_tseq_din;
  assign dptr_tseq_full = ah_lc_dptr_tseq_full;
  assign ah_lc_dptr_tseq_push = (ah_extn_dptr_tseq_push & ~ah_dptr_info_rapid_en) | ah_impt_wdup_tseq_push;
  assign ah_lc_dptr_tseq_din = ah_extn_dptr_tseq_push ? dptr_tseq_din :
      {{(DPTR_TSEQW-WDUP_TSEQW){1'b0}}, ah_impt_wdup_tseq_head};
  assign ah_dptr_info_rapid_en = ((fsm_q == ST_IDLE) | (fsm_q == ST_CMD))
      & ~(ah_dptr_ldr_any_alive | ah_cur_dptr_info_vlds[LP_DPTR_SN-1]
          | ah_inatv_flow_ongo | ah_addr_tseq_abor_req | ah_addr_tseq_obit_req);

  assign ah_ptrdone_set_nxt0 = ah_expr_dptr_tseq_vld & ah_expr_dptr_tseq_rdy & ah_expr_dptr_tseq_inatv
      & (ah_expr_dptr_tseq_meta.seqt == `D_NVMC_DMA_DPTRT_META);
  assign ah_ptrdone_set_nxt1 = ah_cmd_obit_clr;
  assign ah_ptrdone_set_nxt2 = cmd_rslt_done | (ah_fcher_cmd_set & ah_cur_dptr_spc_rapid);


  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      fsm_q <= ST_IDLE;
      ah_expr_dptr_tseq_rdy <= 1'b0;
      ah_fcher_cmd_set <= 1'b0;
      ah_cmd_cfg_done <= 1'b0;
      ah_qlb_lba_ofst <= 16'h0;
      ah_addr_tseq_actv_req <= 1'b0;
      ah_addr_tseq_actv_sel <= 1'b0;
      ah_addr_tseq_actv_head <= {ADDR_TSEQW{1'b0}};
      ah_addr_tseq_x_addr <= 64'h0;
      ah_addr_tseq_x_size <= 13'h0;
      ah_addr_tseq_x_lba_end <= 1'b0;
      ah_addr_tseq_x_axcmb <= 2'h0;
      ah_rslt_actv_blk_rdy <= 1'b0;
      ah_qlb_tseq_done <= 1'b0;
      ah_cmd_last_lba_done <= 1'b0;
      ah_cmd_obit_clr <= 1'b0;
    end else begin
      fsm_q <= fsm_d;
      ah_expr_dptr_tseq_rdy <= ah_expr_dptr_tseq_rdy_nxt;
      ah_fcher_cmd_set <= ah_fcher_cmd_set_nxt;
      ah_cmd_cfg_done <= ah_cmd_cfg_done_nxt;
      ah_qlb_lba_ofst <= ah_qlb_lba_ofst_nxt;
      ah_addr_tseq_actv_req <= ah_addr_tseq_actv_req_nxt;
      ah_addr_tseq_actv_sel <= ah_addr_tseq_actv_sel_nxt;
      ah_addr_tseq_actv_head <= ah_addr_tseq_actv_head_nxt;
      ah_addr_tseq_x_addr <= ah_addr_tseq_x_addr_nxt;
      ah_addr_tseq_x_size <= ah_addr_tseq_x_size_nxt;
      ah_addr_tseq_x_lba_end <= ah_addr_tseq_x_lba_end_nxt;
      ah_addr_tseq_x_axcmb <= ah_addr_tseq_x_axcmb_nxt;
      ah_rslt_actv_blk_rdy <= ah_rslt_actv_blk_rdy_nxt;
      ah_qlb_tseq_done <= ah_qlb_tseq_done_nxt;
      ah_cmd_last_lba_done <= ah_cmd_last_lba_done_nxt;
      ah_cmd_obit_clr <= ah_cmd_obit_clr_nxt;
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      ah_cur_dptr_info_head <= {DPTR_TSEQW{1'b0}};
      ah_cur_dptr_info_datal <= {DPTR_TSEQW{1'b0}};
      ah_cur_dptr_info_datah <= {DPTR_TSEQW{1'b0}};
      ah_cur_dptr_info_meta <= {DPTR_TSEQW{1'b0}};
      ah_cur_dptr_info_vlds <= {LP_DPTR_SN{1'b0}};
    end else begin
      if (ah_cur_dptr_info_set[0])
        ah_cur_dptr_info_head <= ah_expr_dptr_tseq_vld ? ah_expr_dptr_tseq_data : ah_extn_dptr_tseq_din;
      if (ah_cur_dptr_info_set[1])
        ah_cur_dptr_info_datal <= ah_expr_dptr_tseq_vld ? ah_expr_dptr_tseq_data : ah_extn_dptr_tseq_din;
      if (ah_cur_dptr_info_set[2])
        ah_cur_dptr_info_datah <= ah_expr_dptr_tseq_vld ? ah_expr_dptr_tseq_data : ah_extn_dptr_tseq_din;
      if (ah_cur_dptr_info_set[3])
        ah_cur_dptr_info_meta <= ah_expr_dptr_tseq_vld ? ah_expr_dptr_tseq_data : ah_extn_dptr_tseq_din;
      if (ah_dptr_info_fade) ah_cur_dptr_info_vlds <= {LP_DPTR_SN{1'b0}};
      else ah_cur_dptr_info_vlds <= ah_cur_dptr_info_vlds | ah_cur_dptr_info_set;
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      ah_cur_dptr_head_set_d <= 1'b0;
      ah_dptr_info_decode <= 1'b0;
      ah_inatv_flow_set_d <= 1'b0;
      ah_inatv_flow_ongo <= 1'b0;
      ah_inatv_flow_dmacid <= {CID_W{1'b0}};
    end else begin
      if ((fsm_q == ST_IDLE) | (fsm_q == ST_CMD)) begin
        ah_cur_dptr_head_set_d <= ah_cur_dptr_info_set[0];
        ah_dptr_info_decode <= ah_cur_dptr_info_set[LP_DPTR_SN-1];
      end
      ah_inatv_flow_set_d <= ah_inatv_flow_set;
      if (ah_inatv_flow_set) begin
        ah_inatv_flow_ongo <= 1'b1;
        ah_inatv_flow_dmacid <= ah_expr_dptr_tseq_head.dmacid;
      end else if (ah_inatv_flow_fade) begin
        ah_inatv_flow_ongo <= 1'b0;
      end
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      ah_cur_dptr_info_lba_num <= 17'h0;
      ah_cur_dptr_pps_ud4k <= 1'b0;
      ah_cur_dptr_pps_ud8k <= 1'b0;
      ah_cur_dptr_spc_rapid_r <= 1'b0;
    end else begin
      if (ah_cur_dptr_head_set_d) begin
        if (ah_cur_dptr_info_head.size_type)
          ah_cur_dptr_info_lba_num <= {1'b0, ah_cur_dptr_info_dw2lba_num}
                                   + {16'h0, ah_cur_dptr_info_dw2lba_tail};
        else
          ah_cur_dptr_info_lba_num <= ah_cur_dptr_info_head.num[16:0];
        ah_cur_dptr_pps_ud4k <= ~ah_cur_dptr_info_head.size_type & ~ah_cur_dptr_info_head.md_true &
            (((ah_cur_dptr_info_head.lbas_log2 == 3'h3) & (ah_cur_dptr_info_head.num[16:0] == 17'd1)) |
             ((ah_cur_dptr_info_head.lbas_log2 == 3'h0) & (ah_cur_dptr_info_head.num[16:0] == 17'd8)));
        ah_cur_dptr_pps_ud8k <= ~ah_cur_dptr_info_head.size_type & ~ah_cur_dptr_info_head.md_true &
            (((ah_cur_dptr_info_head.lbas_log2 == 3'h3) & (ah_cur_dptr_info_head.num[16:0] == 17'd2)) |
             ((ah_cur_dptr_info_head.lbas_log2 == 3'h0) & (ah_cur_dptr_info_head.num[16:0] == 17'd16)));
      end
      if (ah_dptr_info_decode)
        ah_cur_dptr_spc_rapid_r <= ah_cur_dptr_info_head.dptr_true & ~ah_cur_dptr_info_head.sgl_true
            & (~|ah_cur_dptr_info_datal.ptr[11:0])
            & (ah_cur_dptr_pps_ud4k | (ah_cur_dptr_pps_ud8k & (~|ah_cur_dptr_info_datah.ptr[11:0])));
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      scfg_lkup_req <= 1'b0;
      scfg_lkup_addr <= {CTRL_NUM_W{1'b0}};
      ah_scfg_lkup_done <= 1'b0;
      cmd_prop_mps <= 4'h0;
      ah_cmd_sgls_rdc <= 8'h0;
      cmd_cmb_saddr <= 64'h0;
      cmd_cmb_eaddr <= 64'h0;
      cmd_cmb_info <= {CMB_IFOW{1'b0}};
      cmd_pmr_saddr <= 64'h0;
      cmd_pmr_eaddr <= 64'h0;
      cmd_pmr_info <= {PMR_IFOW{1'b0}};
    end else begin
      if (scfg_lkup_ack) scfg_lkup_req <= 1'b0;
      else if (ah_cur_dptr_head_set_d) scfg_lkup_req <= 1'b1;
      if (ah_cur_dptr_head_set_d) scfg_lkup_addr <= ah_cur_dptr_info_head.ctrl_id;
      if (ah_cur_dptr_head_set_d | scfg_lkup_ack)
        ah_scfg_lkup_done <= ~ah_cur_dptr_head_set_d & scfg_lkup_ack;
      if (scfg_lkup_req & scfg_lkup_ack) begin
        cmd_prop_mps <= scfg_lkup_mps;
        ah_cmd_sgls_rdc <= scfg_lkup_sgls8b;
        cmd_cmb_saddr <= {scfg_lkup_cmbsa, 12'h0};
        cmd_cmb_eaddr <= {scfg_lkup_cmbea, 12'hfff};
        cmd_cmb_info <= scfg_lkup_cmbifo;
        cmd_pmr_saddr <= {scfg_lkup_pmrsa, 12'h0};
        cmd_pmr_eaddr <= {scfg_lkup_pmrea, 12'hfff};
        cmd_pmr_info <= scfg_lkup_pmrifo;
      end
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      ah_cmd_umdat_req_remn <= 33'h0;
      ah_cmd_dixmt_req_remn <= 33'h0;
      ah_cmd_rslt_done_lch <= 1'b0;
    end else begin
      if (ah_dptr_info_decode) begin
        if (ah_cur_dptr_info_head.md_true & ~(ah_cur_dptr_info_head.mptr_true & LP_HOST[0]))
          ah_cmd_umdat_req_remn <= {LP_LINT, ah_cur_dptr_info_ttl_us_bytes}
                                + {LP_LINT, ah_cur_dptr_info_ttl_mt_bytes};
        else
          ah_cmd_umdat_req_remn <= {1'b0, ah_cur_dptr_info_ttl_us_bytes};
        ah_cmd_dixmt_req_remn <= (ah_cur_dptr_info_head.md_true & ah_cur_dptr_info_head.mptr_true) ?
                              {1'b0, ah_cur_dptr_info_ttl_mt_bytes} : 33'h0;
      end else begin
        if (ah_cmd_obit_clr) begin
          ah_cmd_umdat_req_remn <= 33'h0;
          ah_cmd_dixmt_req_remn <= 33'h0;
        end else if (ah_addr_tseq_actv_push & ah_addr_tseq_actv_sel) begin
          if (~ah_rslt_dpart_sel)
            ah_cmd_umdat_req_remn <= {LP_LINT, ah_cmd_umdat_req_remn[31:0]}
                                  - {LP_LINT, 19'h0, ah_addr_tseq_actv_body.size};
          else
            ah_cmd_dixmt_req_remn <= {LP_LINT, ah_cmd_dixmt_req_remn[31:0]}
                                  - {LP_LINT, 19'h0, ah_addr_tseq_actv_body.size};
        end
      end
      if (ah_fcher_cmd_set & (cmd_ready | ah_cur_dptr_spc_rapid))
        ah_cmd_rslt_done_lch <= ah_cur_dptr_spc_rapid;
      else if (cmd_rslt_done | (rslt_err_vld & rslt_err_rdy))
        ah_cmd_rslt_done_lch <= 1'b1;
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      ah_qlb_umdat_req_remn <= 14'h0;
      ah_avl_rslt_umdat_size <= 33'h0;
      ah_pushed_umdat_stop_addr <= 65'h0;
      ah_pushed_qlb_head_ok <= 1'b0;
      ah_qlb_dixmt_req_max <= 13'h0;
      ah_qlb_dixmt_req_remn <= 14'h0;
      ah_avl_rslt_dixmt_size <= 33'h0;
      ah_pushed_dixmt_stop_addr <= 65'h0;
    end else begin
      if (ah_cmd_obit_clr) begin
        ah_qlb_umdat_req_remn <= 14'h0;
        ah_qlb_dixmt_req_remn <= 14'h0;
      end else begin
        if (ah_addr_tseq_actv_req & (~ah_addr_tseq_actv_sel) & ~ah_rslt_dpart_sel)
          ah_qlb_umdat_req_remn <= {1'b0, ah_qlb_umdat_req_max_nxt[12:0]};
        else if (ah_addr_tseq_actv_push & ah_addr_tseq_actv_sel & ~ah_rslt_dpart_sel)
          ah_qlb_umdat_req_remn <= {LP_LINT, ah_qlb_umdat_req_remn[12:0]}
                                - {LP_LINT, ah_addr_tseq_actv_body.size};
        if (ah_addr_tseq_actv_req & (~ah_addr_tseq_actv_sel) & ah_rslt_dpart_sel)
          ah_qlb_dixmt_req_remn <= {1'b0, ah_qlb_dixmt_req_max_nxt};
        else if (ah_addr_tseq_actv_push & ah_addr_tseq_actv_sel & ah_rslt_dpart_sel)
          ah_qlb_dixmt_req_remn <= {LP_LINT, ah_qlb_dixmt_req_remn[12:0]}
                                - {LP_LINT, ah_addr_tseq_actv_body.size};
      end
      if (ah_cur_dptr_head_set_d | ah_cmd_obit_clr) begin
        ah_avl_rslt_umdat_size <= 33'h0;
        ah_avl_rslt_dixmt_size <= 33'h0;
      end else begin
        if (ah_fcher_cmd_set & ah_cur_dptr_spc_rapid)
          ah_avl_rslt_umdat_size <= ah_cur_dptr_pps_ud8k ? 33'd8192 : 33'd4096;
        else if (rslt_dblk_vld & rslt_dblk_rdy)
          ah_avl_rslt_umdat_size <= {1'b0, ah_avl_rslt_umdat_size_nxa[31:0]};
        else if (ah_addr_tseq_actv_push & ah_addr_tseq_actv_sel & ~ah_rslt_dpart_sel)
          ah_avl_rslt_umdat_size <= {LP_LINT, ah_avl_rslt_umdat_size[31:0]}
                                 - {LP_LINT, 19'h0, ah_addr_tseq_actv_body.size};
        if (rslt_mblk_vld & rslt_mblk_rdy)
          ah_avl_rslt_dixmt_size <= {1'b0, ah_avl_rslt_dixmt_size_nxa[31:0]};
        else if (ah_addr_tseq_actv_push & ah_addr_tseq_actv_sel & ah_rslt_dpart_sel)
          ah_avl_rslt_dixmt_size <= {LP_LINT, ah_avl_rslt_dixmt_size[31:0]}
                                 - {LP_LINT, 19'h0, ah_addr_tseq_actv_body.size};
      end
      if (ah_addr_tseq_actv_push & ah_addr_tseq_actv_sel & ~ah_rslt_dpart_sel)
        ah_pushed_umdat_stop_addr <= {LP_LINT, ah_addr_tseq_x_addr}
                                  + {LP_LINT, 51'h0, ah_addr_tseq_x_size};
      if (ah_addr_tseq_actv_push & ah_addr_tseq_actv_sel & ah_rslt_dpart_sel)
        ah_pushed_dixmt_stop_addr <= {LP_LINT, ah_addr_tseq_x_addr}
                                  + {LP_LINT, 51'h0, ah_addr_tseq_x_size};
      if (ah_addr_tseq_actv_push)
        ah_pushed_qlb_head_ok <= ~ah_addr_tseq_actv_sel
                              | (ah_pushed_qlb_head_ok & ~ah_addr_tseq_actv_body.lba_end);
      if (ah_addr_tseq_actv_push & (~ah_addr_tseq_actv_sel))
        ah_qlb_dixmt_req_max <= ah_qlb_dixmt_req_max_nxt;
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      ah_dnstrm_dixmt_qwnum <= 11'h0;
      wdup_req_r <= 1'b0;
      wdup_part_r <= {WDUP_TSEQW{1'b0}};
    end else begin
      if (ah_cmd_obit_clr) ah_dnstrm_dixmt_qwnum <= 11'h0;
      else if (ah_qlb_tseq_done_nxt & ah_rslt_dpart_sel) begin
        if (LP_WR[0])
          ah_dnstrm_dixmt_qwnum <= {LP_LINT, ah_dnstrm_dixmt_qwnum[9:0]}
                                - {LP_LINT, ah_qlb_dixmt_req_max[12:3]};
        else
          ah_dnstrm_dixmt_qwnum <= {LP_LINT, ah_dnstrm_dixmt_qwnum[9:0]}
                                + {LP_LINT, ah_qlb_dixmt_req_max[12:3]};
      end else if (ah_qlb_tseq_done_nxt & ~ah_rslt_dpart_sel
                   & ah_cur_dptr_info_head.md_true & ah_cur_dptr_info_head.mptr_true) begin
        if (LP_WR[0])
          ah_dnstrm_dixmt_qwnum <= {LP_LINT, ah_dnstrm_dixmt_qwnum[9:0]}
                                + {LP_LINT, 5'h0, ah_cur_dptr_info_meta_bytes[7:3]};
        else
          ah_dnstrm_dixmt_qwnum <= {LP_LINT, ah_dnstrm_dixmt_qwnum[9:0]}
                                - {LP_LINT, 5'h0, ah_cur_dptr_info_meta_bytes[7:3]};
      end
      if (ah_addr_tseq_wdup_raise) begin
        wdup_req_r <= 1'b1;
        wdup_part_r <= ah_expr_dptr_tseq_data[WDUP_TSEQW-1:0];
      end else if (addr_tseq_push & (ah_addr_tseq_src_sel == LP_SEL_WDUP)) begin
        wdup_req_r <= 1'b0;
      end
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      ah_addr_tseq_abor_req <= 1'b0;
      ah_addr_tseq_obit_req <= 1'b0;
      ah_addr_tseq_obit_dmacid <= {CID_W{1'b0}};
      addr_tseq_push <= 1'b0;
      addr_tseq_din <= {ADDR_TSEQW{1'b0}};
      ah_addr_tseq_src_sel <= 2'h0;
      rslt_err_rdy <= 1'b0;
    end else begin
      if (ah_addr_tseq_abor_raise) ah_addr_tseq_abor_req <= 1'b1;
      else if (addr_tseq_push & (ah_addr_tseq_src_sel == LP_SEL_ABOR)) ah_addr_tseq_abor_req <= 1'b0;
      if (ah_addr_tseq_obit_raise) begin
        ah_addr_tseq_obit_req <= 1'b1;
        ah_addr_tseq_obit_dmacid <= ah_cur_dptr_info_head.dmacid;
      end else if (addr_tseq_push & (ah_addr_tseq_src_sel == LP_SEL_OBIT)) begin
        ah_addr_tseq_obit_req <= 1'b0;
      end
      addr_tseq_push <= ah_addr_tseq_push_nxt;
      if (ah_addr_tseq_push_nxt) begin
        case (ah_addr_tseq_src_sel_nxt)
          LP_SEL_ACT: addr_tseq_din <= ah_addr_tseq_actv_din;
          LP_SEL_OBIT: addr_tseq_din <= {{(ADDR_TSEQW-4-CID_W){1'b0}},
                                          `D_NVMC_DMA_COMNT_CLR, ah_addr_tseq_obit_dmacid};
          LP_SEL_WDUP: addr_tseq_din <= {{(ADDR_TSEQW-WDUP_TSEQW){1'b0}}, ah_addr_tseq_wdup_part};
          LP_SEL_ABOR: addr_tseq_din <= {{(ADDR_TSEQW-4-CID_W){1'b0}},
                                          `D_NVMC_DMA_COMNT_CLR, ah_inatv_flow_dmacid};
          default: addr_tseq_din <= {ADDR_TSEQW{1'b0}};
        endcase
      end
      ah_addr_tseq_src_sel <= ah_addr_tseq_src_sel_nxt;
      rslt_err_rdy <= rslt_err_vld & ah_rslt_err_rdy_nxt;
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      ah_cmd_obit_ocurd <= 1'b0;
      ah_impt_alms_obit_req <= 1'b0;
      ah_impt_alms_obit_cid <= {CID_W{1'b0}};
      ah_impt_cmd_obit_req <= 1'b0;
      cmd_discard <= 1'b0;
      ah_impt_wdup_push_req <= 1'b0;
      ah_impt_wdup_tseq_head <= {WDUP_TSEQW{1'b0}};
      ah_extn_dptr_push_lock <= 1'b0;
      ptrdone_set <= 1'b0;
      ptrdone_dmacid <= {CID_W{1'b0}};
    end else begin
      if (ah_fcher_cmd_set & (cmd_ready | ah_cur_dptr_spc_rapid)) ah_cmd_obit_ocurd <= 1'b0;
      else if (ah_cmd_obit_raise) ah_cmd_obit_ocurd <= 1'b1;
      if (ah_impt_alms_obit_hit) begin
        ah_impt_alms_obit_req <= 1'b1;
        ah_impt_alms_obit_cid <= ah_wdup_tseq_head.dmacid;
      end else if (ah_impt_alms_obit_rls) ah_impt_alms_obit_req <= 1'b0;
      if (ah_impt_cmd_obit_hit) ah_impt_cmd_obit_req <= 1'b1;
      else if (ah_impt_cmd_obit_rls | ah_cmd_obit_clr) ah_impt_cmd_obit_req <= 1'b0;
      cmd_discard <= ah_cmd_discard_nxt;
      if (ah_impt_wdup_tseq_push) ah_impt_wdup_push_req <= 1'b0;
      else if (wdup_tseq_push) ah_impt_wdup_push_req <= 1'b1;
      if (wdup_tseq_push) ah_impt_wdup_tseq_head <= wdup_tseq_din;
      if (dptr_tseq_push & (ah_extn_dptr_tseq_din.seqt == `D_NVMC_DMA_COMNT_HEAD))
        ah_extn_dptr_push_lock <= 1'b1;
      else if (dptr_tseq_push & (ah_extn_dptr_tseq_din.seqt == `D_NVMC_DMA_DPTRT_META))
        ah_extn_dptr_push_lock <= 1'b0;
      ptrdone_set <= ah_ptrdone_set_nxt0 | ah_ptrdone_set_nxt1 | ah_ptrdone_set_nxt2;
      if (ah_ptrdone_set_nxt0) ptrdone_dmacid <= ah_expr_dptr_tseq_head.dmacid;
      else if (ah_ptrdone_set_nxt1) ptrdone_dmacid <= ah_cur_dptr_info_meta.dmacid;
      else if (ah_ptrdone_set_nxt2) ptrdone_dmacid <= ah_cur_dptr_info_head.dmacid;
    end
  end


  nvmc_dma_cmn_tseq_loader #(
    .PAYLD_DEPTH (DPTR_TSEQ_DEP), .PAYLD_TSEQW (DPTR_TSEQW), .ABDN_TSEQW (ABDN_TSEQW),
    .TYPE_SIZE (4), .TYPE_HEAD (`D_NVMC_DMA_COMNT_HEAD), .TYPE_WDUP (`D_NVMC_DMA_COMNT_WDUP),
    .CID_W (CID_W)
  ) dptr_tseq_loader (
    .abdn_tseq_full (abdn_tseq_full), .abdn_tseq_din (abdn_tseq_din), .abdn_tseq_push (abdn_tseq_push),
    .abdn_flush_en (1'b0), .payld_tseq_full (ah_lc_dptr_tseq_full), .payld_tseq_din (ah_lc_dptr_tseq_din),
    .payld_tseq_push (ah_lc_dptr_tseq_push), .expr_tseq_inatv (ah_expr_dptr_tseq_inatv),
    .expr_tseq_isclr (ah_expr_dptr_tseq_isclr), .expr_tseq_iswdup (ah_expr_dptr_tseq_iswdup),
    .expr_tseq_data (ah_expr_dptr_tseq_data), .expr_tseq_vld (ah_expr_dptr_tseq_vld),
    .expr_tseq_rdy (ah_expr_dptr_tseq_rdy), .payld_suspend (dptr_tseq_suspd),
    .payld_alive (ah_dptr_ldr_payld_alive), .chker_alive (ah_dptr_ldr_chker_alive),
    .clk (clk), .rst_n (rst_n)
  );
endmodule
