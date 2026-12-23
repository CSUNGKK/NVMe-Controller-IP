module nvmc_sub #(
parameter NVMC_CFG_IDW    = 12,
          NVMC_CFG_ADRW   = 37,
          NVMC_CFG_DATAW  = 128,
          NVMC_SH_IDW     = 6,
          NVMC_SH_ADRW    = 64,
          NVMC_SH_DATAW   = 128,
          NVMC_SH_USERW   = 10,
          NVMC_MH_IDW     = 20,
          NVMC_MH_ADRW    = 64,
          NVMC_MH_DATAW   = 512,
          NVMC_MH_USERW   = 10,
          NVMC_MMC_IDW    = 10,
          NVMC_MMC_ADRW   = 64,
          NVMC_MMC_DATAW  = 256,
          NVMC_MMD_IDW    = 20,
          NVMC_MMD_ADRW   = 64,
          NVMC_MMD_DATAW  = 512,
          NVMC_MSIX_IDW   = 6,
          NVMC_MSIX_ADRW  = 32,
          NVMC_MSIX_DATAW = 256,
          NVMC_MSIX_USERW = 8,
          QUEUE_NUM       = 256,
          QUEUE_NUM_LOG   = 9
)

(
    clk,
    sys_rst_n,


    apb_sl_paddr,
    apb_sl_psel,
    apb_sl_penable,
    apb_sl_pwrite,
    apb_sl_pwdata,
    apb_sl_pready,
    apb_sl_prdata,
    apb_sl_pslverr,


    apb_sl_cryp_psel,
    apb_sl_cryp_penable,
    apb_sl_cryp_pwrite,
    apb_sl_cryp_paddr,
    apb_sl_cryp_pwdata,
    apb_sl_cryp_prdata,
    apb_sl_cryp_pready,
    apb_sl_cryp_pslverr,


    axi_s_cfg_arid,
    axi_s_cfg_araddr,
    axi_s_cfg_arlen,
    axi_s_cfg_arsize,
    axi_s_cfg_arburst,
    axi_s_cfg_arvalid,
    axi_s_cfg_arready,
    axi_s_cfg_rid,
    axi_s_cfg_rdata,
    axi_s_cfg_rresp,
    axi_s_cfg_rlast,
    axi_s_cfg_rvalid,
    axi_s_cfg_rready,
    axi_s_cfg_awid,
    axi_s_cfg_awaddr,
    axi_s_cfg_awlen,
    axi_s_cfg_awsize,
    axi_s_cfg_awburst,
    axi_s_cfg_awvalid,
    axi_s_cfg_awready,
    axi_s_cfg_wdata,
    axi_s_cfg_wstrb,
    axi_s_cfg_wlast,
    axi_s_cfg_wvalid,
    axi_s_cfg_wready,
    axi_s_cfg_bid,
    axi_s_cfg_bresp,
    axi_s_cfg_bvalid,
    axi_s_cfg_bready,


    axi_s_arid,
    axi_s_araddr,
    axi_s_arlen,
    axi_s_arsize,
    axi_s_arburst,
    axi_s_arvalid,
    axi_s_arready,
    axi_s_aruser,
    axi_s_rid,
    axi_s_rdata,
    axi_s_rresp,
    axi_s_rlast,
    axi_s_rvalid,
    axi_s_rready,
    axi_s_awid,
    axi_s_awaddr,
    axi_s_awlen,
    axi_s_awsize,
    axi_s_awburst,
    axi_s_awvalid,
    axi_s_awready,
    axi_s_awuser,
    axi_s_wdata,
    axi_s_wstrb,
    axi_s_wlast,
    axi_s_wvalid,
    axi_s_wready,
    axi_s_bid,
    axi_s_bresp,
    axi_s_bvalid,
    axi_s_bready,


    dp0_axi_m_h_arid,
    dp0_axi_m_h_araddr,
    dp0_axi_m_h_arlen,
    dp0_axi_m_h_arsize,
    dp0_axi_m_h_arburst,
    dp0_axi_m_h_arvalid,
    dp0_axi_m_h_arready,
    dp0_axi_m_h_aruser,
    dp0_axi_m_h_rid,
    dp0_axi_m_h_rdata,
    dp0_axi_m_h_rresp,
    dp0_axi_m_h_rlast,
    dp0_axi_m_h_rvalid,
    dp0_axi_m_h_rready,
    dp0_axi_m_h_awid,
    dp0_axi_m_h_awaddr,
    dp0_axi_m_h_awlen,
    dp0_axi_m_h_awsize,
    dp0_axi_m_h_awburst,
    dp0_axi_m_h_awvalid,
    dp0_axi_m_h_awready,
    dp0_axi_m_h_awuser,
    dp0_axi_m_h_wid,
    dp0_axi_m_h_wdata,
    dp0_axi_m_h_wstrb,
    dp0_axi_m_h_wlast,
    dp0_axi_m_h_wvalid,
    dp0_axi_m_h_wready,
    dp0_axi_m_h_bid,
    dp0_axi_m_h_bresp,
    dp0_axi_m_h_bvalid,
    dp0_axi_m_h_bready,


    dp1_axi_m_h_arid,
    dp1_axi_m_h_araddr,
    dp1_axi_m_h_arlen,
    dp1_axi_m_h_arsize,
    dp1_axi_m_h_arburst,
    dp1_axi_m_h_arvalid,
    dp1_axi_m_h_arready,
    dp1_axi_m_h_aruser,
    dp1_axi_m_h_rid,
    dp1_axi_m_h_rdata,
    dp1_axi_m_h_rresp,
    dp1_axi_m_h_rlast,
    dp1_axi_m_h_rvalid,
    dp1_axi_m_h_rready,
    dp1_axi_m_h_awid,
    dp1_axi_m_h_awaddr,
    dp1_axi_m_h_awlen,
    dp1_axi_m_h_awsize,
    dp1_axi_m_h_awburst,
    dp1_axi_m_h_awvalid,
    dp1_axi_m_h_awready,
    dp1_axi_m_h_awuser,
    dp1_axi_m_h_wid,
    dp1_axi_m_h_wdata,
    dp1_axi_m_h_wstrb,
    dp1_axi_m_h_wlast,
    dp1_axi_m_h_wvalid,
    dp1_axi_m_h_wready,
    dp1_axi_m_h_bid,
    dp1_axi_m_h_bresp,
    dp1_axi_m_h_bvalid,
    dp1_axi_m_h_bready,


    cmb_axi_m_h_arid,
    cmb_axi_m_h_araddr,
    cmb_axi_m_h_arlen,
    cmb_axi_m_h_arsize,
    cmb_axi_m_h_arburst,
    cmb_axi_m_h_arvalid,
    cmb_axi_m_h_arready,
    cmb_axi_m_h_aruser,
    cmb_axi_m_h_rid,
    cmb_axi_m_h_rdata,
    cmb_axi_m_h_rresp,
    cmb_axi_m_h_rlast,
    cmb_axi_m_h_rvalid,
    cmb_axi_m_h_rready,
    cmb_axi_m_h_awid,
    cmb_axi_m_h_awaddr,
    cmb_axi_m_h_awlen,
    cmb_axi_m_h_awsize,
    cmb_axi_m_h_awburst,
    cmb_axi_m_h_awvalid,
    cmb_axi_m_h_awready,
    cmb_axi_m_h_awuser,
    cmb_axi_m_h_wid,
    cmb_axi_m_h_wdata,
    cmb_axi_m_h_wstrb,
    cmb_axi_m_h_wlast,
    cmb_axi_m_h_wvalid,
    cmb_axi_m_h_wready,
    cmb_axi_m_h_bid,
    cmb_axi_m_h_bresp,
    cmb_axi_m_h_bvalid,
    cmb_axi_m_h_bready,

    axi_m_m_cmd_arid,
    axi_m_m_cmd_araddr,
    axi_m_m_cmd_arlen,
    axi_m_m_cmd_arsize,
    axi_m_m_cmd_arburst,
    axi_m_m_cmd_arvalid,
    axi_m_m_cmd_arready,
    axi_m_m_cmd_rid,
    axi_m_m_cmd_rdata,
    axi_m_m_cmd_rresp,
    axi_m_m_cmd_rlast,
    axi_m_m_cmd_rvalid,
    axi_m_m_cmd_rready,
    axi_m_m_cmd_awid,
    axi_m_m_cmd_awaddr,
    axi_m_m_cmd_awlen,
    axi_m_m_cmd_awsize,
    axi_m_m_cmd_awburst,
    axi_m_m_cmd_awvalid,
    axi_m_m_cmd_awready,
    axi_m_m_cmd_wid,
    axi_m_m_cmd_wdata,
    axi_m_m_cmd_wstrb,
    axi_m_m_cmd_wlast,
    axi_m_m_cmd_wvalid,
    axi_m_m_cmd_wready,
    axi_m_m_cmd_bid,
    axi_m_m_cmd_bresp,
    axi_m_m_cmd_bvalid,
    axi_m_m_cmd_bready,


    axi_m_m_data_arid,
    axi_m_m_data_araddr,
    axi_m_m_data_arlen,
    axi_m_m_data_arsize,
    axi_m_m_data_arburst,
    axi_m_m_data_arvalid,
    axi_m_m_data_arready,
    axi_m_m_data_rid,
    axi_m_m_data_rdata,
    axi_m_m_data_rresp,
    axi_m_m_data_rlast,
    axi_m_m_data_rvalid,
    axi_m_m_data_rready,
    axi_m_m_data_awid,
    axi_m_m_data_awaddr,
    axi_m_m_data_awlen,
    axi_m_m_data_awsize,
    axi_m_m_data_awburst,
    axi_m_m_data_awvalid,
    axi_m_m_data_awready,
    axi_m_m_data_wid,
    axi_m_m_data_wdata,
    axi_m_m_data_wstrb,
    axi_m_m_data_wlast,
    axi_m_m_data_wvalid,
    axi_m_m_data_wready,
    axi_m_m_data_bid,
    axi_m_m_data_bresp,
    axi_m_m_data_bvalid,
    axi_m_m_data_bready,


    axi_s_msix_arid,
    axi_s_msix_araddr,
    axi_s_msix_arlen,
    axi_s_msix_arsize,
    axi_s_msix_arburst,
    axi_s_msix_arvalid,
    axi_s_msix_arready,
    axi_s_msix_aruser,
    axi_s_msix_rid,
    axi_s_msix_ruser,
    axi_s_msix_rdata,
    axi_s_msix_rresp,
    axi_s_msix_rlast,
    axi_s_msix_rvalid,
    axi_s_msix_rready,
    axi_s_msix_awid,
    axi_s_msix_awaddr,
    axi_s_msix_awlen,
    axi_s_msix_awsize,
    axi_s_msix_awburst,
    axi_s_msix_awvalid,
    axi_s_msix_awready,
    axi_s_msix_awuser,
    axi_s_msix_wid,
    axi_s_msix_wdata,
    axi_s_msix_wstrb,
    axi_s_msix_wlast,
    axi_s_msix_wvalid,
    axi_s_msix_wready,
    axi_s_msix_bid,
    axi_s_msix_buser,
    axi_s_msix_bresp,
    axi_s_msix_bvalid,
    axi_s_msix_bready,


    ldm_be0_req,
    ldm_be0_ack,
    ldm_be0_req_info,
    ldm_be0_chid,
    ldm_be0_din,
    ldm_be0_din_nlb,
    ldm_be0_ecc_sts,
    ldm_be0_din_valid,
    ldm_be0_din_ready,
    ldm_be0_din_fst,
    ldm_be0_din_lst,


    ldm_be1_req,
    ldm_be1_ack,
    ldm_be1_req_info,
    ldm_be1_chid,
    ldm_be1_din,
    ldm_be1_din_nlb,
    ldm_be1_ecc_sts,
    ldm_be1_din_valid,
    ldm_be1_din_ready,
    ldm_be1_din_fst,
    ldm_be1_din_lst,


    ldm_be2_req,
    ldm_be2_ack,
    ldm_be2_req_info,
    ldm_be2_chid,
    ldm_be2_din,
    ldm_be2_din_nlb,
    ldm_be2_ecc_sts,
    ldm_be2_din_valid,
    ldm_be2_din_ready,
    ldm_be2_din_fst,
    ldm_be2_din_lst,


    ldm_be3_req,
    ldm_be3_ack,
    ldm_be3_req_info,
    ldm_be3_chid,
    ldm_be3_din,
    ldm_be3_din_nlb,
    ldm_be3_ecc_sts,
    ldm_be3_din_valid,
    ldm_be3_din_ready,
    ldm_be3_din_fst,
    ldm_be3_din_lst,


    nfc0_rls_en,
    nfc0_rls_id,
    nfc0_rls_grp,
    nfc0_rls_ack,
    nfc1_rls_en,
    nfc1_rls_id,
    nfc1_rls_grp,
    nfc1_rls_ack,
    nfc2_rls_en,
    nfc2_rls_id,
    nfc2_rls_grp,
    nfc2_rls_ack,
    nfc3_rls_en,
    nfc3_rls_id,
    nfc3_rls_grp,
    nfc3_rls_ack,

    pcie0_reg_wr,
    pcie0_reg_waddr,
    pcie0_reg_wdata,
    pcie0_intx_set,
    pcie1_reg_wr,
    pcie1_reg_waddr,
    pcie1_reg_wdata,
    pcie1_intx_set,


    nvmc_intr,


    pcie0_aer_in,
    pcie1_aer_in,
    pcie0_flr_req,
    pcie1_flr_req,
    pcie0_flr_done,
    pcie1_flr_done,
    pcie0_aer_out,
    pcie1_aer_out,
    pcie0_flr_ack,
    pcie1_flr_ack,
    nvmc_fatal_w1c,
    nvmc_fatal_status,
    nvmc_fatal_summary,


    slp_i,
    dslp_i,
    sd_i,
    dft_scan_en_i,
    dft_mbist_mode_i,
    dft_scan_mode_i,
    uhd2prf_rtsel_i,
    uhd2prf_wtsel_i,
    uhd2prf_mtsel_i,
    rtsel_i,
    wtsel_i,


    media_aes_secure_rst_n,
    media_aes_cfg_we,
    media_aes_cfg_idx,
    media_aes_cfg_wdata,
    media_aes_cfg_lock,
    media_aes_cfg_ren,
    media_aes_cfg_raddr,
    media_aes_cfg_rdata,
    media_aes_cfg_locked,
    media_aes_cfg_parity_err,
    media_aes_apb_paddr,
    media_aes_apb_psel,
    media_aes_apb_penable,
    media_aes_apb_pwrite,
    media_aes_apb_pwdata,
    media_aes_apb_pprot,
    media_aes_apb_pstrb,
    media_aes_apb_prdata,
    media_aes_apb_pready,
    media_aes_apb_pslverr,
    media_aes_cfg_parity_err_clr,
    media_aes_cfg_range_err,
    media_aes_cfg_fatal
    );


