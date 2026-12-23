`include "nvmc_dma_def.svh"




module nvmc_dma_addr_engine_m2h (
  output [CTRL_NUM_W-1:0] hwp_cmd_ctrl_id_h,
  input [CTRL_NUM_W-1:0] hwp_cmd_ctrl_id_a,
  input [63:0] hwp_rslt_dblk_addr_h,
  output [63:0] hwp_rslt_dblk_addr_a,
  input [31:0] hwp_rslt_dblk_size_h,
  output [31:0] hwp_rslt_dblk_size_a,
  input [1:0] hwp_rslt_dblk_axcmb_h,
  output [1:0] hwp_rslt_dblk_axcmb_a,
  input hwp_rslt_dblk_vld_h,
  output hwp_rslt_dblk_vld_a,
  input [63:0] hwp_rslt_mblk_addr_h,
  output [63:0] hwp_rslt_mblk_addr_a,
  input [31:0] hwp_rslt_mblk_size_h,
  output [31:0] hwp_rslt_mblk_size_a,
  input [1:0] hwp_rslt_mblk_axcmb_h,
  output [1:0] hwp_rslt_mblk_axcmb_a,
  input hwp_rslt_mblk_vld_h,
  output hwp_rslt_mblk_vld_a,
  output h_wdptr_tseq_full,
  input [DPTR_TSEQW-1:0] h_wdptr_tseq_din,
  input h_wdptr_tseq_push,
  input csr_nvmrd_suspd_ack,
  input hwp_addr_tseq_full,
  output [ADDR_TSEQW-1:0] hwp_addr_tseq_din,
  output hwp_addr_tseq_push,
  input hwp_buserr_tseq_full,
  output [BUSERR_TSEQW-1:0] hwp_buserr_tseq_din,
  output hwp_buserr_tseq_push,
  input hwp_ptrerr_tseq_full,
  output [HPTRERR_TSEQW-1:0] hwp_ptrerr_tseq_din,
  output hwp_ptrerr_tseq_push,
  output [DMACID_W-1:0] hwp_ptrdone_dmacid,
  output hwp_ptrdone_set,
  output hwp_abdn_tseq_full,
  input [ABDN_TSEQW-1:0] hwp_abdn_tseq_din,
  input hwp_abdn_tseq_push,
  output hwp_wdup_tseq_full,
  input [WDUP_TSEQW-1:0] hwp_wdup_tseq_din,
  input hwp_wdup_tseq_push,
  output [CTRL_NUM_W-1:0] hwp_scfg_lkup_addr,
  output hwp_scfg_lkup_req,
  input hwp_scfg_lkup_ack,
  input [3:0] scfg_lkupx_mps,
  input [7:0] scfg_lkupx_sgls8b,
  input [51:0] scfg_lkupx_cmbsa,
  input [51:0] scfg_lkupx_cmbea,
  input [CMB_IFOW-1:0] scfg_lkupx_cmbifo,
  input [51:0] scfg_lkupx_pmrsa,
  input [51:0] scfg_lkupx_pmrea,
  input [PMR_IFOW-1:0] scfg_lkupx_pmrifo,
  input clk,
  input rst_n,
  output hwp_bus_rd_req,
  input hwp_bus_rd_ack,
  output [63:0] hwp_bus_rd_addr,
  output [12:0] hwp_bus_rd_size,
  output [HRBUS_INTIDW-1:0] hwp_bus_rd_intid,
  output [HPRPSGL_USERW-1:0] hwp_bus_rd_aruser,
  input hwp_bus_rd_avail,
  output hwp_bus_rd_cnsum,
  input [HPRPSGL_USERW-1:0] hwp_bus_rd_ruser,
  input [DATAW-1:0] hwp_bus_rd_data,
  input [(DATAW/8)-1:0] hwp_bus_rd_parity,
  input [1:0] hwp_bus_rd_resp,
  input [HRBUS_INTIDW-1:0] hwp_bus_rd_retid,
  input hwp_bus_rd_eop,
  output hwp_dptr_sram_we,
  output [HOST_DPTR_SRAM_AW-1:0] hwp_dptr_sram_waddr,
  output [(DATAW/8)-1:0] hwp_dptr_sram_wbe,
  output [DATAW-1:0] hwp_dptr_sram_wdata,
  output hwp_dptr_sram_re,
  output [HOST_DPTR_SRAM_AW-1:0] hwp_dptr_sram_raddr,
  input [DATAW-1:0] hwp_dptr_sram_rdata,
  input [1:0] hwp_dptr_sram_ecc_error,
  output hwp_mptr_sram_we,
  output [HOST_MPTR_SRAM_AW-1:0] hwp_mptr_sram_waddr,
  output [(DATAW/8)-1:0] hwp_mptr_sram_wbe,
  output [DATAW-1:0] hwp_mptr_sram_wdata,
  output hwp_mptr_sram_re,
  output [HOST_MPTR_SRAM_AW-1:0] hwp_mptr_sram_raddr,
  input [DATAW-1:0] hwp_mptr_sram_rdata,
  input [1:0] hwp_mptr_sram_ecc_error,
  output [63:0] mrp_bus_rd_addr,
  output [12:0] mrp_bus_rd_size,
  output [MRBUS_INTIDW-1:0] mrp_bus_rd_intid,
  output [MRBUS_USERW-1:0] mrp_bus_rd_aruser,
  output mrp_bus_rd_req,
  input mrp_bus_rd_ack,
  input [DESCW-1:0] mrp_bus_rd_data,
  input [(DESCW/8)-1:0] mrp_bus_rd_parity,
  input [1:0] mrp_bus_rd_resp,
  input [HRBUS_INTIDW-1:0] mrp_bus_rd_retid,
  input mrp_bus_rd_eop,
  input mrp_bus_rd_avail,
  output mrp_bus_rd_cnsum,
  output m_rdptr_tseq_full,
  input [DPTR_TSEQW-1:0] m_rdptr_tseq_din,
  input m_rdptr_tseq_push,
  input mrp_cryp_tseq_full,
  output [CRYP_TSEQW-1:0] mrp_cryp_tseq_din,
  output mrp_cryp_tseq_push,
  input mrp_addr_tseq_full,
  output [ADDR_TSEQW-1:0] mrp_addr_tseq_din,
  output mrp_addr_tseq_push,
  input mrp_buserr_tseq_full,
  output [BUSERR_TSEQW-1:0] mrp_buserr_tseq_din,
  output mrp_buserr_tseq_push,
  input mrp_ptrerr_tseq_full,
  output [MPTRERR_TSEQW-1:0] mrp_ptrerr_tseq_din,
  output mrp_ptrerr_tseq_push,
  output mrp_abdn_tseq_full,
  input [ABDN_TSEQW-1:0] mrp_abdn_tseq_din,
  input mrp_abdn_tseq_push,
  output mrp_wdup_tseq_full,
  input [WDUP_TSEQW-1:0] mrp_wdup_tseq_din,
  input mrp_wdup_tseq_push,
  output [`D_NVMC_DMA_CID_W-1:0] x_h_cmd_index,
  input x_a_cmd_wr_host,
  output [7:0] x_m_hww_buf_req_id,
  output x_m_hww_buf_req,
  input x_m_hww_buf_ack,
  input [15:0] x_m_hww_buf_bid,
  input [7:0] x_m_hww_buf_num,
  input [1:0] x_m_hww_buf_grp,
  input [47:6] x_m_scfg_buf_grp0_base,
  input [47:6] x_m_scfg_buf_grp1_base,
  input [47:6] x_m_scfg_buf_grp2_base,
  input [47:6] x_m_scfg_buf_grp3_base
);
  localparam CTRL_NUM_W        = `D_NVMC_DMA_MAX_CTRL_NUM_LOG2;
  localparam CTRL_NUM          = (2**`D_NVMC_DMA_MAX_CTRL_NUM_LOG2);
  localparam SQ_NUM            = (2**`D_NVMC_DMA_MAX_SQ_NUM_LOG2);
  localparam DESC_FSRC_W       = `D_NVMC_DMA_DESC_SRC_NUM_LOG2;
  localparam DESC_FSRC_NUM     = `D_NVMC_DMA_DESC_SRC_NUM;
  localparam DESC_FCH_IDW      = `D_NVMC_DMA_DESC_FCH_IDW;
  localparam START_TSEQW       = `D_NVMC_DMA_START_TSEQW;
  localparam DPTR_TSEQW        = `D_NVMC_DMA_DPTR_TSEQW;
  localparam CRYP_TSEQW        = `D_NVMC_DMA_CRYP_TSEQW;
  localparam ADDR_TSEQW        = `D_NVMC_DMA_ADDR_TSEQW;
  localparam RBUF_TSEQW        = `D_NVMC_DMA_RBUF_TSEQW;
  localparam WBUF_TSEQW        = `D_NVMC_DMA_WBUF_TSEQW;
  localparam SECU_TSEQW        = `D_NVMC_DMA_SECU_TSEQW;
  localparam RETN_TSEQW        = `D_NVMC_DMA_RETN_TSEQW;
  localparam DONE_TSEQW        = `D_NVMC_DMA_DONE_TSEQW;
  localparam CMPL_TSEQW        = `D_NVMC_DMA_CMPL_TSEQW;
  localparam CMPR_TSEQW        = `D_NVMC_DMA_CMPR_TSEQW;
  localparam VCKERR_TSEQW      = `D_NVMC_DMA_VCKERR_TSEQW;
  localparam BUSERR_TSEQW      = `D_NVMC_DMA_BUSERR_TSEQW;
  localparam PIERR_TSEQW       = `D_NVMC_DMA_PIERR_TSEQW;
  localparam HPTRERR_TSEQW     = `D_NVMC_DMA_HPTRERR_TSEQW;
  localparam MPTRERR_TSEQW     = `D_NVMC_DMA_MPTRERR_TSEQW;
  localparam ABDN_TSEQW        = `D_NVMC_DMA_ABDN_TSEQW;
  localparam WDUP_TSEQW        = `D_NVMC_DMA_WDUP_TSEQW;
  localparam CRYP_CFGW         = `D_NVMC_DMA_CRYP_CFG_IFOW;
  localparam PICHK_CFGW        = `D_NVMC_DMA_PICHK_CFG_IFOW;
  localparam DMACID_W          = `D_NVMC_DMA_CID_W;
  localparam DATAW             = `D_NVMC_DMA_DATA_BUS_DW;
  localparam DESCW             = `D_NVMC_DMA_DESC_BUS_DW;
  localparam DATA_EW           = `D_NVMC_DMA_DATA_PARI_DW;
  localparam HRBUS_INTIDW      = `D_NVMC_DMA_HOST_RBUS_INTIDW;
  localparam HWBUS_INTIDW      = `D_NVMC_DMA_HOST_WBUS_INTIDW;
  localparam MRBUS_INTIDW      = `D_NVMC_DMA_MSUB_RBUS_INTIDW;
  localparam MWBUS_INTIDW      = `D_NVMC_DMA_MSUB_WBUS_INTIDW;
  localparam DRBUS_INTIDW      = `D_NVMC_DMA_DESC_RBUS_INTIDW;
  localparam DWBUS_INTIDW      = `D_NVMC_DMA_DESC_WBUS_INTIDW;
  localparam HRBUS_USERW       = `D_NVMC_DMA_HOST_RBUS_USERW;
  localparam HWBUS_USERW       = `D_NVMC_DMA_HOST_WBUS_USERW;
  localparam MRBUS_USERW       = `D_NVMC_DMA_MSUB_RBUS_USERW;
  localparam MWBUS_USERW       = `D_NVMC_DMA_MSUB_WBUS_USERW;
  localparam HPRPSGL_USERW     = `D_NVMC_DMA_PRPSGL_BUS_USERW;
  localparam RBUF_SEG_NUMW     = `D_NVMC_DMA_RBUF_SEG_NUM_LOG2;
  localparam WBUF_SEG_NUMW     = `D_NVMC_DMA_WBUF_SEG_NUM_LOG2;
  localparam BUF_SEG_DEPW      = `D_NVMC_DMA_BUF_SEG_DDEP_LOG2;
  localparam HOST_DPTR_SRAM_AW = 7;
  localparam HOST_MPTR_SRAM_AW = 3;
  localparam ERR_RPT2_IFOW     = `D_NVMC_DMA_ERR_RPT2_IFOW;
  localparam CMB_IFOW          = 7;
  localparam PMR_IFOW          = 3;
  localparam SRAM_ECCW         = 11;
  localparam H_DPTR_TSEQ_DEP = 4;
  localparam H_DPTR_TSEQW = `D_NVMC_DMA_DPTR_TSEQW;
  localparam H_ADDR_TSEQW = `D_NVMC_DMA_ADDR_TSEQW;
  localparam H_ABDN_TSEQW = `D_NVMC_DMA_ABDN_TSEQW;
  localparam H_WDUP_TSEQW = `D_NVMC_DMA_WDUP_TSEQW;
  localparam H_BUSERR_TSEQW = `D_NVMC_DMA_BUSERR_TSEQW;
  localparam H_HPTRERR_TSEQW = `D_NVMC_DMA_HPTRERR_TSEQW;
  localparam H_CID_W = `D_NVMC_DMA_CID_W;
  localparam H_CTRL_NUM_W = `D_NVMC_DMA_MAX_CTRL_NUM_LOG2;
  localparam H_CMB_IFOW = CMB_IFOW;
  localparam H_PMR_IFOW = PMR_IFOW;
  localparam H_WR_HOST_MODE = 1;
  localparam A_DPTR_SRAM_AW = 7;
  localparam A_MPTR_SRAM_AW = HOST_MPTR_SRAM_AW;
  localparam A_INTIDW = HRBUS_INTIDW;
  localparam A_USERW = HPRPSGL_USERW;
  localparam A_DATAW = `D_NVMC_DMA_DATA_BUS_DW;
  localparam M_DPTR_TSEQ_DEP = 2;
  localparam M_DPTR_TSEQW = `D_NVMC_DMA_DPTR_TSEQW;
  localparam M_ADDR_TSEQW = `D_NVMC_DMA_ADDR_TSEQW;
  localparam M_CRYP_TSEQW = `D_NVMC_DMA_CRYP_TSEQW;
  localparam M_ABDN_TSEQW = `D_NVMC_DMA_ABDN_TSEQW;
  localparam M_WDUP_TSEQW = `D_NVMC_DMA_WDUP_TSEQW;
  localparam M_BUSERR_TSEQW = `D_NVMC_DMA_BUSERR_TSEQW;
  localparam M_MPTRERR_TSEQW = `D_NVMC_DMA_MPTRERR_TSEQW;
  localparam M_INTIDW = MRBUS_INTIDW;
  localparam M_USERW = MRBUS_USERW;
  localparam M_DATAW = DESCW;
  localparam M_IS_WR_PTR = 0;
  wire hwp_cmd_dptr_true;
  wire [1:0] hwp_cmd_dptr_type;
  wire [127:0] hwp_cmd_dptr_value;
  wire [31:0] hwp_cmd_dptr_size;
  wire hwp_cmd_mptr_true;
  wire [63:0] hwp_cmd_mptr_value;
  wire [31:0] hwp_cmd_mptr_size;
  wire hwp_cmd_from_cmb;
  wire hwp_cmd_port_id;
  wire hwp_cmd_valid;
  wire hwp_cmd_ready;
  wire hwp_cmd_discard;
  wire hwp_cmd_rslt_done;
  wire hwp_rslt_dblk_last;
  wire hwp_rslt_dblk_rdy;
  wire hwp_rslt_mblk_last;
  wire hwp_rslt_mblk_rdy;
  wire [28:0] hwp_rslt_err_info;
  wire hwp_rslt_err_vld;
  wire hwp_rslt_err_rdy;
  wire [3:0] hwp_cmd_prop_mps;
  wire [63:0] hwp_cmd_cmb_saddr;
  wire [63:0] hwp_cmd_cmb_eaddr;
  wire [6:0] hwp_cmd_cmb_info;
  wire [63:0] hwp_cmd_pmr_saddr;
  wire [63:0] hwp_cmd_pmr_eaddr;
  wire [2:0] hwp_cmd_pmr_info;
  wire [31:0] hwp_cmd_idntf_sgls;


nvmc_dma_addr_host #(
  .DPTR_TSEQ_DEP (H_DPTR_TSEQ_DEP),
  .DPTR_TSEQW (H_DPTR_TSEQW),
  .ADDR_TSEQW (H_ADDR_TSEQW),
  .ABDN_TSEQW (H_ABDN_TSEQW),
  .WDUP_TSEQW (H_WDUP_TSEQW),
  .BUSERR_TSEQW (H_BUSERR_TSEQW),
  .HPTRERR_TSEQW (H_HPTRERR_TSEQW),
  .CID_W (H_CID_W),
  .CTRL_NUM_W (H_CTRL_NUM_W),
  .CMB_IFOW (H_CMB_IFOW),
  .PMR_IFOW (H_PMR_IFOW),
  .WR_HOST_MODE (H_WR_HOST_MODE)
) u_m2h_dptr_host_wr (
  .cmd_dptr_true    (hwp_cmd_dptr_true   ),
  .cmd_dptr_type    (hwp_cmd_dptr_type   ),
  .cmd_dptr_value   (hwp_cmd_dptr_value  ),
  .cmd_dptr_size    (hwp_cmd_dptr_size   ),
  .cmd_mptr_true    (hwp_cmd_mptr_true   ),
  .cmd_mptr_value   (hwp_cmd_mptr_value  ),
  .cmd_mptr_size    (hwp_cmd_mptr_size   ),
  .cmd_from_cmb     (hwp_cmd_from_cmb    ),
  .cmd_port_id      (hwp_cmd_port_id     ),
  .cmd_ctrl_id (hwp_cmd_ctrl_id_h),
  .cmd_index (x_h_cmd_index),
  .cmd_valid        (hwp_cmd_valid       ),
  .cmd_ready        (hwp_cmd_ready       ),
  .cmd_discard      (hwp_cmd_discard     ),
  .cmd_rslt_done    (hwp_cmd_rslt_done   ),
  .rslt_dblk_addr (hwp_rslt_dblk_addr_h),
  .rslt_dblk_size (hwp_rslt_dblk_size_h),
  .rslt_dblk_last   (hwp_rslt_dblk_last  ),
  .rslt_dblk_axcmb (hwp_rslt_dblk_axcmb_h),
  .rslt_dblk_vld (hwp_rslt_dblk_vld_h),
  .rslt_dblk_rdy    (hwp_rslt_dblk_rdy   ),
  .rslt_mblk_addr (hwp_rslt_mblk_addr_h),
  .rslt_mblk_size (hwp_rslt_mblk_size_h),
  .rslt_mblk_last   (hwp_rslt_mblk_last  ),
  .rslt_mblk_axcmb (hwp_rslt_mblk_axcmb_h),
  .rslt_mblk_vld (hwp_rslt_mblk_vld_h),
  .rslt_mblk_rdy    (hwp_rslt_mblk_rdy   ),
  .rslt_err_info    (hwp_rslt_err_info   ),
  .rslt_err_vld     (hwp_rslt_err_vld    ),
  .rslt_err_rdy     (hwp_rslt_err_rdy    ),
  .cmd_prop_mps     (hwp_cmd_prop_mps    ),
  .cmd_cmb_saddr    (hwp_cmd_cmb_saddr   ),
  .cmd_cmb_eaddr    (hwp_cmd_cmb_eaddr   ),
  .cmd_cmb_info     (hwp_cmd_cmb_info    ),
  .cmd_pmr_saddr    (hwp_cmd_pmr_saddr   ),
  .cmd_pmr_eaddr    (hwp_cmd_pmr_eaddr   ),
  .cmd_pmr_info     (hwp_cmd_pmr_info    ),
  .cmd_idntf_sgls   (hwp_cmd_idntf_sgls  ),
  .dptr_tseq_full   (h_wdptr_tseq_full   ),
  .dptr_tseq_din    (h_wdptr_tseq_din    ),
  .dptr_tseq_push   (h_wdptr_tseq_push   ),
  .dptr_tseq_suspd  (csr_nvmrd_suspd_ack ),
  .addr_tseq_full   (hwp_addr_tseq_full  ),
  .addr_tseq_din    (hwp_addr_tseq_din   ),
  .addr_tseq_push   (hwp_addr_tseq_push  ),
  .buserr_tseq_full (hwp_buserr_tseq_full),
  .buserr_tseq_din  (hwp_buserr_tseq_din ),
  .buserr_tseq_push (hwp_buserr_tseq_push),
  .ptrerr_tseq_full (hwp_ptrerr_tseq_full),
  .ptrerr_tseq_din  (hwp_ptrerr_tseq_din ),
  .ptrerr_tseq_push (hwp_ptrerr_tseq_push),
  .ptrdone_dmacid   (hwp_ptrdone_dmacid  ),
  .ptrdone_set      (hwp_ptrdone_set     ),
  .abdn_tseq_full   (hwp_abdn_tseq_full  ),
  .abdn_tseq_din    (hwp_abdn_tseq_din   ),
  .abdn_tseq_push   (hwp_abdn_tseq_push  ),
  .wdup_tseq_full   (hwp_wdup_tseq_full  ),
  .wdup_tseq_din    (hwp_wdup_tseq_din   ),
  .wdup_tseq_push   (hwp_wdup_tseq_push  ),
  .scfg_lkup_addr   (hwp_scfg_lkup_addr  ),
  .scfg_lkup_req    (hwp_scfg_lkup_req   ),
  .scfg_lkup_ack    (hwp_scfg_lkup_ack   ),
  .scfg_lkup_mps    (scfg_lkupx_mps      ),
  .scfg_lkup_sgls8b (scfg_lkupx_sgls8b   ),
  .scfg_lkup_cmbsa  (scfg_lkupx_cmbsa    ),
  .scfg_lkup_cmbea  (scfg_lkupx_cmbea    ),
  .scfg_lkup_cmbifo (scfg_lkupx_cmbifo   ),
  .scfg_lkup_pmrsa  (scfg_lkupx_pmrsa    ),
  .scfg_lkup_pmrea  (scfg_lkupx_pmrea    ),
  .scfg_lkup_pmrifo (scfg_lkupx_pmrifo   ),
  .clk              (clk                 ),
  .rst_n            (rst_n               )
);

nvmc_dma_addr_align #(
  .DPTR_SRAM_AW (A_DPTR_SRAM_AW),
  .MPTR_SRAM_AW (A_MPTR_SRAM_AW),
  .INTIDW (A_INTIDW),
  .USERW (A_USERW),
  .DATAW (A_DATAW)
) u_m2h_dptr_prpsgl_adapt (
  .amst_rd_req         (hwp_bus_rd_req         ),
  .amst_rd_ack         (hwp_bus_rd_ack         ),
  .amst_rd_addr        (hwp_bus_rd_addr        ),
  .amst_rd_size        (hwp_bus_rd_size        ),
  .amst_rd_intid       (hwp_bus_rd_intid       ),
  .amst_rd_aruser      (hwp_bus_rd_aruser      ),
  .amst_rd_avail       (hwp_bus_rd_avail       ),
  .amst_rd_cnsum       (hwp_bus_rd_cnsum       ),
  .amst_rd_ruser       (hwp_bus_rd_ruser       ),
  .amst_rd_data        (hwp_bus_rd_data        ),
  .amst_rd_parity      (hwp_bus_rd_parity      ),
  .amst_rd_resp        (hwp_bus_rd_resp        ),
  .amst_rd_retid       (hwp_bus_rd_retid       ),
  .amst_rd_eop         (hwp_bus_rd_eop         ),
  .cmd_dptr_true       (hwp_cmd_dptr_true      ),
  .cmd_dptr_type       (hwp_cmd_dptr_type      ),
  .cmd_dptr_value      (hwp_cmd_dptr_value     ),
  .cmd_dptr_size       (hwp_cmd_dptr_size      ),
  .cmd_mptr_true       (hwp_cmd_mptr_true      ),
  .cmd_mptr_value      (hwp_cmd_mptr_value     ),
  .cmd_mptr_size       (hwp_cmd_mptr_size      ),
  .cmd_wr_host (x_a_cmd_wr_host),
  .cmd_from_cmb        (hwp_cmd_from_cmb       ),
  .cmd_port_id         (hwp_cmd_port_id        ),
  .cmd_ctrl_id (hwp_cmd_ctrl_id_a),
  .cmd_valid           (hwp_cmd_valid          ),
  .cmd_ready           (hwp_cmd_ready          ),
  .cmd_discard         (hwp_cmd_discard        ),
  .cmd_rslt_done       (hwp_cmd_rslt_done      ),
  .rslt_dblk_addr (hwp_rslt_dblk_addr_a),
  .rslt_dblk_size (hwp_rslt_dblk_size_a),
  .rslt_dblk_last      (hwp_rslt_dblk_last     ),
  .rslt_dblk_axcmb (hwp_rslt_dblk_axcmb_a),
  .rslt_dblk_vld (hwp_rslt_dblk_vld_a),
  .rslt_dblk_rdy       (hwp_rslt_dblk_rdy      ),
  .rslt_mblk_addr (hwp_rslt_mblk_addr_a),
  .rslt_mblk_size (hwp_rslt_mblk_size_a),
  .rslt_mblk_last      (hwp_rslt_mblk_last     ),
  .rslt_mblk_axcmb (hwp_rslt_mblk_axcmb_a),
  .rslt_mblk_vld (hwp_rslt_mblk_vld_a),
  .rslt_mblk_rdy       (hwp_rslt_mblk_rdy      ),
  .rslt_err_info       (hwp_rslt_err_info      ),
  .rslt_err_vld        (hwp_rslt_err_vld       ),
  .rslt_err_rdy        (hwp_rslt_err_rdy       ),
  .dptr_sram_we        (hwp_dptr_sram_we       ),
  .dptr_sram_waddr     (hwp_dptr_sram_waddr    ),
  .dptr_sram_wbe       (hwp_dptr_sram_wbe      ),
  .dptr_sram_wdata     (hwp_dptr_sram_wdata    ),
  .dptr_sram_re        (hwp_dptr_sram_re       ),
  .dptr_sram_raddr     (hwp_dptr_sram_raddr    ),
  .dptr_sram_rdata     (hwp_dptr_sram_rdata    ),
  .dptr_sram_ecc_error (hwp_dptr_sram_ecc_error),
  .mptr_sram_we        (hwp_mptr_sram_we       ),
  .mptr_sram_waddr     (hwp_mptr_sram_waddr    ),
  .mptr_sram_wbe       (hwp_mptr_sram_wbe      ),
  .mptr_sram_wdata     (hwp_mptr_sram_wdata    ),
  .mptr_sram_re        (hwp_mptr_sram_re       ),
  .mptr_sram_raddr     (hwp_mptr_sram_raddr    ),
  .mptr_sram_rdata     (hwp_mptr_sram_rdata    ),
  .mptr_sram_ecc_error (hwp_mptr_sram_ecc_error),
  .scfg_prop_mps       (hwp_cmd_prop_mps       ),
  .scfg_cmb_start_addr (hwp_cmd_cmb_saddr      ),
  .scfg_cmb_end_addr   (hwp_cmd_cmb_eaddr      ),
  .scfg_cmb_info       (hwp_cmd_cmb_info       ),
  .scfg_pmr_start_addr (hwp_cmd_pmr_saddr      ),
  .scfg_pmr_end_addr   (hwp_cmd_pmr_eaddr      ),
  .scfg_pmr_info       (hwp_cmd_pmr_info       ),
  .scfg_idntf_sgls     (hwp_cmd_idntf_sgls     ),
  .clk                 (clk                    ),
  .rst_n               (rst_n                  )
);

nvmc_dma_addr_media #(
  .DPTR_TSEQ_DEP (M_DPTR_TSEQ_DEP),
  .DPTR_TSEQW (M_DPTR_TSEQW),
  .ADDR_TSEQW (M_ADDR_TSEQW),
  .CRYP_TSEQW (M_CRYP_TSEQW),
  .ABDN_TSEQW (M_ABDN_TSEQW),
  .WDUP_TSEQW (M_WDUP_TSEQW),
  .BUSERR_TSEQW (M_BUSERR_TSEQW),
  .MPTRERR_TSEQW (M_MPTRERR_TSEQW),
  .INTIDW (M_INTIDW),
  .USERW (M_USERW),
  .DATAW (M_DATAW),
  .IS_WR_PTR (M_IS_WR_PTR)
) u_m2h_dptr_msub_rd (
  .amst_rd_addr       (mrp_bus_rd_addr        ),
  .amst_rd_size       (mrp_bus_rd_size        ),
  .amst_rd_intid      (mrp_bus_rd_intid       ),
  .amst_rd_aruser     (mrp_bus_rd_aruser      ),
  .amst_rd_req        (mrp_bus_rd_req         ),
  .amst_rd_ack        (mrp_bus_rd_ack         ),
  .amst_rd_data       (mrp_bus_rd_data        ),
  .amst_rd_parity     (mrp_bus_rd_parity      ),
  .amst_rd_resp       (mrp_bus_rd_resp        ),
  .amst_rd_retid      (mrp_bus_rd_retid       ),
  .amst_rd_eop        (mrp_bus_rd_eop         ),
  .amst_rd_avail      (mrp_bus_rd_avail       ),
  .amst_rd_cnsum      (mrp_bus_rd_cnsum       ),
  .hww_buf_req_id (x_m_hww_buf_req_id),
  .hww_buf_req (x_m_hww_buf_req),
  .hww_buf_ack (x_m_hww_buf_ack),
  .hww_buf_bid (x_m_hww_buf_bid),
  .hww_buf_num (x_m_hww_buf_num),
  .hww_buf_grp (x_m_hww_buf_grp),
  .dptr_tseq_full     (m_rdptr_tseq_full      ),
  .dptr_tseq_din      (m_rdptr_tseq_din       ),
  .dptr_tseq_push     (m_rdptr_tseq_push      ),
  .dptr_tseq_suspd    (csr_nvmrd_suspd_ack    ),
  .cryp_tseq_full     (mrp_cryp_tseq_full     ),
  .cryp_tseq_din      (mrp_cryp_tseq_din      ),
  .cryp_tseq_push     (mrp_cryp_tseq_push     ),
  .addr_tseq_full     (mrp_addr_tseq_full     ),
  .addr_tseq_din      (mrp_addr_tseq_din      ),
  .addr_tseq_push     (mrp_addr_tseq_push     ),
  .buserr_tseq_full   (mrp_buserr_tseq_full   ),
  .buserr_tseq_din    (mrp_buserr_tseq_din    ),
  .buserr_tseq_push   (mrp_buserr_tseq_push   ),
  .ptrerr_tseq_full   (mrp_ptrerr_tseq_full   ),
  .ptrerr_tseq_din    (mrp_ptrerr_tseq_din    ),
  .ptrerr_tseq_push   (mrp_ptrerr_tseq_push   ),
  .abdn_tseq_full     (mrp_abdn_tseq_full     ),
  .abdn_tseq_din      (mrp_abdn_tseq_din      ),
  .abdn_tseq_push     (mrp_abdn_tseq_push     ),
  .wdup_tseq_full     (mrp_wdup_tseq_full     ),
  .wdup_tseq_din      (mrp_wdup_tseq_din      ),
  .wdup_tseq_push     (mrp_wdup_tseq_push     ),
  .scfg_buf_grp0_base (x_m_scfg_buf_grp0_base),
  .scfg_buf_grp1_base (x_m_scfg_buf_grp1_base),
  .scfg_buf_grp2_base (x_m_scfg_buf_grp2_base),
  .scfg_buf_grp3_base (x_m_scfg_buf_grp3_base),
  .clk                (clk                    ),
  .rst_n              (rst_n                  )
);
endmodule
