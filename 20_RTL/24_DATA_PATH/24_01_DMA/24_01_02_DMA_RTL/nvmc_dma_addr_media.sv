`include "nvmc_dma_def.svh"

module nvmc_dma_addr_media #(
  parameter DPTR_TSEQ_DEP = 2, parameter DPTR_TSEQW    = `D_NVMC_DMA_DPTR_TSEQW,
  parameter ADDR_TSEQW    = `D_NVMC_DMA_ADDR_TSEQW, parameter CRYP_TSEQW    = `D_NVMC_DMA_CRYP_TSEQW,
  parameter ABDN_TSEQW    = `D_NVMC_DMA_ABDN_TSEQW, parameter WDUP_TSEQW    = `D_NVMC_DMA_WDUP_TSEQW,
  parameter BUSERR_TSEQW  = `D_NVMC_DMA_BUSERR_TSEQW, parameter MPTRERR_TSEQW = `D_NVMC_DMA_MPTRERR_TSEQW,
  parameter INTIDW        = `D_NVMC_DMA_MSUB_RBUS_INTIDW, parameter USERW         = `D_NVMC_DMA_MSUB_RBUS_USERW,
  parameter DATAW         = `D_NVMC_DMA_DESC_BUS_DW, parameter IS_WR_PTR     = 0
)(
  output logic [63:0]              amst_rd_addr, output logic [12:0]              amst_rd_size,
  output logic [INTIDW-1:0]        amst_rd_intid, output logic [USERW-1:0]         amst_rd_aruser,
  output logic                     amst_rd_req, input                            amst_rd_ack,
  input        [DATAW-1:0]         amst_rd_data, input        [(DATAW/8)-1:0]     amst_rd_parity,
  input        [1:0]               amst_rd_resp, input        [INTIDW-1:0]        amst_rd_retid,
  input                            amst_rd_eop, input                            amst_rd_avail,
  output logic                     amst_rd_cnsum, output logic [7:0]               hww_buf_req_id,
  output logic                     hww_buf_req, input                            hww_buf_ack,
  input        [15:0]              hww_buf_bid, input        [7:0]               hww_buf_num,
  input        [1:0]               hww_buf_grp, output logic                     dptr_tseq_full,
  input        [DPTR_TSEQW-1:0]    dptr_tseq_din, input                            dptr_tseq_push,
  input                            dptr_tseq_suspd, input                            cryp_tseq_full,
  output logic [CRYP_TSEQW-1:0]    cryp_tseq_din, output logic                     cryp_tseq_push,
  input                            addr_tseq_full, output logic [ADDR_TSEQW-1:0]    addr_tseq_din,
  output logic                     addr_tseq_push, input                            buserr_tseq_full,
  output logic [BUSERR_TSEQW-1:0]  buserr_tseq_din, output logic                     buserr_tseq_push,
  input                            ptrerr_tseq_full, output logic [MPTRERR_TSEQW-1:0] ptrerr_tseq_din,
  output logic                     ptrerr_tseq_push, output logic                     abdn_tseq_full,
  input        [ABDN_TSEQW-1:0]    abdn_tseq_din, input                            abdn_tseq_push,
  output logic                     wdup_tseq_full, input        [WDUP_TSEQW-1:0]    wdup_tseq_din,
  input                            wdup_tseq_push, input        [47:6]              scfg_buf_grp0_base,
  input        [47:6]              scfg_buf_grp1_base, input        [47:6]              scfg_buf_grp2_base,
  input        [47:6]              scfg_buf_grp3_base, input                            clk,
  input                            rst_n
);

`define NVMC_DMA_DEF_STRUCT
`include "nvmc_dma_def.svh"
`undef NVMC_DMA_DEF_STRUCT
localparam OTSEQ_SEL_ACTV = 2'h0; localparam OTSEQ_SEL_OBIT = 2'h1; localparam OTSEQ_SEL_ABOR = 2'h2; localparam OTSEQ_SEL_WDUP = 2'h3; localparam OCRYP_SEL_ACTV = 2'h0;
localparam OCRYP_SEL_OBIT = 2'h1; localparam OCRYP_SEL_ABOR = 2'h2; localparam CID_W = `D_NVMC_DMA_CID_W; localparam HOST_SIDE = 0;
localparam DPTR_SN = `D_NVMC_DMA_MDPTR_TNUM; localparam LINTB = 1'b0; localparam logic [2:0] AM_ST_DONE = 3'd0, AM_ST_BPUSH = 3'd1, AM_ST_HEAD = 3'd2,
AM_ST_IDLE = 3'd3, AM_ST_CMD = 3'd4, AM_ST_CRYP = 3'd5, AM_ST_RLOAD = 3'd6; logic [2:0] am_fetch_cur_state, am_fetch_nxt_state; logic [CID_W-1:0] am_cur_ongo_dmacid;
dptr_tseq_head_t am_extn_dptr_tseq_s; buserr_tseq_t am_buserr_tseq_din_s; mptrerr_tseq_t am_ptrerr_tseq_din_s; cryp_tseq_head_t am_cryp_tseq_din_s;
wdup_tseq_head_t am_wdup_tseq_head; logic am_extn_dptr_push_lock; logic am_extn_dptr_tseq_push; dptr_tseq_head_t am_extn_dptr_tseq_din ; logic am_lc_dptr_tseq_push;
logic [DPTR_TSEQW-1:0] am_lc_dptr_tseq_din; logic am_lc_dptr_tseq_full; logic am_dptr_info_rapid_en; logic am_expr_dptr_tseq_inatv; logic am_expr_dptr_tseq_isclr;
logic am_expr_dptr_tseq_iswdup; logic [DPTR_TSEQW-1:0] am_expr_dptr_tseq_data; logic am_expr_dptr_tseq_vld; logic am_expr_dptr_tseq_rdy; logic am_actv_dptr_tseq_vld;
logic am_expr_dptr_tseq_rdy_nxt; dptr_tseq_head_t am_expr_dptr_tseq_head ; dptr_tseq_datal_t am_expr_dptr_tseq_datal ; logic am_dptr_ldr_payld_alive;
logic am_dptr_ldr_chker_alive; logic am_dptr_ldr_any_alive; dptr_tseq_head_t am_cur_dptr_info_head ; dptr_tseq_datal_t am_cur_dptr_info_datal ;
logic [DPTR_SN-1:0] am_cur_dptr_info_vlds; logic [DPTR_SN-1:0] am_cur_dptr_info_set; logic am_cur_dptr_head_set_d; logic [DPTR_SN-1:0] am_dptr_info_norm_set;
logic [DPTR_SN-1:0] am_dptr_info_rapid_set; logic am_dptr_info_decode; logic am_dptr_info_fade; logic am_inatv_flow_set; logic am_inatv_flow_set_d;
logic am_inatv_flow_fade; logic am_inatv_flow_ongo; logic [CID_W-1:0] am_inatv_flow_dmacid; logic [12:0] am_cur_dptr_info_lba_bytes;
logic [7:0] am_cur_dptr_info_meta_bytes; logic [31:0] am_cur_dptr_info_ttl_us_bytes; logic [31:0] am_cur_dptr_info_ttl_mt_bytes; logic [15:0] am_cur_dptr_info_dw2lba_num;
logic am_cur_dptr_info_dw2lba_tail; logic [16:0] am_cur_dptr_info_lba_num; logic [32:0] am_cmd_umdat_req_remn; logic [13:0] am_qlb_umdat_req_max_nxt;
logic [13:0] am_qlb_umdat_req_remn; logic [12:0] am_qlb_dpart_req_remn; logic [1:0] am_qlb_blk_type; logic am_qlb_is_cmd_last; logic [15:0] am_qlb_lba_ofst;
logic [16:0] am_qlb_lba_ofst_a1; logic [15:0] am_qlb_lba_ofst_nxt; logic am_qlb_tseq_done; logic am_qlb_tseq_done_nxt; logic am_addr_tseq_actv_req;
logic am_addr_tseq_actv_req_nxt; logic am_addr_tseq_actv_sel; logic am_addr_tseq_actv_sel_nxt; addr_tseq_head_t am_addr_tseq_actv_head ;
addr_tseq_head_t am_addr_tseq_actv_head_nxt ; logic [63:0] am_addr_tseq_x_addr; logic [63:0] am_addr_tseq_x_addr_nxt; logic [12:0] am_addr_tseq_x_size;
logic [12:0] am_addr_tseq_x_size_nxt; logic am_addr_tseq_x_lba_end; logic am_addr_tseq_x_lba_end_nxt; addr_tseq_body_t am_addr_tseq_actv_body ;
logic am_cryp_tseq_actv_req; logic am_cryp_tseq_actv_req_nxt; logic am_addr_tseq_actv_push; logic [ADDR_TSEQW-1:0] am_addr_tseq_actv_din; logic am_cryp_tseq_actv_push;
cryp_tseq_head_t am_cryp_tseq_actv_din ; cryp_tseq_head_t am_cryp_tseq_actv_din_nxt ; logic am_rslt_dpart_sel; logic [63:0] am_rslt_actv_blk_addr;
logic [31:0] am_rslt_actv_blk_size; logic am_rslt_actv_blk_last; logic am_rslt_actv_blk_vld; logic am_rslt_actv_blk_rdy; logic am_rslt_actv_blk_rdy_nxt;
logic am_qlb_umdat_prv_enough_al; logic am_qlb_dpart_prv_enough_al; logic am_qlb_umdat_prv_enough; logic am_qlb_dpart_prv_enough; logic [32:0] am_avl_rslt_umdat_size;
logic [32:0] am_avl_rslt_umdat_size_nxa; logic [31:0] am_avl_rslt_dpart_size; logic [64:0] am_pushed_umdat_stop_addr; logic [63:0] am_pushed_dpart_stop_addr;
logic am_addr_tseq_abor_raise; logic am_addr_tseq_abor_req; logic am_addr_tseq_obit_raise; logic am_addr_tseq_obit_req; logic [CID_W-1:0] am_addr_tseq_obit_dmacid;
logic am_addr_tseq_wdup_raise; logic am_addr_tseq_wdup_req; wdup_tseq_head_t am_addr_tseq_wdup_part ; logic am_addr_tseq_push_nxt; logic [1:0] am_addr_tseq_src_sel_nxt;
logic [1:0] am_addr_tseq_src_sel; logic am_cryp_tseq_abor_raise; logic am_cryp_tseq_abor_req; logic am_cryp_tseq_obit_raise; logic am_cryp_tseq_obit_req;
logic [CID_W-1:0] am_cryp_tseq_obit_dmacid; logic am_cryp_tseq_push_nxt; logic [1:0] am_cryp_tseq_src_sel_nxt; logic [1:0] am_cryp_tseq_src_sel; logic am_fcher_cmd_set;
logic am_fcher_cmd_set_nxt; logic [1:0] am_cmd_dptr_type; logic [63:0] am_cmd_dptr_value; logic [31:0] am_cmd_dptr_size; logic [2:0] am_cmd_dptr_lbads;
logic [3:0] am_cmd_dptr_lbams; logic am_cmd_from_cmb; logic am_cmd_port_id; logic [6:0] am_cmd_ctrl_id; logic [CID_W-1:0] am_cmd_index; logic am_cmd_valid;
logic am_cmd_ready; logic am_cmd_discard; logic am_cmd_discard_nxt; logic am_cmd_cfg_done; logic am_cmd_cfg_done_nxt; logic [63:0] am_rslt_dblk_addr;
logic [31:0] am_rslt_dblk_size; cryp_ctrl_t am_rslt_dblk_cryp ; logic am_rslt_dblk_last; logic am_rslt_dblk_vld; logic am_rslt_dblk_rdy; logic [1:0] am_rslt_err_info;
logic am_rslt_err_vld; logic am_rslt_err_rdy; logic am_rslt_err_rdy_nxt; logic [3:0] am_cmd_mps; logic [63:0] am_cmd_cmb_start_addr; logic [63:0] am_cmd_cmb_end_addr;
logic [8:0] am_cmd_cmb_info; logic [7:0] am_cmd_sgls_rdc; logic am_cmd_obit_clr; logic am_cmd_obit_clr_nxt; logic am_cmd_obit_raise; logic am_cmd_obit_ocurd;
logic am_impt_alms_obit_hit; logic am_impt_alms_obit_req; logic [CID_W-1:0] am_impt_alms_obit_cid; logic am_impt_alms_obit_rls; logic am_impt_cmd_obit_hit;
logic am_impt_cmd_obit_rls; logic am_impt_cmd_obit_req; logic am_impt_wdup_push_req; logic am_impt_wdup_tseq_full; logic am_impt_wdup_tseq_push;
wdup_tseq_head_t am_impt_wdup_tseq_head ; always_ff @(posedge clk or negedge rst_n) begin if(!rst_n) begin am_fetch_cur_state <= AM_ST_IDLE;
am_expr_dptr_tseq_rdy <= 1'b0; am_fcher_cmd_set <= 1'b0; am_cmd_cfg_done <= 1'b0; am_qlb_lba_ofst <= 16'h0; am_cryp_tseq_actv_req <= 1'b0;
am_cryp_tseq_actv_din <= {CRYP_TSEQW{1'b0}}; am_addr_tseq_actv_req <= 1'b0; am_addr_tseq_actv_sel <= 1'b0; am_addr_tseq_actv_head <= {ADDR_TSEQW{1'b0}};
am_addr_tseq_x_addr <= 64'h0; am_addr_tseq_x_size <= 13'h0; am_addr_tseq_x_lba_end <= 1'b0; am_rslt_actv_blk_rdy <= 1'b0; am_qlb_tseq_done <= 1'b0;
am_cmd_obit_clr <= 1'b0; end else begin am_fetch_cur_state <= am_fetch_nxt_state; am_expr_dptr_tseq_rdy <= am_expr_dptr_tseq_rdy_nxt;
am_fcher_cmd_set <= am_fcher_cmd_set_nxt; am_cmd_cfg_done <= am_cmd_cfg_done_nxt; am_qlb_lba_ofst <= am_qlb_lba_ofst_nxt;
am_cryp_tseq_actv_req <= am_cryp_tseq_actv_req_nxt; am_cryp_tseq_actv_din <= am_cryp_tseq_actv_din_nxt; am_addr_tseq_actv_req <= am_addr_tseq_actv_req_nxt;
am_addr_tseq_actv_sel <= am_addr_tseq_actv_sel_nxt; am_addr_tseq_actv_head <= am_addr_tseq_actv_head_nxt; am_addr_tseq_x_addr <= am_addr_tseq_x_addr_nxt;
am_addr_tseq_x_size <= am_addr_tseq_x_size_nxt; am_addr_tseq_x_lba_end <= am_addr_tseq_x_lba_end_nxt; am_rslt_actv_blk_rdy <= am_rslt_actv_blk_rdy_nxt;
am_qlb_tseq_done <= am_qlb_tseq_done_nxt; am_cmd_obit_clr <= am_cmd_obit_clr_nxt; end if(!rst_n) am_cur_dptr_info_head <= {DPTR_TSEQW{1'b0}};
else if(am_cur_dptr_info_set[0]) am_cur_dptr_info_head <= am_expr_dptr_tseq_vld? am_expr_dptr_tseq_head: am_extn_dptr_tseq_din; if(!rst_n)
am_cur_dptr_info_datal <= {DPTR_TSEQW{1'b0}}; else if(am_cur_dptr_info_set[1]) am_cur_dptr_info_datal <= am_expr_dptr_tseq_vld? am_expr_dptr_tseq_datal:
am_extn_dptr_tseq_din; if(!rst_n) am_cur_dptr_info_vlds[0] <= 1'b0; else if(am_dptr_info_fade) am_cur_dptr_info_vlds[0] <= 1'b0; else if(am_cur_dptr_info_set[0])
am_cur_dptr_info_vlds[0] <= 1'b1; if(!rst_n) am_cur_dptr_info_vlds[1] <= 1'b0; else if(am_dptr_info_fade) am_cur_dptr_info_vlds[1] <= 1'b0;
else if(am_cur_dptr_info_set[1]) am_cur_dptr_info_vlds[1] <= 1'b1; if(!rst_n) am_cur_dptr_head_set_d <= 1'b0;
else if(((am_fetch_cur_state==AM_ST_IDLE) | (am_fetch_cur_state==AM_ST_CMD))) am_cur_dptr_head_set_d <= am_cur_dptr_info_set[0]; if(!rst_n) am_dptr_info_decode <= 1'b0;
else if(((am_fetch_cur_state==AM_ST_IDLE) | (am_fetch_cur_state==AM_ST_CMD))) am_dptr_info_decode <= am_cur_dptr_info_set[DPTR_SN-1]; if(!rst_n)
am_inatv_flow_set_d <= 1'b0; else am_inatv_flow_set_d <= am_inatv_flow_set; if(!rst_n) am_inatv_flow_ongo <= 1'b0; else if(am_inatv_flow_set) am_inatv_flow_ongo <= 1'b1;
else if(am_inatv_flow_fade) am_inatv_flow_ongo <= 1'b0; if(!rst_n) am_inatv_flow_dmacid <= {CID_W{1'b0}}; else if(am_inatv_flow_set)
am_inatv_flow_dmacid <= am_expr_dptr_tseq_head.dmacid; end always_ff @(posedge clk or negedge rst_n) begin if(~rst_n) am_cur_dptr_info_lba_num <= 17'h0;
else if(am_cur_dptr_head_set_d) if(am_cur_dptr_info_head.size_type) am_cur_dptr_info_lba_num <= ( {1'b0, am_cur_dptr_info_dw2lba_num}
+{16'h0,am_cur_dptr_info_dw2lba_tail}); else am_cur_dptr_info_lba_num <= am_cur_dptr_info_head.num[16:0]; else am_cur_dptr_info_lba_num <= am_cur_dptr_info_lba_num;
if(!rst_n) am_cmd_umdat_req_remn <= 33'h0; else if(am_dptr_info_decode) if(am_cur_dptr_info_head.md_true &~(am_cur_dptr_info_head.mptr_true &HOST_SIDE[0]))
am_cmd_umdat_req_remn <= ({LINTB,am_cur_dptr_info_ttl_us_bytes} +{LINTB,am_cur_dptr_info_ttl_mt_bytes}); else
am_cmd_umdat_req_remn <= {1'b0,am_cur_dptr_info_ttl_us_bytes}; else if(am_cmd_obit_clr) am_cmd_umdat_req_remn <= 33'h0;
else if(am_addr_tseq_actv_push &( am_addr_tseq_actv_sel) &~am_rslt_dpart_sel) am_cmd_umdat_req_remn <= ({LINTB,am_cmd_umdat_req_remn[31:0]}
-{LINTB,19'h0,am_addr_tseq_actv_body.size}); if(!rst_n) am_qlb_umdat_req_remn <= 14'h0; else if(am_cmd_obit_clr) am_qlb_umdat_req_remn <= 14'h0;
else if(am_addr_tseq_actv_push &(~am_addr_tseq_actv_sel) &~am_rslt_dpart_sel) am_qlb_umdat_req_remn <= {1'b0,am_qlb_umdat_req_max_nxt[12:0]};
else if(am_addr_tseq_actv_push &( am_addr_tseq_actv_sel) &~am_rslt_dpart_sel) am_qlb_umdat_req_remn <= {LINTB,am_qlb_umdat_req_remn[12:0]}
-{LINTB,am_addr_tseq_actv_body.size}; if(!rst_n) am_avl_rslt_umdat_size <= 33'h0; else if(am_cur_dptr_head_set_d |am_cmd_obit_clr) am_avl_rslt_umdat_size <= 33'h0;
else if(am_rslt_dblk_vld &am_rslt_dblk_rdy) am_avl_rslt_umdat_size <= {1'b0,am_avl_rslt_umdat_size_nxa[31:0]};
else if(am_addr_tseq_actv_push &( am_addr_tseq_actv_sel) &~am_rslt_dpart_sel) am_avl_rslt_umdat_size <= ({LINTB,am_avl_rslt_umdat_size[31:0]}
-{LINTB,19'h0,am_addr_tseq_actv_body.size}); if(!rst_n) am_pushed_umdat_stop_addr <= 65'h0; else if(am_addr_tseq_actv_push &( am_addr_tseq_actv_sel) &~am_rslt_dpart_sel)
am_pushed_umdat_stop_addr <= {LINTB,am_addr_tseq_x_addr} +{LINTB,51'h0,am_addr_tseq_x_size}; if(!rst_n) am_addr_tseq_abor_req <= 1'b0; else if(am_addr_tseq_abor_raise)
am_addr_tseq_abor_req <= 1'b1; else if(addr_tseq_push &(am_addr_tseq_src_sel==OTSEQ_SEL_ABOR)) am_addr_tseq_abor_req <= 1'b0; if(!rst_n) am_addr_tseq_obit_req <= 1'b0;
else if(am_addr_tseq_obit_raise) am_addr_tseq_obit_req <= 1'b1; else if(addr_tseq_push &(am_addr_tseq_src_sel==OTSEQ_SEL_OBIT)) am_addr_tseq_obit_req <= 1'b0; if(!rst_n)
am_addr_tseq_obit_dmacid <= {CID_W{1'b0}}; else if(am_addr_tseq_obit_raise) am_addr_tseq_obit_dmacid <= am_cur_dptr_info_head.dmacid; if(!rst_n) begin
am_addr_tseq_wdup_req <= 1'b0; am_addr_tseq_wdup_part <= {WDUP_TSEQW{1'b0}}; end else if(IS_WR_PTR[0]) begin am_addr_tseq_wdup_req <= 1'b0;
am_addr_tseq_wdup_part <= {WDUP_TSEQW{1'b0}}; end else begin if(am_addr_tseq_wdup_raise) am_addr_tseq_wdup_req <= 1'b1;
else if(addr_tseq_push &(am_addr_tseq_src_sel==OTSEQ_SEL_WDUP)) am_addr_tseq_wdup_req <= 1'b0;
if(am_addr_tseq_wdup_raise) am_addr_tseq_wdup_part <= am_expr_dptr_tseq_data[WDUP_TSEQW-1:0]; end end always_ff @(posedge clk or negedge rst_n) begin if(!rst_n)
addr_tseq_push <= 1'b0; else addr_tseq_push <= am_addr_tseq_push_nxt; if(!rst_n) addr_tseq_din <= {ADDR_TSEQW{1'b0}}; else if(am_addr_tseq_push_nxt) begin
case(am_addr_tseq_src_sel_nxt) OTSEQ_SEL_ACTV: addr_tseq_din <= am_addr_tseq_actv_din; OTSEQ_SEL_OBIT: addr_tseq_din <= {{(ADDR_TSEQW-4-CID_W){1'b0}},
`D_NVMC_DMA_COMNT_CLR,
am_addr_tseq_obit_dmacid }; OTSEQ_SEL_WDUP: addr_tseq_din <= {{(ADDR_TSEQW-WDUP_TSEQW){1'b0}}, am_addr_tseq_wdup_part };
OTSEQ_SEL_ABOR: addr_tseq_din <= {{(ADDR_TSEQW-4-CID_W){1'b0}},
`D_NVMC_DMA_COMNT_CLR,
am_inatv_flow_dmacid }; default: addr_tseq_din <= {ADDR_TSEQW{1'b0}}; endcase end else addr_tseq_din <= addr_tseq_din; if(!rst_n) am_addr_tseq_src_sel <= 2'h0; else
am_addr_tseq_src_sel <= am_addr_tseq_src_sel_nxt; if(!rst_n) am_cryp_tseq_abor_req <= 1'b0; else if(am_cryp_tseq_abor_raise) am_cryp_tseq_abor_req <= 1'b1;
else if(cryp_tseq_push &(am_cryp_tseq_src_sel==OCRYP_SEL_ABOR)) am_cryp_tseq_abor_req <= 1'b0; if(!rst_n) am_cryp_tseq_obit_req <= 1'b0; else if(am_cryp_tseq_obit_raise)
am_cryp_tseq_obit_req <= 1'b1; else if(cryp_tseq_push &(am_cryp_tseq_src_sel==OCRYP_SEL_OBIT)) am_cryp_tseq_obit_req <= 1'b0; if(!rst_n)
am_cryp_tseq_obit_dmacid <= {CID_W{1'b0}}; else if(am_cryp_tseq_obit_raise) am_cryp_tseq_obit_dmacid <= am_cur_dptr_info_head.dmacid; if(!rst_n) cryp_tseq_push <= 1'b0;
else cryp_tseq_push <= am_cryp_tseq_push_nxt; if(!rst_n) cryp_tseq_din <= {CRYP_TSEQW{1'b0}}; else if(am_cryp_tseq_push_nxt) case(am_cryp_tseq_src_sel_nxt)
OCRYP_SEL_ACTV: cryp_tseq_din <= am_cryp_tseq_actv_din; OCRYP_SEL_OBIT: cryp_tseq_din <= {{(CRYP_TSEQW-4-CID_W){1'b0}},
`D_NVMC_DMA_COMNT_CLR,
am_cryp_tseq_obit_dmacid}; OCRYP_SEL_ABOR: cryp_tseq_din <= {{(CRYP_TSEQW-4-CID_W){1'b0}},
`D_NVMC_DMA_COMNT_CLR,
am_inatv_flow_dmacid }; default: cryp_tseq_din <= {CRYP_TSEQW{1'b0}}; endcase else cryp_tseq_din <= cryp_tseq_din; if(!rst_n) am_cryp_tseq_src_sel <= 2'h0; else
am_cryp_tseq_src_sel <= am_cryp_tseq_src_sel_nxt; end always_ff @(posedge clk or negedge rst_n) begin if(!rst_n) am_rslt_err_rdy <= 1'b0;
else if(am_rslt_err_vld &am_rslt_err_rdy_nxt) am_rslt_err_rdy <= 1'b1; else am_rslt_err_rdy <= 1'b0; if(!rst_n) am_cmd_obit_ocurd <= 1'b0;
else if(am_cmd_valid &am_cmd_ready) am_cmd_obit_ocurd <= 1'b0; else if(am_cmd_obit_raise) am_cmd_obit_ocurd <= 1'b1; if(!rst_n) am_impt_alms_obit_req <= 1'b0;
else if(am_impt_alms_obit_hit) am_impt_alms_obit_req <= 1'b1; else if(am_impt_alms_obit_rls) am_impt_alms_obit_req <= 1'b0; if(!rst_n)
am_impt_alms_obit_cid <= {CID_W{1'b0}}; else if(am_impt_alms_obit_hit) am_impt_alms_obit_cid <= am_wdup_tseq_head.dmacid; if(!rst_n) am_impt_cmd_obit_req <= 1'b0;
else if(am_impt_cmd_obit_hit) am_impt_cmd_obit_req <= 1'b1; else if(am_impt_cmd_obit_rls |am_cmd_obit_clr) am_impt_cmd_obit_req <= 1'b0; if(!rst_n)
am_cmd_discard <= 1'b0; else am_cmd_discard <= am_cmd_discard_nxt; if(!rst_n) am_impt_wdup_push_req <= 1'b0; else if(am_impt_wdup_tseq_push)
am_impt_wdup_push_req <= 1'b0; else if(wdup_tseq_push) am_impt_wdup_push_req <= 1'b1; if(!rst_n) am_impt_wdup_tseq_head <= {WDUP_TSEQW{1'b0}}; else if(wdup_tseq_push)
am_impt_wdup_tseq_head <= wdup_tseq_din; if(!rst_n) am_extn_dptr_push_lock <= 1'b0; else if(dptr_tseq_push &am_extn_dptr_tseq_s.seqt==`D_NVMC_DMA_COMNT_HEAD)
am_extn_dptr_push_lock <= 1'b1; else if(dptr_tseq_push &am_extn_dptr_tseq_s.seqt==`D_NVMC_DMA_DPTRT_DATAL) am_extn_dptr_push_lock <= 1'b0; end
always_comb begin: FSM_NXT_BLK am_fetch_nxt_state = am_fetch_cur_state; am_expr_dptr_tseq_rdy_nxt = 1'b0; am_fcher_cmd_set_nxt = 1'b0;
am_cmd_cfg_done_nxt = am_cmd_cfg_done; am_qlb_lba_ofst_nxt = am_qlb_lba_ofst; am_cryp_tseq_actv_req_nxt = am_cryp_tseq_actv_req;
am_cryp_tseq_actv_din_nxt = am_cryp_tseq_actv_din; am_addr_tseq_actv_req_nxt = am_addr_tseq_actv_req; am_addr_tseq_actv_sel_nxt = am_addr_tseq_actv_sel;
am_addr_tseq_actv_head_nxt = am_addr_tseq_actv_head; am_addr_tseq_x_addr_nxt = am_addr_tseq_x_addr; am_addr_tseq_x_size_nxt = am_addr_tseq_x_size;
am_addr_tseq_x_lba_end_nxt = am_addr_tseq_x_lba_end; am_rslt_actv_blk_rdy_nxt = 1'b0; am_qlb_tseq_done_nxt = am_qlb_tseq_done; am_cmd_obit_clr_nxt = 1'b0;
case(am_fetch_cur_state) AM_ST_IDLE: begin if((am_actv_dptr_tseq_vld |am_cur_dptr_info_vlds[1]) &~am_inatv_flow_ongo &~(am_addr_tseq_abor_req |am_addr_tseq_obit_req
|am_cryp_tseq_abor_req |am_cryp_tseq_obit_req |am_cmd_obit_clr) ) begin am_fetch_nxt_state = AM_ST_CMD;
am_expr_dptr_tseq_rdy_nxt = (am_expr_dptr_tseq_vld &~am_cur_dptr_info_vlds[0]); end else if(am_expr_dptr_tseq_vld &~am_expr_dptr_tseq_rdy) begin
if(am_expr_dptr_tseq_iswdup) am_expr_dptr_tseq_rdy_nxt = ~am_addr_tseq_wdup_req; else am_expr_dptr_tseq_rdy_nxt = am_inatv_flow_ongo
&~(|(am_expr_dptr_tseq_head.dmacid^am_inatv_flow_dmacid)); end else begin am_expr_dptr_tseq_rdy_nxt = 1'b0; end end AM_ST_CMD: begin if(&am_cur_dptr_info_vlds) begin
am_expr_dptr_tseq_rdy_nxt = 1'b0; if(am_fcher_cmd_set &am_cmd_ready) begin am_fetch_nxt_state = AM_ST_CRYP; am_qlb_lba_ofst_nxt = 16'h0; am_fcher_cmd_set_nxt = 1'b0;
am_cmd_cfg_done_nxt = 1'b1; end else if((~am_fcher_cmd_set &am_impt_cmd_obit_req) |am_impt_alms_obit_rls) begin am_fetch_nxt_state = AM_ST_DONE;
am_fcher_cmd_set_nxt = 1'b0; am_cmd_cfg_done_nxt = 1'b0; end else begin am_fcher_cmd_set_nxt = 1'b1; am_cmd_cfg_done_nxt = 1'b0; end
end else if(am_expr_dptr_tseq_vld) begin if(am_expr_dptr_tseq_iswdup &~am_expr_dptr_tseq_rdy) am_expr_dptr_tseq_rdy_nxt = ~am_addr_tseq_wdup_req; else
am_expr_dptr_tseq_rdy_nxt = (~am_cur_dptr_info_vlds[DPTR_SN-1]) & (~am_dptr_info_norm_set[DPTR_SN-1]); am_fcher_cmd_set_nxt = 1'b0; am_cmd_cfg_done_nxt = am_cmd_cfg_done;
end end AM_ST_CRYP: begin if( ((|am_avl_rslt_dpart_size) |am_rslt_dblk_vld) &(~am_cryp_tseq_actv_req)) begin am_fetch_nxt_state = AM_ST_CRYP;
am_cryp_tseq_actv_din_nxt.ctrl = (|am_avl_rslt_dpart_size)? am_cryp_tseq_din_s.ctrl: am_rslt_dblk_cryp;
am_cryp_tseq_actv_din_nxt.last_lba = (am_qlb_lba_ofst_a1==am_cur_dptr_info_lba_num); am_cryp_tseq_actv_din_nxt.lba_ofst = am_qlb_lba_ofst;
am_cryp_tseq_actv_din_nxt.seqt = `D_NVMC_DMA_COMNT_HEAD; am_cryp_tseq_actv_din_nxt.dmacid = am_cur_dptr_info_head.dmacid; am_cryp_tseq_actv_req_nxt = 1'b1;
end else if(am_cryp_tseq_actv_push) begin am_fetch_nxt_state = AM_ST_HEAD; am_cryp_tseq_actv_req_nxt = 1'b0; end else if(am_cmd_obit_ocurd) begin
am_fetch_nxt_state = AM_ST_DONE; am_cryp_tseq_actv_req_nxt = 1'b0; end else begin am_fetch_nxt_state = AM_ST_CRYP; am_cryp_tseq_actv_req_nxt = am_cryp_tseq_actv_req; end
end AM_ST_HEAD: begin am_addr_tseq_actv_sel_nxt = 1'b0; am_addr_tseq_actv_head_nxt.ctrl_id = am_cur_dptr_info_head.ctrl_id;
am_addr_tseq_actv_head_nxt.port_id = am_cur_dptr_info_head.port_id; am_addr_tseq_actv_head_nxt.last_lba = (am_qlb_lba_ofst_a1==am_cur_dptr_info_lba_num);
am_addr_tseq_actv_head_nxt.md_dix = am_cur_dptr_info_head.md_true &am_cur_dptr_info_head.mptr_true; am_addr_tseq_actv_head_nxt.md_true = am_cur_dptr_info_head.md_true;
am_addr_tseq_actv_head_nxt.blk_type = am_qlb_blk_type; am_addr_tseq_actv_head_nxt.md_size = am_cur_dptr_info_head.md_size;
am_addr_tseq_actv_head_nxt.lbas_log2 = am_cur_dptr_info_head.lbas_log2; am_addr_tseq_actv_head_nxt.lba_ofst = am_qlb_lba_ofst;
am_addr_tseq_actv_head_nxt.seqt = `D_NVMC_DMA_COMNT_HEAD; am_addr_tseq_actv_head_nxt.dmacid = am_cur_dptr_info_head.dmacid;
if(am_addr_tseq_actv_push &(~am_addr_tseq_actv_sel)) begin am_fetch_nxt_state = AM_ST_RLOAD; am_addr_tseq_actv_req_nxt = 1'b0; end else begin
am_addr_tseq_actv_req_nxt = 1'b1; end am_qlb_tseq_done_nxt = 1'b0; end AM_ST_RLOAD: begin if(|am_avl_rslt_dpart_size) begin am_fetch_nxt_state = AM_ST_BPUSH;
am_rslt_actv_blk_rdy_nxt = 1'b0; am_addr_tseq_actv_sel_nxt = 1'b1; am_addr_tseq_actv_req_nxt = 1'b1; am_addr_tseq_x_addr_nxt = am_pushed_dpart_stop_addr;
if(am_qlb_dpart_prv_enough) begin am_addr_tseq_x_size_nxt = am_qlb_dpart_req_remn; am_addr_tseq_x_lba_end_nxt = 1'b1; end else begin
am_addr_tseq_x_size_nxt = am_avl_rslt_dpart_size[12:0]; am_addr_tseq_x_lba_end_nxt = 1'b0; end end else if(am_rslt_actv_blk_vld &am_rslt_actv_blk_rdy) begin
am_fetch_nxt_state = AM_ST_BPUSH; am_rslt_actv_blk_rdy_nxt = 1'b0; am_addr_tseq_actv_sel_nxt = 1'b1; am_addr_tseq_actv_req_nxt = 1'b1;
am_addr_tseq_x_addr_nxt = am_rslt_actv_blk_addr; if(am_qlb_dpart_prv_enough_al) begin am_addr_tseq_x_size_nxt = am_qlb_dpart_req_remn; am_addr_tseq_x_lba_end_nxt = 1'b1;
end else begin am_addr_tseq_x_size_nxt = am_rslt_actv_blk_size[12:0]; am_addr_tseq_x_lba_end_nxt = 1'b0; end end else if(am_cmd_obit_ocurd) begin
am_fetch_nxt_state = AM_ST_DONE; am_rslt_actv_blk_rdy_nxt = 1'b1; end else begin am_rslt_actv_blk_rdy_nxt = 1'b1; end end AM_ST_BPUSH: begin
if(am_addr_tseq_actv_push) begin if(am_addr_tseq_actv_sel) begin am_fetch_nxt_state = am_addr_tseq_x_lba_end? AM_ST_DONE: AM_ST_RLOAD;
am_addr_tseq_actv_sel_nxt = am_addr_tseq_actv_sel; am_addr_tseq_actv_req_nxt = 1'b0; am_qlb_tseq_done_nxt = am_addr_tseq_x_lba_end; end end else begin
am_addr_tseq_actv_req_nxt = 1'b1; am_qlb_tseq_done_nxt = 1'b0; end end AM_ST_DONE: begin if(am_qlb_is_cmd_last |am_cmd_obit_ocurd) begin am_fetch_nxt_state = AM_ST_IDLE;
am_cmd_obit_clr_nxt = am_cmd_obit_ocurd; am_rslt_actv_blk_rdy_nxt = am_cmd_obit_ocurd; am_cmd_cfg_done_nxt = 1'b0; end else begin am_fetch_nxt_state = AM_ST_CRYP;
am_cmd_obit_clr_nxt = 1'b0; am_rslt_actv_blk_rdy_nxt = 1'b0; am_qlb_lba_ofst_nxt = (am_addr_tseq_actv_head.blk_type!=2'h2)? am_qlb_lba_ofst_a1[15:0]: am_qlb_lba_ofst;
am_cmd_cfg_done_nxt = am_cmd_cfg_done; end end default: am_fetch_nxt_state = AM_ST_IDLE; endcase end
assign am_expr_dptr_tseq_head = am_expr_dptr_tseq_data, am_expr_dptr_tseq_datal = am_expr_dptr_tseq_data, am_wdup_tseq_head = wdup_tseq_din;
assign am_actv_dptr_tseq_vld = ~(am_expr_dptr_tseq_inatv |am_expr_dptr_tseq_isclr |am_expr_dptr_tseq_iswdup) &am_expr_dptr_tseq_vld;
assign am_dptr_ldr_any_alive = am_dptr_ldr_payld_alive |am_dptr_ldr_chker_alive; assign am_dptr_info_norm_set = {2{am_actv_dptr_tseq_vld & am_expr_dptr_tseq_rdy}} & {
am_expr_dptr_tseq_datal.seqt == `D_NVMC_DMA_DPTRT_DATAL, am_expr_dptr_tseq_head.seqt == `D_NVMC_DMA_COMNT_HEAD};
assign am_dptr_info_rapid_set = {2{am_dptr_info_rapid_en & am_extn_dptr_tseq_push}} & { am_extn_dptr_tseq_din.seqt == `D_NVMC_DMA_DPTRT_DATAL,
am_extn_dptr_tseq_din.seqt == `D_NVMC_DMA_COMNT_HEAD}; assign am_cur_dptr_info_set = ~am_cur_dptr_info_vlds & (am_dptr_info_norm_set | am_dptr_info_rapid_set);
assign am_dptr_info_fade = (am_fetch_cur_state==AM_ST_DONE) &(am_qlb_is_cmd_last |am_cmd_obit_ocurd); assign am_cur_ongo_dmacid = am_cur_dptr_info_head.dmacid;
assign am_inatv_flow_set = (am_expr_dptr_tseq_vld &am_expr_dptr_tseq_inatv &(am_fetch_cur_state==AM_ST_IDLE)
&~am_inatv_flow_ongo &~am_addr_tseq_abor_req &~am_cryp_tseq_abor_req); assign am_inatv_flow_fade = ( am_inatv_flow_ongo &am_expr_dptr_tseq_vld
&(|(am_expr_dptr_tseq_head.dmacid^am_inatv_flow_dmacid))); assign am_addr_tseq_abor_raise = am_inatv_flow_set_d, am_cryp_tseq_abor_raise = am_inatv_flow_set_d;
always_comb begin case(am_cur_dptr_info_head.lbas_log2) 3'h0: begin am_cur_dptr_info_dw2lba_num = am_cur_dptr_info_head.num[(9-2)+:16];
am_cur_dptr_info_dw2lba_tail = |am_cur_dptr_info_head.num[(9-2)-1:0]; am_cur_dptr_info_lba_bytes = 13'd512; end 3'h1: begin
am_cur_dptr_info_dw2lba_num = am_cur_dptr_info_head.num[(10-2)+:16]; am_cur_dptr_info_dw2lba_tail = |am_cur_dptr_info_head.num[(10-2)-1:0];
am_cur_dptr_info_lba_bytes = 13'd1024; end 3'h2: begin am_cur_dptr_info_dw2lba_num = am_cur_dptr_info_head.num[(11-2)+:16];
am_cur_dptr_info_dw2lba_tail = |am_cur_dptr_info_head.num[(11-2)-1:0]; am_cur_dptr_info_lba_bytes = 13'd2048; end 3'h3: begin
am_cur_dptr_info_dw2lba_num = am_cur_dptr_info_head.num[(12-2)+:16]; am_cur_dptr_info_dw2lba_tail = |am_cur_dptr_info_head.num[(12-2)-1:0];
am_cur_dptr_info_lba_bytes = 13'd4096; end default: begin am_cur_dptr_info_dw2lba_num = am_cur_dptr_info_head.num[(12-2)+:16];
am_cur_dptr_info_dw2lba_tail = |am_cur_dptr_info_head.num[(12-2)-1:0]; am_cur_dptr_info_lba_bytes = 13'd512; end endcase case(am_cur_dptr_info_head.md_size)
3'h0: am_cur_dptr_info_meta_bytes = 8'd8; 3'h1: am_cur_dptr_info_meta_bytes = 8'd16; 3'h2: am_cur_dptr_info_meta_bytes = 8'd32; 3'h3: am_cur_dptr_info_meta_bytes = 8'd64;
3'h4: am_cur_dptr_info_meta_bytes = 8'd128; default: am_cur_dptr_info_meta_bytes = 8'd8; endcase if(am_cur_dptr_info_head.size_type)
am_cur_dptr_info_ttl_us_bytes = am_cur_dptr_info_head.num << 2; else begin case(am_cur_dptr_info_head.lbas_log2)
3'h0: am_cur_dptr_info_ttl_us_bytes = am_cur_dptr_info_head.num << 9; 3'h1: am_cur_dptr_info_ttl_us_bytes = am_cur_dptr_info_head.num << 10;
3'h2: am_cur_dptr_info_ttl_us_bytes = am_cur_dptr_info_head.num << 11; 3'h3: am_cur_dptr_info_ttl_us_bytes = am_cur_dptr_info_head.num << 12;
default: am_cur_dptr_info_ttl_us_bytes = am_cur_dptr_info_head.num << 9; endcase end case(am_cur_dptr_info_head.md_size)
3'h0: am_cur_dptr_info_ttl_mt_bytes = am_cur_dptr_info_head.num << 3; 3'h1: am_cur_dptr_info_ttl_mt_bytes = am_cur_dptr_info_head.num << 4;
3'h2: am_cur_dptr_info_ttl_mt_bytes = am_cur_dptr_info_head.num << 5; 3'h3: am_cur_dptr_info_ttl_mt_bytes = am_cur_dptr_info_head.num << 6;
3'h4: am_cur_dptr_info_ttl_mt_bytes = am_cur_dptr_info_head.num << 7; default: am_cur_dptr_info_ttl_mt_bytes = am_cur_dptr_info_head.num << 3; endcase end
assign am_qlb_blk_type = am_cur_dptr_info_head.md_true? 2'b11: 2'b01, am_qlb_is_cmd_last = am_addr_tseq_actv_head.last_lba, am_cmd_dptr_type[1:0] = am_cur_dptr_info_datal.ptr[63:62], am_cmd_dptr_value = am_cur_dptr_info_datal.ptr[63:0];
assign am_cmd_dptr_lbads = am_cur_dptr_info_head.lbas_log2, am_cmd_dptr_lbams = {am_cur_dptr_info_head.md_true,am_cur_dptr_info_head.md_size}, am_cmd_index = am_cur_dptr_info_head.dmacid, am_cmd_from_cmb = am_cur_dptr_info_head.from_cmb;
assign am_cmd_port_id = am_cur_dptr_info_head.port_id, am_cmd_ctrl_id = am_cur_dptr_info_head.ctrl_id, am_cmd_mps = am_cur_dptr_info_head.mps, am_cmd_sgls_rdc = am_cur_dptr_info_head.sgls_rdc;
assign am_cmd_cmb_start_addr = 64'h0, am_cmd_cmb_end_addr = 64'h0, am_cmd_cmb_info = 9'h0, am_cmd_dptr_size = am_cmd_umdat_req_remn[31:0];
assign am_cmd_valid = am_fcher_cmd_set, am_rslt_dpart_sel = 1'b0, am_rslt_actv_blk_addr = am_rslt_dblk_addr, am_rslt_actv_blk_size = am_rslt_dblk_size;
assign am_rslt_actv_blk_last = am_rslt_dblk_last, am_rslt_actv_blk_vld = am_rslt_dblk_vld, am_rslt_dblk_rdy = am_rslt_actv_blk_rdy |am_cmd_obit_ocurd, am_qlb_dpart_req_remn = am_qlb_umdat_req_remn[12:0];
assign am_avl_rslt_umdat_size_nxa = {LINTB,am_avl_rslt_umdat_size[31:0]} +{LINTB,am_rslt_dblk_size}, am_avl_rslt_dpart_size = am_avl_rslt_umdat_size[31:0], am_qlb_umdat_prv_enough_al = (am_avl_rslt_umdat_size_nxa[31:0] >={19'h0,am_qlb_umdat_req_remn[12:0]}), am_qlb_dpart_prv_enough_al = am_qlb_umdat_prv_enough_al;
assign am_qlb_umdat_prv_enough = (am_avl_rslt_umdat_size[31:0] >={19'h0,am_qlb_umdat_req_remn[12:0]}), am_qlb_dpart_prv_enough = am_qlb_umdat_prv_enough, am_pushed_dpart_stop_addr = am_pushed_umdat_stop_addr[63:0], am_qlb_lba_ofst_a1 = {LINTB,am_qlb_lba_ofst} +1'b1;
assign am_addr_tseq_actv_body.axcmb = 2'h0, am_addr_tseq_actv_body.lba_end = am_addr_tseq_x_lba_end, am_addr_tseq_actv_body.size = am_addr_tseq_x_size, am_addr_tseq_actv_body.addr = am_addr_tseq_x_addr;
assign am_addr_tseq_actv_body.seqt = `D_NVMC_DMA_ADDRT_BODY, am_addr_tseq_actv_body.dmacid = am_addr_tseq_actv_head.dmacid, am_addr_tseq_actv_din = am_addr_tseq_actv_sel? am_addr_tseq_actv_body: am_addr_tseq_actv_head, am_addr_tseq_actv_push = addr_tseq_push &(am_addr_tseq_src_sel==OTSEQ_SEL_ACTV);
assign am_addr_tseq_obit_raise = am_cmd_obit_clr; always_comb begin if(am_addr_tseq_actv_head.md_true &~(am_addr_tseq_actv_head.md_dix&HOST_SIDE[0]))
am_qlb_umdat_req_max_nxt = ({LINTB,am_cur_dptr_info_lba_bytes} + {LINTB,5'h0,am_cur_dptr_info_meta_bytes});
else if({19'h0,am_cur_dptr_info_lba_bytes}>am_cmd_umdat_req_remn[31:0]) am_qlb_umdat_req_max_nxt = {1'b0,am_cmd_umdat_req_remn[12:0]}; else
am_qlb_umdat_req_max_nxt = {1'b0,am_cur_dptr_info_lba_bytes}; end
assign am_addr_tseq_wdup_raise = IS_WR_PTR[0] ? 1'b0 : (am_expr_dptr_tseq_vld & am_expr_dptr_tseq_rdy & (am_expr_dptr_tseq_head.seqt==`D_NVMC_DMA_COMNT_WDUP));
assign am_addr_tseq_push_nxt = ~addr_tseq_full &~addr_tseq_push &( am_addr_tseq_actv_req | am_addr_tseq_obit_req | am_addr_tseq_wdup_req | am_addr_tseq_abor_req );
assign am_addr_tseq_src_sel_nxt = am_addr_tseq_actv_req? OTSEQ_SEL_ACTV: am_addr_tseq_obit_req? OTSEQ_SEL_OBIT: am_addr_tseq_wdup_req? OTSEQ_SEL_WDUP:
am_addr_tseq_abor_req? OTSEQ_SEL_ABOR: am_addr_tseq_src_sel;
assign am_cryp_tseq_actv_push = cryp_tseq_push &(am_cryp_tseq_src_sel==OCRYP_SEL_ACTV), am_cryp_tseq_obit_raise = am_cmd_obit_clr;
assign am_cryp_tseq_push_nxt = ~cryp_tseq_full &~cryp_tseq_push &( am_cryp_tseq_actv_req | am_cryp_tseq_obit_req | am_cryp_tseq_abor_req );
assign am_cryp_tseq_src_sel_nxt = am_cryp_tseq_actv_req? OCRYP_SEL_ACTV: am_cryp_tseq_obit_req? OCRYP_SEL_OBIT: am_cryp_tseq_abor_req? OCRYP_SEL_ABOR:
am_cryp_tseq_src_sel; assign am_cryp_tseq_din_s = cryp_tseq_din; assign am_rslt_err_rdy_nxt = (~am_rslt_err_info[0] &~ptrerr_tseq_full)
|( am_rslt_err_info[0] &~buserr_tseq_full);
assign buserr_tseq_push = am_rslt_err_vld &am_rslt_err_info[0], am_buserr_tseq_din_s.dmacid = am_cmd_index, buserr_tseq_din = am_buserr_tseq_din_s, ptrerr_tseq_push = am_rslt_err_vld &~am_rslt_err_info[0];
assign am_ptrerr_tseq_din_s.dmacid = am_cmd_index, ptrerr_tseq_din = am_ptrerr_tseq_din_s, am_rslt_dblk_addr[63:48] = 16'h0;
assign am_impt_cmd_obit_hit = am_cur_dptr_info_vlds[DPTR_SN-1] &(~am_dptr_info_fade) &( wdup_tseq_push &(am_cur_dptr_info_head.dmacid==am_wdup_tseq_head.dmacid) );
assign am_impt_cmd_obit_rls = am_cur_dptr_info_vlds[DPTR_SN-1] &am_impt_cmd_obit_req &(~am_cmd_valid |am_cmd_cfg_done); assign am_impt_alms_obit_hit = wdup_tseq_push &(
(am_actv_dptr_tseq_vld &(am_expr_dptr_tseq_head.dmacid==am_wdup_tseq_head.dmacid)) ||(~am_cur_dptr_info_vlds[DPTR_SN-1] &am_cur_dptr_info_vlds[0]
&(am_cur_dptr_info_head.dmacid==am_wdup_tseq_head.dmacid)) ); assign am_impt_alms_obit_rls = am_cur_dptr_info_vlds[DPTR_SN-1] &am_impt_alms_obit_req
&(am_cur_dptr_info_head.dmacid==am_impt_alms_obit_cid); assign am_cmd_obit_raise = (am_rslt_err_vld &am_rslt_err_rdy) |am_impt_cmd_obit_rls |am_impt_alms_obit_rls;
assign am_cmd_discard_nxt = am_impt_cmd_obit_req &am_cmd_cfg_done, wdup_tseq_full = am_impt_wdup_push_req |am_impt_cmd_obit_req |am_impt_alms_obit_req, am_impt_wdup_tseq_full = am_lc_dptr_tseq_full |am_extn_dptr_tseq_push |am_extn_dptr_push_lock, am_impt_wdup_tseq_push = ~am_impt_wdup_tseq_full &am_impt_wdup_push_req;
assign am_extn_dptr_tseq_s = dptr_tseq_din, am_extn_dptr_tseq_push = dptr_tseq_push, am_extn_dptr_tseq_din = dptr_tseq_din, dptr_tseq_full = am_lc_dptr_tseq_full;
assign am_lc_dptr_tseq_push = (am_extn_dptr_tseq_push &~am_dptr_info_rapid_en) |am_impt_wdup_tseq_push;
assign am_lc_dptr_tseq_din = am_extn_dptr_tseq_push? dptr_tseq_din: {{(DPTR_TSEQW-WDUP_TSEQW){1'b0}},am_impt_wdup_tseq_head};
assign am_dptr_info_rapid_en = (((am_fetch_cur_state==AM_ST_IDLE) | (am_fetch_cur_state==AM_ST_CMD))) &~( am_dptr_ldr_any_alive |am_cur_dptr_info_vlds[DPTR_SN-1]
|am_inatv_flow_ongo |am_addr_tseq_abor_req |am_addr_tseq_obit_req); nvmc_dma_cmn_tseq_loader #(            .PAYLD_DEPTH (DPTR_TSEQ_DEP ), .PAYLD_TSEQW (DPTR_TSEQW ),
.ABDN_TSEQW (ABDN_TSEQW ), .TYPE_SIZE (4 ), .TYPE_HEAD (`D_NVMC_DMA_COMNT_HEAD), .TYPE_WDUP (`D_NVMC_DMA_COMNT_WDUP), .CID_W (CID_W ) ) dptr_tseq_loader (
.abdn_tseq_full (abdn_tseq_full ), .abdn_tseq_din (abdn_tseq_din ), .abdn_tseq_push (abdn_tseq_push ), .abdn_flush_en (1'b0 ), .payld_tseq_full (am_lc_dptr_tseq_full ),
.payld_tseq_din (am_lc_dptr_tseq_din ), .payld_tseq_push (am_lc_dptr_tseq_push ), .expr_tseq_inatv (am_expr_dptr_tseq_inatv ),
.expr_tseq_isclr (am_expr_dptr_tseq_isclr ), .expr_tseq_iswdup (am_expr_dptr_tseq_iswdup), .expr_tseq_data (am_expr_dptr_tseq_data ),
.expr_tseq_vld (am_expr_dptr_tseq_vld ), .expr_tseq_rdy (am_expr_dptr_tseq_rdy ), .payld_suspend (dptr_tseq_suspd ), .payld_alive (am_dptr_ldr_payld_alive ),
.chker_alive (am_dptr_ldr_chker_alive ), .clk (clk ), .rst_n (rst_n ) ); nvmc_dma_addr_bufid #(            .INTIDW (INTIDW ), .USERW (USERW ), .DATAW (DATAW ),
.IS_WR_PTR (IS_WR_PTR) ) bufid_fetch ( .amst_rd_req (amst_rd_req ), .amst_rd_ack (amst_rd_ack ), .amst_rd_addr (amst_rd_addr ), .amst_rd_size (amst_rd_size ),
.amst_rd_intid (amst_rd_intid ), .amst_rd_aruser (amst_rd_aruser ), .amst_rd_avail (amst_rd_avail ), .amst_rd_cnsum (amst_rd_cnsum ), .amst_rd_data (amst_rd_data ),
.amst_rd_parity (amst_rd_parity ), .amst_rd_resp (amst_rd_resp ), .amst_rd_retid (amst_rd_retid ), .amst_rd_eop (amst_rd_eop ), .hww_buf_req (hww_buf_req ),
.hww_buf_req_id (hww_buf_req_id ), .hww_buf_ack (hww_buf_ack ), .hww_buf_bid (hww_buf_bid ), .hww_buf_num (hww_buf_num ), .hww_buf_grp (hww_buf_grp ),
.cmd_dptr_type (am_cmd_dptr_type ), .cmd_dptr_value (am_cmd_dptr_value ), .cmd_dptr_size (am_cmd_dptr_size ), .cmd_dptr_lbads (am_cmd_dptr_lbads ),
.cmd_dptr_lbams (am_cmd_dptr_lbams ), .cmd_port_id (am_cmd_port_id ), .cmd_ctrl_id (am_cmd_ctrl_id ), .cmd_index (am_cmd_index[7:0] ), .cmd_valid (am_cmd_valid ),
.cmd_ready (am_cmd_ready ), .cmd_discard (am_cmd_discard ), .rslt_dblk_addr (am_rslt_dblk_addr[47:0]), .rslt_dblk_size (am_rslt_dblk_size ),
.rslt_dblk_cryp (am_rslt_dblk_cryp ), .rslt_dblk_last (am_rslt_dblk_last ), .rslt_dblk_vld (am_rslt_dblk_vld ), .rslt_dblk_rdy (am_rslt_dblk_rdy ),
.rslt_err_info (am_rslt_err_info ), .rslt_err_vld (am_rslt_err_vld ), .rslt_err_rdy (am_rslt_err_rdy ), .scfg_buf_grp0_base (scfg_buf_grp0_base ),
.scfg_buf_grp1_base (scfg_buf_grp1_base ), .scfg_buf_grp2_base (scfg_buf_grp2_base ), .scfg_buf_grp3_base (scfg_buf_grp3_base ), .clk (clk ), .rst_n (rst_n ) );

endmodule