input                            clk;
input                            sys_rst_n;


input  [28-1:0]                  apb_sl_paddr;
input                            apb_sl_psel;
input                            apb_sl_penable;
input                            apb_sl_pwrite;
input  [31:0]                    apb_sl_pwdata;
output                           apb_sl_pready;
output [31:0]                    apb_sl_prdata;
output                           apb_sl_pslverr;


input                            apb_sl_cryp_psel;
input                            apb_sl_cryp_penable;
input                            apb_sl_cryp_pwrite;
input  [12:0]                    apb_sl_cryp_paddr;
input  [31:0]                    apb_sl_cryp_pwdata;
output [31:0]                    apb_sl_cryp_prdata;
output                           apb_sl_cryp_pready;
output                           apb_sl_cryp_pslverr;


input  [NVMC_CFG_IDW-1:0]        axi_s_cfg_arid;
input  [NVMC_CFG_ADRW-1:0]       axi_s_cfg_araddr;
input  [7:0]                     axi_s_cfg_arlen;
input  [2:0]                     axi_s_cfg_arsize;
input  [1:0]                     axi_s_cfg_arburst;
input                            axi_s_cfg_arvalid;
output                           axi_s_cfg_arready;
output [NVMC_CFG_IDW-1:0]        axi_s_cfg_rid;
output [NVMC_CFG_DATAW-1:0]      axi_s_cfg_rdata;
output [1:0]                     axi_s_cfg_rresp;
output                           axi_s_cfg_rlast;
output                           axi_s_cfg_rvalid;
input                            axi_s_cfg_rready;
input  [NVMC_CFG_IDW-1:0]        axi_s_cfg_awid;
input  [NVMC_CFG_ADRW-1:0]       axi_s_cfg_awaddr;
input  [7:0]                     axi_s_cfg_awlen;
input  [2:0]                     axi_s_cfg_awsize;
input  [1:0]                     axi_s_cfg_awburst;
input                            axi_s_cfg_awvalid;
output                           axi_s_cfg_awready;
input  [NVMC_CFG_DATAW-1:0]      axi_s_cfg_wdata;
input  [(NVMC_CFG_DATAW/8)-1:0]  axi_s_cfg_wstrb;
input                            axi_s_cfg_wlast;
input                            axi_s_cfg_wvalid;
output                           axi_s_cfg_wready;
output [NVMC_CFG_IDW-1:0]        axi_s_cfg_bid;
output [1:0]                     axi_s_cfg_bresp;
output                           axi_s_cfg_bvalid;
input                            axi_s_cfg_bready;

