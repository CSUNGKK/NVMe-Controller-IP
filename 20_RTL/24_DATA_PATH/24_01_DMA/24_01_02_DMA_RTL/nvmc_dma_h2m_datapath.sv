`include "nvmc_dma_def.svh"

module nvmc_dma_h2m_datapath #(
  parameter RADDR_TSEQ_DEP    = 16,
  parameter RBUF_TSEQ_DEP     = 4,
  parameter SECU_TSEQ_DEP     = 16,
  parameter CRYP_TSEQ_DEP     = 8,
  parameter WBUF_TSEQ_DEP     = 8,
  parameter WADDR_TSEQ_DEP    = 16,
  parameter BUSR_INTIDW       = `D_NVMC_DMA_HOST_RBUS_INTIDW,
  parameter BUSW_INTIDW       = `D_NVMC_DMA_MSUB_WBUS_INTIDW,
  parameter BUSR_USERW        = `D_NVMC_DMA_HOST_RBUS_USERW,
  parameter BUSW_USERW        = `D_NVMC_DMA_MSUB_WBUS_USERW,
  parameter CRYP_TSEQW        = `D_NVMC_DMA_CRYP_TSEQW,
  parameter ADDR_TSEQW        = `D_NVMC_DMA_ADDR_TSEQW,
  parameter RBUF_TSEQW        = `D_NVMC_DMA_RBUF_TSEQW,
  parameter WBUF_TSEQW        = `D_NVMC_DMA_WBUF_TSEQW,
  parameter SECU_TSEQW        = `D_NVMC_DMA_SECU_TSEQW,
  parameter DONE_TSEQW        = `D_NVMC_DMA_DONE_TSEQW,
  parameter PIERR_TSEQW       = `D_NVMC_DMA_PIERR_TSEQW,
  parameter BUSERR_TSEQW      = `D_NVMC_DMA_BUSERR_TSEQW,
  parameter ABDN_TSEQW        = `D_NVMC_DMA_ABDN_TSEQW,
  parameter CRYP_CFGW         = `D_NVMC_DMA_CRYP_CFG_IFOW,
  parameter PICHK_CFGW        = `D_NVMC_DMA_PICHK_CFG_IFOW,
  parameter DATAW             = `D_NVMC_DMA_DATA_BUS_DW,
  parameter CID_W             = `D_NVMC_DMA_CID_W,
  parameter RBUF_SEG_NUM      = `D_NVMC_DMA_RBUF_SEG_NUM,
  parameter WBUF_SEG_NUM      = `D_NVMC_DMA_WBUF_SEG_NUM,
  parameter RBUF_SEG_NUM_LOG2 = `D_NVMC_DMA_RBUF_SEG_NUM_LOG2,
  parameter WBUF_SEG_NUM_LOG2 = `D_NVMC_DMA_WBUF_SEG_NUM_LOG2,
  parameter BUF_SEG_DDEP_LOG2 = `D_NVMC_DMA_BUF_SEG_DDEP_LOG2,
  parameter DATA_EW           = `D_NVMC_DMA_DATA_PARI_DW,
  parameter RBUF_SRAM_AW      = RBUF_SEG_NUM_LOG2+BUF_SEG_DDEP_LOG2+1,
  parameter WBUF_SRAM_AW      = WBUF_SEG_NUM_LOG2+BUF_SEG_DDEP_LOG2+1
)(
  output logic [63:0]                  amst_rd_addr,
  output logic [12:0]                  amst_rd_size,
  output logic [BUSR_INTIDW-1:0]       amst_rd_intid,
  output logic [BUSR_USERW-1:0]        amst_rd_aruser,
  output logic                         amst_rd_req,
  input                                amst_rd_ack,
  input        [DATAW-1:0]             amst_rd_data,
  input        [(DATAW/8)-1:0]         amst_rd_parity,
  input        [1:0]                   amst_rd_resp,
  input        [BUSR_INTIDW-1:0]       amst_rd_retid,
  input                                amst_rd_avail,
  output logic                         amst_rd_cnsum,
  output logic [63:0]                  amst_wr_addr,
  output logic [12:0]                  amst_wr_size,
  output logic [BUSW_INTIDW-1:0]       amst_wr_intid,
  output logic [BUSW_USERW-1:0]        amst_wr_wuser,
  output logic [DATAW-1:0]             amst_wr_data,
  output logic [DATAW/8-1:0]           amst_wr_parity,
  output logic                         amst_wr_req,
  input                                amst_wr_ack,
  input        [BUSW_INTIDW-1:0]       amst_wr_bretid,
  input        [1:0]                   amst_wr_bresp,
  input                                amst_wr_bvalid,
  output logic                         amst_wr_bready,

  output logic                         raddr_tseq_full,
  input        [ADDR_TSEQW-1:0]        raddr_tseq_din,
  input                                raddr_tseq_push,
  output logic                         secu_tseq_full,
  input        [SECU_TSEQW-1:0]        secu_tseq_din,
  input                                secu_tseq_push,
  output logic                         cryp_tseq_full,
  input        [CRYP_TSEQW-1:0]        cryp_tseq_din,
  input                                cryp_tseq_push,
  output logic                         waddr_tseq_full,
  input        [ADDR_TSEQW-1:0]        waddr_tseq_din,
  input                                waddr_tseq_push,
  input                                done_tseq_full,
  output logic [DONE_TSEQW-1:0]        done_tseq_din,
  output logic                         done_tseq_push,
  input                                flow_tseq_suspd,

  input                                rbuserr_tseq_full,
  output logic [BUSERR_TSEQW-1:0]      rbuserr_tseq_din,
  output logic                         rbuserr_tseq_push,
  input                                pierr_tseq_full,
  output logic [PIERR_TSEQW-1:0]       pierr_tseq_din,
  output logic                         pierr_tseq_push,
  input                                wbuserr_tseq_full,
  output logic [BUSERR_TSEQW-1:0]      wbuserr_tseq_din,
  output logic                         wbuserr_tseq_push,
  input                                rsmecc_tseq_full,
  output logic [CID_W-1:0]             rsmecc_tseq_din,
  output logic                         rsmecc_tseq_push,
  input                                wsmecc_tseq_full,
  output logic [CID_W-1:0]             wsmecc_tseq_din,
  output logic                         wsmecc_tseq_push,
  output logic                         rabdn_tseq_full,
  input        [ABDN_TSEQW-1:0]        rabdn_tseq_din,
  input                                rabdn_tseq_push,
  output logic                         pabdn_tseq_full,
  input        [ABDN_TSEQW-1:0]        pabdn_tseq_din,
  input                                pabdn_tseq_push,
  output logic                         wabdn_tseq_full,
  input        [ABDN_TSEQW-1:0]        wabdn_tseq_din,
  input                                wabdn_tseq_push,

  output logic                         cryp_arb_req,
  input                                cryp_arb_ack,
  output logic [CRYP_CFGW-1:0]         cryp_hwcfg_data,
  output logic                         cryp_hwcfg_req,
  input                                cryp_hwcfg_ack,
  output logic [DATAW-1:0]             cryp_drv_data,
  output logic                         cryp_drv_vld,
  input                                cryp_drv_rdy,
  input        [DATAW-1:0]             cryp_load_data,
  input                                cryp_load_vld,
  output logic                         cryp_load_rdy,
  output logic [127:0]                 cryp_tw_data,
  output logic [2:0]                   cryp_tw_mem_id,
  output logic                         cryp_tw_algo,
  output logic [3:0]                   cryp_tw_key_id,
  output logic                         cryp_tw_push,

  output logic                         pichk_arb_req,
  input                                pichk_arb_ack,
  output logic [PICHK_CFGW-1:0]        pichk_cfg_data,
  output logic                         pichk_cfg_req,
  input                                pichk_cfg_ack,
  output logic [DATAW-1:0]             pichk_drv_data,
  output logic                         pichk_drv_ismt,
  output logic                         pichk_drv_vld,
  input                                pichk_drv_rdy,
  input        [DATAW-1:0]             pichk_load_data,
  input                                pichk_load_ismt,
  input                                pichk_load_vld,
  output logic                         pichk_load_rdy,
  input        [4:0]                   pichk_stat_data,
  input                                pichk_stat_vld,
  output logic                         pichk_stat_rdy,

  output logic                         impt_rbuf_pop_arb_req,
  input                                impt_rbuf_pop_arb_ack,
  output logic [WBUF_SEG_NUM_LOG2-1:0] impt_rbuf_pop_seg,
  output logic                         impt_rbuf_pop_en,
  input        [DATAW-1:0]             impt_rbuf_pop_data,
  input        [DATAW/8-1:0]           impt_rbuf_pop_parity,
  input        [1:0]                   impt_rbuf_pop_eccsts,
  input                                impt_rbuf_pop_dvld,
  output logic                         impt_rbuf_pop_ord_sel,
  input                                impt_rbuf_pop_ord_empty,
  output logic [WBUF_SEG_NUM_LOG2-1:0] impt_rbuf_seg_rls_idx,
  output logic                         impt_rbuf_seg_rls_en,
  output logic                         impt_wbuf_tseq_full,
  input        [WBUF_TSEQW-1:0]        impt_wbuf_tseq_din,
  input        [15:0]                  impt_wbuf_tseq_lbaidx,
  input        [12:0]                  impt_wbuf_tseq_lbasz,
  input                                impt_wbuf_tseq_push,
  input                                impt_wbuf_tseq_cnfm,
  input                                expt_wbuf_tseq_full1,
  output logic [WBUF_TSEQW-1:0]        expt_wbuf_tseq_din,
  output logic [15:0]                  expt_wbuf_tseq_lbaidx,
  output logic [12:0]                  expt_wbuf_tseq_lbasz,
  output logic                         expt_wbuf_tseq_push1,
  output logic                         expt_wbuf_tseq_cnfm1,
  input                                expt_wbuf_pop_arb_req,
  output logic                         expt_wbuf_pop_arb_ack,
  input        [WBUF_SEG_NUM_LOG2-1:0] expt_wbuf_pop_seg,
  input                                expt_wbuf_pop_en,
  output logic [DATAW-1:0]             expt_wbuf_pop_data,
  output logic [DATAW/8-1:0]           expt_wbuf_pop_parity,
  output logic [1:0]                   expt_wbuf_pop_eccsts,
  output logic                         expt_wbuf_pop_dvld,
  input                                expt_wbuf_pop_ord_sel,
  output logic                         expt_wbuf_pop_ord_empty,
  input        [WBUF_SEG_NUM_LOG2-1:0] expt_wbuf_seg_rls_idx,
  input                                expt_wbuf_seg_rls_en,

  output logic [RBUF_SRAM_AW-1:0]      rbuf_sram_waddr,
  output logic [DATA_EW-1:0]           rbuf_sram_wdata,
  output logic                         rbuf_sram_we,
  output logic [RBUF_SRAM_AW-1:0]      rbuf_sram_raddr,
  output logic                         rbuf_sram_re,
  input        [DATA_EW-1:0]           rbuf_sram_rdata,
  input        [1:0]                   rbuf_sram_ecc_error,
  output logic [WBUF_SRAM_AW-1:0]      wbuf_sram_waddr,
  output logic [DATA_EW-1:0]           wbuf_sram_wdata,
  output logic                         wbuf_sram_we,
  output logic [WBUF_SRAM_AW-1:0]      wbuf_sram_raddr,
  output logic                         wbuf_sram_re,
  input        [DATA_EW-1:0]           wbuf_sram_rdata,
  input        [1:0]                   wbuf_sram_ecc_error,

  output logic [CID_W-1:0]             sigmon_proc_ok_dmacid,
  output logic [15:0]                  sigmon_proc_ok_lbaidx,
  input        [2:0]                   scfg_max_burst_size_h,
  input        [2:0]                   scfg_max_burst_size_m,

  input                                clk,
  input                                rst_n
);
  localparam BUF_SEG_META_DEP_LOG2 = `D_NVMC_DMA_BUF_SEG_MDEP_LOG2;
  localparam CLR_TSEQW             = `D_NVMC_DMA_CLR_TSEQW;
  `define NVMC_DMA_DEF_STRUCT
`include "nvmc_dma_def.svh"
`undef NVMC_DMA_DEF_STRUCT


  logic                         rbuf_tseq_full;
  logic [RBUF_TSEQW-1:0]        rbuf_tseq_din;
  logic                         rbuf_tseq_push;

  logic                         ntv_rbuf_tseq_push;
  logic                         ntv_rbuf_tseq_full;
  logic [RBUF_TSEQW-1:0]        ntv_rbuf_tseq_din;
  logic                         ntv_rbuf_tseq_expect;
  logic [RBUF_TSEQW-1:0]        impt_rbuf_tseq_din;
  logic                         impt_rbuf_tseq_push;

  logic                         wbuf_tseq_push;
  logic                         wbuf_tseq_full;
  logic [WBUF_TSEQW-1:0]        wbuf_tseq_din;
  wbuf_tseq_head_t            wbuf_tseq_din_s   ;
  logic                         wbuf_tseq_ishint;

  logic                         rbuf_seg_aval_cnsm;
  logic                         rbuf_seg_aval_ok;
  logic [RBUF_SEG_NUM_LOG2-1:0] rbuf_seg_aval_idx;
  logic [RBUF_SEG_NUM_LOG2:0]   rbuf_seg_aval_cnt;
  logic                         rbuf_seg_rls_en;
  logic [RBUF_SEG_NUM_LOG2-1:0] rbuf_seg_rls_idx;
  logic [RBUF_SEG_NUM_LOG2-1:0] rbuf_push_seg;
  logic                         rbuf_push_en;
  logic [BUF_SEG_DDEP_LOG2:0]   rbuf_push_ptr;
  logic [DATAW-1:0]             rbuf_push_data;
  logic [DATAW/8-1:0]           rbuf_push_parity;
  logic [DATA_EW-1:0]           rbuf_push_exdata;
  logic                         rbuf_push_ord_full;
  logic [RBUF_SEG_NUM_LOG2-1:0] rbuf_pop_seg;
  logic                         rbuf_pop_en;
  logic [BUF_SEG_DDEP_LOG2:0]   rbuf_pop_ptr;
  logic                         rbuf_pop_dvld;
  logic [DATAW-1:0]             rbuf_pop_data;
  logic [DATAW/8-1:0]           rbuf_pop_parity;
  logic [DATA_EW-1:0]           rbuf_pop_exdata;
  logic [1:0]                   rbuf_pop_eccsts;
  logic                         rbuf_pop_ord_empty;

  logic                         rbuf_pop_src_ext;
  logic                         edp_rbuf_pop_arb_req;
  logic                         edp_rbuf_pop_arb_ack;
  logic                         edp_rbuf_pop_arb_sel;
  logic [RBUF_SEG_NUM_LOG2-1:0] edp_rbuf_pop_seg;
  logic                         edp_rbuf_pop_en;
  logic [BUF_SEG_DDEP_LOG2:0]   edp_rbuf_pop_ptr;
  logic                         edp_rbuf_pop_dvld;
  logic [DATAW-1:0]             edp_rbuf_pop_data;
  logic [1:0]                   edp_rbuf_pop_eccsts;
  logic [DATAW/8-1:0]           edp_rbuf_pop_parity;
  logic                         edp_rbuf_seg_rls_en;
  logic [RBUF_SEG_NUM_LOG2-1:0] edp_rbuf_seg_rls_idx;
  logic                         edp_rbuf_seg_rls_bsel;
  logic                         impt_rbuf_pop_arb_ack_d;

  logic                         wbuf_seg_aval_cnsm;
  logic                         wbuf_seg_aval_ok;
  logic [WBUF_SEG_NUM_LOG2-1:0] wbuf_seg_aval_idx;
  logic [WBUF_SEG_NUM_LOG2:0]   wbuf_seg_aval_cnt;
  logic                         wbuf_seg_rls_en;
  logic [WBUF_SEG_NUM_LOG2-1:0] wbuf_seg_rls_idx;
  logic [WBUF_SEG_NUM_LOG2-1:0] wbuf_push_seg;
  logic                         wbuf_push_en;
  logic [BUF_SEG_DDEP_LOG2:0]   wbuf_push_ptr;
  logic [DATAW-1:0]             wbuf_push_data;
  logic [DATAW/8-1:0]           wbuf_push_parity;
  logic [DATA_EW-1:0]           wbuf_push_exdata;
  logic                         wbuf_push_ord_sel;
  logic                         wbuf_push_ord_full;
  logic                         wbuf_push_done;
  logic [WBUF_SEG_NUM_LOG2-1:0] wbuf_pop_seg;
  logic                         wbuf_pop_en;
  logic [BUF_SEG_DDEP_LOG2:0]   wbuf_pop_ptr;
  logic                         wbuf_pop_dvld;
  logic [DATAW-1:0]             wbuf_pop_data;
  logic [1:0]                   wbuf_pop_eccsts;
  logic [DATAW/8-1:0]           wbuf_pop_parity;
  logic [DATA_EW-1:0]           wbuf_pop_exdata;
  logic                         wbuf_pop_ord_sel;
  logic                         wbuf_pop_ord_empty;

  logic                         wbuf_pop_dst_ext;
  logic                         ntv_wbuf_tseq_push0;
  logic                         ntv_wbuf_tseq_push2;
  logic                         ntv_wbuf_pop_arb_req;
  logic                         ntv_wbuf_pop_arb_ack;
  logic [WBUF_SEG_NUM_LOG2-1:0] ntv_wbuf_pop_seg;
  logic                         ntv_wbuf_pop_en;
  logic [BUF_SEG_DDEP_LOG2:0]   ntv_wbuf_pop_ptr;
  logic                         ntv_wbuf_pop_ord_sel;
  logic                         ntv_wbuf_pop_dvld;
  logic                         ntv_wbuf_seg_rls_en;
  logic [WBUF_SEG_NUM_LOG2-1:0] ntv_wbuf_seg_rls_idx;
  logic [1:0]                   fulwid_wbuf_pop_arb_req;
  logic [1:0]                   fulwid_wbuf_pop_arb_ack;
  logic                         fulwid_wbuf_pop_arb_sel;
  logic                         expt_wbuf_seg_rls_en1_rcd;
  logic [WBUF_SEG_NUM_LOG2-1:0] expt_wbuf_seg_rls_idx1_rcd;
  logic                         impt_rbuf_tseq_push_req;




  assign rbuf_push_exdata[DATAW-1:0] = rbuf_push_data;
  assign wbuf_push_exdata[DATAW-1:0] = wbuf_push_data;
  assign rbuf_pop_data               = rbuf_pop_exdata[DATAW-1:0];
  assign wbuf_pop_data               = wbuf_pop_exdata[DATAW-1:0];
  `ifdef D_NVMC_DMA_VZ_PARITY
  assign rbuf_push_exdata[DATAW+:(DATAW/8)] = rbuf_push_parity;
  assign wbuf_push_exdata[DATAW+:(DATAW/8)] = wbuf_push_parity;
  assign rbuf_pop_parity                    = rbuf_pop_exdata[DATAW+:(DATAW/8)];
  assign wbuf_pop_parity                    = wbuf_pop_exdata[DATAW+:(DATAW/8)];
  `else
  assign wbuf_pop_parity = {(DATAW/8){1'b0}};
  assign rbuf_pop_parity = {(DATAW/8){1'b0}};
  `endif

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      sigmon_proc_ok_dmacid <= {CID_W{1'b0}};
    else if(wbuf_tseq_push |expt_wbuf_tseq_push1)
      sigmon_proc_ok_dmacid <= wbuf_tseq_din[CID_W-1:0];
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      sigmon_proc_ok_lbaidx <= 16'h0;
    else if(wbuf_tseq_push |expt_wbuf_tseq_push1)
      sigmon_proc_ok_lbaidx <= expt_wbuf_tseq_lbaidx;
  end




  assign fulwid_wbuf_pop_arb_req                       = {expt_wbuf_pop_arb_req ,ntv_wbuf_pop_arb_req};
  assign {expt_wbuf_pop_arb_ack, ntv_wbuf_pop_arb_ack} = fulwid_wbuf_pop_arb_ack;
  assign wbuf_tseq_push                                = ntv_wbuf_tseq_push0 |ntv_wbuf_tseq_push2;
  assign wbuf_pop_dst_ext                              = fulwid_wbuf_pop_arb_sel;
  assign wbuf_seg_rls_en                               = ntv_wbuf_seg_rls_en |expt_wbuf_seg_rls_en1_rcd;
  assign wbuf_seg_rls_idx                              = ntv_wbuf_seg_rls_en? ntv_wbuf_seg_rls_idx: expt_wbuf_seg_rls_idx1_rcd;
  assign wbuf_pop_seg                                  = wbuf_pop_dst_ext? expt_wbuf_pop_seg: ntv_wbuf_pop_seg;
  assign wbuf_pop_en                                   = wbuf_pop_dst_ext? expt_wbuf_pop_en: ntv_wbuf_pop_en;
  assign wbuf_pop_ord_sel                              = wbuf_pop_dst_ext? expt_wbuf_pop_ord_sel: ntv_wbuf_pop_ord_sel;
  assign wbuf_pop_ptr                                  = {(BUF_SEG_DDEP_LOG2+1){1'b0}};
  assign expt_wbuf_pop_dvld                            = wbuf_pop_dst_ext &wbuf_pop_dvld;
  assign expt_wbuf_pop_data                            = wbuf_pop_data;
  assign expt_wbuf_pop_eccsts                          = wbuf_pop_eccsts;
  assign expt_wbuf_pop_parity                          = wbuf_pop_parity;
  assign expt_wbuf_pop_ord_empty                       = wbuf_pop_ord_empty;
  assign expt_wbuf_tseq_din                            = wbuf_tseq_din;
  assign wbuf_tseq_din_s                               = wbuf_tseq_din;
  assign wbuf_tseq_ishint                              = wbuf_tseq_din_s.seqt[3] &(|wbuf_tseq_din_s.seqt[2:0]);
  assign ntv_wbuf_pop_dvld                             = ~wbuf_pop_dst_ext &wbuf_pop_dvld;


  assign rbuf_pop_src_ext      = edp_rbuf_pop_arb_sel;
  assign rbuf_pop_seg          = edp_rbuf_pop_seg;
  assign rbuf_pop_en           = (~rbuf_pop_src_ext &edp_rbuf_pop_en);
  assign rbuf_pop_ptr          = edp_rbuf_pop_ptr;
  assign rbuf_seg_rls_en       = (~edp_rbuf_seg_rls_bsel &edp_rbuf_seg_rls_en);
  assign rbuf_seg_rls_idx      = edp_rbuf_seg_rls_idx;
  assign impt_rbuf_pop_arb_req = edp_rbuf_pop_arb_req &edp_rbuf_pop_arb_sel;
  assign impt_rbuf_pop_seg     = edp_rbuf_pop_seg[WBUF_SEG_NUM_LOG2-1:0];
  assign impt_rbuf_pop_en      = ( rbuf_pop_src_ext &edp_rbuf_pop_en);
  assign impt_rbuf_pop_ord_sel = ~impt_rbuf_pop_arb_ack_d &impt_rbuf_pop_arb_ack;
  assign impt_rbuf_seg_rls_en  = ( edp_rbuf_seg_rls_bsel &edp_rbuf_seg_rls_en);
  assign impt_rbuf_seg_rls_idx = edp_rbuf_seg_rls_idx[WBUF_SEG_NUM_LOG2-1:0];
  assign edp_rbuf_pop_arb_ack = (~edp_rbuf_pop_arb_sel) |
                                ( edp_rbuf_pop_arb_sel &impt_rbuf_pop_arb_ack);
  assign edp_rbuf_pop_dvld   = rbuf_pop_dvld |impt_rbuf_pop_dvld;
  assign edp_rbuf_pop_data   = rbuf_pop_src_ext? impt_rbuf_pop_data: rbuf_pop_data;
  assign edp_rbuf_pop_eccsts = rbuf_pop_src_ext? impt_rbuf_pop_eccsts: rbuf_pop_eccsts;
  `ifdef D_NVMC_DMA_VZ_PARITY
  assign edp_rbuf_pop_parity = rbuf_pop_src_ext? impt_rbuf_pop_parity: rbuf_pop_parity;
  `else
  assign edp_rbuf_pop_parity = {(DATAW/8){1'b0}};
  `endif

  assign ntv_rbuf_tseq_full = rbuf_tseq_full;
  assign rbuf_tseq_push     = ntv_rbuf_tseq_push |impt_rbuf_tseq_push;
  assign rbuf_tseq_din    = (impt_rbuf_tseq_push_req &~ntv_rbuf_tseq_push)?
                              impt_rbuf_tseq_din: ntv_rbuf_tseq_din;

  nvmc_dma_impt_stage #(
    .WBUF_TSEQW     (WBUF_TSEQW        ),
    .RBUF_TSEQW     (RBUF_TSEQW        ),
    .CLR_TSEQW      (CLR_TSEQW         ),
    .CID_W          (CID_W             )
  ) u_impt_stage (
    .wbuf_tseq_din      (impt_wbuf_tseq_din    ),
    .wbuf_tseq_lbaidx   (impt_wbuf_tseq_lbaidx ),
    .wbuf_tseq_lbasz    (impt_wbuf_tseq_lbasz  ),
    .wbuf_tseq_push     (impt_wbuf_tseq_push   ),
    .wbuf_tseq_cnfm     (impt_wbuf_tseq_cnfm   ),
    .rbuf_seg_rls_en    (impt_rbuf_seg_rls_en  ),
    .rbuf_tseq_full     (rbuf_tseq_full        ),
    .ntv_rbuf_tseq_expect(ntv_rbuf_tseq_expect ),
    .wbuf_tseq_full     (impt_wbuf_tseq_full   ),
    .rbuf_tseq_din      (impt_rbuf_tseq_din    ),
    .rbuf_tseq_push     (impt_rbuf_tseq_push   ),
    .rbuf_tseq_push_req (impt_rbuf_tseq_push_req),
    .clk                (clk                   ),
    .rst_n              (rst_n                 )
  );

  nvmc_dma_expt_stage #(
    .SEG_NUM_LOG2   (WBUF_SEG_NUM_LOG2 )
  ) u_expt1_stage (
    .tseq_push      (expt_wbuf_tseq_push1     ),
    .wbuf_ishint    (wbuf_tseq_ishint         ),
    .push_done      (wbuf_push_done           ),
    .hold_mask      (ntv_wbuf_seg_rls_en      ),
    .seg_rls_en     (expt_wbuf_seg_rls_en     ),
    .seg_rls_idx    (expt_wbuf_seg_rls_idx    ),
    .prepared       (),
    .cnfm           (expt_wbuf_tseq_cnfm1     ),
    .hint_d         (),
    .seg_rls_en_rcd (expt_wbuf_seg_rls_en1_rcd),
    .seg_rls_idx_rcd(expt_wbuf_seg_rls_idx1_rcd),
    .clk            (clk                      ),
    .rst_n          (rst_n                    )
  );





nvmc_seg_buffer #(
  .SEG_NUM_LOG2  (RBUF_SEG_NUM_LOG2    ),
  .SEG_NUM       (RBUF_SEG_NUM         ),
  .DATA_DEP_LOG2 (BUF_SEG_DDEP_LOG2    ),
  .META_PART_EN  (1                    ),
  .META_DEP_LOG2 (BUF_SEG_META_DEP_LOG2),
  .RAM_IODLY_OFF (1                    ),
  .ORDER_ACC     (0                    ),
  .DATAW         (DATA_EW              )
) dpath_rbuf (
  .seg_aval_cnsm  (rbuf_seg_aval_cnsm ),
  .seg_aval_ok    (rbuf_seg_aval_ok   ),
  .seg_aval_idx   (rbuf_seg_aval_idx  ),
  .seg_aval_cnt   (rbuf_seg_aval_cnt  ),
  .seg_rls_en     (rbuf_seg_rls_en    ),
  .seg_rls_idx    (rbuf_seg_rls_idx   ),
  .push_seg       (rbuf_push_seg      ),
  .push_en        (rbuf_push_en       ),
  .push_ptr       (rbuf_push_ptr      ),
  .push_data      (rbuf_push_exdata   ),
  .push_ord_sel   (1'b0               ),
  .push_ord_full  (rbuf_push_ord_full ),
  .pop_seg        (rbuf_pop_seg       ),
  .pop_en         (rbuf_pop_en        ),
  .pop_ptr        (rbuf_pop_ptr       ),
  .pop_dvld       (rbuf_pop_dvld      ),
  .pop_data       (rbuf_pop_exdata    ),
  .pop_eccsts     (rbuf_pop_eccsts    ),
  .pop_ord_sel    (1'b0               ),
  .pop_ord_empty  (rbuf_pop_ord_empty ),
  .sram_waddr     (rbuf_sram_waddr    ),
  .sram_wen       (rbuf_sram_we       ),
  .sram_wdata     (rbuf_sram_wdata    ),
  .sram_raddr     (rbuf_sram_raddr    ),
  .sram_ren       (rbuf_sram_re       ),
  .sram_rdata     (rbuf_sram_rdata    ),
  .sram_ecc_error (rbuf_sram_ecc_error),
  .clk            (clk                ),
  .rst_n          (rst_n              )
);


nvmc_seg_buffer #(
  .SEG_NUM_LOG2  (WBUF_SEG_NUM_LOG2    ),
  .SEG_NUM       (WBUF_SEG_NUM         ),
  .DATA_DEP_LOG2 (BUF_SEG_DDEP_LOG2    ),
  .META_PART_EN  (1                    ),
  .META_DEP_LOG2 (BUF_SEG_META_DEP_LOG2),
  .RAM_IODLY_OFF (1                    ),
  .ORDER_ACC     (1                    ),
  .DATAW         (DATA_EW              )
) dpath_wbuf (
  .seg_aval_cnsm  (wbuf_seg_aval_cnsm ),
  .seg_aval_ok    (wbuf_seg_aval_ok   ),
  .seg_aval_idx   (wbuf_seg_aval_idx  ),
  .seg_aval_cnt   (wbuf_seg_aval_cnt  ),
  .seg_rls_en     (wbuf_seg_rls_en    ),
  .seg_rls_idx    (wbuf_seg_rls_idx   ),
  .push_seg       (wbuf_push_seg      ),
  .push_en        (wbuf_push_en       ),
  .push_ptr       (wbuf_push_ptr      ),
  .push_data      (wbuf_push_exdata   ),
  .push_ord_sel   (wbuf_push_ord_sel  ),
  .push_ord_full  (wbuf_push_ord_full ),
  .pop_seg        (wbuf_pop_seg       ),
  .pop_en         (wbuf_pop_en        ),
  .pop_ptr        (wbuf_pop_ptr       ),
  .pop_dvld       (wbuf_pop_dvld      ),
  .pop_data       (wbuf_pop_exdata    ),
  .pop_eccsts     (wbuf_pop_eccsts    ),
  .pop_ord_sel    (wbuf_pop_ord_sel   ),
  .pop_ord_empty  (wbuf_pop_ord_empty ),
  .sram_waddr     (wbuf_sram_waddr    ),
  .sram_wen       (wbuf_sram_we       ),
  .sram_wdata     (wbuf_sram_wdata    ),
  .sram_raddr     (wbuf_sram_raddr    ),
  .sram_ren       (wbuf_sram_re       ),
  .sram_rdata     (wbuf_sram_rdata    ),
  .sram_ecc_error (wbuf_sram_ecc_error),
  .clk            (clk                ),
  .rst_n          (rst_n              )
);


nvmc_dma_dp_rd_if #(
  .ADDR_TSEQ_DEP (RADDR_TSEQ_DEP   ),
  .INTIDW        (BUSR_INTIDW      ),
  .USERW         (BUSR_USERW       ),
  .SEG_NUM_LOG2  (RBUF_SEG_NUM_LOG2),
  .SEG_DDEP_LOG2 (BUF_SEG_DDEP_LOG2),
  .RD_HOST_MODE  (1                )
) dpath_read (
  .amst_rd_addr        (amst_rd_addr         ),
  .amst_rd_size        (amst_rd_size         ),
  .amst_rd_intid       (amst_rd_intid        ),
  .amst_rd_aruser      (amst_rd_aruser       ),
  .amst_rd_req         (amst_rd_req          ),
  .amst_rd_ack         (amst_rd_ack          ),
  .amst_rd_data        (amst_rd_data         ),
  .amst_rd_parity      (amst_rd_parity       ),
  .amst_rd_resp        (amst_rd_resp         ),
  .amst_rd_retid       (amst_rd_retid        ),
  .amst_rd_avail       (amst_rd_avail        ),
  .amst_rd_cnsum       (amst_rd_cnsum        ),
  .seg_aval_idx        (rbuf_seg_aval_idx    ),
  .seg_aval_cnt        (rbuf_seg_aval_cnt    ),
  .seg_aval_ok         (rbuf_seg_aval_ok     ),
  .seg_aval_cnsm       (rbuf_seg_aval_cnsm   ),
  .push_seg            (rbuf_push_seg        ),
  .push_ptr            (rbuf_push_ptr        ),
  .push_data           (rbuf_push_data       ),
  .push_parity         (rbuf_push_parity     ),
  .push_en             (rbuf_push_en         ),
  .addr_tseq_full      (raddr_tseq_full      ),
  .addr_tseq_din       (raddr_tseq_din       ),
  .addr_tseq_push      (raddr_tseq_push      ),
  .obuf_tseq_full      (ntv_rbuf_tseq_full   ),
  .obuf_tseq_din       (ntv_rbuf_tseq_din    ),
  .obuf_tseq_push      (ntv_rbuf_tseq_push   ),
  .obuf_tseq_expect    (ntv_rbuf_tseq_expect ),
  .buserr_tseq_full    (rbuserr_tseq_full    ),
  .buserr_tseq_din     (rbuserr_tseq_din     ),
  .buserr_tseq_push    (rbuserr_tseq_push    ),
  .abdn_tseq_full      (rabdn_tseq_full      ),
  .abdn_tseq_din       (rabdn_tseq_din       ),
  .abdn_tseq_push      (rabdn_tseq_push      ),
  .flow_tseq_suspd     (flow_tseq_suspd      ),
  .scfg_max_burst_size (scfg_max_burst_size_h),
  .clk                 (clk                  ),
  .rst_n               (rst_n                )
);


nvmc_dma_dp_proc #(
  .CRYP_DECODE   (0                ),
  .IBUF_TSEQ_DEP (RBUF_TSEQ_DEP    ),
  .SECU_TSEQ_DEP (SECU_TSEQ_DEP    ),
  .CRYP_TSEQ_DEP (CRYP_TSEQ_DEP    ),
  .CRYP_CFGW     (CRYP_CFGW        ),
  .PICHK_CFGW    (PICHK_CFGW       ),
  .ISEG_NUM_LOG2 (RBUF_SEG_NUM_LOG2),
  .OSEG_NUM_LOG2 (WBUF_SEG_NUM_LOG2),
  .SEG_DDEP_LOG2 (BUF_SEG_DDEP_LOG2)
) dpath_proc (
  .src_pop_arb_req   (edp_rbuf_pop_arb_req ),
  .src_pop_arb_ack   (edp_rbuf_pop_arb_ack ),
  .src_pop_arb_sel   (edp_rbuf_pop_arb_sel ),
  .src_pop_seg       (edp_rbuf_pop_seg     ),
  .src_pop_ptr       (edp_rbuf_pop_ptr     ),
  .src_pop_en        (edp_rbuf_pop_en      ),
  .src_pop_data      (edp_rbuf_pop_data    ),
  .src_pop_parity    (edp_rbuf_pop_parity  ),
  .src_pop_eccsts    (edp_rbuf_pop_eccsts  ),
  .src_pop_dvld      (edp_rbuf_pop_dvld    ),
  .src_seg_rls_bsel  (edp_rbuf_seg_rls_bsel),
  .src_seg_rls_idx   (edp_rbuf_seg_rls_idx ),
  .src_seg_rls_en    (edp_rbuf_seg_rls_en  ),
  .dst_seg_aval_idx  (wbuf_seg_aval_idx    ),
  .dst_seg_aval_cnt  (wbuf_seg_aval_cnt    ),
  .dst_seg_aval_ok   (wbuf_seg_aval_ok     ),
  .dst_seg_aval_cnsm (wbuf_seg_aval_cnsm   ),
  .dst_push_seg      (wbuf_push_seg        ),
  .dst_push_ptr      (wbuf_push_ptr        ),
  .dst_push_data     (wbuf_push_data       ),
  .dst_push_parity   (wbuf_push_parity     ),
  .dst_push_en       (wbuf_push_en         ),
  .dst_push_ord_sel  (wbuf_push_ord_sel    ),
  .dst_push_ord_full (wbuf_push_ord_full   ),
  .dst_push_done     (wbuf_push_done       ),
  .cryp_arb_req      (cryp_arb_req         ),
  .cryp_arb_ack      (cryp_arb_ack         ),
  .cryp_hwcfg_data   (cryp_hwcfg_data      ),
  .cryp_hwcfg_req    (cryp_hwcfg_req       ),
  .cryp_hwcfg_ack    (cryp_hwcfg_ack       ),
  .cryp_drv_data     (cryp_drv_data        ),
  .cryp_drv_vld      (cryp_drv_vld         ),
  .cryp_drv_rdy      (cryp_drv_rdy         ),
  .cryp_load_data    (cryp_load_data       ),
  .cryp_load_vld     (cryp_load_vld        ),
  .cryp_load_rdy     (cryp_load_rdy        ),
  .cryp_tw_data      (cryp_tw_data         ),
  .cryp_tw_mem_id    (cryp_tw_mem_id       ),
  .cryp_tw_algo      (cryp_tw_algo         ),
  .cryp_tw_key_id    (cryp_tw_key_id       ),
  .cryp_tw_push      (cryp_tw_push         ),
  .pichk_arb_req     (pichk_arb_req        ),
  .pichk_arb_ack     (pichk_arb_ack        ),
  .pichk_cfg_data    (pichk_cfg_data       ),
  .pichk_cfg_req     (pichk_cfg_req        ),
  .pichk_cfg_ack     (pichk_cfg_ack        ),
  .pichk_drv_data    (pichk_drv_data       ),
  .pichk_drv_ismt    (pichk_drv_ismt       ),
  .pichk_drv_vld     (pichk_drv_vld        ),
  .pichk_drv_rdy     (pichk_drv_rdy        ),
  .pichk_load_data   (pichk_load_data      ),
  .pichk_load_ismt   (pichk_load_ismt      ),
  .pichk_load_vld    (pichk_load_vld       ),
  .pichk_load_rdy    (pichk_load_rdy       ),
  .pichk_stat_data   (pichk_stat_data      ),
  .pichk_stat_vld    (pichk_stat_vld       ),
  .pichk_stat_rdy    (pichk_stat_rdy       ),
  .ibuf_tseq_full    (rbuf_tseq_full       ),
  .ibuf_tseq_din     (rbuf_tseq_din        ),
  .ibuf_tseq_push    (rbuf_tseq_push       ),
  .secu_tseq_full    (secu_tseq_full       ),
  .secu_tseq_din     (secu_tseq_din        ),
  .secu_tseq_push    (secu_tseq_push       ),
  .cryp_tseq_full    (cryp_tseq_full       ),
  .cryp_tseq_din     (cryp_tseq_din        ),
  .cryp_tseq_push    (cryp_tseq_push       ),
  .obuf_tseq_full_p0 (wbuf_tseq_full       ),
  .obuf_tseq_full_p1 (expt_wbuf_tseq_full1 ),
  .obuf_tseq_full_p2 (wbuf_tseq_full       ),
  .obuf_tseq_din     (wbuf_tseq_din        ),
  .obuf_tseq_lbaidx  (expt_wbuf_tseq_lbaidx),
  .obuf_tseq_lbasz   (expt_wbuf_tseq_lbasz ),
  .obuf_tseq_push_p0 (ntv_wbuf_tseq_push0  ),
  .obuf_tseq_push_p1 (expt_wbuf_tseq_push1 ),
  .obuf_tseq_push_p2 (ntv_wbuf_tseq_push2  ),
  .abdn_tseq_full    (pabdn_tseq_full      ),
  .abdn_tseq_din     (pabdn_tseq_din       ),
  .abdn_tseq_push    (pabdn_tseq_push      ),
  .pierr_tseq_full   (pierr_tseq_full      ),
  .pierr_tseq_din    (pierr_tseq_din       ),
  .pierr_tseq_push   (pierr_tseq_push      ),
  .bfecc_tseq_full   (rsmecc_tseq_full     ),
  .bfecc_tseq_din    (rsmecc_tseq_din      ),
  .bfecc_tseq_push   (rsmecc_tseq_push     ),
  .flow_tseq_suspd   (flow_tseq_suspd      ),
  .clk               (clk                  ),
  .rst_n             (rst_n                )
);


nvmc_dma_dp_wr_if #(
  .ADDR_TSEQ_DEP (WADDR_TSEQ_DEP   ),
  .IBUF_TSEQ_DEP (WBUF_TSEQ_DEP    ),
  .INTIDW        (BUSW_INTIDW      ),
  .USERW         (BUSW_USERW       ),
  .SEG_NUM_LOG2  (WBUF_SEG_NUM_LOG2),
  .SEG_DDEP_LOG2 (BUF_SEG_DDEP_LOG2),
  .WR_HOST_MODE  (0                )
) dpath_write (
  .amst_wr_addr       (amst_wr_addr        ),
  .amst_wr_size       (amst_wr_size        ),
  .amst_wr_intid      (amst_wr_intid       ),
  .amst_wr_wuser      (amst_wr_wuser       ),
  .amst_wr_data       (amst_wr_data        ),
  .amst_wr_parity     (amst_wr_parity      ),
  .amst_wr_req        (amst_wr_req         ),
  .amst_wr_ack        (amst_wr_ack         ),
  .amst_wr_bretid     (amst_wr_bretid      ),
  .amst_wr_bresp      (amst_wr_bresp       ),
  .amst_wr_bvalid     (amst_wr_bvalid      ),
  .amst_wr_bready     (amst_wr_bready      ),
  .pop_arb_req        (ntv_wbuf_pop_arb_req),
  .pop_arb_ack        (ntv_wbuf_pop_arb_ack),
  .pop_seg            (ntv_wbuf_pop_seg    ),
  .pop_ptr            (ntv_wbuf_pop_ptr    ),
  .pop_en             (ntv_wbuf_pop_en     ),
  .pop_data           (wbuf_pop_data       ),
  .pop_parity         (wbuf_pop_parity     ),
  .pop_eccsts         (wbuf_pop_eccsts     ),
  .pop_dvld           (ntv_wbuf_pop_dvld   ),
  .pop_ord_sel        (ntv_wbuf_pop_ord_sel),
  .pop_ord_empty      (wbuf_pop_ord_empty  ),
  .seg_rls_idx        (ntv_wbuf_seg_rls_idx),
  .seg_rls_en         (ntv_wbuf_seg_rls_en ),
  .addr_tseq_full     (waddr_tseq_full     ),
  .addr_tseq_din      (waddr_tseq_din      ),
  .addr_tseq_push     (waddr_tseq_push     ),
  .ibuf_tseq_full     (wbuf_tseq_full      ),
  .ibuf_tseq_din      (wbuf_tseq_din       ),
  .ibuf_tseq_push     (wbuf_tseq_push      ),
  .done_tseq_full     (done_tseq_full      ),
  .done_tseq_din      (done_tseq_din       ),
  .done_tseq_push     (done_tseq_push      ),
  .buserr_tseq_full   (wbuserr_tseq_full   ),
  .buserr_tseq_din    (wbuserr_tseq_din    ),
  .buserr_tseq_push   (wbuserr_tseq_push   ),
  .bfecc_tseq_full    (wsmecc_tseq_full    ),
  .bfecc_tseq_din     (wsmecc_tseq_din     ),
  .bfecc_tseq_push    (wsmecc_tseq_push    ),
  .xmecc_tseq_full    (1'b0                ),
  .xmecc_tseq_din     (),
  .xmecc_tseq_push    (),
  .abdn_tseq_full     (wabdn_tseq_full     ),
  .abdn_tseq_din      (wabdn_tseq_din      ),
  .abdn_tseq_push     (wabdn_tseq_push     ),
  .dixmt_sram_waddr   (),
  .dixmt_sram_wdata   (),
  .dixmt_sram_wparity (),
  .dixmt_sram_we      (),
  .dixmt_sram_raddr   (),
  .dixmt_sram_re      (),
  .dixmt_sram_rdata   ({DATAW{1'b0}}       ),
  .dixmt_sram_rparity   ({(DATAW/8){1'b0}}    ),
  .dixmt_sram_ecc_error (2'b0                 ),
  .flow_tseq_suspd      (flow_tseq_suspd      ),
  .scfg_max_burst_size  (scfg_max_burst_size_m),
  .clk                  (clk                  ),
  .rst_n                (rst_n                )
);

nvmc_dma_bus_wr_arb #(
  .ARB_NUM_LOG2 (1),
  .SDBD_NEED    (0)
) wbuf_pop_arbiter (
  .arb_req_vec  (fulwid_wbuf_pop_arb_req),
  .arb_ack_vec  (fulwid_wbuf_pop_arb_ack),
  .arb_sel_idx  (fulwid_wbuf_pop_arb_sel),
  .arb_sel_rls  (1'b0                   ),
  .sdbd_din_arr (),
  .sdbd_dout    (),
  .clk          (clk                    ),
  .rst_n        (rst_n                  )
);


endmodule