input  [NVMC_SH_IDW-1:0]         axi_s_arid;
input  [NVMC_SH_ADRW-1:0]        axi_s_araddr;
input  [7:0]                     axi_s_arlen;
input  [2:0]                     axi_s_arsize;
input  [1:0]                     axi_s_arburst;
input                            axi_s_arvalid;
output                           axi_s_arready;
input  [NVMC_SH_USERW-1:0]       axi_s_aruser;
output [NVMC_SH_IDW-1:0]         axi_s_rid;
output [NVMC_SH_DATAW-1:0]       axi_s_rdata;
output [1:0]                     axi_s_rresp;
output                           axi_s_rlast;
output                           axi_s_rvalid;
input                            axi_s_rready;
input  [NVMC_SH_IDW-1:0]         axi_s_awid;
input  [NVMC_SH_ADRW-1:0]        axi_s_awaddr;
input  [7:0]                     axi_s_awlen;
input  [2:0]                     axi_s_awsize;
input  [1:0]                     axi_s_awburst;
input                            axi_s_awvalid;
output                           axi_s_awready;
input  [NVMC_SH_USERW-1:0]       axi_s_awuser;
input  [NVMC_SH_DATAW-1:0]       axi_s_wdata;
input  [(NVMC_SH_DATAW/8)-1:0]   axi_s_wstrb;
input                            axi_s_wlast;
input                            axi_s_wvalid;
output                           axi_s_wready;
output [NVMC_SH_IDW-1:0]         axi_s_bid;
output [1:0]                     axi_s_bresp;
output                           axi_s_bvalid;
input                            axi_s_bready;


output [NVMC_MH_IDW-1:0]         dp0_axi_m_h_arid;
output [NVMC_MH_ADRW-1:0]        dp0_axi_m_h_araddr;
output [7:0]                     dp0_axi_m_h_arlen;
output [2:0]                     dp0_axi_m_h_arsize;
output [1:0]                     dp0_axi_m_h_arburst;
output                           dp0_axi_m_h_arvalid;
input                            dp0_axi_m_h_arready;
output [NVMC_MH_USERW-1:0]       dp0_axi_m_h_aruser;
input  [NVMC_MH_IDW-1:0]         dp0_axi_m_h_rid;
input  [NVMC_MH_DATAW-1:0]       dp0_axi_m_h_rdata;
input  [1:0]                     dp0_axi_m_h_rresp;
input                            dp0_axi_m_h_rlast;
input                            dp0_axi_m_h_rvalid;
output                           dp0_axi_m_h_rready;
output [NVMC_MH_IDW-1:0]         dp0_axi_m_h_awid;
output [NVMC_MH_ADRW-1:0]        dp0_axi_m_h_awaddr;
output [7:0]                     dp0_axi_m_h_awlen;
output [2:0]                     dp0_axi_m_h_awsize;
output [1:0]                     dp0_axi_m_h_awburst;
output                           dp0_axi_m_h_awvalid;
input                            dp0_axi_m_h_awready;
output [NVMC_MH_USERW-1:0]       dp0_axi_m_h_awuser;
output [NVMC_MH_IDW-1:0]         dp0_axi_m_h_wid;
output [NVMC_MH_DATAW-1:0]       dp0_axi_m_h_wdata;
output [(NVMC_MH_DATAW/8)-1:0]   dp0_axi_m_h_wstrb;
output                           dp0_axi_m_h_wlast;
output                           dp0_axi_m_h_wvalid;
input                            dp0_axi_m_h_wready;
input  [NVMC_MH_IDW-1:0]         dp0_axi_m_h_bid;
input  [1:0]                     dp0_axi_m_h_bresp;
input                            dp0_axi_m_h_bvalid;
output                           dp0_axi_m_h_bready;


output [NVMC_MH_IDW-1:0]         dp1_axi_m_h_arid;
output [NVMC_MH_ADRW-1:0]        dp1_axi_m_h_araddr;
output [7:0]                     dp1_axi_m_h_arlen;
output [2:0]                     dp1_axi_m_h_arsize;
output [1:0]                     dp1_axi_m_h_arburst;
output                           dp1_axi_m_h_arvalid;
input                            dp1_axi_m_h_arready;
output [NVMC_MH_USERW-1:0]       dp1_axi_m_h_aruser;
input  [NVMC_MH_IDW-1:0]         dp1_axi_m_h_rid;
input  [NVMC_MH_DATAW-1:0]       dp1_axi_m_h_rdata;
input  [1:0]                     dp1_axi_m_h_rresp;
input                            dp1_axi_m_h_rlast;
input                            dp1_axi_m_h_rvalid;
output                           dp1_axi_m_h_rready;
output [NVMC_MH_IDW-1:0]         dp1_axi_m_h_awid;
output [NVMC_MH_ADRW-1:0]        dp1_axi_m_h_awaddr;
output [7:0]                     dp1_axi_m_h_awlen;
output [2:0]                     dp1_axi_m_h_awsize;
output [1:0]                     dp1_axi_m_h_awburst;
output                           dp1_axi_m_h_awvalid;
input                            dp1_axi_m_h_awready;
output [NVMC_MH_USERW-1:0]       dp1_axi_m_h_awuser;
output [NVMC_MH_IDW-1:0]         dp1_axi_m_h_wid;
output [NVMC_MH_DATAW-1:0]       dp1_axi_m_h_wdata;
output [(NVMC_MH_DATAW/8)-1:0]   dp1_axi_m_h_wstrb;
output                           dp1_axi_m_h_wlast;
output                           dp1_axi_m_h_wvalid;
input                            dp1_axi_m_h_wready;
input  [NVMC_MH_IDW-1:0]         dp1_axi_m_h_bid;
input  [1:0]                     dp1_axi_m_h_bresp;
input                            dp1_axi_m_h_bvalid;
output                           dp1_axi_m_h_bready;


output [NVMC_MH_IDW-1:0]         cmb_axi_m_h_arid;
output [NVMC_MH_ADRW-1:0]        cmb_axi_m_h_araddr;
output [7:0]                     cmb_axi_m_h_arlen;
output [2:0]                     cmb_axi_m_h_arsize;
output [1:0]                     cmb_axi_m_h_arburst;
output                           cmb_axi_m_h_arvalid;
input                            cmb_axi_m_h_arready;
output [NVMC_MH_USERW-1:0]       cmb_axi_m_h_aruser;
input  [NVMC_MH_IDW-1:0]         cmb_axi_m_h_rid;
input  [NVMC_MH_DATAW-1:0]       cmb_axi_m_h_rdata;
input  [1:0]                     cmb_axi_m_h_rresp;
input                            cmb_axi_m_h_rlast;
input                            cmb_axi_m_h_rvalid;
output                           cmb_axi_m_h_rready;
output [NVMC_MH_IDW-1:0]         cmb_axi_m_h_awid;
output [NVMC_MH_ADRW-1:0]        cmb_axi_m_h_awaddr;
output [7:0]                     cmb_axi_m_h_awlen;
output [2:0]                     cmb_axi_m_h_awsize;
output [1:0]                     cmb_axi_m_h_awburst;
output                           cmb_axi_m_h_awvalid;
input                            cmb_axi_m_h_awready;
output [NVMC_MH_USERW-1:0]       cmb_axi_m_h_awuser;
output [NVMC_MH_IDW-1:0]         cmb_axi_m_h_wid;
output [NVMC_MH_DATAW-1:0]       cmb_axi_m_h_wdata;
output [(NVMC_MH_DATAW/8)-1:0]   cmb_axi_m_h_wstrb;
output                           cmb_axi_m_h_wlast;
output                           cmb_axi_m_h_wvalid;
input                            cmb_axi_m_h_wready;
input  [NVMC_MH_IDW-1:0]         cmb_axi_m_h_bid;
input  [1:0]                     cmb_axi_m_h_bresp;
input                            cmb_axi_m_h_bvalid;
output                           cmb_axi_m_h_bready;


output [NVMC_MMC_IDW-1:0]        axi_m_m_cmd_arid;
output [NVMC_MMC_ADRW-1:0]       axi_m_m_cmd_araddr;
output [7:0]                     axi_m_m_cmd_arlen;
output [2:0]                     axi_m_m_cmd_arsize;
output [1:0]                     axi_m_m_cmd_arburst;
output                           axi_m_m_cmd_arvalid;
input                            axi_m_m_cmd_arready;
input  [NVMC_MMC_IDW-1:0]        axi_m_m_cmd_rid;
input  [NVMC_MMC_DATAW-1:0]      axi_m_m_cmd_rdata;
input  [1:0]                     axi_m_m_cmd_rresp;
input                            axi_m_m_cmd_rlast;
input                            axi_m_m_cmd_rvalid;
output                           axi_m_m_cmd_rready;
output [NVMC_MMC_IDW-1:0]        axi_m_m_cmd_awid;
output [NVMC_MMC_ADRW-1:0]       axi_m_m_cmd_awaddr;
output [7:0]                     axi_m_m_cmd_awlen;
output [2:0]                     axi_m_m_cmd_awsize;
output [1:0]                     axi_m_m_cmd_awburst;
output                           axi_m_m_cmd_awvalid;
input                            axi_m_m_cmd_awready;
output [NVMC_MMC_IDW-1:0]        axi_m_m_cmd_wid;
output [NVMC_MMC_DATAW-1:0]      axi_m_m_cmd_wdata;
output [(NVMC_MMC_DATAW/8)-1:0]  axi_m_m_cmd_wstrb;
output                           axi_m_m_cmd_wlast;
output                           axi_m_m_cmd_wvalid;
input                            axi_m_m_cmd_wready;
input  [NVMC_MMC_IDW-1:0]        axi_m_m_cmd_bid;
input  [1:0]                     axi_m_m_cmd_bresp;
input                            axi_m_m_cmd_bvalid;
output                           axi_m_m_cmd_bready;


output [NVMC_MMD_IDW-1:0]        axi_m_m_data_arid;
output [NVMC_MMD_ADRW-1:0]       axi_m_m_data_araddr;
output [7:0]                     axi_m_m_data_arlen;
output [2:0]                     axi_m_m_data_arsize;
output [1:0]                     axi_m_m_data_arburst;
output                           axi_m_m_data_arvalid;
input                            axi_m_m_data_arready;
input  [NVMC_MMD_IDW-1:0]        axi_m_m_data_rid;
input  [NVMC_MMD_DATAW-1:0]      axi_m_m_data_rdata;
input  [1:0]                     axi_m_m_data_rresp;
input                            axi_m_m_data_rlast;
input                            axi_m_m_data_rvalid;
output                           axi_m_m_data_rready;
output [NVMC_MMD_IDW-1:0]        axi_m_m_data_awid;
output [NVMC_MMD_ADRW-1:0]       axi_m_m_data_awaddr;
output [7:0]                     axi_m_m_data_awlen;
output [2:0]                     axi_m_m_data_awsize;
output [1:0]                     axi_m_m_data_awburst;
output                           axi_m_m_data_awvalid;
input                            axi_m_m_data_awready;
output [NVMC_MMD_IDW-1:0]        axi_m_m_data_wid;
output [NVMC_MMD_DATAW-1:0]      axi_m_m_data_wdata;
output [(NVMC_MMD_DATAW/8)-1:0]  axi_m_m_data_wstrb;
output                           axi_m_m_data_wlast;
output                           axi_m_m_data_wvalid;
input                            axi_m_m_data_wready;
input  [NVMC_MMD_IDW-1:0]        axi_m_m_data_bid;
input  [1:0]                     axi_m_m_data_bresp;
input                            axi_m_m_data_bvalid;
output                           axi_m_m_data_bready;


input  [NVMC_MSIX_IDW-1:0]       axi_s_msix_arid;
input  [NVMC_MSIX_ADRW-1:0]      axi_s_msix_araddr;
input  [6:0]                     axi_s_msix_arlen;
input  [2:0]                     axi_s_msix_arsize;
input  [1:0]                     axi_s_msix_arburst;
input                            axi_s_msix_arvalid;
output                           axi_s_msix_arready;
input  [NVMC_MSIX_USERW-1:0]     axi_s_msix_aruser;
output [NVMC_MSIX_IDW-1:0]       axi_s_msix_rid;
output [NVMC_MSIX_USERW-1:0]     axi_s_msix_ruser;
output [NVMC_MSIX_DATAW-1:0]     axi_s_msix_rdata;
output [1:0]                     axi_s_msix_rresp;
output                           axi_s_msix_rlast;
output                           axi_s_msix_rvalid;
input                            axi_s_msix_rready;
input  [NVMC_MSIX_IDW-1:0]       axi_s_msix_awid;
input  [NVMC_MSIX_ADRW-1:0]      axi_s_msix_awaddr;
input  [6:0]                     axi_s_msix_awlen;
input  [2:0]                     axi_s_msix_awsize;
input  [1:0]                     axi_s_msix_awburst;
input                            axi_s_msix_awvalid;
output                           axi_s_msix_awready;
input  [NVMC_MSIX_USERW-1:0]     axi_s_msix_awuser;
input  [NVMC_MSIX_IDW-1:0]       axi_s_msix_wid;
input  [NVMC_MSIX_DATAW-1:0]     axi_s_msix_wdata;
input  [(NVMC_MSIX_DATAW/8)-1:0] axi_s_msix_wstrb;
input                            axi_s_msix_wlast;
input                            axi_s_msix_wvalid;
output                           axi_s_msix_wready;
output [NVMC_MSIX_IDW-1:0]       axi_s_msix_bid;
output [NVMC_MSIX_USERW-1:0]     axi_s_msix_buser;
output [1:0]                     axi_s_msix_bresp;
output                           axi_s_msix_bvalid;
input                            axi_s_msix_bready;


input                            ldm_be0_req;
output                           ldm_be0_ack;
input  [32:0]                    ldm_be0_req_info;
input  [1:0]                     ldm_be0_chid;
input  [255:0]                   ldm_be0_din;
input  [2:0]                     ldm_be0_din_nlb;
input  [1:0]                     ldm_be0_ecc_sts;
input                            ldm_be0_din_valid;
output                           ldm_be0_din_ready;
input                            ldm_be0_din_fst;
input                            ldm_be0_din_lst;


input                            ldm_be1_req;
output                           ldm_be1_ack;
input  [32:0]                    ldm_be1_req_info;
input  [1:0]                     ldm_be1_chid;
input  [255:0]                   ldm_be1_din;
input  [2:0]                     ldm_be1_din_nlb;
input  [1:0]                     ldm_be1_ecc_sts;
input                            ldm_be1_din_valid;
output                           ldm_be1_din_ready;
input                            ldm_be1_din_fst;
input                            ldm_be1_din_lst;


input                            ldm_be2_req;
output                           ldm_be2_ack;
input  [32:0]                    ldm_be2_req_info;
input  [1:0]                     ldm_be2_chid;
input  [255:0]                   ldm_be2_din;
input  [2:0]                     ldm_be2_din_nlb;
input  [1:0]                     ldm_be2_ecc_sts;
input                            ldm_be2_din_valid;
output                           ldm_be2_din_ready;
input                            ldm_be2_din_fst;
input                            ldm_be2_din_lst;


input                            ldm_be3_req;
output                           ldm_be3_ack;
input  [32:0]                    ldm_be3_req_info;
input  [1:0]                     ldm_be3_chid;
input  [255:0]                   ldm_be3_din;
input  [2:0]                     ldm_be3_din_nlb;
input  [1:0]                     ldm_be3_ecc_sts;
input                            ldm_be3_din_valid;
output                           ldm_be3_din_ready;
input                            ldm_be3_din_fst;
input                            ldm_be3_din_lst;


input                            nfc0_rls_en;
input  [15:0]                    nfc0_rls_id;
input  [1:0]                     nfc0_rls_grp;
output                           nfc0_rls_ack;
input                            nfc1_rls_en;
input  [15:0]                    nfc1_rls_id;
input  [1:0]                     nfc1_rls_grp;
output                           nfc1_rls_ack;
input                            nfc2_rls_en;
input  [15:0]                    nfc2_rls_id;
input  [1:0]                     nfc2_rls_grp;
output                           nfc2_rls_ack;
input                            nfc3_rls_en;
input  [15:0]                    nfc3_rls_id;
input  [1:0]                     nfc3_rls_grp;
output                           nfc3_rls_ack;


input                            pcie0_reg_wr;
input  [31:0]                    pcie0_reg_waddr;
input  [31:0]                    pcie0_reg_wdata;
output [127:0]                   pcie0_intx_set;
input                            pcie1_reg_wr;
input  [31:0]                    pcie1_reg_waddr;
input  [31:0]                    pcie1_reg_wdata;
output [127:0]                   pcie1_intx_set;


output                           nvmc_intr;
wire         nvmc_top_intr;


input                            pcie0_aer_in;
input                            pcie1_aer_in;
input                            pcie0_flr_req;
input                            pcie1_flr_req;
input                            pcie0_flr_done;
input                            pcie1_flr_done;
output                           pcie0_aer_out;
output                           pcie1_aer_out;
output                           pcie0_flr_ack;
output                           pcie1_flr_ack;
input  [15:0]                    nvmc_fatal_w1c;
output [15:0]                    nvmc_fatal_status;
output                           nvmc_fatal_summary;


input                            slp_i;
input                            dslp_i;
input                            sd_i;
input                            dft_scan_en_i;
input                            dft_mbist_mode_i;
input                            dft_scan_mode_i;
input  [2:0]                     uhd2prf_rtsel_i;
input  [2:0]                     uhd2prf_wtsel_i;
input  [1:0]                     uhd2prf_mtsel_i;
input  [1:0]                     rtsel_i;
input  [1:0]                     wtsel_i;


input                            media_aes_secure_rst_n;
input                            media_aes_cfg_we;
input  [4:0]                     media_aes_cfg_idx;
input  [241:0]                   media_aes_cfg_wdata;
input                            media_aes_cfg_lock;
input                            media_aes_cfg_ren;
input  [7:0]                     media_aes_cfg_raddr;
output [31:0]                    media_aes_cfg_rdata;
output                           media_aes_cfg_locked;
output                           media_aes_cfg_parity_err;
input  [11:0]                    media_aes_apb_paddr;
input                            media_aes_apb_psel;
input                            media_aes_apb_penable;
input                            media_aes_apb_pwrite;
input  [31:0]                    media_aes_apb_pwdata;
input  [2:0]                     media_aes_apb_pprot;
input  [3:0]                     media_aes_apb_pstrb;
output [31:0]                    media_aes_apb_prdata;
output                           media_aes_apb_pready;
output                           media_aes_apb_pslverr;
input                            media_aes_cfg_parity_err_clr;
output                           media_aes_cfg_range_err;
output                           media_aes_cfg_fatal;


wire         encryp_crypto_intr;
wire         decryp_crypto_intr;

wire [31:0]  decryp_hwcfg_data;
wire         decryp_hwcfg_req;
wire         decryp_hwcfg_ack;
wire [511:0] decryp_din_data;
wire         decryp_din_vld;
wire         decryp_din_rdy;
wire [511:0] decryp_dout_data;
wire         decryp_dout_vld;
wire         decryp_dout_rdy;
wire [127:0] decryp_xts_tw_data;
wire [2:0]   decryp_xts_tw_mem_id;
wire [3:0]   decryp_xts_tw_key_id;
wire         decryp_xts_tw_algo;
wire [4:0]   decryp_xts_twk_ext_id;
wire         decryp_xts_tw_push;
wire [1:0]   decryp_i_sel;
wire [1:0]   decryp_o_sel;

wire         encryp_arb_req;
wire         encryp_arb_ack;
wire         encryp_hwcfg_req;
wire         encryp_hwcfg_ack;
wire [31:0]  encryp_hwcfg_data;
wire         encryp_drv_vld;
wire         encryp_drv_rdy;
wire [511:0] encryp_drv_data;
wire         encryp_load_vld;
wire         encryp_load_rdy;
wire [511:0] encryp_load_data;
wire [127:0] encryp_xts_tw_data;
wire [2:0]   encryp_xts_tw_mem_id;
wire         encryp_xts_tw_algo;
wire [3:0]   encryp_xts_tw_key_id;
wire [4:0]   encryp_xts_twk_ext_id;
wire         encryp_xts_tw_push;







wire         cryp_c0_ack;
wire         cryp_c1_ack;
wire         cryp_c2_ack;
wire         cryp_c2_din_rdy;
wire [511:0] cryp_c2_dout;
wire         cryp_c2_dout_vld;
wire         cryp_c2_hwcfg_ack;

`ifndef HEMU_PORTING_NVMC_MINUS_2CTRL


nvmc_encrypt_top #(
  .DW          (512),
  .KEY_NUM     (16),
  .CFGW        (32),
  .RND_PER_CLK (1),
  .GCM_EN      (1),
  .ARB_BYPASS  (1),
  .RS_LV       (0)
) crypto_block (
  .clk             (clk                   ),
  .rst_n           (sys_rst_n            ),
  .test_mode       (1'b0                  ),
  .scan_en         (1'b0                  ),
  .ext_rst_n       (1'b1                  ),
  .clk_en          (1'b1                  ),
  .apb_psel        (apb_sl_cryp_psel      ),
  .apb_penable     (apb_sl_cryp_penable   ),
  .apb_pwrite      (apb_sl_cryp_pwrite    ),
  .apb_paddr       (apb_sl_cryp_paddr     ),
  .apb_pwdata      (apb_sl_cryp_pwdata    ),
  .apb_prdata      (apb_sl_cryp_prdata    ),
  .apb_pready      (apb_sl_cryp_pready    ),
  .apb_pslverr     (apb_sl_cryp_pslverr   ),


  .c0_req          (1'b0                  ),
  .c0_ack          (cryp_c0_ack           ),
  .c0_din          (encryp_drv_data       ),
  .c0_din_vld      (encryp_drv_vld        ),
  .c0_din_rdy      (encryp_drv_rdy        ),
  .c0_dout         (encryp_load_data      ),
  .c0_dout_vld     (encryp_load_vld       ),
  .c0_dout_rdy     (encryp_load_rdy       ),
  .c0_hwcfg_req    (encryp_hwcfg_req      ),
  .c0_hwcfg_data   (encryp_hwcfg_data     ),
  .c0_hwcfg_ack    (encryp_hwcfg_ack      ),
  .c0_xts_tw_push  (encryp_xts_tw_push    ),
  .c0_xts_tw_data  (encryp_xts_tw_data    ),
  .c0_xts_tw_mem_id(encryp_xts_tw_mem_id  ),
  .c0_xts_tw_ext_id(encryp_xts_twk_ext_id ),


  .c1_req          (1'b0                  ),
  .c1_ack          (cryp_c1_ack           ),
  .c1_din          (decryp_din_data       ),
  .c1_din_vld      (decryp_din_vld        ),
  .c1_din_rdy      (decryp_din_rdy        ),
  .c1_dout         (decryp_dout_data      ),
  .c1_dout_vld     (decryp_dout_vld       ),
  .c1_dout_rdy     (decryp_dout_rdy       ),
  .c1_hwcfg_req    (decryp_hwcfg_req      ),
  .c1_hwcfg_data   (decryp_hwcfg_data     ),
  .c1_hwcfg_ack    (decryp_hwcfg_ack      ),
  .c1_xts_tw_push  (decryp_xts_tw_push    ),
  .c1_xts_tw_data  (decryp_xts_tw_data    ),
  .c1_xts_tw_mem_id(decryp_xts_tw_mem_id  ),
  .c1_xts_tw_ext_id(decryp_xts_twk_ext_id ),


  .c2_req          (1'b0                  ),
  .c2_ack          (cryp_c2_ack           ),
  .c2_din          (512'h0                ),
  .c2_din_vld      (1'b0                  ),
  .c2_din_rdy      (cryp_c2_din_rdy       ),
  .c2_dout         (cryp_c2_dout          ),
  .c2_dout_vld     (cryp_c2_dout_vld      ),
  .c2_dout_rdy     (1'b1                  ),
  .c2_hwcfg_req    (1'b0                  ),
  .c2_hwcfg_data   (32'h0                 ),
  .c2_hwcfg_ack    (cryp_c2_hwcfg_ack     ),
  .c2_xts_tw_push  (1'b0                  ),
  .c2_xts_tw_data  (128'h0                ),
  .c2_xts_tw_mem_id(3'h0                  ),
  .c2_xts_tw_ext_id(5'h0                  ),

  .intr_e0         (encryp_crypto_intr    ),
  .intr_e1         (decryp_crypto_intr    )
);
`else
assign apb_sl_cryp_pready  = 1'b0;
assign apb_sl_cryp_prdata  = 32'h0;
assign apb_sl_cryp_pslverr = 1'b0;
assign encryp_hwcfg_ack    = 1'b0;
assign encryp_drv_rdy      = 1'b0;
assign encryp_load_data    = 512'h0;
assign encryp_load_vld     = 1'b0;
assign encryp_crypto_intr  = 1'b0;
assign decryp_hwcfg_ack    = 1'b0;
assign decryp_din_rdy      = 1'b0;
assign decryp_dout_data    = 512'h0;
assign decryp_dout_vld     = 1'b0;
assign decryp_crypto_intr  = 1'b0;
`endif





nvmc_top nvmc_top (
    .clk        (clk       ),
    .sys_rst_n (sys_rst_n),

    .apb_sl_paddr   (apb_sl_paddr  ),
    .apb_sl_psel    (apb_sl_psel   ),
    .apb_sl_penable (apb_sl_penable),
    .apb_sl_pwrite  (apb_sl_pwrite ),
    .apb_sl_pwdata  (apb_sl_pwdata ),
    .apb_sl_pready  (apb_sl_pready ),
    .apb_sl_prdata  (apb_sl_prdata ),
    .apb_sl_pslverr (apb_sl_pslverr),


    .axi_s_cfg_arid    (axi_s_cfg_arid   ),
    .axi_s_cfg_araddr  (axi_s_cfg_araddr ),
    .axi_s_cfg_arlen   (axi_s_cfg_arlen  ),
    .axi_s_cfg_arsize  (axi_s_cfg_arsize ),
    .axi_s_cfg_arburst (axi_s_cfg_arburst),
    .axi_s_cfg_arvalid (axi_s_cfg_arvalid),
    .axi_s_cfg_arready (axi_s_cfg_arready),
    .axi_s_cfg_rid     (axi_s_cfg_rid    ),
    .axi_s_cfg_rdata   (axi_s_cfg_rdata  ),
    .axi_s_cfg_rresp   (axi_s_cfg_rresp  ),
    .axi_s_cfg_rlast   (axi_s_cfg_rlast  ),
    .axi_s_cfg_rvalid  (axi_s_cfg_rvalid ),
    .axi_s_cfg_rready  (axi_s_cfg_rready ),
    .axi_s_cfg_awid    (axi_s_cfg_awid   ),
    .axi_s_cfg_awaddr  (axi_s_cfg_awaddr ),
    .axi_s_cfg_awlen   (axi_s_cfg_awlen  ),
    .axi_s_cfg_awsize  (axi_s_cfg_awsize ),
    .axi_s_cfg_awburst (axi_s_cfg_awburst),
    .axi_s_cfg_awvalid (axi_s_cfg_awvalid),
    .axi_s_cfg_awready (axi_s_cfg_awready),
    .axi_s_cfg_wdata   (axi_s_cfg_wdata  ),
    .axi_s_cfg_wstrb   (axi_s_cfg_wstrb  ),
    .axi_s_cfg_wlast   (axi_s_cfg_wlast  ),
    .axi_s_cfg_wvalid  (axi_s_cfg_wvalid ),
    .axi_s_cfg_wready  (axi_s_cfg_wready ),
    .axi_s_cfg_bid     (axi_s_cfg_bid    ),
    .axi_s_cfg_bresp   (axi_s_cfg_bresp  ),
    .axi_s_cfg_bvalid  (axi_s_cfg_bvalid ),
    .axi_s_cfg_bready  (axi_s_cfg_bready ),

    .axi_s_arid    (axi_s_arid   ),
    .axi_s_araddr  (axi_s_araddr ),
    .axi_s_arlen   (axi_s_arlen  ),
    .axi_s_arsize  (axi_s_arsize ),
    .axi_s_arburst (axi_s_arburst),
    .axi_s_arvalid (axi_s_arvalid),
    .axi_s_arready (axi_s_arready),
    .axi_s_aruser  (axi_s_aruser ),
    .axi_s_rid     (axi_s_rid    ),
    .axi_s_rdata   (axi_s_rdata  ),
    .axi_s_rresp   (axi_s_rresp  ),
    .axi_s_rlast   (axi_s_rlast  ),
    .axi_s_rvalid  (axi_s_rvalid ),
    .axi_s_rready  (axi_s_rready ),
    .axi_s_awid    (axi_s_awid   ),
    .axi_s_awaddr  (axi_s_awaddr ),
    .axi_s_awlen   (axi_s_awlen  ),
    .axi_s_awsize  (axi_s_awsize ),
    .axi_s_awburst (axi_s_awburst),
    .axi_s_awvalid (axi_s_awvalid),
    .axi_s_awready (axi_s_awready),
    .axi_s_awuser  (axi_s_awuser ),
    .axi_s_wdata   (axi_s_wdata  ),
    .axi_s_wstrb   (axi_s_wstrb  ),
    .axi_s_wlast   (axi_s_wlast  ),
    .axi_s_wvalid  (axi_s_wvalid ),
    .axi_s_wready  (axi_s_wready ),
    .axi_s_bid     (axi_s_bid    ),
    .axi_s_bresp   (axi_s_bresp  ),
    .axi_s_bvalid  (axi_s_bvalid ),
    .axi_s_bready  (axi_s_bready ),

    .dp0_axi_m_h_arid    (dp0_axi_m_h_arid   ),
    .dp0_axi_m_h_araddr  (dp0_axi_m_h_araddr ),
    .dp0_axi_m_h_arlen   (dp0_axi_m_h_arlen  ),
    .dp0_axi_m_h_arsize  (dp0_axi_m_h_arsize ),
    .dp0_axi_m_h_arburst (dp0_axi_m_h_arburst),
    .dp0_axi_m_h_arvalid (dp0_axi_m_h_arvalid),
    .dp0_axi_m_h_arready (dp0_axi_m_h_arready),
    .dp0_axi_m_h_aruser  (dp0_axi_m_h_aruser ),
    .dp0_axi_m_h_rid     (dp0_axi_m_h_rid    ),
    .dp0_axi_m_h_rdata   (dp0_axi_m_h_rdata  ),
    .dp0_axi_m_h_rresp   (dp0_axi_m_h_rresp  ),
    .dp0_axi_m_h_rlast   (dp0_axi_m_h_rlast  ),
    .dp0_axi_m_h_rvalid  (dp0_axi_m_h_rvalid ),
    .dp0_axi_m_h_rready  (dp0_axi_m_h_rready ),
    .dp0_axi_m_h_awid    (dp0_axi_m_h_awid   ),
    .dp0_axi_m_h_awaddr  (dp0_axi_m_h_awaddr ),
    .dp0_axi_m_h_awlen   (dp0_axi_m_h_awlen  ),
    .dp0_axi_m_h_awsize  (dp0_axi_m_h_awsize ),
    .dp0_axi_m_h_awburst (dp0_axi_m_h_awburst),
    .dp0_axi_m_h_awvalid (dp0_axi_m_h_awvalid),
    .dp0_axi_m_h_awready (dp0_axi_m_h_awready),
    .dp0_axi_m_h_awuser  (dp0_axi_m_h_awuser ),
    .dp0_axi_m_h_wid     (dp0_axi_m_h_wid    ),
    .dp0_axi_m_h_wdata   (dp0_axi_m_h_wdata  ),
    .dp0_axi_m_h_wstrb   (dp0_axi_m_h_wstrb  ),
    .dp0_axi_m_h_wlast   (dp0_axi_m_h_wlast  ),
    .dp0_axi_m_h_wvalid  (dp0_axi_m_h_wvalid ),
    .dp0_axi_m_h_wready  (dp0_axi_m_h_wready ),
    .dp0_axi_m_h_bid     (dp0_axi_m_h_bid    ),
    .dp0_axi_m_h_bresp   (dp0_axi_m_h_bresp  ),
    .dp0_axi_m_h_bvalid  (dp0_axi_m_h_bvalid ),
    .dp0_axi_m_h_bready  (dp0_axi_m_h_bready ),

    .dp1_axi_m_h_arid    (dp1_axi_m_h_arid   ),
    .dp1_axi_m_h_araddr  (dp1_axi_m_h_araddr ),
    .dp1_axi_m_h_arlen   (dp1_axi_m_h_arlen  ),
    .dp1_axi_m_h_arsize  (dp1_axi_m_h_arsize ),
    .dp1_axi_m_h_arburst (dp1_axi_m_h_arburst),
    .dp1_axi_m_h_arvalid (dp1_axi_m_h_arvalid),
    .dp1_axi_m_h_arready (dp1_axi_m_h_arready),
    .dp1_axi_m_h_aruser  (dp1_axi_m_h_aruser ),
    .dp1_axi_m_h_rid     (dp1_axi_m_h_rid    ),
    .dp1_axi_m_h_rdata   (dp1_axi_m_h_rdata  ),
    .dp1_axi_m_h_rresp   (dp1_axi_m_h_rresp  ),
    .dp1_axi_m_h_rlast   (dp1_axi_m_h_rlast  ),
    .dp1_axi_m_h_rvalid  (dp1_axi_m_h_rvalid ),
    .dp1_axi_m_h_rready  (dp1_axi_m_h_rready ),
    .dp1_axi_m_h_awid    (dp1_axi_m_h_awid   ),
    .dp1_axi_m_h_awaddr  (dp1_axi_m_h_awaddr ),
    .dp1_axi_m_h_awlen   (dp1_axi_m_h_awlen  ),
    .dp1_axi_m_h_awsize  (dp1_axi_m_h_awsize ),
    .dp1_axi_m_h_awburst (dp1_axi_m_h_awburst),
    .dp1_axi_m_h_awvalid (dp1_axi_m_h_awvalid),
    .dp1_axi_m_h_awready (dp1_axi_m_h_awready),
    .dp1_axi_m_h_awuser  (dp1_axi_m_h_awuser ),
    .dp1_axi_m_h_wid     (dp1_axi_m_h_wid    ),
    .dp1_axi_m_h_wdata   (dp1_axi_m_h_wdata  ),
    .dp1_axi_m_h_wstrb   (dp1_axi_m_h_wstrb  ),
    .dp1_axi_m_h_wlast   (dp1_axi_m_h_wlast  ),
    .dp1_axi_m_h_wvalid  (dp1_axi_m_h_wvalid ),
    .dp1_axi_m_h_wready  (dp1_axi_m_h_wready ),
    .dp1_axi_m_h_bid     (dp1_axi_m_h_bid    ),
    .dp1_axi_m_h_bresp   (dp1_axi_m_h_bresp  ),
    .dp1_axi_m_h_bvalid  (dp1_axi_m_h_bvalid ),
    .dp1_axi_m_h_bready  (dp1_axi_m_h_bready ),

    .cmb_axi_m_h_arid    (cmb_axi_m_h_arid   ),
    .cmb_axi_m_h_araddr  (cmb_axi_m_h_araddr ),
    .cmb_axi_m_h_arlen   (cmb_axi_m_h_arlen  ),
    .cmb_axi_m_h_arsize  (cmb_axi_m_h_arsize ),
    .cmb_axi_m_h_arburst (cmb_axi_m_h_arburst),
    .cmb_axi_m_h_arvalid (cmb_axi_m_h_arvalid),
    .cmb_axi_m_h_arready (cmb_axi_m_h_arready),
    .cmb_axi_m_h_aruser  (cmb_axi_m_h_aruser ),
    .cmb_axi_m_h_rid     (cmb_axi_m_h_rid    ),
    .cmb_axi_m_h_rdata   (cmb_axi_m_h_rdata  ),
    .cmb_axi_m_h_rresp   (cmb_axi_m_h_rresp  ),
    .cmb_axi_m_h_rlast   (cmb_axi_m_h_rlast  ),
    .cmb_axi_m_h_rvalid  (cmb_axi_m_h_rvalid ),
    .cmb_axi_m_h_rready  (cmb_axi_m_h_rready ),
    .cmb_axi_m_h_awid    (cmb_axi_m_h_awid   ),
    .cmb_axi_m_h_awaddr  (cmb_axi_m_h_awaddr ),
    .cmb_axi_m_h_awlen   (cmb_axi_m_h_awlen  ),
    .cmb_axi_m_h_awsize  (cmb_axi_m_h_awsize ),
    .cmb_axi_m_h_awburst (cmb_axi_m_h_awburst),
    .cmb_axi_m_h_awvalid (cmb_axi_m_h_awvalid),
    .cmb_axi_m_h_awready (cmb_axi_m_h_awready),
    .cmb_axi_m_h_awuser  (cmb_axi_m_h_awuser ),
    .cmb_axi_m_h_wid     (cmb_axi_m_h_wid    ),
    .cmb_axi_m_h_wdata   (cmb_axi_m_h_wdata  ),
    .cmb_axi_m_h_wstrb   (cmb_axi_m_h_wstrb  ),
    .cmb_axi_m_h_wlast   (cmb_axi_m_h_wlast  ),
    .cmb_axi_m_h_wvalid  (cmb_axi_m_h_wvalid ),
    .cmb_axi_m_h_wready  (cmb_axi_m_h_wready ),
    .cmb_axi_m_h_bid     (cmb_axi_m_h_bid    ),
    .cmb_axi_m_h_bresp   (cmb_axi_m_h_bresp  ),
    .cmb_axi_m_h_bvalid  (cmb_axi_m_h_bvalid ),
    .cmb_axi_m_h_bready  (cmb_axi_m_h_bready ),
    .axi_m_m_cmd_arid    (axi_m_m_cmd_arid   ),
    .axi_m_m_cmd_araddr  (axi_m_m_cmd_araddr ),
    .axi_m_m_cmd_arlen   (axi_m_m_cmd_arlen  ),
    .axi_m_m_cmd_arsize  (axi_m_m_cmd_arsize ),
    .axi_m_m_cmd_arburst (axi_m_m_cmd_arburst),
    .axi_m_m_cmd_arvalid (axi_m_m_cmd_arvalid),
    .axi_m_m_cmd_arready (axi_m_m_cmd_arready),
    .axi_m_m_cmd_rid     (axi_m_m_cmd_rid    ),
    .axi_m_m_cmd_rdata   (axi_m_m_cmd_rdata  ),
    .axi_m_m_cmd_rresp   (axi_m_m_cmd_rresp  ),
    .axi_m_m_cmd_rlast   (axi_m_m_cmd_rlast  ),
    .axi_m_m_cmd_rvalid  (axi_m_m_cmd_rvalid ),
    .axi_m_m_cmd_rready  (axi_m_m_cmd_rready ),
    .axi_m_m_cmd_awid    (axi_m_m_cmd_awid   ),
    .axi_m_m_cmd_awaddr  (axi_m_m_cmd_awaddr ),
    .axi_m_m_cmd_awlen   (axi_m_m_cmd_awlen  ),
    .axi_m_m_cmd_awsize  (axi_m_m_cmd_awsize ),
    .axi_m_m_cmd_awburst (axi_m_m_cmd_awburst),
    .axi_m_m_cmd_awvalid (axi_m_m_cmd_awvalid),
    .axi_m_m_cmd_awready (axi_m_m_cmd_awready),
    .axi_m_m_cmd_wid     (axi_m_m_cmd_wid    ),
    .axi_m_m_cmd_wdata   (axi_m_m_cmd_wdata  ),
    .axi_m_m_cmd_wstrb   (axi_m_m_cmd_wstrb  ),
    .axi_m_m_cmd_wlast   (axi_m_m_cmd_wlast  ),
    .axi_m_m_cmd_wvalid  (axi_m_m_cmd_wvalid ),
    .axi_m_m_cmd_wready  (axi_m_m_cmd_wready ),
    .axi_m_m_cmd_bid     (axi_m_m_cmd_bid    ),
    .axi_m_m_cmd_bresp   (axi_m_m_cmd_bresp  ),
    .axi_m_m_cmd_bvalid  (axi_m_m_cmd_bvalid ),
    .axi_m_m_cmd_bready  (axi_m_m_cmd_bready ),

    .axi_m_m_data_arid    (axi_m_m_data_arid   ),
    .axi_m_m_data_araddr  (axi_m_m_data_araddr ),
    .axi_m_m_data_arlen   (axi_m_m_data_arlen  ),
    .axi_m_m_data_arsize  (axi_m_m_data_arsize ),
    .axi_m_m_data_arburst (axi_m_m_data_arburst),
    .axi_m_m_data_arvalid (axi_m_m_data_arvalid),
    .axi_m_m_data_arready (axi_m_m_data_arready),
    .axi_m_m_data_rid     (axi_m_m_data_rid    ),
    .axi_m_m_data_rdata   (axi_m_m_data_rdata  ),
    .axi_m_m_data_rresp   (axi_m_m_data_rresp  ),
    .axi_m_m_data_rlast   (axi_m_m_data_rlast  ),
    .axi_m_m_data_rvalid  (axi_m_m_data_rvalid ),
    .axi_m_m_data_rready  (axi_m_m_data_rready ),
    .axi_m_m_data_awid    (axi_m_m_data_awid   ),
    .axi_m_m_data_awaddr  (axi_m_m_data_awaddr ),
    .axi_m_m_data_awlen   (axi_m_m_data_awlen  ),
    .axi_m_m_data_awsize  (axi_m_m_data_awsize ),
    .axi_m_m_data_awburst (axi_m_m_data_awburst),
    .axi_m_m_data_awvalid (axi_m_m_data_awvalid),
    .axi_m_m_data_awready (axi_m_m_data_awready),
    .axi_m_m_data_wid     (axi_m_m_data_wid    ),
    .axi_m_m_data_wdata   (axi_m_m_data_wdata  ),
    .axi_m_m_data_wstrb   (axi_m_m_data_wstrb  ),
    .axi_m_m_data_wlast   (axi_m_m_data_wlast  ),
    .axi_m_m_data_wvalid  (axi_m_m_data_wvalid ),
    .axi_m_m_data_wready  (axi_m_m_data_wready ),
    .axi_m_m_data_bid     (axi_m_m_data_bid    ),
    .axi_m_m_data_bresp   (axi_m_m_data_bresp  ),
    .axi_m_m_data_bvalid  (axi_m_m_data_bvalid ),
    .axi_m_m_data_bready  (axi_m_m_data_bready ),

    .axi_s_msix_arid    (axi_s_msix_arid   ),
    .axi_s_msix_araddr  (axi_s_msix_araddr ),
    .axi_s_msix_arlen   (axi_s_msix_arlen  ),
    .axi_s_msix_arsize  (axi_s_msix_arsize ),
    .axi_s_msix_arburst (axi_s_msix_arburst),
    .axi_s_msix_arvalid (axi_s_msix_arvalid),
    .axi_s_msix_arready (axi_s_msix_arready),
    .axi_s_msix_aruser  (axi_s_msix_aruser ),
    .axi_s_msix_rid     (axi_s_msix_rid    ),
    .axi_s_msix_ruser   (axi_s_msix_ruser  ),
    .axi_s_msix_rdata   (axi_s_msix_rdata  ),
    .axi_s_msix_rresp   (axi_s_msix_rresp  ),
    .axi_s_msix_rlast   (axi_s_msix_rlast  ),
    .axi_s_msix_rvalid  (axi_s_msix_rvalid ),
    .axi_s_msix_rready  (axi_s_msix_rready ),
    .axi_s_msix_awid    (axi_s_msix_awid   ),
    .axi_s_msix_awaddr  (axi_s_msix_awaddr ),
    .axi_s_msix_awlen   (axi_s_msix_awlen  ),
    .axi_s_msix_awsize  (axi_s_msix_awsize ),
    .axi_s_msix_awburst (axi_s_msix_awburst),
    .axi_s_msix_awvalid (axi_s_msix_awvalid),
    .axi_s_msix_awready (axi_s_msix_awready),
    .axi_s_msix_awuser  (axi_s_msix_awuser ),
    .axi_s_msix_wid     (axi_s_msix_wid    ),
    .axi_s_msix_wdata   (axi_s_msix_wdata  ),
    .axi_s_msix_wstrb   (axi_s_msix_wstrb  ),
    .axi_s_msix_wlast   (axi_s_msix_wlast  ),
    .axi_s_msix_wvalid  (axi_s_msix_wvalid ),
    .axi_s_msix_wready  (axi_s_msix_wready ),
    .axi_s_msix_bid     (axi_s_msix_bid    ),
    .axi_s_msix_buser   (axi_s_msix_buser  ),
    .axi_s_msix_bresp   (axi_s_msix_bresp  ),
    .axi_s_msix_bvalid  (axi_s_msix_bvalid ),
    .axi_s_msix_bready  (axi_s_msix_bready ),

    .drbb_be0_req       (ldm_be0_req      ),
    .drbb_be0_ack       (ldm_be0_ack      ),
    .drbb_be0_req_info  (ldm_be0_req_info ),
    .drbb_be0_chid      (ldm_be0_chid     ),
    .drbb_be0_din       (ldm_be0_din      ),
    .drbb_be0_din_nlb   (ldm_be0_din_nlb  ),
    .drbb_be0_ecc_sts   (ldm_be0_ecc_sts  ),
    .drbb_be0_din_valid (ldm_be0_din_valid),
    .drbb_be0_din_ready (ldm_be0_din_ready),
    .drbb_be0_din_fst   (ldm_be0_din_fst  ),
    .drbb_be0_din_lst   (ldm_be0_din_lst  ),

    .drbb_be1_req       (ldm_be1_req      ),
    .drbb_be1_ack       (ldm_be1_ack      ),
    .drbb_be1_req_info  (ldm_be1_req_info ),
    .drbb_be1_chid      (ldm_be1_chid     ),
    .drbb_be1_din       (ldm_be1_din      ),
    .drbb_be1_din_nlb   (ldm_be1_din_nlb  ),
    .drbb_be1_ecc_sts   (ldm_be1_ecc_sts  ),
    .drbb_be1_din_valid (ldm_be1_din_valid),
    .drbb_be1_din_ready (ldm_be1_din_ready),
    .drbb_be1_din_fst   (ldm_be1_din_fst  ),
    .drbb_be1_din_lst   (ldm_be1_din_lst  ),

    .drbb_be2_req       (ldm_be2_req      ),
    .drbb_be2_ack       (ldm_be2_ack      ),
    .drbb_be2_req_info  (ldm_be2_req_info ),
    .drbb_be2_chid      (ldm_be2_chid     ),
    .drbb_be2_din       (ldm_be2_din      ),
    .drbb_be2_din_nlb   (ldm_be2_din_nlb  ),
    .drbb_be2_ecc_sts   (ldm_be2_ecc_sts  ),
    .drbb_be2_din_valid (ldm_be2_din_valid),
    .drbb_be2_din_ready (ldm_be2_din_ready),
    .drbb_be2_din_fst   (ldm_be2_din_fst  ),
    .drbb_be2_din_lst   (ldm_be2_din_lst  ),

    .drbb_be3_req       (ldm_be3_req      ),
    .drbb_be3_ack       (ldm_be3_ack      ),
    .drbb_be3_req_info  (ldm_be3_req_info ),
    .drbb_be3_chid      (ldm_be3_chid     ),
    .drbb_be3_din       (ldm_be3_din      ),
    .drbb_be3_din_nlb   (ldm_be3_din_nlb  ),
    .drbb_be3_ecc_sts   (ldm_be3_ecc_sts  ),
    .drbb_be3_din_valid (ldm_be3_din_valid),
    .drbb_be3_din_ready (ldm_be3_din_ready),
    .drbb_be3_din_fst   (ldm_be3_din_fst  ),
    .drbb_be3_din_lst   (ldm_be3_din_lst  ),

    .nfc0_rls_en  (nfc0_rls_en ),
    .nfc0_rls_id  (nfc0_rls_id ),
    .nfc0_rls_grp (nfc0_rls_grp),
    .nfc0_rls_ack (nfc0_rls_ack),
    .nfc1_rls_en  (nfc1_rls_en ),
    .nfc1_rls_id  (nfc1_rls_id ),
    .nfc1_rls_grp (nfc1_rls_grp),
    .nfc1_rls_ack (nfc1_rls_ack),
    .nfc2_rls_en  (nfc2_rls_en ),
    .nfc2_rls_id  (nfc2_rls_id ),
    .nfc2_rls_grp (nfc2_rls_grp),
    .nfc2_rls_ack (nfc2_rls_ack),
    .nfc3_rls_en  (nfc3_rls_en ),
    .nfc3_rls_id  (nfc3_rls_id ),
    .nfc3_rls_grp (nfc3_rls_grp),
    .nfc3_rls_ack (nfc3_rls_ack),

    .decryp_hwcfg_req     (decryp_hwcfg_req    ),
    .decryp_hwcfg_ack     (decryp_hwcfg_ack    ),
    .decryp_hwcfg_data    (decryp_hwcfg_data   ),
    .decryp_din_vld       (decryp_din_vld      ),
    .decryp_din_rdy       (decryp_din_rdy      ),
    .decryp_din_data      (decryp_din_data     ),
    .decryp_dout_vld      (decryp_dout_vld     ),
    .decryp_dout_rdy      (decryp_dout_rdy     ),
    .decryp_dout_data     (decryp_dout_data    ),
    .decryp_xts_tw_data   (decryp_xts_tw_data  ),
    .decryp_xts_tw_mem_id (decryp_xts_tw_mem_id),
    .decryp_xts_tw_algo   (decryp_xts_tw_algo  ),
    .decryp_xts_tw_key_id (decryp_xts_tw_key_id),
    .decryp_xts_tw_push   (decryp_xts_tw_push  ),
    .decryp_i_sel         (decryp_i_sel        ),
    .decryp_o_sel         (decryp_o_sel        ),

    .encryp_hwcfg_req     (encryp_hwcfg_req    ),
    .encryp_hwcfg_ack     (encryp_hwcfg_ack    ),
    .encryp_hwcfg_data    (encryp_hwcfg_data   ),
    .encryp_drv_vld       (encryp_drv_vld      ),
    .encryp_drv_rdy       (encryp_drv_rdy      ),
    .encryp_drv_data      (encryp_drv_data     ),
    .encryp_load_vld      (encryp_load_vld     ),
    .encryp_load_rdy      (encryp_load_rdy     ),
    .encryp_load_data     (encryp_load_data    ),
    .encryp_xts_tw_data   (encryp_xts_tw_data  ),
    .encryp_xts_tw_mem_id (encryp_xts_tw_mem_id),
    .encryp_xts_tw_algo   (encryp_xts_tw_algo  ),
    .encryp_xts_tw_key_id (encryp_xts_tw_key_id),
    .encryp_xts_tw_push   (encryp_xts_tw_push  ),

    .pcie0_reg_wr    (pcie0_reg_wr   ),
    .pcie0_reg_waddr (pcie0_reg_waddr),
    .pcie0_reg_wdata (pcie0_reg_wdata),
    .pcie0_intx_set  (pcie0_intx_set ),
    .pcie1_reg_wr    (pcie1_reg_wr   ),
    .pcie1_reg_waddr (pcie1_reg_waddr),
    .pcie1_reg_wdata (pcie1_reg_wdata),
    .pcie1_intx_set  (pcie1_intx_set ),

    .nvmc_intr (nvmc_top_intr),

    .pcie0_aer_in       (pcie0_aer_in      ),
    .pcie1_aer_in       (pcie1_aer_in      ),
    .pcie0_flr_req      (pcie0_flr_req     ),
    .pcie1_flr_req      (pcie1_flr_req     ),
    .pcie0_flr_done     (pcie0_flr_done    ),
    .pcie1_flr_done     (pcie1_flr_done    ),
    .pcie0_aer_out      (pcie0_aer_out     ),
    .pcie1_aer_out      (pcie1_aer_out     ),
    .pcie0_flr_ack      (pcie0_flr_ack     ),
    .pcie1_flr_ack      (pcie1_flr_ack     ),
    .nvmc_fatal_w1c     (nvmc_fatal_w1c    ),
    .nvmc_fatal_status  (nvmc_fatal_status ),
    .nvmc_fatal_summary (nvmc_fatal_summary),

    .slp_i            (slp_i           ),
    .dslp_i           (dslp_i          ),
    .sd_i             (sd_i            ),
    .dft_scan_en_i    (dft_scan_en_i   ),
    .dft_mbist_mode_i (dft_mbist_mode_i),
    .dft_scan_mode_i  (dft_scan_mode_i ),
    .uhd2prf_rtsel_i  (uhd2prf_rtsel_i ),
    .uhd2prf_wtsel_i  (uhd2prf_wtsel_i ),
    .uhd2prf_mtsel_i  (uhd2prf_mtsel_i ),
    .rtsel_i          (rtsel_i         ),
    .wtsel_i          (wtsel_i         ),

    .media_aes_secure_rst_n      (media_aes_secure_rst_n     ),
    .media_aes_cfg_we             (media_aes_cfg_we            ),
    .media_aes_cfg_idx            (media_aes_cfg_idx           ),
    .media_aes_cfg_wdata          (media_aes_cfg_wdata         ),
    .media_aes_cfg_lock           (media_aes_cfg_lock          ),
    .media_aes_cfg_ren            (media_aes_cfg_ren           ),
    .media_aes_cfg_raddr          (media_aes_cfg_raddr         ),
    .media_aes_cfg_rdata          (media_aes_cfg_rdata         ),
    .media_aes_cfg_locked         (media_aes_cfg_locked        ),
    .media_aes_cfg_parity_err     (media_aes_cfg_parity_err    ),
    .media_aes_apb_paddr          (media_aes_apb_paddr         ),
    .media_aes_apb_psel           (media_aes_apb_psel          ),
    .media_aes_apb_penable        (media_aes_apb_penable       ),
    .media_aes_apb_pwrite         (media_aes_apb_pwrite        ),
    .media_aes_apb_pwdata         (media_aes_apb_pwdata        ),
    .media_aes_apb_pprot          (media_aes_apb_pprot         ),
    .media_aes_apb_pstrb          (media_aes_apb_pstrb         ),
    .media_aes_apb_prdata         (media_aes_apb_prdata        ),
    .media_aes_apb_pready         (media_aes_apb_pready        ),
    .media_aes_apb_pslverr        (media_aes_apb_pslverr       ),
    .media_aes_cfg_parity_err_clr (media_aes_cfg_parity_err_clr),
    .media_aes_cfg_range_err      (media_aes_cfg_range_err     ),
    .media_aes_cfg_fatal          (media_aes_cfg_fatal         )
);

assign nvmc_intr = nvmc_top_intr | encryp_crypto_intr | decryp_crypto_intr;



endmodule
