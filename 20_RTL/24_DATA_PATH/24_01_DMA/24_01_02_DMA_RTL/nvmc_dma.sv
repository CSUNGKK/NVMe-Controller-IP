`include "nvmc_dma_def.svh"

module nvmc_dma (

  output logic             descr_amst_rd_req,
  input                    descr_amst_rd_ack,
  output logic [63:0]      descr_amst_rd_addr,
  output logic [6:0]       descr_amst_rd_size,
  output logic [15:0]      descr_amst_rd_intid,
  output logic             descr_amst_rd_aruser,
  input                    descr_amst_rd_avail,
  input        [255:0]     descr_amst_rd_data,
  input        [1:0]       descr_amst_rd_resp,
  input        [15:0]      descr_amst_rd_retid,
  input                    descr_amst_rd_eop,
  output logic             descr_amst_wr_req,
  input                    descr_amst_wr_ack,
  output logic [63:0]      descr_amst_wr_addr,
  output logic [6:0]       descr_amst_wr_size,
  output logic [1:0]       descr_amst_wr_intid,
  output logic             descr_amst_wr_wuser,
  output logic [255:0]     descr_amst_wr_data,
  input                    descr_amst_wr_bvalid,
  input        [1:0]       descr_amst_wr_bretid,
  input        [1:0]       descr_amst_wr_bresp,
  output logic             descr_amst_wr_bready,

  output logic             host_amst_rd_req,
  input                    host_amst_rd_ack,
  output logic [63:0]      host_amst_rd_addr,
  output logic [12:0]      host_amst_rd_size,
  output logic [18:0]      host_amst_rd_intid,
  output logic [9:0]       host_amst_rd_aruser,
  input                    host_amst_rd_avail,
  input        [511:0]     host_amst_rd_data,
  input        [1:0]       host_amst_rd_resp,
  input        [18:0]      host_amst_rd_retid,
  input                    host_amst_rd_eop,
  output logic             host_amst_wr_req,
  input                    host_amst_wr_ack,
  output logic [63:0]      host_amst_wr_addr,
  output logic [12:0]      host_amst_wr_size,
  output logic [18:0]      host_amst_wr_intid,
  output logic [9:0]       host_amst_wr_wuser,
  output logic [511:0]     host_amst_wr_data,
  input                    host_amst_wr_bvalid,
  input        [18:0]      host_amst_wr_bretid,
  input        [1:0]       host_amst_wr_bresp,
  output logic             host_amst_wr_bready,

  output logic             prpsgl_amst_rd_req,
  input                    prpsgl_amst_rd_ack,
  output logic [63:0]      prpsgl_amst_rd_addr,
  output logic [12:0]      prpsgl_amst_rd_size,
  output logic [18:0]      prpsgl_amst_rd_intid,
  output logic [9:0]       prpsgl_amst_rd_aruser,
  input                    prpsgl_amst_rd_avail,
  input        [511:0]     prpsgl_amst_rd_data,
  input        [1:0]       prpsgl_amst_rd_resp,
  input        [18:0]      prpsgl_amst_rd_retid,
  input                    prpsgl_amst_rd_eop,
  input        [9:0]       prpsgl_amst_rd_ruser,

  output logic             msub_amst_rd_req,
  input                    msub_amst_rd_ack,
  output logic [63:0]      msub_amst_rd_addr,
  output logic [12:0]      msub_amst_rd_size,
  output logic [18:0]      msub_amst_rd_intid,
  output logic [7:0]       msub_amst_rd_aruser,
  input                    msub_amst_rd_avail,
  input        [511:0]     msub_amst_rd_data,
  input        [1:0]       msub_amst_rd_resp,
  input        [18:0]      msub_amst_rd_retid,
  input                    msub_amst_rd_eop,
  output logic             msub_amst_wr_req,
  input                    msub_amst_wr_ack,
  output logic [63:0]      msub_amst_wr_addr,
  output logic [12:0]      msub_amst_wr_size,
  output logic [18:0]      msub_amst_wr_intid,
  output logic [7:0]       msub_amst_wr_wuser,
  output logic [511:0]     msub_amst_wr_data,
  input                    msub_amst_wr_bvalid,
  input        [18:0]      msub_amst_wr_bretid,
  input        [1:0]       msub_amst_wr_bresp,
  output logic             msub_amst_wr_bready,

  output logic             buflk_amst_rd_req,
  input                    buflk_amst_rd_ack,
  output logic [63:0]      buflk_amst_rd_addr,
  output logic [12:0]      buflk_amst_rd_size,
  output logic [18:0]      buflk_amst_rd_intid,
  output logic [7:0]       buflk_amst_rd_aruser,
  input                    buflk_amst_rd_avail,
  input        [255:0]     buflk_amst_rd_data,
  input        [1:0]       buflk_amst_rd_resp,
  input        [18:0]      buflk_amst_rd_retid,
  input                    buflk_amst_rd_eop,

  input                    hww_descr_empty,
  output                   hww_descr_pop,
  input        [32*24-1:0] hww_descr_pop_data,
  input                    hww_stat_full,
  output logic             hww_stat_push,
  output logic [7:0]       hww_stat_cmd_id,
  output logic [31:0]      hww_stat_push_data,
  output logic             hww_buf_req,
  output logic [7:0]       hww_buf_req_id,
  input                    hww_buf_ack,
  input        [15:0]      hww_buf_bid,
  input        [1:0]       hww_buf_grp,
  input        [7:0]       hww_buf_num,

  output logic             h2m_cryp_arb_req,
  input                    h2m_cryp_arb_ack,
  output logic             h2m_cryp_hwcfg_req,
  input                    h2m_cryp_hwcfg_ack,
  output logic [31:0]      h2m_cryp_hwcfg_data,
  output logic             h2m_cryp_drv_vld,
  input                    h2m_cryp_drv_rdy,
  output logic [511:0]     h2m_cryp_drv_data,
  input                    h2m_cryp_load_vld,
  output logic             h2m_cryp_load_rdy,
  input        [511:0]     h2m_cryp_load_data,
  output logic [127:0]     h2m_cryp_tw_data,
  output logic [2:0]       h2m_cryp_tw_mem_id,
  output logic             h2m_cryp_tw_algo,
  output logic [3:0]       h2m_cryp_tw_key_id,
  output logic             h2m_cryp_tw_push,
  output logic             m2h_cryp_arb_req,
  input                    m2h_cryp_arb_ack,
  output logic             m2h_cryp_hwcfg_req,
  input                    m2h_cryp_hwcfg_ack,
  output logic [31:0]      m2h_cryp_hwcfg_data,
  output logic             m2h_cryp_drv_vld,
  input                    m2h_cryp_drv_rdy,
  output logic [511:0]     m2h_cryp_drv_data,
  input                    m2h_cryp_load_vld,
  output logic             m2h_cryp_load_rdy,
  input        [511:0]     m2h_cryp_load_data,
  output logic [127:0]     m2h_cryp_tw_data,
  output logic [2:0]       m2h_cryp_tw_mem_id,
  output logic             m2h_cryp_tw_algo,
  output logic [3:0]       m2h_cryp_tw_key_id,
  output logic             m2h_cryp_tw_push,

  output logic             m2h_pichk_arb_req,
  input                    m2h_pichk_arb_ack,
  output logic [215:0]     m2h_pichk_cfg_data,
  output logic             m2h_pichk_drv_vld,
  input                    m2h_pichk_drv_rdy,
  output logic             m2h_pichk_drv_ismt,
  output logic [511:0]     m2h_pichk_drv_data,
  input                    m2h_pichk_load_vld,
  output logic             m2h_pichk_load_rdy,
  input                    m2h_pichk_load_ismt,
  input        [511:0]     m2h_pichk_load_data,
  input                    m2h_pichk_stat_vld,
  output logic             m2h_pichk_stat_rdy,
  input        [4:0]       m2h_pichk_stat_data,

  input                    dmacq_full,
  output logic             dmacq_push,
  output logic [159:0]     dmacq_info,
  input        [2:0]       dmacq_rls_info,
  input                    dmacq_rls_vld,
  output logic             dmacq_rls_rdy,

  input                    csr_nvmwr_hww_disab,
  input                    csr_nvmwr_suspd_req,
  output logic             csr_nvmwr_suspd_ack,
  input                    csr_nvmrd_suspd_req,
  output logic             csr_nvmrd_suspd_ack,
  input        [2:0]       csr_max_burst_size_h,
  input        [2:0]       csr_max_burst_size_m,
  input                    csr_nvmwr0_fch_enab,
  output logic             csr_nvmwr0_clr_enab,
  output logic             csr_nvmwr0_slpng,
  input                    csr_nvmwr0_wkup,
  input                    csr_nvmwr0_addr_updt,
  input        [63:0]      csr_nvmwr0_baseaddr,
  input                    csr_nvmrd0_fch_enab,
  output logic             csr_nvmrd0_clr_enab,
  output logic             csr_nvmrd0_slpng,
  input                    csr_nvmrd0_wkup,
  input                    csr_nvmrd0_addr_updt,
  input        [63:0]      csr_nvmrd0_baseaddr,
  input                    csr_nvmwr1_fch_enab,
  output logic             csr_nvmwr1_clr_enab,
  output logic             csr_nvmwr1_slpng,
  input                    csr_nvmwr1_wkup,
  input                    csr_nvmwr1_addr_updt,
  input        [63:0]      csr_nvmwr1_baseaddr,
  input                    csr_nvmrd1_fch_enab,
  output logic             csr_nvmrd1_clr_enab,
  output logic             csr_nvmrd1_slpng,
  input                    csr_nvmrd1_wkup,
  input                    csr_nvmrd1_addr_updt,
  input        [63:0]      csr_nvmrd1_baseaddr,
  input                    csr_nvmwr2_fch_enab,
  output logic             csr_nvmwr2_clr_enab,
  output logic             csr_nvmwr2_slpng,
  input                    csr_nvmwr2_wkup,
  input                    csr_nvmwr2_addr_updt,
  input        [63:0]      csr_nvmwr2_baseaddr,
  input                    csr_nvmrd2_fch_enab,
  output logic             csr_nvmrd2_clr_enab,
  output logic             csr_nvmrd2_slpng,
  input                    csr_nvmrd2_wkup,
  input                    csr_nvmrd2_addr_updt,
  input        [63:0]      csr_nvmrd2_baseaddr,
  input                    csr_nvmwr3_fch_enab,
  output logic             csr_nvmwr3_clr_enab,
  output logic             csr_nvmwr3_slpng,
  input                    csr_nvmwr3_wkup,
  input                    csr_nvmwr3_addr_updt,
  input        [63:0]      csr_nvmwr3_baseaddr,
  input                    csr_nvmrd3_fch_enab,
  output logic             csr_nvmrd3_clr_enab,
  output logic             csr_nvmrd3_slpng,
  input                    csr_nvmrd3_wkup,
  input                    csr_nvmrd3_addr_updt,
  input        [63:0]      csr_nvmrd3_baseaddr,
  input                    csr_nvmwr4_fch_enab,
  output logic             csr_nvmwr4_clr_enab,
  output logic             csr_nvmwr4_slpng,
  input                    csr_nvmwr4_wkup,
  input                    csr_nvmwr4_addr_updt,
  input        [63:0]      csr_nvmwr4_baseaddr,
  input                    csr_nvmrd4_fch_enab,
  output logic             csr_nvmrd4_clr_enab,
  output logic             csr_nvmrd4_slpng,
  input                    csr_nvmrd4_wkup,
  input                    csr_nvmrd4_addr_updt,
  input        [63:0]      csr_nvmrd4_baseaddr,
  input                    csr_nvmwr5_fch_enab,
  output logic             csr_nvmwr5_clr_enab,
  output logic             csr_nvmwr5_slpng,
  input                    csr_nvmwr5_wkup,
  input                    csr_nvmwr5_addr_updt,
  input        [63:0]      csr_nvmwr5_baseaddr,
  input                    csr_nvmrd5_fch_enab,
  output logic             csr_nvmrd5_clr_enab,
  output logic             csr_nvmrd5_slpng,
  input                    csr_nvmrd5_wkup,
  input                    csr_nvmrd5_addr_updt,
  input        [63:0]      csr_nvmrd5_baseaddr,
  input                    csr_nvmwr6_fch_enab,
  output logic             csr_nvmwr6_clr_enab,
  output logic             csr_nvmwr6_slpng,
  input                    csr_nvmwr6_wkup,
  input                    csr_nvmwr6_addr_updt,
  input        [63:0]      csr_nvmwr6_baseaddr,
  input                    csr_nvmrd6_fch_enab,
  output logic             csr_nvmrd6_clr_enab,
  output logic             csr_nvmrd6_slpng,
  input                    csr_nvmrd6_wkup,
  input                    csr_nvmrd6_addr_updt,
  input        [63:0]      csr_nvmrd6_baseaddr,
  input                    csr_nvmwr7_fch_enab,
  output logic             csr_nvmwr7_clr_enab,
  output logic             csr_nvmwr7_slpng,
  input                    csr_nvmwr7_wkup,
  input                    csr_nvmwr7_addr_updt,
  input        [63:0]      csr_nvmwr7_baseaddr,
  input                    csr_nvmrd7_fch_enab,
  output logic             csr_nvmrd7_clr_enab,
  output logic             csr_nvmrd7_slpng,
  input                    csr_nvmrd7_wkup,
  input                    csr_nvmrd7_addr_updt,
  input        [63:0]      csr_nvmrd7_baseaddr,
  output logic             csr_rpt_nvmwr0_valid,
  output logic             csr_rpt_nvmwr0_more,
  output logic [25:0]      csr_rpt_nvmwr0_status,
  output logic [11:0]      csr_rpt_nvmwr0_dmacid,
  input                    csr_rpt_nvmwr0_ready,
  input                    csr_rpt_nvmwr0_clear,
  output logic             csr_rpt_nvmwr0_busy,
  output logic             csr_rpt_nvmrd0_valid,
  output logic             csr_rpt_nvmrd0_more,
  output logic [25:0]      csr_rpt_nvmrd0_status,
  output logic [11:0]      csr_rpt_nvmrd0_dmacid,
  input                    csr_rpt_nvmrd0_ready,
  input                    csr_rpt_nvmrd0_clear,
  output logic             csr_rpt_nvmrd0_busy,
  output logic             csr_rpt_nvmwr1_valid,
  output logic             csr_rpt_nvmwr1_more,
  output logic [25:0]      csr_rpt_nvmwr1_status,
  output logic [11:0]      csr_rpt_nvmwr1_dmacid,
  input                    csr_rpt_nvmwr1_ready,
  input                    csr_rpt_nvmwr1_clear,
  output logic             csr_rpt_nvmwr1_busy,
  output logic             csr_rpt_nvmrd1_valid,
  output logic             csr_rpt_nvmrd1_more,
  output logic [25:0]      csr_rpt_nvmrd1_status,
  output logic [11:0]      csr_rpt_nvmrd1_dmacid,
  input                    csr_rpt_nvmrd1_ready,
  input                    csr_rpt_nvmrd1_clear,
  output logic             csr_rpt_nvmrd1_busy,
  output logic             csr_rpt_nvmwr2_valid,
  output logic             csr_rpt_nvmwr2_more,
  output logic [25:0]      csr_rpt_nvmwr2_status,
  output logic [11:0]      csr_rpt_nvmwr2_dmacid,
  input                    csr_rpt_nvmwr2_ready,
  input                    csr_rpt_nvmwr2_clear,
  output logic             csr_rpt_nvmwr2_busy,
  output logic             csr_rpt_nvmrd2_valid,
  output logic             csr_rpt_nvmrd2_more,
  output logic [25:0]      csr_rpt_nvmrd2_status,
  output logic [11:0]      csr_rpt_nvmrd2_dmacid,
  input                    csr_rpt_nvmrd2_ready,
  input                    csr_rpt_nvmrd2_clear,
  output logic             csr_rpt_nvmrd2_busy,
  output logic             csr_rpt_nvmwr3_valid,
  output logic             csr_rpt_nvmwr3_more,
  output logic [25:0]      csr_rpt_nvmwr3_status,
  output logic [11:0]      csr_rpt_nvmwr3_dmacid,
  input                    csr_rpt_nvmwr3_ready,
  input                    csr_rpt_nvmwr3_clear,
  output logic             csr_rpt_nvmwr3_busy,
  output logic             csr_rpt_nvmrd3_valid,
  output logic             csr_rpt_nvmrd3_more,
  output logic [25:0]      csr_rpt_nvmrd3_status,
  output logic [11:0]      csr_rpt_nvmrd3_dmacid,
  input                    csr_rpt_nvmrd3_ready,
  input                    csr_rpt_nvmrd3_clear,
  output logic             csr_rpt_nvmrd3_busy,
  output logic             csr_rpt_nvmwr4_valid,
  output logic             csr_rpt_nvmwr4_more,
  output logic [25:0]      csr_rpt_nvmwr4_status,
  output logic [11:0]      csr_rpt_nvmwr4_dmacid,
  input                    csr_rpt_nvmwr4_ready,
  input                    csr_rpt_nvmwr4_clear,
  output logic             csr_rpt_nvmwr4_busy,
  output logic             csr_rpt_nvmrd4_valid,
  output logic             csr_rpt_nvmrd4_more,
  output logic [25:0]      csr_rpt_nvmrd4_status,
  output logic [11:0]      csr_rpt_nvmrd4_dmacid,
  input                    csr_rpt_nvmrd4_ready,
  input                    csr_rpt_nvmrd4_clear,
  output logic             csr_rpt_nvmrd4_busy,
  output logic             csr_rpt_nvmwr5_valid,
  output logic             csr_rpt_nvmwr5_more,
  output logic [25:0]      csr_rpt_nvmwr5_status,
  output logic [11:0]      csr_rpt_nvmwr5_dmacid,
  input                    csr_rpt_nvmwr5_ready,
  input                    csr_rpt_nvmwr5_clear,
  output logic             csr_rpt_nvmwr5_busy,
  output logic             csr_rpt_nvmrd5_valid,
  output logic             csr_rpt_nvmrd5_more,
  output logic [25:0]      csr_rpt_nvmrd5_status,
  output logic [11:0]      csr_rpt_nvmrd5_dmacid,
  input                    csr_rpt_nvmrd5_ready,
  input                    csr_rpt_nvmrd5_clear,
  output logic             csr_rpt_nvmrd5_busy,
  output logic             csr_rpt_nvmwr6_valid,
  output logic             csr_rpt_nvmwr6_more,
  output logic [25:0]      csr_rpt_nvmwr6_status,
  output logic [11:0]      csr_rpt_nvmwr6_dmacid,
  input                    csr_rpt_nvmwr6_ready,
  input                    csr_rpt_nvmwr6_clear,
  output logic             csr_rpt_nvmwr6_busy,
  output logic             csr_rpt_nvmrd6_valid,
  output logic             csr_rpt_nvmrd6_more,
  output logic [25:0]      csr_rpt_nvmrd6_status,
  output logic [11:0]      csr_rpt_nvmrd6_dmacid,
  input                    csr_rpt_nvmrd6_ready,
  input                    csr_rpt_nvmrd6_clear,
  output logic             csr_rpt_nvmrd6_busy,
  output logic             csr_rpt_nvmwr7_valid,
  output logic             csr_rpt_nvmwr7_more,
  output logic [25:0]      csr_rpt_nvmwr7_status,
  output logic [11:0]      csr_rpt_nvmwr7_dmacid,
  input                    csr_rpt_nvmwr7_ready,
  input                    csr_rpt_nvmwr7_clear,
  output logic             csr_rpt_nvmwr7_busy,
  output logic             csr_rpt_nvmrd7_valid,
  output logic             csr_rpt_nvmrd7_more,
  output logic [25:0]      csr_rpt_nvmrd7_status,
  output logic [11:0]      csr_rpt_nvmrd7_dmacid,
  input                    csr_rpt_nvmrd7_ready,
  input                    csr_rpt_nvmrd7_clear,
  output logic             csr_rpt_nvmrd7_busy,
  output logic             itrp_nvmwr0_err_ocurd,
  output logic             itrp_nvmwr1_err_ocurd,
  output logic             itrp_nvmwr2_err_ocurd,
  output logic             itrp_nvmwr3_err_ocurd,
  output logic             itrp_nvmwr4_err_ocurd,
  output logic             itrp_nvmwr5_err_ocurd,
  output logic             itrp_nvmwr6_err_ocurd,
  output logic             itrp_nvmwr7_err_ocurd,
  output logic             itrp_nvmrd0_err_ocurd,
  output logic             itrp_nvmrd1_err_ocurd,
  output logic             itrp_nvmrd2_err_ocurd,
  output logic             itrp_nvmrd3_err_ocurd,
  output logic             itrp_nvmrd4_err_ocurd,
  output logic             itrp_nvmrd5_err_ocurd,
  output logic             itrp_nvmrd6_err_ocurd,
  output logic             itrp_nvmrd7_err_ocurd,
  input        [47:0]      csr_buf_grp0_base,
  input        [47:0]      csr_buf_grp1_base,
  input        [47:0]      csr_buf_grp2_base,
  input        [47:0]      csr_buf_grp3_base,
  input        [3:0]       csr_ctrl0_prop_mps,
  input        [3:0]       csr_ctrl1_prop_mps,
  input        [3:0]       csr_ctrl2_prop_mps,
  input        [3:0]       csr_ctrl3_prop_mps,
  input        [3:0]       csr_ctrl4_prop_mps,
  input        [3:0]       csr_ctrl5_prop_mps,
  input        [3:0]       csr_ctrl6_prop_mps,
  input        [3:0]       csr_ctrl7_prop_mps,
  input        [3:0]       csr_ctrl8_prop_mps,
  input        [3:0]       csr_ctrl9_prop_mps,
  input        [3:0]       csr_ctrl10_prop_mps,
  input        [3:0]       csr_ctrl11_prop_mps,
  input        [3:0]       csr_ctrl12_prop_mps,
  input        [3:0]       csr_ctrl13_prop_mps,
  input        [3:0]       csr_ctrl14_prop_mps,
  input        [3:0]       csr_ctrl15_prop_mps,
  input        [3:0]       csr_ctrl16_prop_mps,
  input        [3:0]       csr_ctrl17_prop_mps,
  input        [3:0]       csr_ctrl18_prop_mps,
  input        [3:0]       csr_ctrl19_prop_mps,
  input        [3:0]       csr_ctrl20_prop_mps,
  input        [3:0]       csr_ctrl21_prop_mps,
  input        [3:0]       csr_ctrl22_prop_mps,
  input        [3:0]       csr_ctrl23_prop_mps,
  input        [3:0]       csr_ctrl24_prop_mps,
  input        [3:0]       csr_ctrl25_prop_mps,
  input        [3:0]       csr_ctrl26_prop_mps,
  input        [3:0]       csr_ctrl27_prop_mps,
  input        [3:0]       csr_ctrl28_prop_mps,
  input        [3:0]       csr_ctrl29_prop_mps,
  input        [3:0]       csr_ctrl30_prop_mps,
  input        [3:0]       csr_ctrl31_prop_mps,
  input        [3:0]       csr_ctrl32_prop_mps,
  input        [3:0]       csr_ctrl33_prop_mps,
  input        [3:0]       csr_ctrl34_prop_mps,
  input        [3:0]       csr_ctrl35_prop_mps,
  input        [3:0]       csr_ctrl36_prop_mps,
  input        [3:0]       csr_ctrl37_prop_mps,
  input        [3:0]       csr_ctrl38_prop_mps,
  input        [3:0]       csr_ctrl39_prop_mps,
  input        [3:0]       csr_ctrl40_prop_mps,
  input        [3:0]       csr_ctrl41_prop_mps,
  input        [3:0]       csr_ctrl42_prop_mps,
  input        [3:0]       csr_ctrl43_prop_mps,
  input        [3:0]       csr_ctrl44_prop_mps,
  input        [3:0]       csr_ctrl45_prop_mps,
  input        [3:0]       csr_ctrl46_prop_mps,
  input        [3:0]       csr_ctrl47_prop_mps,
  input        [3:0]       csr_ctrl48_prop_mps,
  input        [3:0]       csr_ctrl49_prop_mps,
  input        [3:0]       csr_ctrl50_prop_mps,
  input        [3:0]       csr_ctrl51_prop_mps,
  input        [3:0]       csr_ctrl52_prop_mps,
  input        [3:0]       csr_ctrl53_prop_mps,
  input        [3:0]       csr_ctrl54_prop_mps,
  input        [3:0]       csr_ctrl55_prop_mps,
  input        [3:0]       csr_ctrl56_prop_mps,
  input        [3:0]       csr_ctrl57_prop_mps,
  input        [3:0]       csr_ctrl58_prop_mps,
  input        [3:0]       csr_ctrl59_prop_mps,
  input        [3:0]       csr_ctrl60_prop_mps,
  input        [3:0]       csr_ctrl61_prop_mps,
  input        [3:0]       csr_ctrl62_prop_mps,
  input        [3:0]       csr_ctrl63_prop_mps,
  input        [3:0]       csr_ctrl64_prop_mps,
  input        [3:0]       csr_ctrl65_prop_mps,
  input        [3:0]       csr_ctrl66_prop_mps,
  input        [3:0]       csr_ctrl67_prop_mps,
  input        [3:0]       csr_ctrl68_prop_mps,
  input        [3:0]       csr_ctrl69_prop_mps,
  input        [3:0]       csr_ctrl70_prop_mps,
  input        [3:0]       csr_ctrl71_prop_mps,
  input        [3:0]       csr_ctrl72_prop_mps,
  input        [3:0]       csr_ctrl73_prop_mps,
  input        [3:0]       csr_ctrl74_prop_mps,
  input        [3:0]       csr_ctrl75_prop_mps,
  input        [3:0]       csr_ctrl76_prop_mps,
  input        [3:0]       csr_ctrl77_prop_mps,
  input        [3:0]       csr_ctrl78_prop_mps,
  input        [3:0]       csr_ctrl79_prop_mps,
  input        [3:0]       csr_ctrl80_prop_mps,
  input        [3:0]       csr_ctrl81_prop_mps,
  input        [3:0]       csr_ctrl82_prop_mps,
  input        [3:0]       csr_ctrl83_prop_mps,
  input        [3:0]       csr_ctrl84_prop_mps,
  input        [3:0]       csr_ctrl85_prop_mps,
  input        [3:0]       csr_ctrl86_prop_mps,
  input        [3:0]       csr_ctrl87_prop_mps,
  input        [3:0]       csr_ctrl88_prop_mps,
  input        [3:0]       csr_ctrl89_prop_mps,
  input        [3:0]       csr_ctrl90_prop_mps,
  input        [3:0]       csr_ctrl91_prop_mps,
  input        [3:0]       csr_ctrl92_prop_mps,
  input        [3:0]       csr_ctrl93_prop_mps,
  input        [3:0]       csr_ctrl94_prop_mps,
  input        [3:0]       csr_ctrl95_prop_mps,
  input        [3:0]       csr_ctrl96_prop_mps,
  input        [3:0]       csr_ctrl97_prop_mps,
  input        [3:0]       csr_ctrl98_prop_mps,
  input        [3:0]       csr_ctrl99_prop_mps,
  input        [3:0]       csr_ctrl100_prop_mps,
  input        [3:0]       csr_ctrl101_prop_mps,
  input        [3:0]       csr_ctrl102_prop_mps,
  input        [3:0]       csr_ctrl103_prop_mps,
  input        [3:0]       csr_ctrl104_prop_mps,
  input        [3:0]       csr_ctrl105_prop_mps,
  input        [3:0]       csr_ctrl106_prop_mps,
  input        [3:0]       csr_ctrl107_prop_mps,
  input        [3:0]       csr_ctrl108_prop_mps,
  input        [3:0]       csr_ctrl109_prop_mps,
  input        [3:0]       csr_ctrl110_prop_mps,
  input        [3:0]       csr_ctrl111_prop_mps,
  input        [3:0]       csr_ctrl112_prop_mps,
  input        [3:0]       csr_ctrl113_prop_mps,
  input        [3:0]       csr_ctrl114_prop_mps,
  input        [3:0]       csr_ctrl115_prop_mps,
  input        [3:0]       csr_ctrl116_prop_mps,
  input        [3:0]       csr_ctrl117_prop_mps,
  input        [3:0]       csr_ctrl118_prop_mps,
  input        [3:0]       csr_ctrl119_prop_mps,
  input        [3:0]       csr_ctrl120_prop_mps,
  input        [3:0]       csr_ctrl121_prop_mps,
  input        [3:0]       csr_ctrl122_prop_mps,
  input        [3:0]       csr_ctrl123_prop_mps,
  input        [3:0]       csr_ctrl124_prop_mps,
  input        [3:0]       csr_ctrl125_prop_mps,
  input        [3:0]       csr_ctrl126_prop_mps,
  input        [3:0]       csr_ctrl127_prop_mps,
  input        [31:0]      csr_ctrl0_idntf_sgls,
  input        [31:0]      csr_ctrl1_idntf_sgls,
  input        [31:0]      csr_ctrl2_idntf_sgls,
  input        [31:0]      csr_ctrl3_idntf_sgls,
  input        [31:0]      csr_ctrl4_idntf_sgls,
  input        [31:0]      csr_ctrl5_idntf_sgls,
  input        [31:0]      csr_ctrl6_idntf_sgls,
  input        [31:0]      csr_ctrl7_idntf_sgls,
  input        [31:0]      csr_ctrl8_idntf_sgls,
  input        [31:0]      csr_ctrl9_idntf_sgls,
  input        [31:0]      csr_ctrl10_idntf_sgls,
  input        [31:0]      csr_ctrl11_idntf_sgls,
  input        [31:0]      csr_ctrl12_idntf_sgls,
  input        [31:0]      csr_ctrl13_idntf_sgls,
  input        [31:0]      csr_ctrl14_idntf_sgls,
  input        [31:0]      csr_ctrl15_idntf_sgls,
  input        [31:0]      csr_ctrl16_idntf_sgls,
  input        [31:0]      csr_ctrl17_idntf_sgls,
  input        [31:0]      csr_ctrl18_idntf_sgls,
  input        [31:0]      csr_ctrl19_idntf_sgls,
  input        [31:0]      csr_ctrl20_idntf_sgls,
  input        [31:0]      csr_ctrl21_idntf_sgls,
  input        [31:0]      csr_ctrl22_idntf_sgls,
  input        [31:0]      csr_ctrl23_idntf_sgls,
  input        [31:0]      csr_ctrl24_idntf_sgls,
  input        [31:0]      csr_ctrl25_idntf_sgls,
  input        [31:0]      csr_ctrl26_idntf_sgls,
  input        [31:0]      csr_ctrl27_idntf_sgls,
  input        [31:0]      csr_ctrl28_idntf_sgls,
  input        [31:0]      csr_ctrl29_idntf_sgls,
  input        [31:0]      csr_ctrl30_idntf_sgls,
  input        [31:0]      csr_ctrl31_idntf_sgls,
  input        [31:0]      csr_ctrl32_idntf_sgls,
  input        [31:0]      csr_ctrl33_idntf_sgls,
  input        [31:0]      csr_ctrl34_idntf_sgls,
  input        [31:0]      csr_ctrl35_idntf_sgls,
  input        [31:0]      csr_ctrl36_idntf_sgls,
  input        [31:0]      csr_ctrl37_idntf_sgls,
  input        [31:0]      csr_ctrl38_idntf_sgls,
  input        [31:0]      csr_ctrl39_idntf_sgls,
  input        [31:0]      csr_ctrl40_idntf_sgls,
  input        [31:0]      csr_ctrl41_idntf_sgls,
  input        [31:0]      csr_ctrl42_idntf_sgls,
  input        [31:0]      csr_ctrl43_idntf_sgls,
  input        [31:0]      csr_ctrl44_idntf_sgls,
  input        [31:0]      csr_ctrl45_idntf_sgls,
  input        [31:0]      csr_ctrl46_idntf_sgls,
  input        [31:0]      csr_ctrl47_idntf_sgls,
  input        [31:0]      csr_ctrl48_idntf_sgls,
  input        [31:0]      csr_ctrl49_idntf_sgls,
  input        [31:0]      csr_ctrl50_idntf_sgls,
  input        [31:0]      csr_ctrl51_idntf_sgls,
  input        [31:0]      csr_ctrl52_idntf_sgls,
  input        [31:0]      csr_ctrl53_idntf_sgls,
  input        [31:0]      csr_ctrl54_idntf_sgls,
  input        [31:0]      csr_ctrl55_idntf_sgls,
  input        [31:0]      csr_ctrl56_idntf_sgls,
  input        [31:0]      csr_ctrl57_idntf_sgls,
  input        [31:0]      csr_ctrl58_idntf_sgls,
  input        [31:0]      csr_ctrl59_idntf_sgls,
  input        [31:0]      csr_ctrl60_idntf_sgls,
  input        [31:0]      csr_ctrl61_idntf_sgls,
  input        [31:0]      csr_ctrl62_idntf_sgls,
  input        [31:0]      csr_ctrl63_idntf_sgls,
  input        [31:0]      csr_ctrl64_idntf_sgls,
  input        [31:0]      csr_ctrl65_idntf_sgls,
  input        [31:0]      csr_ctrl66_idntf_sgls,
  input        [31:0]      csr_ctrl67_idntf_sgls,
  input        [31:0]      csr_ctrl68_idntf_sgls,
  input        [31:0]      csr_ctrl69_idntf_sgls,
  input        [31:0]      csr_ctrl70_idntf_sgls,
  input        [31:0]      csr_ctrl71_idntf_sgls,
  input        [31:0]      csr_ctrl72_idntf_sgls,
  input        [31:0]      csr_ctrl73_idntf_sgls,
  input        [31:0]      csr_ctrl74_idntf_sgls,
  input        [31:0]      csr_ctrl75_idntf_sgls,
  input        [31:0]      csr_ctrl76_idntf_sgls,
  input        [31:0]      csr_ctrl77_idntf_sgls,
  input        [31:0]      csr_ctrl78_idntf_sgls,
  input        [31:0]      csr_ctrl79_idntf_sgls,
  input        [31:0]      csr_ctrl80_idntf_sgls,
  input        [31:0]      csr_ctrl81_idntf_sgls,
  input        [31:0]      csr_ctrl82_idntf_sgls,
  input        [31:0]      csr_ctrl83_idntf_sgls,
  input        [31:0]      csr_ctrl84_idntf_sgls,
  input        [31:0]      csr_ctrl85_idntf_sgls,
  input        [31:0]      csr_ctrl86_idntf_sgls,
  input        [31:0]      csr_ctrl87_idntf_sgls,
  input        [31:0]      csr_ctrl88_idntf_sgls,
  input        [31:0]      csr_ctrl89_idntf_sgls,
  input        [31:0]      csr_ctrl90_idntf_sgls,
  input        [31:0]      csr_ctrl91_idntf_sgls,
  input        [31:0]      csr_ctrl92_idntf_sgls,
  input        [31:0]      csr_ctrl93_idntf_sgls,
  input        [31:0]      csr_ctrl94_idntf_sgls,
  input        [31:0]      csr_ctrl95_idntf_sgls,
  input        [31:0]      csr_ctrl96_idntf_sgls,
  input        [31:0]      csr_ctrl97_idntf_sgls,
  input        [31:0]      csr_ctrl98_idntf_sgls,
  input        [31:0]      csr_ctrl99_idntf_sgls,
  input        [31:0]      csr_ctrl100_idntf_sgls,
  input        [31:0]      csr_ctrl101_idntf_sgls,
  input        [31:0]      csr_ctrl102_idntf_sgls,
  input        [31:0]      csr_ctrl103_idntf_sgls,
  input        [31:0]      csr_ctrl104_idntf_sgls,
  input        [31:0]      csr_ctrl105_idntf_sgls,
  input        [31:0]      csr_ctrl106_idntf_sgls,
  input        [31:0]      csr_ctrl107_idntf_sgls,
  input        [31:0]      csr_ctrl108_idntf_sgls,
  input        [31:0]      csr_ctrl109_idntf_sgls,
  input        [31:0]      csr_ctrl110_idntf_sgls,
  input        [31:0]      csr_ctrl111_idntf_sgls,
  input        [31:0]      csr_ctrl112_idntf_sgls,
  input        [31:0]      csr_ctrl113_idntf_sgls,
  input        [31:0]      csr_ctrl114_idntf_sgls,
  input        [31:0]      csr_ctrl115_idntf_sgls,
  input        [31:0]      csr_ctrl116_idntf_sgls,
  input        [31:0]      csr_ctrl117_idntf_sgls,
  input        [31:0]      csr_ctrl118_idntf_sgls,
  input        [31:0]      csr_ctrl119_idntf_sgls,
  input        [31:0]      csr_ctrl120_idntf_sgls,
  input        [31:0]      csr_ctrl121_idntf_sgls,
  input        [31:0]      csr_ctrl122_idntf_sgls,
  input        [31:0]      csr_ctrl123_idntf_sgls,
  input        [31:0]      csr_ctrl124_idntf_sgls,
  input        [31:0]      csr_ctrl125_idntf_sgls,
  input        [31:0]      csr_ctrl126_idntf_sgls,
  input        [31:0]      csr_ctrl127_idntf_sgls,
  input        [63:0]      csr_ctrl0_prop_cmb_sadr,
  input        [63:0]      csr_ctrl0_prop_cmb_eadr,
  input        [6:0]       csr_ctrl0_prop_cmb_info,
  input        [63:0]      csr_ctrl64_prop_cmb_sadr,
  input        [63:0]      csr_ctrl64_prop_cmb_eadr,
  input        [6:0]       csr_ctrl64_prop_cmb_info,
  input        [63:0]      csr_ctrl0_prop_pmr_sadr,
  input        [63:0]      csr_ctrl0_prop_pmr_eadr,
  input        [2:0]       csr_ctrl0_prop_pmr_info,
  input                    csr_ctrl0_pmr_health_err,
  input        [63:0]      csr_ctrl64_prop_pmr_sadr,
  input        [63:0]      csr_ctrl64_prop_pmr_eadr,
  input        [2:0]       csr_ctrl64_prop_pmr_info,
  input                    csr_ctrl64_pmr_health_err,
  input        [127:0]     csr_ctrlx_cc_en,
  input        [255:0]     csr_nvme_sqx_en,

  input                    sram_slp,
  input                    sram_sd,
  input                    sram_dslplv,
  input                    sram_dft_scan_en,
  input                    sram_dft_mbist_mode,
  input                    sram_dft_scan_mode,
  input        [2:0]       sram_uhd2prf_rtsel,
  input        [2:0]       sram_uhd2prf_wtsel,
  input        [1:0]       sram_uhd2prf_mtsel,

  input                    clk,
  input                    rst_n
);
  `define NVMC_DMA_DEF_STRUCT
`include "nvmc_dma_def.svh"
`undef NVMC_DMA_DEF_STRUCT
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




  logic                         host_amst_rd_ready;
  logic                         prpsgl_amst_rd_ready;
  logic                         msub_amst_rd_ready;
  logic                         buflk_amst_rd_ready;
  logic                         csr_vld_chk_strict;
  logic                         csr_descr_retn_en;
  logic [1:0]                   csr_nvmwr_perfer;
  logic [15:0]                  sigmon_h2m_proc_dmacid;
  logic [15:0]                  sigmon_h2m_proc_lbaidx;
  logic [15:0]                  sigmon_m2h_proc_dmacid;
  logic [15:0]                  sigmon_m2h_proc_lbaidx;


  logic [3:0]                   ctrlx_scfg_mps_va[CTRL_NUM-1:0];
  logic [7:0]                   ctrlx_scfg_sgls8b_va[CTRL_NUM-1:0];
  logic [51:0]                  ctrlx_scfg_cmbsa_va[CTRL_NUM-1:0];
  logic [51:0]                  ctrlx_scfg_cmbea_va[CTRL_NUM-1:0];
  logic [CMB_IFOW-1:0]          ctrlx_scfg_cmbifo_va[CTRL_NUM-1:0];
  logic [51:0]                  ctrlx_scfg_pmrsa_va[CTRL_NUM-1:0];
  logic [51:0]                  ctrlx_scfg_pmrea_va[CTRL_NUM-1:0];
  logic [PMR_IFOW-1:0]          ctrlx_scfg_pmrifo_va[CTRL_NUM-1:0];
  logic [CTRL_NUM-1:0]          ctrlx_pmr_health_err;
  logic [CTRL_NUM-1:0]          hwp_pmr_target_push;
  logic                         hwp_pmr_target;
  logic [2:0]                   hwp_pmr_info;
  logic [63:0]                  hwp_pmr_sadr;
  logic [63:0]                  hwp_pmr_eadr;
  logic [DESC_FSRC_NUM-1:0]     itrp_nvmwrx_err_ocurd;
  logic [DESC_FSRC_NUM-1:0]     itrp_nvmrdx_err_ocurd;

  logic [DESC_FSRC_NUM-1:0]     csr_nvmwrx_fch_enab;
  logic [DESC_FSRC_NUM-1:0]     csr_nvmwrx_clr_enab;
  logic [DESC_FSRC_NUM-1:0]     csr_nvmwrx_slpng;
  logic [DESC_FSRC_NUM-1:0]     csr_nvmwrx_wkup;
  logic [DESC_FSRC_NUM-1:0]     csr_nvmwrx_addr_updt;
  logic [63:0]                  csr_nvmwrx_baseaddr[DESC_FSRC_NUM-1:0];
  logic [DESC_FSRC_NUM-1:0]     csr_nvmrdx_fch_enab;
  logic [DESC_FSRC_NUM-1:0]     csr_nvmrdx_clr_enab;
  logic [DESC_FSRC_NUM-1:0]     csr_nvmrdx_slpng;
  logic [DESC_FSRC_NUM-1:0]     csr_nvmrdx_wkup;
  logic [DESC_FSRC_NUM-1:0]     csr_nvmrdx_addr_updt;
  logic [63:0]                  csr_nvmrdx_baseaddr[DESC_FSRC_NUM-1:0];


  logic                         mrs_buserr_tseq_full;
  logic                         mrs_buserr_tseq_push;
  logic [BUSERR_TSEQW-1:0]      mrs_buserr_tseq_din;
  logic [DESC_FCH_IDW-1:0]      mrs_buserr_fch_idx;

  logic                         nvmwr_err_ocurd;
  logic [DESC_FSRC_W:0]         nvmwr_err_efsrc;
  logic                         nvmrd_err_ocurd;
  logic [DESC_FSRC_W:0]         nvmrd_err_efsrc;
  logic                         start_tseq_full;
  logic                         start_tseq_push;
  logic [START_TSEQW-1:0]       start_tseq_din;
  logic [DMACID_W-1:0]          start_onsite_cid[1:0];
  logic [1:0]                   start_onsite_push;
  logic                         start_ldma_busy;
  logic                         start_wcdma_busy;
  logic                         retn_tseq_full;
  logic                         retn_tseq_push;
  logic [RETN_TSEQW-1:0]        retn_tseq_din;
  logic                         h_rdptr_tseq_full;
  logic                         h_rdptr_tseq_push;
  logic [DPTR_TSEQW-1:0]        h_rdptr_tseq_din;
  logic                         m_rdptr_tseq_full;
  logic                         m_rdptr_tseq_push;
  logic [DPTR_TSEQW-1:0]        m_rdptr_tseq_din;
  logic                         h_wdptr_tseq_full;
  logic                         h_wdptr_tseq_push;
  logic [DPTR_TSEQW-1:0]        h_wdptr_tseq_din;
  logic                         m_wdptr_tseq_full;
  logic                         m_wdptr_tseq_push;
  logic [DPTR_TSEQW-1:0]        m_wdptr_tseq_din;
  logic                         h2m_secu_tseq_full;
  logic                         h2m_secu_tseq_push;
  logic [SECU_TSEQW-1:0]        h2m_secu_tseq_din;
  logic                         m2h_secu_tseq_full;
  logic                         m2h_secu_tseq_push;
  logic [SECU_TSEQW-1:0]        m2h_secu_tseq_din;
  logic                         vckerr_tseq_full;
  logic                         vckerr_tseq_push;
  logic [VCKERR_TSEQW-1:0]      vckerr_tseq_din;

  logic [3:0]                   scfg_lkupx_mps;
  logic [7:0]                   scfg_lkupx_sgls8b;
  logic [51:0]                  scfg_lkupx_cmbsa;
  logic [51:0]                  scfg_lkupx_cmbea;
  logic [CMB_IFOW-1:0]          scfg_lkupx_cmbifo;
  logic [51:0]                  scfg_lkupx_pmrsa;
  logic [51:0]                  scfg_lkupx_pmrea;
  logic [PMR_IFOW-1:0]          scfg_lkupx_pmrifo;

  logic                         hrp_addr_tseq_full;
  logic                         hrp_addr_tseq_push;
  logic [ADDR_TSEQW-1:0]        hrp_addr_tseq_din;
  logic                         hrp_buserr_tseq_full;
  logic                         hrp_buserr_tseq_push;
  logic [BUSERR_TSEQW-1:0]      hrp_buserr_tseq_din;
  logic                         hrp_ptrerr_tseq_full;
  logic                         hrp_ptrerr_tseq_push;
  logic [HPTRERR_TSEQW-1:0]     hrp_ptrerr_tseq_din;
  logic                         hrp_ptrdone_set;
  logic [DMACID_W-1:0]          hrp_ptrdone_dmacid;
  logic                         hrp_abdn_tseq_full;
  logic                         hrp_abdn_tseq_push;
  logic [ABDN_TSEQW-1:0]        hrp_abdn_tseq_din;
  logic                         hrp_wdup_tseq_full;
  logic                         hrp_wdup_tseq_push;
  logic [WDUP_TSEQW-1:0]        hrp_wdup_tseq_din;
  logic [CTRL_NUM_W-1:0]        hrp_scfg_lkup_addr;
  logic                         hrp_scfg_lkup_req;
  logic                         hrp_scfg_lkup_ack;

  logic                         hrp_bus_rd_req;
  logic                         hrp_bus_rd_ack;
  logic [63:0]                  hrp_bus_rd_addr;
  logic [12:0]                  hrp_bus_rd_size;
  logic [HRBUS_INTIDW-1:0]      hrp_bus_rd_intid;
  logic [HPRPSGL_USERW-1:0]     hrp_bus_rd_aruser;
  logic                         hrp_bus_rd_avail;
  logic                         hrp_bus_rd_cnsum;
  logic [HPRPSGL_USERW-1:0]     hrp_bus_rd_ruser;
  logic [DATAW-1:0]             hrp_bus_rd_data;
  logic [(DATAW/8)-1:0]         hrp_bus_rd_parity;
  logic [1:0]                   hrp_bus_rd_resp;
  logic [HRBUS_INTIDW-1:0]      hrp_bus_rd_retid;
  logic                         hrp_bus_rd_eop;

  logic                         hwp_cmd_wr_host;
  logic [CTRL_NUM_W-1:0]        hwp_cmd_ctrl_id;
  logic [63:0]                  hwp_rslt_dblk_addr;
  logic [31:0]                  hwp_rslt_dblk_size;
  logic [1:0]                   hwp_rslt_dblk_axcmb;
  logic                         hwp_rslt_dblk_vld;
  logic [63:0]                  hwp_rslt_mblk_addr;
  logic [31:0]                  hwp_rslt_mblk_size;
  logic [1:0]                   hwp_rslt_mblk_axcmb;
  logic                         hwp_rslt_mblk_vld;
  logic                         hwp_addr_tseq_full;
  logic                         hwp_addr_tseq_push;
  logic [ADDR_TSEQW-1:0]        hwp_addr_tseq_din;
  logic                         hwp_buserr_tseq_full;
  logic                         hwp_buserr_tseq_push;
  logic [BUSERR_TSEQW-1:0]      hwp_buserr_tseq_din;
  logic                         hwp_ptrerr_tseq_full;
  logic                         hwp_ptrerr_tseq_push;
  logic [HPTRERR_TSEQW-1:0]     hwp_ptrerr_tseq_din;
  logic                         hwp_ptrdone_set;
  logic [DMACID_W-1:0]          hwp_ptrdone_dmacid;
  logic                         hwp_abdn_tseq_full;
  logic                         hwp_abdn_tseq_push;
  logic [ABDN_TSEQW-1:0]        hwp_abdn_tseq_din;
  logic                         hwp_wdup_tseq_full;
  logic                         hwp_wdup_tseq_push;
  logic [WDUP_TSEQW-1:0]        hwp_wdup_tseq_din;
  logic [CTRL_NUM_W-1:0]        hwp_scfg_lkup_addr;
  logic                         hwp_scfg_lkup_req;
  logic                         hwp_scfg_lkup_ack;

  logic                         hwp_bus_rd_req;
  logic                         hwp_bus_rd_ack;
  logic [63:0]                  hwp_bus_rd_addr;
  logic [12:0]                  hwp_bus_rd_size;
  logic [HRBUS_INTIDW-1:0]      hwp_bus_rd_intid;
  logic [HPRPSGL_USERW-1:0]     hwp_bus_rd_aruser;
  logic                         hwp_bus_rd_avail;
  logic                         hwp_bus_rd_cnsum;
  logic [HPRPSGL_USERW-1:0]     hwp_bus_rd_ruser;
  logic [DATAW-1:0]             hwp_bus_rd_data;
  logic [(DATAW/8)-1:0]         hwp_bus_rd_parity;
  logic [1:0]                   hwp_bus_rd_resp;
  logic [HRBUS_INTIDW-1:0]      hwp_bus_rd_retid;
  logic                         hwp_bus_rd_eop;

  logic                         mrp_bus_rd_req;
  logic                         mrp_bus_rd_ack;
  logic [63:0]                  mrp_bus_rd_addr;
  logic [12:0]                  mrp_bus_rd_size;
  logic [MRBUS_INTIDW-1:0]      mrp_bus_rd_intid;
  logic [MRBUS_USERW-1:0]       mrp_bus_rd_aruser;
  logic                         mrp_bus_rd_avail;
  logic                         mrp_bus_rd_cnsum;
  logic [DESCW-1:0]             mrp_bus_rd_data;
  logic [(DESCW/8)-1:0]         mrp_bus_rd_parity;
  logic [1:0]                   mrp_bus_rd_resp;
  logic [HRBUS_INTIDW-1:0]      mrp_bus_rd_retid;
  logic                         mrp_bus_rd_eop;
  logic                         mrp_cryp_tseq_full;
  logic                         mrp_cryp_tseq_push;
  logic [CRYP_TSEQW-1:0]        mrp_cryp_tseq_din;
  logic                         mrp_addr_tseq_full;
  logic                         mrp_addr_tseq_push;
  logic [ADDR_TSEQW-1:0]        mrp_addr_tseq_din;
  logic                         mrp_buserr_tseq_full;
  logic                         mrp_buserr_tseq_push;
  logic [BUSERR_TSEQW-1:0]      mrp_buserr_tseq_din;
  logic                         mrp_ptrerr_tseq_full;
  logic                         mrp_ptrerr_tseq_push;
  logic [MPTRERR_TSEQW-1:0]     mrp_ptrerr_tseq_din;
  logic                         mrp_abdn_tseq_full;
  logic                         mrp_abdn_tseq_push;
  logic [ABDN_TSEQW-1:0]        mrp_abdn_tseq_din;
  logic                         mrp_wdup_tseq_full;
  logic                         mrp_wdup_tseq_push;
  logic [WDUP_TSEQW-1:0]        mrp_wdup_tseq_din;

  logic                         mwp_bus_rd_req;
  logic                         mwp_bus_rd_ack;
  logic [63:0]                  mwp_bus_rd_addr;
  logic [12:0]                  mwp_bus_rd_size;
  logic [MRBUS_INTIDW-1:0]      mwp_bus_rd_intid;
  logic [MRBUS_USERW-1:0]       mwp_bus_rd_aruser;
  logic                         mwp_bus_rd_avail;
  logic                         mwp_bus_rd_cnsum;
  logic [DESCW-1:0]             mwp_bus_rd_data;
  logic [(DESCW/8)-1:0]         mwp_bus_rd_parity;
  logic [1:0]                   mwp_bus_rd_resp;
  logic [HRBUS_INTIDW-1:0]      mwp_bus_rd_retid;
  logic                         mwp_bus_rd_eop;
  logic                         mwp_cryp_tseq_full;
  logic                         mwp_cryp_tseq_push;
  logic [CRYP_TSEQW-1:0]        mwp_cryp_tseq_din;
  logic                         mwp_addr_tseq_full;
  logic                         mwp_addr_tseq_push;
  logic [ADDR_TSEQW-1:0]        mwp_addr_tseq_din;
  logic                         mwp_buserr_tseq_full;
  logic                         mwp_buserr_tseq_push;
  logic [BUSERR_TSEQW-1:0]      mwp_buserr_tseq_din;
  logic                         mwp_ptrerr_tseq_full;
  logic                         mwp_ptrerr_tseq_push;
  logic [MPTRERR_TSEQW-1:0]     mwp_ptrerr_tseq_din;
  logic                         mwp_abdn_tseq_full;
  logic                         mwp_abdn_tseq_push;
  logic [ABDN_TSEQW-1:0]        mwp_abdn_tseq_din;
  logic                         mwp_wdup_tseq_full;
  logic                         mwp_wdup_tseq_push;
  logic [WDUP_TSEQW-1:0]        mwp_wdup_tseq_din;


  logic                         h2m_done_tseq_full;
  logic                         h2m_done_tseq_push;
  logic [DONE_TSEQW-1:0]        h2m_done_tseq_din;
  logic                         hrd_buserr_tseq_full;
  logic                         hrd_buserr_tseq_push;
  logic [BUSERR_TSEQW-1:0]      hrd_buserr_tseq_din;
  logic                         h2m_pierr_tseq_full;
  logic                         h2m_pierr_tseq_push;
  logic [PIERR_TSEQW-1:0]       h2m_pierr_tseq_din;
  logic [DMACID_W-1:0]          h2m_rsmecc_tseq_din;
  logic                         h2m_rsmecc_tseq_push;
  logic [DMACID_W-1:0]          h2m_wsmecc_tseq_din;
  logic                         h2m_wsmecc_tseq_push;
  logic                         mwd_buserr_tseq_full;
  logic                         mwd_buserr_tseq_push;
  logic [BUSERR_TSEQW-1:0]      mwd_buserr_tseq_din;
  logic                         hrd_abdn_tseq_full;
  logic                         hrd_abdn_tseq_push;
  logic [ABDN_TSEQW-1:0]        hrd_abdn_tseq_din;
  logic                         h2m_abdn_tseq_full;
  logic                         h2m_abdn_tseq_push;
  logic [ABDN_TSEQW-1:0]        h2m_abdn_tseq_din;
  logic                         mwd_abdn_tseq_full;
  logic                         mwd_abdn_tseq_push;
  logic [ABDN_TSEQW-1:0]        mwd_abdn_tseq_din;


  logic                         m2h_done_tseq_full;
  logic                         m2h_done_tseq_push;
  logic [DONE_TSEQW-1:0]        m2h_done_tseq_din;
  logic                         mrd_buserr_tseq_full;
  logic                         mrd_buserr_tseq_push;
  logic [BUSERR_TSEQW-1:0]      mrd_buserr_tseq_din;
  logic                         m2h_pierr_tseq_full;
  logic                         m2h_pierr_tseq_push;
  logic [PIERR_TSEQW-1:0]       m2h_pierr_tseq_din;
  logic [DMACID_W-1:0]          m2h_rsmecc_tseq_din;
  logic                         m2h_rsmecc_tseq_push;
  logic [DMACID_W-1:0]          m2h_wsmecc_tseq_din;
  logic                         m2h_wsmecc_tseq_push;
  logic [DMACID_W-1:0]          m2h_xsmecc_tseq_din;
  logic                         m2h_xsmecc_tseq_push;
  logic                         hwd_buserr_tseq_full;
  logic                         hwd_buserr_tseq_push;
  logic [BUSERR_TSEQW-1:0]      hwd_buserr_tseq_din;
  logic                         mrd_abdn_tseq_full;
  logic                         mrd_abdn_tseq_push;
  logic [ABDN_TSEQW-1:0]        mrd_abdn_tseq_din;
  logic                         m2h_abdn_tseq_full;
  logic                         m2h_abdn_tseq_push;
  logic [ABDN_TSEQW-1:0]        m2h_abdn_tseq_din;
  logic                         hwd_abdn_tseq_full;
  logic                         hwd_abdn_tseq_push;
  logic [ABDN_TSEQW-1:0]        hwd_abdn_tseq_din;

  logic [DMACID_W-1:0]          mvh_sm0ecc_tseq_din;
  logic                         mvh_sm0ecc_tseq_push;
  logic [DMACID_W-1:0]          mvh_sm1ecc_tseq_din;
  logic                         mvh_sm1ecc_tseq_push;
  logic                         mvh_cmpr_tseq_full;
  logic                         mvh_cmpr_tseq_push;
  logic [CMPR_TSEQW-1:0]        mvh_cmpr_tseq_din;
  logic                         mvh_abdn_tseq_full;
  logic                         mvh_abdn_tseq_push;
  logic [ABDN_TSEQW-1:0]        mvh_abdn_tseq_din;

  logic [DESC_FSRC_NUM-1:0]     csr_rpt_nvmwrx_valid;
  logic [DESC_FSRC_NUM-1:0]     csr_rpt_nvmwrx_more;
  logic [ERR_RPT2_IFOW-1:0]     csr_rpt_nvmwrx_status[DESC_FSRC_NUM-1:0];
  logic [DESC_FCH_IDW-1:0]      csr_rpt_nvmwrx_dmacid[DESC_FSRC_NUM-1:0];
  logic [DESC_FSRC_NUM-1:0]     csr_rpt_nvmwrx_ready;
  logic [DESC_FSRC_NUM-1:0]     csr_rpt_nvmwrx_clear;
  logic [DESC_FSRC_NUM-1:0]     csr_rpt_nvmwrx_busy;
  logic [DESC_FSRC_NUM-1:0]     csr_rpt_nvmrdx_valid;
  logic [DESC_FSRC_NUM-1:0]     csr_rpt_nvmrdx_more;
  logic [ERR_RPT2_IFOW-1:0]     csr_rpt_nvmrdx_status[DESC_FSRC_NUM-1:0];
  logic [DESC_FCH_IDW-1:0]      csr_rpt_nvmrdx_dmacid[DESC_FSRC_NUM-1:0];
  logic [DESC_FSRC_NUM-1:0]     csr_rpt_nvmrdx_ready;
  logic [DESC_FSRC_NUM-1:0]     csr_rpt_nvmrdx_clear;
  logic [DESC_FSRC_NUM-1:0]     csr_rpt_nvmrdx_busy;

  logic                         m2h_pichk_cfg_req;
  logic                         m2h_pichk_cfg_ack;
  logic                         h2m_pichk_arb_req;
  logic                         h2m_pichk_arb_ack;
  logic                         h2m_pichk_cfg_req;
  logic                         h2m_pichk_cfg_ack;
  logic [PICHK_CFGW-1:0]        h2m_pichk_cfg_data;
  logic                         h2m_pichk_drv_vld;
  logic                         h2m_pichk_drv_rdy;
  logic                         h2m_pichk_drv_ismt;
  logic [DATAW-1:0]             h2m_pichk_drv_data;
  logic                         h2m_pichk_load_vld;
  logic                         h2m_pichk_load_rdy;
  logic                         h2m_pichk_load_ismt;
  logic [DATAW-1:0]             h2m_pichk_load_data;
  logic                         h2m_pichk_stat_vld;
  logic                         h2m_pichk_stat_rdy;
  logic [4:0]                   h2m_pichk_stat_data;

  logic                         copy_wbuf_tseq_full;
  logic                         copy_wbuf_tseq_push;
  logic                         copy_wbuf_tseq_cnfm;
  logic                         cmpr_hbuf_tseq_full;
  logic                         cmpr_hbuf_tseq_push;
  logic                         cmpr_hbuf_tseq_cnfm;
  logic                         cmpr_mbuf_tseq_full;
  logic                         cmpr_mbuf_tseq_push;
  logic                         cmpr_mbuf_tseq_cnfm;
  logic [WBUF_TSEQW-1:0]        m2h_expt_wbuf_tseq_din;
  logic [15:0]                  m2h_expt_wbuf_tseq_lbaidx;
  logic [12:0]                  m2h_expt_wbuf_tseq_lbasz;
  logic [WBUF_TSEQW-1:0]        h2m_expt_wbuf_tseq_din;
  logic [15:0]                  h2m_expt_wbuf_tseq_lbaidx;
  logic [12:0]                  h2m_expt_wbuf_tseq_lbasz;

  logic                         copy_wbuf_pop_arb_req;
  logic                         copy_wbuf_pop_arb_ack;
  logic [WBUF_SEG_NUMW-1:0]     copy_wbuf_pop_seg;
  logic                         copy_wbuf_pop_en;
  logic                         copy_wbuf_pop_dvld;
  logic                         copy_wbuf_pop_ord_sel;
  logic                         copy_wbuf_seg_rls_en;
  logic [WBUF_SEG_NUMW-1:0]     copy_wbuf_seg_rls_idx;
  logic                         cmpr_hbuf_pop_arb_req;
  logic                         cmpr_hbuf_pop_arb_ack;
  logic [WBUF_SEG_NUMW-1:0]     cmpr_hbuf_pop_seg;
  logic                         cmpr_hbuf_pop_en;
  logic                         cmpr_hbuf_pop_dvld;
  logic                         cmpr_hbuf_pop_ord_sel;
  logic                         cmpr_hbuf_seg_rls_en;
  logic [WBUF_SEG_NUMW-1:0]     cmpr_hbuf_seg_rls_idx;
  logic                         cmpr_mbuf_pop_arb_req;
  logic                         cmpr_mbuf_pop_arb_ack;
  logic [WBUF_SEG_NUMW-1:0]     cmpr_mbuf_pop_seg;
  logic                         cmpr_mbuf_pop_en;
  logic                         cmpr_mbuf_pop_dvld;
  logic                         cmpr_mbuf_pop_ord_sel;
  logic                         cmpr_mbuf_seg_rls_en;
  logic [WBUF_SEG_NUMW-1:0]     cmpr_mbuf_seg_rls_idx;
  logic [DATAW-1:0]             m2h_expt_wbuf_pop_data;
  logic [DATAW/8-1:0]           m2h_expt_wbuf_pop_parity;
  logic [1:0]                   m2h_expt_wbuf_pop_eccsts;
  logic                         m2h_expt_wbuf_pop_ord_empty;
  logic [DATAW-1:0]             h2m_expt_wbuf_pop_data;
  logic [DATAW/8-1:0]           h2m_expt_wbuf_pop_parity;
  logic [1:0]                   h2m_expt_wbuf_pop_eccsts;
  logic                         h2m_expt_wbuf_pop_ord_empty;

  logic [8:0]                   h2m_rbuf_sram_waddr;
  logic                         h2m_rbuf_sram_we;
  logic [DATA_EW-1:0]           h2m_rbuf_sram_wdata;
  logic [8:0]                   h2m_rbuf_sram_raddr;
  logic                         h2m_rbuf_sram_re;
  logic [DATA_EW-1:0]           h2m_rbuf_sram_rdata;
  logic [SRAM_ECCW-1:0]         h2m_rbuf_sram_ecc_par_in;
  logic [1:0]                   h2m_rbuf_sram_ecc_bypass;
  logic [1:0]                   h2m_rbuf_sram_ecc_error;
  logic [7:0]                   h2m_wbuf_sram_waddr;
  logic                         h2m_wbuf_sram_we;
  logic [DATA_EW-1:0]           h2m_wbuf_sram_wdata;
  logic [7:0]                   h2m_wbuf_sram_raddr;
  logic                         h2m_wbuf_sram_re;
  logic [DATA_EW-1:0]           h2m_wbuf_sram_rdata;
  logic [SRAM_ECCW-1:0]         h2m_wbuf_sram_ecc_par_in;
  logic [1:0]                   h2m_wbuf_sram_ecc_bypass;
  logic [1:0]                   h2m_wbuf_sram_ecc_error;
  logic [8:0]                   m2h_rbuf_sram_waddr;
  logic                         m2h_rbuf_sram_we;
  logic [DATA_EW-1:0]           m2h_rbuf_sram_wdata;
  logic [8:0]                   m2h_rbuf_sram_raddr;
  logic                         m2h_rbuf_sram_re;
  logic [DATA_EW-1:0]           m2h_rbuf_sram_rdata;
  logic [SRAM_ECCW-1:0]         m2h_rbuf_sram_ecc_par_in;
  logic [1:0]                   m2h_rbuf_sram_ecc_bypass;
  logic [1:0]                   m2h_rbuf_sram_ecc_error;
  logic [7:0]                   m2h_wbuf_sram_waddr;
  logic                         m2h_wbuf_sram_we;
  logic [DATA_EW-1:0]           m2h_wbuf_sram_wdata;
  logic [7:0]                   m2h_wbuf_sram_raddr;
  logic                         m2h_wbuf_sram_re;
  logic [DATA_EW-1:0]           m2h_wbuf_sram_rdata;
  logic [SRAM_ECCW-1:0]         m2h_wbuf_sram_ecc_par_in;
  logic [1:0]                   m2h_wbuf_sram_ecc_bypass;
  logic [1:0]                   m2h_wbuf_sram_ecc_error;
  logic                         m2h_dixmt_sram_we;
  logic [5:0]                   m2h_dixmt_sram_waddr;
  logic [DATA_EW-1:0]           m2h_dixmt_sram_wdata;
  logic                         m2h_dixmt_sram_re;
  logic [5:0]                   m2h_dixmt_sram_raddr;
  logic [DATA_EW-1:0]           m2h_dixmt_sram_rdata;
  logic [SRAM_ECCW-1:0]         m2h_dixmt_sram_ecc_par_in;
  logic [1:0]                   m2h_dixmt_sram_ecc_bypass;
  logic [1:0]                   m2h_dixmt_sram_ecc_error;

  logic                         hrp_dptr_sram_we;
  logic [HOST_DPTR_SRAM_AW-1:0] hrp_dptr_sram_waddr;
  logic [(DATAW/8)-1:0]         hrp_dptr_sram_wbe;
  logic [DATAW-1:0]             hrp_dptr_sram_wdata;
  logic                         hrp_dptr_sram_re;
  logic [HOST_DPTR_SRAM_AW-1:0] hrp_dptr_sram_raddr;
  logic [DATAW-1:0]             hrp_dptr_sram_rdata;
  logic [SRAM_ECCW-1:0]         hrp_dptr_sram_ecc_par_in;
  logic [1:0]                   hrp_dptr_sram_ecc_bypass;
  logic [1:0]                   hrp_dptr_sram_ecc_error;
  logic                         hrp_mptr_sram_we;
  logic [HOST_MPTR_SRAM_AW-1:0] hrp_mptr_sram_waddr;
  logic [(DATAW/8)-1:0]         hrp_mptr_sram_wbe;
  logic [DATAW-1:0]             hrp_mptr_sram_wdata;
  logic                         hrp_mptr_sram_re;
  logic [HOST_MPTR_SRAM_AW-1:0] hrp_mptr_sram_raddr;
  logic [DATAW-1:0]             hrp_mptr_sram_rdata;
  logic [SRAM_ECCW-1:0]         hrp_mptr_sram_ecc_par_in;
  logic [1:0]                   hrp_mptr_sram_ecc_bypass;
  logic [1:0]                   hrp_mptr_sram_ecc_error;
  logic                         hwp_dptr_sram_we;
  logic [HOST_DPTR_SRAM_AW-1:0] hwp_dptr_sram_waddr;
  logic [(DATAW/8)-1:0]         hwp_dptr_sram_wbe;
  logic [DATAW-1:0]             hwp_dptr_sram_wdata;
  logic                         hwp_dptr_sram_re;
  logic [HOST_DPTR_SRAM_AW-1:0] hwp_dptr_sram_raddr;
  logic [DATAW-1:0]             hwp_dptr_sram_rdata;
  logic [SRAM_ECCW-1:0]         hwp_dptr_sram_ecc_par_in;
  logic [1:0]                   hwp_dptr_sram_ecc_bypass;
  logic [1:0]                   hwp_dptr_sram_ecc_error;
  logic                         hwp_mptr_sram_we;
  logic [HOST_MPTR_SRAM_AW-1:0] hwp_mptr_sram_waddr;
  logic [(DATAW/8)-1:0]         hwp_mptr_sram_wbe;
  logic [DATAW-1:0]             hwp_mptr_sram_wdata;
  logic                         hwp_mptr_sram_re;
  logic [HOST_MPTR_SRAM_AW-1:0] hwp_mptr_sram_raddr;
  logic [DATAW-1:0]             hwp_mptr_sram_rdata;
  logic [SRAM_ECCW-1:0]         hwp_mptr_sram_ecc_par_in;
  logic [1:0]                   hwp_mptr_sram_ecc_bypass;
  logic [1:0]                   hwp_mptr_sram_ecc_error;


  assign csr_nvmwr_perfer          = 2'b00;
  assign csr_vld_chk_strict        = 1'b1;
  assign csr_descr_retn_en         = 1'b1;
  assign h2m_rbuf_sram_ecc_par_in  = {SRAM_ECCW{1'b0}};
  assign h2m_rbuf_sram_ecc_bypass  = 2'b0;
  assign h2m_wbuf_sram_ecc_par_in  = {SRAM_ECCW{1'b0}};
  assign h2m_wbuf_sram_ecc_bypass  = 2'b0;
  assign m2h_rbuf_sram_ecc_par_in  = {SRAM_ECCW{1'b0}};
  assign m2h_rbuf_sram_ecc_bypass  = 2'b0;
  assign m2h_wbuf_sram_ecc_par_in  = {SRAM_ECCW{1'b0}};
  assign m2h_wbuf_sram_ecc_bypass  = 2'b0;
  assign m2h_dixmt_sram_ecc_par_in = {SRAM_ECCW{1'b0}};
  assign m2h_dixmt_sram_ecc_bypass = 2'b0;
  assign hrp_dptr_sram_ecc_par_in  = {SRAM_ECCW{1'b0}};
  assign hrp_dptr_sram_ecc_bypass  = 2'b0;
  assign hrp_mptr_sram_ecc_par_in  = {SRAM_ECCW{1'b0}};
  assign hrp_mptr_sram_ecc_bypass  = 2'b0;
  assign hwp_dptr_sram_ecc_par_in  = {SRAM_ECCW{1'b0}};
  assign hwp_dptr_sram_ecc_bypass  = 2'b0;
  assign hwp_mptr_sram_ecc_par_in  = {SRAM_ECCW{1'b0}};
  assign hwp_mptr_sram_ecc_bypass  = 2'b0;

  `ifndef D_NVMC_DMA_VZ_FAKE_PROC
  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      h2m_pichk_cfg_ack <= 1'b0;
    else
      h2m_pichk_cfg_ack <= h2m_pichk_cfg_req &~h2m_pichk_cfg_ack;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      m2h_pichk_cfg_ack <= 1'b0;
    else
      m2h_pichk_cfg_ack <= m2h_pichk_cfg_req &~m2h_pichk_cfg_ack;
  end
  `endif


  assign csr_nvmwrx_fch_enab  [0] = csr_nvmwr0_fch_enab;
  assign csr_nvmwr0_clr_enab      = csr_nvmwrx_clr_enab[0];
  assign csr_nvmwr0_slpng         = csr_nvmwrx_slpng[0];
  assign csr_nvmwrx_wkup      [0] = csr_nvmwr0_wkup;
  assign csr_nvmwrx_addr_updt [0] = csr_nvmwr0_addr_updt;
  assign csr_nvmwrx_baseaddr  [0] = csr_nvmwr0_baseaddr;
  assign csr_nvmrdx_fch_enab  [0] = csr_nvmrd0_fch_enab;
  assign csr_nvmrd0_clr_enab      = csr_nvmrdx_clr_enab[0];
  assign csr_nvmrd0_slpng         = csr_nvmrdx_slpng[0];
  assign csr_nvmrdx_wkup      [0] = csr_nvmrd0_wkup;
  assign csr_nvmrdx_addr_updt [0] = csr_nvmrd0_addr_updt;
  assign csr_nvmrdx_baseaddr  [0] = csr_nvmrd0_baseaddr;
  assign csr_rpt_nvmwr0_valid     = csr_rpt_nvmwrx_valid[0];
  assign csr_rpt_nvmwr0_more      = csr_rpt_nvmwrx_more[0];
  assign csr_rpt_nvmwr0_status    = csr_rpt_nvmwrx_status[0];
  assign csr_rpt_nvmwr0_dmacid    = {1'b0,csr_rpt_nvmwrx_dmacid[0]};
  assign csr_rpt_nvmwrx_ready [0] = csr_rpt_nvmwr0_ready;
  assign csr_rpt_nvmwrx_clear [0] = csr_rpt_nvmwr0_clear;
  assign csr_rpt_nvmwr0_busy      = csr_rpt_nvmwrx_busy[0];
  assign csr_rpt_nvmrd0_valid     = csr_rpt_nvmrdx_valid[0];
  assign csr_rpt_nvmrd0_more      = csr_rpt_nvmrdx_more[0];
  assign csr_rpt_nvmrd0_status    = csr_rpt_nvmrdx_status[0];
  assign csr_rpt_nvmrd0_dmacid    = {1'b0,csr_rpt_nvmrdx_dmacid[0]};
  assign csr_rpt_nvmrdx_ready [0] = csr_rpt_nvmrd0_ready;
  assign csr_rpt_nvmrdx_clear [0] = csr_rpt_nvmrd0_clear;
  assign csr_rpt_nvmrd0_busy      = csr_rpt_nvmrdx_busy[0];
  assign itrp_nvmwr0_err_ocurd    = itrp_nvmwrx_err_ocurd[0];
  assign itrp_nvmrd0_err_ocurd    = itrp_nvmrdx_err_ocurd[0];

  assign csr_nvmwrx_fch_enab  [1] = csr_nvmwr1_fch_enab;
  assign csr_nvmwr1_clr_enab      = csr_nvmwrx_clr_enab[1];
  assign csr_nvmwr1_slpng         = csr_nvmwrx_slpng[1];
  assign csr_nvmwrx_wkup      [1] = csr_nvmwr1_wkup;
  assign csr_nvmwrx_addr_updt [1] = csr_nvmwr1_addr_updt;
  assign csr_nvmwrx_baseaddr  [1] = csr_nvmwr1_baseaddr;
  assign csr_nvmrdx_fch_enab  [1] = csr_nvmrd1_fch_enab;
  assign csr_nvmrd1_clr_enab      = csr_nvmrdx_clr_enab[1];
  assign csr_nvmrd1_slpng         = csr_nvmrdx_slpng[1];
  assign csr_nvmrdx_wkup      [1] = csr_nvmrd1_wkup;
  assign csr_nvmrdx_addr_updt [1] = csr_nvmrd1_addr_updt;
  assign csr_nvmrdx_baseaddr  [1] = csr_nvmrd1_baseaddr;
  assign csr_rpt_nvmwr1_valid     = csr_rpt_nvmwrx_valid[1];
  assign csr_rpt_nvmwr1_more      = csr_rpt_nvmwrx_more[1];
  assign csr_rpt_nvmwr1_status    = csr_rpt_nvmwrx_status[1];
  assign csr_rpt_nvmwr1_dmacid    = {1'b0,csr_rpt_nvmwrx_dmacid[1]};
  assign csr_rpt_nvmwrx_ready [1] = csr_rpt_nvmwr1_ready;
  assign csr_rpt_nvmwrx_clear [1] = csr_rpt_nvmwr1_clear;
  assign csr_rpt_nvmwr1_busy      = csr_rpt_nvmwrx_busy[1];
  assign csr_rpt_nvmrd1_valid     = csr_rpt_nvmrdx_valid[1];
  assign csr_rpt_nvmrd1_more      = csr_rpt_nvmrdx_more[1];
  assign csr_rpt_nvmrd1_status    = csr_rpt_nvmrdx_status[1];
  assign csr_rpt_nvmrd1_dmacid    = {1'b0,csr_rpt_nvmrdx_dmacid[1]};
  assign csr_rpt_nvmrdx_ready [1] = csr_rpt_nvmrd1_ready;
  assign csr_rpt_nvmrdx_clear [1] = csr_rpt_nvmrd1_clear;
  assign csr_rpt_nvmrd1_busy      = csr_rpt_nvmrdx_busy[1];
  assign itrp_nvmwr1_err_ocurd    = itrp_nvmwrx_err_ocurd[1];
  assign itrp_nvmrd1_err_ocurd    = itrp_nvmrdx_err_ocurd[1];

  assign csr_nvmwrx_fch_enab  [2] = csr_nvmwr2_fch_enab;
  assign csr_nvmwr2_clr_enab      = csr_nvmwrx_clr_enab[2];
  assign csr_nvmwr2_slpng         = csr_nvmwrx_slpng[2];
  assign csr_nvmwrx_wkup      [2] = csr_nvmwr2_wkup;
  assign csr_nvmwrx_addr_updt [2] = csr_nvmwr2_addr_updt;
  assign csr_nvmwrx_baseaddr  [2] = csr_nvmwr2_baseaddr;
  assign csr_nvmrdx_fch_enab  [2] = csr_nvmrd2_fch_enab;
  assign csr_nvmrd2_clr_enab      = csr_nvmrdx_clr_enab[2];
  assign csr_nvmrd2_slpng         = csr_nvmrdx_slpng[2];
  assign csr_nvmrdx_wkup      [2] = csr_nvmrd2_wkup;
  assign csr_nvmrdx_addr_updt [2] = csr_nvmrd2_addr_updt;
  assign csr_nvmrdx_baseaddr  [2] = csr_nvmrd2_baseaddr;
  assign csr_rpt_nvmwr2_valid     = csr_rpt_nvmwrx_valid[2];
  assign csr_rpt_nvmwr2_more      = csr_rpt_nvmwrx_more[2];
  assign csr_rpt_nvmwr2_status    = csr_rpt_nvmwrx_status[2];
  assign csr_rpt_nvmwr2_dmacid    = {1'b0,csr_rpt_nvmwrx_dmacid[2]};
  assign csr_rpt_nvmwrx_ready [2] = csr_rpt_nvmwr2_ready;
  assign csr_rpt_nvmwrx_clear [2] = csr_rpt_nvmwr2_clear;
  assign csr_rpt_nvmwr2_busy      = csr_rpt_nvmwrx_busy[2];
  assign csr_rpt_nvmrd2_valid     = csr_rpt_nvmrdx_valid[2];
  assign csr_rpt_nvmrd2_more      = csr_rpt_nvmrdx_more[2];
  assign csr_rpt_nvmrd2_status    = csr_rpt_nvmrdx_status[2];
  assign csr_rpt_nvmrd2_dmacid    = {1'b0,csr_rpt_nvmrdx_dmacid[2]};
  assign csr_rpt_nvmrdx_ready [2] = csr_rpt_nvmrd2_ready;
  assign csr_rpt_nvmrdx_clear [2] = csr_rpt_nvmrd2_clear;
  assign csr_rpt_nvmrd2_busy      = csr_rpt_nvmrdx_busy[2];
  assign itrp_nvmwr2_err_ocurd    = itrp_nvmwrx_err_ocurd[2];
  assign itrp_nvmrd2_err_ocurd    = itrp_nvmrdx_err_ocurd[2];

  assign csr_nvmwrx_fch_enab  [3] = csr_nvmwr3_fch_enab;
  assign csr_nvmwr3_clr_enab      = csr_nvmwrx_clr_enab[3];
  assign csr_nvmwr3_slpng         = csr_nvmwrx_slpng[3];
  assign csr_nvmwrx_wkup      [3] = csr_nvmwr3_wkup;
  assign csr_nvmwrx_addr_updt [3] = csr_nvmwr3_addr_updt;
  assign csr_nvmwrx_baseaddr  [3] = csr_nvmwr3_baseaddr;
  assign csr_nvmrdx_fch_enab  [3] = csr_nvmrd3_fch_enab;
  assign csr_nvmrd3_clr_enab      = csr_nvmrdx_clr_enab[3];
  assign csr_nvmrd3_slpng         = csr_nvmrdx_slpng[3];
  assign csr_nvmrdx_wkup      [3] = csr_nvmrd3_wkup;
  assign csr_nvmrdx_addr_updt [3] = csr_nvmrd3_addr_updt;
  assign csr_nvmrdx_baseaddr  [3] = csr_nvmrd3_baseaddr;
  assign csr_rpt_nvmwr3_valid     = csr_rpt_nvmwrx_valid[3];
  assign csr_rpt_nvmwr3_more      = csr_rpt_nvmwrx_more[3];
  assign csr_rpt_nvmwr3_status    = csr_rpt_nvmwrx_status[3];
  assign csr_rpt_nvmwr3_dmacid    = {1'b0,csr_rpt_nvmwrx_dmacid[3]};
  assign csr_rpt_nvmwrx_ready [3] = csr_rpt_nvmwr3_ready;
  assign csr_rpt_nvmwrx_clear [3] = csr_rpt_nvmwr3_clear;
  assign csr_rpt_nvmwr3_busy      = csr_rpt_nvmwrx_busy[3];
  assign csr_rpt_nvmrd3_valid     = csr_rpt_nvmrdx_valid[3];
  assign csr_rpt_nvmrd3_more      = csr_rpt_nvmrdx_more[3];
  assign csr_rpt_nvmrd3_status    = csr_rpt_nvmrdx_status[3];
  assign csr_rpt_nvmrd3_dmacid    = {1'b0,csr_rpt_nvmrdx_dmacid[3]};
  assign csr_rpt_nvmrdx_ready [3] = csr_rpt_nvmrd3_ready;
  assign csr_rpt_nvmrdx_clear [3] = csr_rpt_nvmrd3_clear;
  assign csr_rpt_nvmrd3_busy      = csr_rpt_nvmrdx_busy[3];
  assign itrp_nvmwr3_err_ocurd    = itrp_nvmwrx_err_ocurd[3];
  assign itrp_nvmrd3_err_ocurd    = itrp_nvmrdx_err_ocurd[3];

  assign csr_nvmwrx_fch_enab  [4] = csr_nvmwr4_fch_enab;
  assign csr_nvmwr4_clr_enab      = csr_nvmwrx_clr_enab[4];
  assign csr_nvmwr4_slpng         = csr_nvmwrx_slpng[4];
  assign csr_nvmwrx_wkup      [4] = csr_nvmwr4_wkup;
  assign csr_nvmwrx_addr_updt [4] = csr_nvmwr4_addr_updt;
  assign csr_nvmwrx_baseaddr  [4] = csr_nvmwr4_baseaddr;
  assign csr_nvmrdx_fch_enab  [4] = csr_nvmrd4_fch_enab;
  assign csr_nvmrd4_clr_enab      = csr_nvmrdx_clr_enab[4];
  assign csr_nvmrd4_slpng         = csr_nvmrdx_slpng[4];
  assign csr_nvmrdx_wkup      [4] = csr_nvmrd4_wkup;
  assign csr_nvmrdx_addr_updt [4] = csr_nvmrd4_addr_updt;
  assign csr_nvmrdx_baseaddr  [4] = csr_nvmrd4_baseaddr;
  assign csr_rpt_nvmwr4_valid     = csr_rpt_nvmwrx_valid[4];
  assign csr_rpt_nvmwr4_more      = csr_rpt_nvmwrx_more[4];
  assign csr_rpt_nvmwr4_status    = csr_rpt_nvmwrx_status[4];
  assign csr_rpt_nvmwr4_dmacid    = {1'b0,csr_rpt_nvmwrx_dmacid[4]};
  assign csr_rpt_nvmwrx_ready [4] = csr_rpt_nvmwr4_ready;
  assign csr_rpt_nvmwrx_clear [4] = csr_rpt_nvmwr4_clear;
  assign csr_rpt_nvmwr4_busy      = csr_rpt_nvmwrx_busy[4];
  assign csr_rpt_nvmrd4_valid     = csr_rpt_nvmrdx_valid[4];
  assign csr_rpt_nvmrd4_more      = csr_rpt_nvmrdx_more[4];
  assign csr_rpt_nvmrd4_status    = csr_rpt_nvmrdx_status[4];
  assign csr_rpt_nvmrd4_dmacid    = {1'b0,csr_rpt_nvmrdx_dmacid[4]};
  assign csr_rpt_nvmrdx_ready [4] = csr_rpt_nvmrd4_ready;
  assign csr_rpt_nvmrdx_clear [4] = csr_rpt_nvmrd4_clear;
  assign csr_rpt_nvmrd4_busy      = csr_rpt_nvmrdx_busy[4];
  assign itrp_nvmwr4_err_ocurd    = itrp_nvmwrx_err_ocurd[4];
  assign itrp_nvmrd4_err_ocurd    = itrp_nvmrdx_err_ocurd[4];

  assign csr_nvmwrx_fch_enab  [5] = csr_nvmwr5_fch_enab;
  assign csr_nvmwr5_clr_enab      = csr_nvmwrx_clr_enab[5];
  assign csr_nvmwr5_slpng         = csr_nvmwrx_slpng[5];
  assign csr_nvmwrx_wkup      [5] = csr_nvmwr5_wkup;
  assign csr_nvmwrx_addr_updt [5] = csr_nvmwr5_addr_updt;
  assign csr_nvmwrx_baseaddr  [5] = csr_nvmwr5_baseaddr;
  assign csr_nvmrdx_fch_enab  [5] = csr_nvmrd5_fch_enab;
  assign csr_nvmrd5_clr_enab      = csr_nvmrdx_clr_enab[5];
  assign csr_nvmrd5_slpng         = csr_nvmrdx_slpng[5];
  assign csr_nvmrdx_wkup      [5] = csr_nvmrd5_wkup;
  assign csr_nvmrdx_addr_updt [5] = csr_nvmrd5_addr_updt;
  assign csr_nvmrdx_baseaddr  [5] = csr_nvmrd5_baseaddr;
  assign csr_rpt_nvmwr5_valid     = csr_rpt_nvmwrx_valid[5];
  assign csr_rpt_nvmwr5_more      = csr_rpt_nvmwrx_more[5];
  assign csr_rpt_nvmwr5_status    = csr_rpt_nvmwrx_status[5];
  assign csr_rpt_nvmwr5_dmacid    = {1'b0,csr_rpt_nvmwrx_dmacid[5]};
  assign csr_rpt_nvmwrx_ready [5] = csr_rpt_nvmwr5_ready;
  assign csr_rpt_nvmwrx_clear [5] = csr_rpt_nvmwr5_clear;
  assign csr_rpt_nvmwr5_busy      = csr_rpt_nvmwrx_busy[5];
  assign csr_rpt_nvmrd5_valid     = csr_rpt_nvmrdx_valid[5];
  assign csr_rpt_nvmrd5_more      = csr_rpt_nvmrdx_more[5];
  assign csr_rpt_nvmrd5_status    = csr_rpt_nvmrdx_status[5];
  assign csr_rpt_nvmrd5_dmacid    = {1'b0,csr_rpt_nvmrdx_dmacid[5]};
  assign csr_rpt_nvmrdx_ready [5] = csr_rpt_nvmrd5_ready;
  assign csr_rpt_nvmrdx_clear [5] = csr_rpt_nvmrd5_clear;
  assign csr_rpt_nvmrd5_busy      = csr_rpt_nvmrdx_busy[5];
  assign itrp_nvmwr5_err_ocurd    = itrp_nvmwrx_err_ocurd[5];
  assign itrp_nvmrd5_err_ocurd    = itrp_nvmrdx_err_ocurd[5];

  assign csr_nvmwrx_fch_enab  [6] = csr_nvmwr6_fch_enab;
  assign csr_nvmwr6_clr_enab      = csr_nvmwrx_clr_enab[6];
  assign csr_nvmwr6_slpng         = csr_nvmwrx_slpng[6];
  assign csr_nvmwrx_wkup      [6] = csr_nvmwr6_wkup;
  assign csr_nvmwrx_addr_updt [6] = csr_nvmwr6_addr_updt;
  assign csr_nvmwrx_baseaddr  [6] = csr_nvmwr6_baseaddr;
  assign csr_nvmrdx_fch_enab  [6] = csr_nvmrd6_fch_enab;
  assign csr_nvmrd6_clr_enab      = csr_nvmrdx_clr_enab[6];
  assign csr_nvmrd6_slpng         = csr_nvmrdx_slpng[6];
  assign csr_nvmrdx_wkup      [6] = csr_nvmrd6_wkup;
  assign csr_nvmrdx_addr_updt [6] = csr_nvmrd6_addr_updt;
  assign csr_nvmrdx_baseaddr  [6] = csr_nvmrd6_baseaddr;
  assign csr_rpt_nvmwr6_valid     = csr_rpt_nvmwrx_valid[6];
  assign csr_rpt_nvmwr6_more      = csr_rpt_nvmwrx_more[6];
  assign csr_rpt_nvmwr6_status    = csr_rpt_nvmwrx_status[6];
  assign csr_rpt_nvmwr6_dmacid    = {1'b0,csr_rpt_nvmwrx_dmacid[6]};
  assign csr_rpt_nvmwrx_ready [6] = csr_rpt_nvmwr6_ready;
  assign csr_rpt_nvmwrx_clear [6] = csr_rpt_nvmwr6_clear;
  assign csr_rpt_nvmwr6_busy      = csr_rpt_nvmwrx_busy[6];
  assign csr_rpt_nvmrd6_valid     = csr_rpt_nvmrdx_valid[6];
  assign csr_rpt_nvmrd6_more      = csr_rpt_nvmrdx_more[6];
  assign csr_rpt_nvmrd6_status    = csr_rpt_nvmrdx_status[6];
  assign csr_rpt_nvmrd6_dmacid    = {1'b0,csr_rpt_nvmrdx_dmacid[6]};
  assign csr_rpt_nvmrdx_ready [6] = csr_rpt_nvmrd6_ready;
  assign csr_rpt_nvmrdx_clear [6] = csr_rpt_nvmrd6_clear;
  assign csr_rpt_nvmrd6_busy      = csr_rpt_nvmrdx_busy[6];
  assign itrp_nvmwr6_err_ocurd    = itrp_nvmwrx_err_ocurd[6];
  assign itrp_nvmrd6_err_ocurd    = itrp_nvmrdx_err_ocurd[6];

  assign csr_nvmwrx_fch_enab  [7] = csr_nvmwr7_fch_enab;
  assign csr_nvmwr7_clr_enab      = csr_nvmwrx_clr_enab[7];
  assign csr_nvmwr7_slpng         = csr_nvmwrx_slpng[7];
  assign csr_nvmwrx_wkup      [7] = csr_nvmwr7_wkup;
  assign csr_nvmwrx_addr_updt [7] = csr_nvmwr7_addr_updt;
  assign csr_nvmwrx_baseaddr  [7] = csr_nvmwr7_baseaddr;
  assign csr_nvmrdx_fch_enab  [7] = csr_nvmrd7_fch_enab;
  assign csr_nvmrd7_clr_enab      = csr_nvmrdx_clr_enab[7];
  assign csr_nvmrd7_slpng         = csr_nvmrdx_slpng[7];
  assign csr_nvmrdx_wkup      [7] = csr_nvmrd7_wkup;
  assign csr_nvmrdx_addr_updt [7] = csr_nvmrd7_addr_updt;
  assign csr_nvmrdx_baseaddr  [7] = csr_nvmrd7_baseaddr;
  assign csr_rpt_nvmwr7_valid     = csr_rpt_nvmwrx_valid[7];
  assign csr_rpt_nvmwr7_more      = csr_rpt_nvmwrx_more[7];
  assign csr_rpt_nvmwr7_status    = csr_rpt_nvmwrx_status[7];
  assign csr_rpt_nvmwr7_dmacid    = {1'b0,csr_rpt_nvmwrx_dmacid[7]};
  assign csr_rpt_nvmwrx_ready [7] = csr_rpt_nvmwr7_ready;
  assign csr_rpt_nvmwrx_clear [7] = csr_rpt_nvmwr7_clear;
  assign csr_rpt_nvmwr7_busy      = csr_rpt_nvmwrx_busy[7];
  assign csr_rpt_nvmrd7_valid     = csr_rpt_nvmrdx_valid[7];
  assign csr_rpt_nvmrd7_more      = csr_rpt_nvmrdx_more[7];
  assign csr_rpt_nvmrd7_status    = csr_rpt_nvmrdx_status[7];
  assign csr_rpt_nvmrd7_dmacid    = {1'b0,csr_rpt_nvmrdx_dmacid[7]};
  assign csr_rpt_nvmrdx_ready [7] = csr_rpt_nvmrd7_ready;
  assign csr_rpt_nvmrdx_clear [7] = csr_rpt_nvmrd7_clear;
  assign csr_rpt_nvmrd7_busy      = csr_rpt_nvmrdx_busy[7];
  assign itrp_nvmwr7_err_ocurd    = itrp_nvmwrx_err_ocurd[7];
  assign itrp_nvmrd7_err_ocurd    = itrp_nvmrdx_err_ocurd[7];

  assign itrp_nvmwrx_err_ocurd    = csr_rpt_nvmwrx_valid;
  assign itrp_nvmrdx_err_ocurd    = csr_rpt_nvmrdx_valid;

  assign ctrlx_scfg_mps_va = {
    csr_ctrl127_prop_mps,
    csr_ctrl126_prop_mps,
    csr_ctrl125_prop_mps,
    csr_ctrl124_prop_mps,
    csr_ctrl123_prop_mps,
    csr_ctrl122_prop_mps,
    csr_ctrl121_prop_mps,
    csr_ctrl120_prop_mps,
    csr_ctrl119_prop_mps,
    csr_ctrl118_prop_mps,
    csr_ctrl117_prop_mps,
    csr_ctrl116_prop_mps,
    csr_ctrl115_prop_mps,
    csr_ctrl114_prop_mps,
    csr_ctrl113_prop_mps,
    csr_ctrl112_prop_mps,
    csr_ctrl111_prop_mps,
    csr_ctrl110_prop_mps,
    csr_ctrl109_prop_mps,
    csr_ctrl108_prop_mps,
    csr_ctrl107_prop_mps,
    csr_ctrl106_prop_mps,
    csr_ctrl105_prop_mps,
    csr_ctrl104_prop_mps,
    csr_ctrl103_prop_mps,
    csr_ctrl102_prop_mps,
    csr_ctrl101_prop_mps,
    csr_ctrl100_prop_mps,
    csr_ctrl99_prop_mps,
    csr_ctrl98_prop_mps,
    csr_ctrl97_prop_mps,
    csr_ctrl96_prop_mps,
    csr_ctrl95_prop_mps,
    csr_ctrl94_prop_mps,
    csr_ctrl93_prop_mps,
    csr_ctrl92_prop_mps,
    csr_ctrl91_prop_mps,
    csr_ctrl90_prop_mps,
    csr_ctrl89_prop_mps,
    csr_ctrl88_prop_mps,
    csr_ctrl87_prop_mps,
    csr_ctrl86_prop_mps,
    csr_ctrl85_prop_mps,
    csr_ctrl84_prop_mps,
    csr_ctrl83_prop_mps,
    csr_ctrl82_prop_mps,
    csr_ctrl81_prop_mps,
    csr_ctrl80_prop_mps,
    csr_ctrl79_prop_mps,
    csr_ctrl78_prop_mps,
    csr_ctrl77_prop_mps,
    csr_ctrl76_prop_mps,
    csr_ctrl75_prop_mps,
    csr_ctrl74_prop_mps,
    csr_ctrl73_prop_mps,
    csr_ctrl72_prop_mps,
    csr_ctrl71_prop_mps,
    csr_ctrl70_prop_mps,
    csr_ctrl69_prop_mps,
    csr_ctrl68_prop_mps,
    csr_ctrl67_prop_mps,
    csr_ctrl66_prop_mps,
    csr_ctrl65_prop_mps,
    csr_ctrl64_prop_mps,
    csr_ctrl63_prop_mps,
    csr_ctrl62_prop_mps,
    csr_ctrl61_prop_mps,
    csr_ctrl60_prop_mps,
    csr_ctrl59_prop_mps,
    csr_ctrl58_prop_mps,
    csr_ctrl57_prop_mps,
    csr_ctrl56_prop_mps,
    csr_ctrl55_prop_mps,
    csr_ctrl54_prop_mps,
    csr_ctrl53_prop_mps,
    csr_ctrl52_prop_mps,
    csr_ctrl51_prop_mps,
    csr_ctrl50_prop_mps,
    csr_ctrl49_prop_mps,
    csr_ctrl48_prop_mps,
    csr_ctrl47_prop_mps,
    csr_ctrl46_prop_mps,
    csr_ctrl45_prop_mps,
    csr_ctrl44_prop_mps,
    csr_ctrl43_prop_mps,
    csr_ctrl42_prop_mps,
    csr_ctrl41_prop_mps,
    csr_ctrl40_prop_mps,
    csr_ctrl39_prop_mps,
    csr_ctrl38_prop_mps,
    csr_ctrl37_prop_mps,
    csr_ctrl36_prop_mps,
    csr_ctrl35_prop_mps,
    csr_ctrl34_prop_mps,
    csr_ctrl33_prop_mps,
    csr_ctrl32_prop_mps,
    csr_ctrl31_prop_mps,
    csr_ctrl30_prop_mps,
    csr_ctrl29_prop_mps,
    csr_ctrl28_prop_mps,
    csr_ctrl27_prop_mps,
    csr_ctrl26_prop_mps,
    csr_ctrl25_prop_mps,
    csr_ctrl24_prop_mps,
    csr_ctrl23_prop_mps,
    csr_ctrl22_prop_mps,
    csr_ctrl21_prop_mps,
    csr_ctrl20_prop_mps,
    csr_ctrl19_prop_mps,
    csr_ctrl18_prop_mps,
    csr_ctrl17_prop_mps,
    csr_ctrl16_prop_mps,
    csr_ctrl15_prop_mps,
    csr_ctrl14_prop_mps,
    csr_ctrl13_prop_mps,
    csr_ctrl12_prop_mps,
    csr_ctrl11_prop_mps,
    csr_ctrl10_prop_mps,
    csr_ctrl9_prop_mps,
    csr_ctrl8_prop_mps,
    csr_ctrl7_prop_mps,
    csr_ctrl6_prop_mps,
    csr_ctrl5_prop_mps,
    csr_ctrl4_prop_mps,
    csr_ctrl3_prop_mps,
    csr_ctrl2_prop_mps,
    csr_ctrl1_prop_mps,
    csr_ctrl0_prop_mps
  };
  assign ctrlx_scfg_sgls8b_va = {
    {csr_ctrl127_idntf_sgls[21:16],csr_ctrl127_idntf_sgls[1:0]},
    {csr_ctrl126_idntf_sgls[21:16],csr_ctrl126_idntf_sgls[1:0]},
    {csr_ctrl125_idntf_sgls[21:16],csr_ctrl125_idntf_sgls[1:0]},
    {csr_ctrl124_idntf_sgls[21:16],csr_ctrl124_idntf_sgls[1:0]},
    {csr_ctrl123_idntf_sgls[21:16],csr_ctrl123_idntf_sgls[1:0]},
    {csr_ctrl122_idntf_sgls[21:16],csr_ctrl122_idntf_sgls[1:0]},
    {csr_ctrl121_idntf_sgls[21:16],csr_ctrl121_idntf_sgls[1:0]},
    {csr_ctrl120_idntf_sgls[21:16],csr_ctrl120_idntf_sgls[1:0]},
    {csr_ctrl119_idntf_sgls[21:16],csr_ctrl119_idntf_sgls[1:0]},
    {csr_ctrl118_idntf_sgls[21:16],csr_ctrl118_idntf_sgls[1:0]},
    {csr_ctrl117_idntf_sgls[21:16],csr_ctrl117_idntf_sgls[1:0]},
    {csr_ctrl116_idntf_sgls[21:16],csr_ctrl116_idntf_sgls[1:0]},
    {csr_ctrl115_idntf_sgls[21:16],csr_ctrl115_idntf_sgls[1:0]},
    {csr_ctrl114_idntf_sgls[21:16],csr_ctrl114_idntf_sgls[1:0]},
    {csr_ctrl113_idntf_sgls[21:16],csr_ctrl113_idntf_sgls[1:0]},
    {csr_ctrl112_idntf_sgls[21:16],csr_ctrl112_idntf_sgls[1:0]},
    {csr_ctrl111_idntf_sgls[21:16],csr_ctrl111_idntf_sgls[1:0]},
    {csr_ctrl110_idntf_sgls[21:16],csr_ctrl110_idntf_sgls[1:0]},
    {csr_ctrl109_idntf_sgls[21:16],csr_ctrl109_idntf_sgls[1:0]},
    {csr_ctrl108_idntf_sgls[21:16],csr_ctrl108_idntf_sgls[1:0]},
    {csr_ctrl107_idntf_sgls[21:16],csr_ctrl107_idntf_sgls[1:0]},
    {csr_ctrl106_idntf_sgls[21:16],csr_ctrl106_idntf_sgls[1:0]},
    {csr_ctrl105_idntf_sgls[21:16],csr_ctrl105_idntf_sgls[1:0]},
    {csr_ctrl104_idntf_sgls[21:16],csr_ctrl104_idntf_sgls[1:0]},
    {csr_ctrl103_idntf_sgls[21:16],csr_ctrl103_idntf_sgls[1:0]},
    {csr_ctrl102_idntf_sgls[21:16],csr_ctrl102_idntf_sgls[1:0]},
    {csr_ctrl101_idntf_sgls[21:16],csr_ctrl101_idntf_sgls[1:0]},
    {csr_ctrl100_idntf_sgls[21:16],csr_ctrl100_idntf_sgls[1:0]},
    {csr_ctrl99_idntf_sgls [21:16],csr_ctrl99_idntf_sgls [1:0]},
    {csr_ctrl98_idntf_sgls [21:16],csr_ctrl98_idntf_sgls [1:0]},
    {csr_ctrl97_idntf_sgls [21:16],csr_ctrl97_idntf_sgls [1:0]},
    {csr_ctrl96_idntf_sgls [21:16],csr_ctrl96_idntf_sgls [1:0]},
    {csr_ctrl95_idntf_sgls [21:16],csr_ctrl95_idntf_sgls [1:0]},
    {csr_ctrl94_idntf_sgls [21:16],csr_ctrl94_idntf_sgls [1:0]},
    {csr_ctrl93_idntf_sgls [21:16],csr_ctrl93_idntf_sgls [1:0]},
    {csr_ctrl92_idntf_sgls [21:16],csr_ctrl92_idntf_sgls [1:0]},
    {csr_ctrl91_idntf_sgls [21:16],csr_ctrl91_idntf_sgls [1:0]},
    {csr_ctrl90_idntf_sgls [21:16],csr_ctrl90_idntf_sgls [1:0]},
    {csr_ctrl89_idntf_sgls [21:16],csr_ctrl89_idntf_sgls [1:0]},
    {csr_ctrl88_idntf_sgls [21:16],csr_ctrl88_idntf_sgls [1:0]},
    {csr_ctrl87_idntf_sgls [21:16],csr_ctrl87_idntf_sgls [1:0]},
    {csr_ctrl86_idntf_sgls [21:16],csr_ctrl86_idntf_sgls [1:0]},
    {csr_ctrl85_idntf_sgls [21:16],csr_ctrl85_idntf_sgls [1:0]},
    {csr_ctrl84_idntf_sgls [21:16],csr_ctrl84_idntf_sgls [1:0]},
    {csr_ctrl83_idntf_sgls [21:16],csr_ctrl83_idntf_sgls [1:0]},
    {csr_ctrl82_idntf_sgls [21:16],csr_ctrl82_idntf_sgls [1:0]},
    {csr_ctrl81_idntf_sgls [21:16],csr_ctrl81_idntf_sgls [1:0]},
    {csr_ctrl80_idntf_sgls [21:16],csr_ctrl80_idntf_sgls [1:0]},
    {csr_ctrl79_idntf_sgls [21:16],csr_ctrl79_idntf_sgls [1:0]},
    {csr_ctrl78_idntf_sgls [21:16],csr_ctrl78_idntf_sgls [1:0]},
    {csr_ctrl77_idntf_sgls [21:16],csr_ctrl77_idntf_sgls [1:0]},
    {csr_ctrl76_idntf_sgls [21:16],csr_ctrl76_idntf_sgls [1:0]},
    {csr_ctrl75_idntf_sgls [21:16],csr_ctrl75_idntf_sgls [1:0]},
    {csr_ctrl74_idntf_sgls [21:16],csr_ctrl74_idntf_sgls [1:0]},
    {csr_ctrl73_idntf_sgls [21:16],csr_ctrl73_idntf_sgls [1:0]},
    {csr_ctrl72_idntf_sgls [21:16],csr_ctrl72_idntf_sgls [1:0]},
    {csr_ctrl71_idntf_sgls [21:16],csr_ctrl71_idntf_sgls [1:0]},
    {csr_ctrl70_idntf_sgls [21:16],csr_ctrl70_idntf_sgls [1:0]},
    {csr_ctrl69_idntf_sgls [21:16],csr_ctrl69_idntf_sgls [1:0]},
    {csr_ctrl68_idntf_sgls [21:16],csr_ctrl68_idntf_sgls [1:0]},
    {csr_ctrl67_idntf_sgls [21:16],csr_ctrl67_idntf_sgls [1:0]},
    {csr_ctrl66_idntf_sgls [21:16],csr_ctrl66_idntf_sgls [1:0]},
    {csr_ctrl65_idntf_sgls [21:16],csr_ctrl65_idntf_sgls [1:0]},
    {csr_ctrl64_idntf_sgls [21:16],csr_ctrl64_idntf_sgls [1:0]},
    {csr_ctrl63_idntf_sgls [21:16],csr_ctrl63_idntf_sgls [1:0]},
    {csr_ctrl62_idntf_sgls [21:16],csr_ctrl62_idntf_sgls [1:0]},
    {csr_ctrl61_idntf_sgls [21:16],csr_ctrl61_idntf_sgls [1:0]},
    {csr_ctrl60_idntf_sgls [21:16],csr_ctrl60_idntf_sgls [1:0]},
    {csr_ctrl59_idntf_sgls [21:16],csr_ctrl59_idntf_sgls [1:0]},
    {csr_ctrl58_idntf_sgls [21:16],csr_ctrl58_idntf_sgls [1:0]},
    {csr_ctrl57_idntf_sgls [21:16],csr_ctrl57_idntf_sgls [1:0]},
    {csr_ctrl56_idntf_sgls [21:16],csr_ctrl56_idntf_sgls [1:0]},
    {csr_ctrl55_idntf_sgls [21:16],csr_ctrl55_idntf_sgls [1:0]},
    {csr_ctrl54_idntf_sgls [21:16],csr_ctrl54_idntf_sgls [1:0]},
    {csr_ctrl53_idntf_sgls [21:16],csr_ctrl53_idntf_sgls [1:0]},
    {csr_ctrl52_idntf_sgls [21:16],csr_ctrl52_idntf_sgls [1:0]},
    {csr_ctrl51_idntf_sgls [21:16],csr_ctrl51_idntf_sgls [1:0]},
    {csr_ctrl50_idntf_sgls [21:16],csr_ctrl50_idntf_sgls [1:0]},
    {csr_ctrl49_idntf_sgls [21:16],csr_ctrl49_idntf_sgls [1:0]},
    {csr_ctrl48_idntf_sgls [21:16],csr_ctrl48_idntf_sgls [1:0]},
    {csr_ctrl47_idntf_sgls [21:16],csr_ctrl47_idntf_sgls [1:0]},
    {csr_ctrl46_idntf_sgls [21:16],csr_ctrl46_idntf_sgls [1:0]},
    {csr_ctrl45_idntf_sgls [21:16],csr_ctrl45_idntf_sgls [1:0]},
    {csr_ctrl44_idntf_sgls [21:16],csr_ctrl44_idntf_sgls [1:0]},
    {csr_ctrl43_idntf_sgls [21:16],csr_ctrl43_idntf_sgls [1:0]},
    {csr_ctrl42_idntf_sgls [21:16],csr_ctrl42_idntf_sgls [1:0]},
    {csr_ctrl41_idntf_sgls [21:16],csr_ctrl41_idntf_sgls [1:0]},
    {csr_ctrl40_idntf_sgls [21:16],csr_ctrl40_idntf_sgls [1:0]},
    {csr_ctrl39_idntf_sgls [21:16],csr_ctrl39_idntf_sgls [1:0]},
    {csr_ctrl38_idntf_sgls [21:16],csr_ctrl38_idntf_sgls [1:0]},
    {csr_ctrl37_idntf_sgls [21:16],csr_ctrl37_idntf_sgls [1:0]},
    {csr_ctrl36_idntf_sgls [21:16],csr_ctrl36_idntf_sgls [1:0]},
    {csr_ctrl35_idntf_sgls [21:16],csr_ctrl35_idntf_sgls [1:0]},
    {csr_ctrl34_idntf_sgls [21:16],csr_ctrl34_idntf_sgls [1:0]},
    {csr_ctrl33_idntf_sgls [21:16],csr_ctrl33_idntf_sgls [1:0]},
    {csr_ctrl32_idntf_sgls [21:16],csr_ctrl32_idntf_sgls [1:0]},
    {csr_ctrl31_idntf_sgls [21:16],csr_ctrl31_idntf_sgls [1:0]},
    {csr_ctrl30_idntf_sgls [21:16],csr_ctrl30_idntf_sgls [1:0]},
    {csr_ctrl29_idntf_sgls [21:16],csr_ctrl29_idntf_sgls [1:0]},
    {csr_ctrl28_idntf_sgls [21:16],csr_ctrl28_idntf_sgls [1:0]},
    {csr_ctrl27_idntf_sgls [21:16],csr_ctrl27_idntf_sgls [1:0]},
    {csr_ctrl26_idntf_sgls [21:16],csr_ctrl26_idntf_sgls [1:0]},
    {csr_ctrl25_idntf_sgls [21:16],csr_ctrl25_idntf_sgls [1:0]},
    {csr_ctrl24_idntf_sgls [21:16],csr_ctrl24_idntf_sgls [1:0]},
    {csr_ctrl23_idntf_sgls [21:16],csr_ctrl23_idntf_sgls [1:0]},
    {csr_ctrl22_idntf_sgls [21:16],csr_ctrl22_idntf_sgls [1:0]},
    {csr_ctrl21_idntf_sgls [21:16],csr_ctrl21_idntf_sgls [1:0]},
    {csr_ctrl20_idntf_sgls [21:16],csr_ctrl20_idntf_sgls [1:0]},
    {csr_ctrl19_idntf_sgls [21:16],csr_ctrl19_idntf_sgls [1:0]},
    {csr_ctrl18_idntf_sgls [21:16],csr_ctrl18_idntf_sgls [1:0]},
    {csr_ctrl17_idntf_sgls [21:16],csr_ctrl17_idntf_sgls [1:0]},
    {csr_ctrl16_idntf_sgls [21:16],csr_ctrl16_idntf_sgls [1:0]},
    {csr_ctrl15_idntf_sgls [21:16],csr_ctrl15_idntf_sgls [1:0]},
    {csr_ctrl14_idntf_sgls [21:16],csr_ctrl14_idntf_sgls [1:0]},
    {csr_ctrl13_idntf_sgls [21:16],csr_ctrl13_idntf_sgls [1:0]},
    {csr_ctrl12_idntf_sgls [21:16],csr_ctrl12_idntf_sgls [1:0]},
    {csr_ctrl11_idntf_sgls [21:16],csr_ctrl11_idntf_sgls [1:0]},
    {csr_ctrl10_idntf_sgls [21:16],csr_ctrl10_idntf_sgls [1:0]},
    {csr_ctrl9_idntf_sgls  [21:16],csr_ctrl9_idntf_sgls  [1:0]},
    {csr_ctrl8_idntf_sgls  [21:16],csr_ctrl8_idntf_sgls  [1:0]},
    {csr_ctrl7_idntf_sgls  [21:16],csr_ctrl7_idntf_sgls  [1:0]},
    {csr_ctrl6_idntf_sgls  [21:16],csr_ctrl6_idntf_sgls  [1:0]},
    {csr_ctrl5_idntf_sgls  [21:16],csr_ctrl5_idntf_sgls  [1:0]},
    {csr_ctrl4_idntf_sgls  [21:16],csr_ctrl4_idntf_sgls  [1:0]},
    {csr_ctrl3_idntf_sgls  [21:16],csr_ctrl3_idntf_sgls  [1:0]},
    {csr_ctrl2_idntf_sgls  [21:16],csr_ctrl2_idntf_sgls  [1:0]},
    {csr_ctrl1_idntf_sgls  [21:16],csr_ctrl1_idntf_sgls  [1:0]},
    {csr_ctrl0_idntf_sgls  [21:16],csr_ctrl0_idntf_sgls  [1:0]}
  };
  assign ctrlx_scfg_cmbsa_va = {
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    csr_ctrl64_prop_cmb_sadr[63:12],
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    csr_ctrl0_prop_cmb_sadr[63:12]
  };
  assign ctrlx_scfg_cmbea_va = {
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  csr_ctrl64_prop_cmb_eadr[63:12],
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  csr_ctrl0_prop_cmb_eadr[63:12]
  };
  assign ctrlx_scfg_cmbifo_va = {
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  csr_ctrl64_prop_cmb_info,
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  {CMB_IFOW{1'b0}},
  csr_ctrl0_prop_cmb_info
  };
  assign ctrlx_scfg_pmrsa_va = {
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    csr_ctrl64_prop_pmr_sadr[63:12],
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    52'h0,
    csr_ctrl0_prop_pmr_sadr[63:12]
  };
  assign ctrlx_scfg_pmrea_va = {
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  csr_ctrl64_prop_pmr_eadr[63:12],
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  52'h0,
  csr_ctrl0_prop_pmr_eadr[63:12]
  };
  assign ctrlx_scfg_pmrifo_va = {
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  csr_ctrl64_prop_pmr_info,
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  {PMR_IFOW{1'b0}},
  csr_ctrl0_prop_pmr_info
  };

always_comb begin
  ctrlx_pmr_health_err = {CTRL_NUM{1'b0}};
  ctrlx_pmr_health_err[0]  = csr_ctrl0_pmr_health_err;
  ctrlx_pmr_health_err[64] = csr_ctrl64_pmr_health_err;
end

assign hwp_pmr_info = (hwp_cmd_ctrl_id == 0)  ? csr_ctrl0_prop_pmr_info :
                      (hwp_cmd_ctrl_id == 64) ? csr_ctrl64_prop_pmr_info : 3'b0;
assign hwp_pmr_sadr = {ctrlx_scfg_pmrsa_va[hwp_cmd_ctrl_id], 12'h0};
assign hwp_pmr_eadr = {ctrlx_scfg_pmrea_va[hwp_cmd_ctrl_id], 12'h0};

nvmc_dma_pmr_target u_hwp_pmr_target_detect (
  .dblk_vld   (hwp_rslt_dblk_vld  ),
  .dblk_addr  (hwp_rslt_dblk_addr ),
  .dblk_size  (hwp_rslt_dblk_size ),
  .dblk_axcmb (hwp_rslt_dblk_axcmb),
  .mblk_vld   (hwp_rslt_mblk_vld  ),
  .mblk_addr  (hwp_rslt_mblk_addr ),
  .mblk_size  (hwp_rslt_mblk_size ),
  .mblk_axcmb (hwp_rslt_mblk_axcmb),
  .pmr_en     (hwp_pmr_info[2]    ),
  .pmr_sadr   (hwp_pmr_sadr       ),
  .pmr_eadr   (hwp_pmr_eadr       ),
  .pmr_target (hwp_pmr_target     )
);

always_comb begin
  hwp_pmr_target_push = {CTRL_NUM{1'b0}};
  if (hwp_pmr_target)
    hwp_pmr_target_push[hwp_cmd_ctrl_id] = 1'b1;
end


nvmc_dma_descr_engine u_descr_engine (
  .descr_amst_rd_addr (descr_amst_rd_addr),
  .descr_amst_rd_size (descr_amst_rd_size),
  .descr_amst_rd_intid (descr_amst_rd_intid),
  .descr_amst_rd_aruser (descr_amst_rd_aruser),
  .descr_amst_rd_req (descr_amst_rd_req),
  .descr_amst_rd_ack (descr_amst_rd_ack),
  .descr_amst_rd_data (descr_amst_rd_data),
  .descr_amst_rd_resp (descr_amst_rd_resp),
  .descr_amst_rd_retid (descr_amst_rd_retid),
  .descr_amst_rd_avail (descr_amst_rd_avail),
  .hww_descr_empty (hww_descr_empty),
  .hww_descr_pop_data (hww_descr_pop_data),
  .hww_descr_pop (hww_descr_pop),
  .mrs_buserr_tseq_full (mrs_buserr_tseq_full),
  .mrs_buserr_tseq_din (mrs_buserr_tseq_din),
  .mrs_buserr_tseq_push (mrs_buserr_tseq_push),
  .mrs_buserr_fch_idx (mrs_buserr_fch_idx),
  .nvmwr_err_efsrc (nvmwr_err_efsrc),
  .nvmwr_err_ocurd (nvmwr_err_ocurd),
  .nvmrd_err_efsrc (nvmrd_err_efsrc),
  .nvmrd_err_ocurd (nvmrd_err_ocurd),
  .csr_nvmwr_perfer (csr_nvmwr_perfer),
  .csr_nvmwr_hww_disab (csr_nvmwr_hww_disab),
  .csr_nvmwr_suspd_req (csr_nvmwr_suspd_req),
  .csr_nvmwr_suspd_ack (csr_nvmwr_suspd_ack),
  .csr_nvmrd_suspd_req (csr_nvmrd_suspd_req),
  .csr_nvmrd_suspd_ack (csr_nvmrd_suspd_ack),
  .csr_nvmwrx_fch_enab (csr_nvmwrx_fch_enab),
  .csr_nvmwrx_clr_enab (csr_nvmwrx_clr_enab),
  .csr_nvmwrx_slpng (csr_nvmwrx_slpng),
  .csr_nvmwrx_wkup (csr_nvmwrx_wkup),
  .csr_nvmwrx_addr_updt (csr_nvmwrx_addr_updt),
  .csr_nvmwrx_baseaddr (csr_nvmwrx_baseaddr),
  .csr_nvmrdx_fch_enab (csr_nvmrdx_fch_enab),
  .csr_nvmrdx_clr_enab (csr_nvmrdx_clr_enab),
  .csr_nvmrdx_slpng (csr_nvmrdx_slpng),
  .csr_nvmrdx_wkup (csr_nvmrdx_wkup),
  .csr_nvmrdx_addr_updt (csr_nvmrdx_addr_updt),
  .csr_nvmrdx_baseaddr (csr_nvmrdx_baseaddr),
  .csr_vld_chk_strict (csr_vld_chk_strict),
  .clk (clk),
  .rst_n (rst_n),
  .start_tseq_full (start_tseq_full),
  .start_tseq_din (start_tseq_din),
  .start_tseq_push (start_tseq_push),
  .start_onsite_cid (start_onsite_cid),
  .start_onsite_push (start_onsite_push),
  .start_ldma_busy (start_ldma_busy),
  .start_wcdma_busy (start_wcdma_busy),
  .retn_tseq_full (retn_tseq_full),
  .retn_tseq_din (retn_tseq_din),
  .retn_tseq_push (retn_tseq_push),
  .h_rdptr_tseq_full (h_rdptr_tseq_full),
  .h_rdptr_tseq_din (h_rdptr_tseq_din),
  .h_rdptr_tseq_push (h_rdptr_tseq_push),
  .m_rdptr_tseq_full (m_rdptr_tseq_full),
  .m_rdptr_tseq_din (m_rdptr_tseq_din),
  .m_rdptr_tseq_push (m_rdptr_tseq_push),
  .h_wdptr_tseq_full (h_wdptr_tseq_full),
  .h_wdptr_tseq_din (h_wdptr_tseq_din),
  .h_wdptr_tseq_push (h_wdptr_tseq_push),
  .m_wdptr_tseq_full (m_wdptr_tseq_full),
  .m_wdptr_tseq_din (m_wdptr_tseq_din),
  .m_wdptr_tseq_push (m_wdptr_tseq_push),
  .h2m_secu_tseq_full (h2m_secu_tseq_full),
  .h2m_secu_tseq_din (h2m_secu_tseq_din),
  .h2m_secu_tseq_push (h2m_secu_tseq_push),
  .m2h_secu_tseq_full (m2h_secu_tseq_full),
  .m2h_secu_tseq_din (m2h_secu_tseq_din),
  .m2h_secu_tseq_push (m2h_secu_tseq_push),
  .vckerr_tseq_full (vckerr_tseq_full),
  .vckerr_tseq_din (vckerr_tseq_din),
  .vckerr_tseq_push (vckerr_tseq_push),
  .csr_descr_retn_en (csr_descr_retn_en),
  .ctrlx_scfg_mps_va (ctrlx_scfg_mps_va),
  .ctrlx_scfg_sgls8b_va (ctrlx_scfg_sgls8b_va)
);


nvmc_dma_cfg_lookup #(
  .CTRL_NUM (CTRL_NUM),
  .CMB_IFOW (CMB_IFOW),
  .PMR_IFOW (PMR_IFOW)
) scfg_lookup_ctrlr (
  .lkup0_req         (hrp_scfg_lkup_req   ),
  .lkup0_addr        (hrp_scfg_lkup_addr  ),
  .lkup0_ack         (hrp_scfg_lkup_ack   ),
  .lkup1_req         (hwp_scfg_lkup_req   ),
  .lkup1_addr        (hwp_scfg_lkup_addr  ),
  .lkup1_ack         (hwp_scfg_lkup_ack   ),
  .lkupx_mps         (scfg_lkupx_mps      ),
  .lkupx_sgls8b      (scfg_lkupx_sgls8b   ),
  .lkupx_cmbsa       (scfg_lkupx_cmbsa    ),
  .lkupx_cmbea       (scfg_lkupx_cmbea    ),
  .lkupx_cmbifo      (scfg_lkupx_cmbifo   ),
  .lkupx_pmrsa       (scfg_lkupx_pmrsa    ),
  .lkupx_pmrea       (scfg_lkupx_pmrea    ),
  .lkupx_pmrifo      (scfg_lkupx_pmrifo   ),
  .ctrlx_scfg_mps    (ctrlx_scfg_mps_va   ),
  .ctrlx_scfg_sgls8b (ctrlx_scfg_sgls8b_va),
  .ctrlx_scfg_cmbsa  (ctrlx_scfg_cmbsa_va ),
  .ctrlx_scfg_cmbea  (ctrlx_scfg_cmbea_va ),
  .ctrlx_scfg_cmbifo (ctrlx_scfg_cmbifo_va),
  .ctrlx_scfg_pmrsa  (ctrlx_scfg_pmrsa_va ),
  .ctrlx_scfg_pmrea  (ctrlx_scfg_pmrea_va ),
  .ctrlx_scfg_pmrifo (ctrlx_scfg_pmrifo_va),
  .clk               (clk                 ),
  .rst_n             (rst_n               )
);

nvmc_dma_addr_engine_h2m u_addr_engine_h2m (
  .h_rdptr_tseq_full (h_rdptr_tseq_full),
  .h_rdptr_tseq_din (h_rdptr_tseq_din),
  .h_rdptr_tseq_push (h_rdptr_tseq_push),
  .csr_nvmwr_suspd_ack (csr_nvmwr_suspd_ack),
  .hrp_addr_tseq_full (hrp_addr_tseq_full),
  .hrp_addr_tseq_din (hrp_addr_tseq_din),
  .hrp_addr_tseq_push (hrp_addr_tseq_push),
  .hrp_buserr_tseq_full (hrp_buserr_tseq_full),
  .hrp_buserr_tseq_din (hrp_buserr_tseq_din),
  .hrp_buserr_tseq_push (hrp_buserr_tseq_push),
  .hrp_ptrerr_tseq_full (hrp_ptrerr_tseq_full),
  .hrp_ptrerr_tseq_din (hrp_ptrerr_tseq_din),
  .hrp_ptrerr_tseq_push (hrp_ptrerr_tseq_push),
  .hrp_ptrdone_dmacid (hrp_ptrdone_dmacid),
  .hrp_ptrdone_set (hrp_ptrdone_set),
  .hrp_abdn_tseq_full (hrp_abdn_tseq_full),
  .hrp_abdn_tseq_din (hrp_abdn_tseq_din),
  .hrp_abdn_tseq_push (hrp_abdn_tseq_push),
  .hrp_wdup_tseq_full (hrp_wdup_tseq_full),
  .hrp_wdup_tseq_din (hrp_wdup_tseq_din),
  .hrp_wdup_tseq_push (hrp_wdup_tseq_push),
  .hrp_scfg_lkup_addr (hrp_scfg_lkup_addr),
  .hrp_scfg_lkup_req (hrp_scfg_lkup_req),
  .hrp_scfg_lkup_ack (hrp_scfg_lkup_ack),
  .scfg_lkupx_mps (scfg_lkupx_mps),
  .scfg_lkupx_sgls8b (scfg_lkupx_sgls8b),
  .scfg_lkupx_cmbsa (scfg_lkupx_cmbsa),
  .scfg_lkupx_cmbea (scfg_lkupx_cmbea),
  .scfg_lkupx_cmbifo (scfg_lkupx_cmbifo),
  .scfg_lkupx_pmrsa (scfg_lkupx_pmrsa),
  .scfg_lkupx_pmrea (scfg_lkupx_pmrea),
  .scfg_lkupx_pmrifo (scfg_lkupx_pmrifo),
  .clk (clk),
  .rst_n (rst_n),
  .hrp_bus_rd_req (hrp_bus_rd_req),
  .hrp_bus_rd_ack (hrp_bus_rd_ack),
  .hrp_bus_rd_addr (hrp_bus_rd_addr),
  .hrp_bus_rd_size (hrp_bus_rd_size),
  .hrp_bus_rd_intid (hrp_bus_rd_intid),
  .hrp_bus_rd_aruser (hrp_bus_rd_aruser),
  .hrp_bus_rd_avail (hrp_bus_rd_avail),
  .hrp_bus_rd_cnsum (hrp_bus_rd_cnsum),
  .hrp_bus_rd_ruser (hrp_bus_rd_ruser),
  .hrp_bus_rd_data (hrp_bus_rd_data),
  .hrp_bus_rd_parity (hrp_bus_rd_parity),
  .hrp_bus_rd_resp (hrp_bus_rd_resp),
  .hrp_bus_rd_retid (hrp_bus_rd_retid),
  .hrp_bus_rd_eop (hrp_bus_rd_eop),
  .hrp_dptr_sram_we (hrp_dptr_sram_we),
  .hrp_dptr_sram_waddr (hrp_dptr_sram_waddr),
  .hrp_dptr_sram_wbe (hrp_dptr_sram_wbe),
  .hrp_dptr_sram_wdata (hrp_dptr_sram_wdata),
  .hrp_dptr_sram_re (hrp_dptr_sram_re),
  .hrp_dptr_sram_raddr (hrp_dptr_sram_raddr),
  .hrp_dptr_sram_rdata (hrp_dptr_sram_rdata),
  .hrp_dptr_sram_ecc_error (hrp_dptr_sram_ecc_error),
  .hrp_mptr_sram_we (hrp_mptr_sram_we),
  .hrp_mptr_sram_waddr (hrp_mptr_sram_waddr),
  .hrp_mptr_sram_wbe (hrp_mptr_sram_wbe),
  .hrp_mptr_sram_wdata (hrp_mptr_sram_wdata),
  .hrp_mptr_sram_re (hrp_mptr_sram_re),
  .hrp_mptr_sram_raddr (hrp_mptr_sram_raddr),
  .hrp_mptr_sram_rdata (hrp_mptr_sram_rdata),
  .hrp_mptr_sram_ecc_error (hrp_mptr_sram_ecc_error),
  .mwp_bus_rd_addr (mwp_bus_rd_addr),
  .mwp_bus_rd_size (mwp_bus_rd_size),
  .mwp_bus_rd_intid (mwp_bus_rd_intid),
  .mwp_bus_rd_aruser (mwp_bus_rd_aruser),
  .mwp_bus_rd_req (mwp_bus_rd_req),
  .mwp_bus_rd_ack (mwp_bus_rd_ack),
  .mwp_bus_rd_data (mwp_bus_rd_data),
  .mwp_bus_rd_parity (mwp_bus_rd_parity),
  .mwp_bus_rd_resp (mwp_bus_rd_resp),
  .mwp_bus_rd_retid (mwp_bus_rd_retid),
  .mwp_bus_rd_eop (mwp_bus_rd_eop),
  .mwp_bus_rd_avail (mwp_bus_rd_avail),
  .mwp_bus_rd_cnsum (mwp_bus_rd_cnsum),
  .hww_buf_req_id (hww_buf_req_id),
  .hww_buf_req (hww_buf_req),
  .hww_buf_ack (hww_buf_ack),
  .hww_buf_bid (hww_buf_bid),
  .hww_buf_num (hww_buf_num),
  .hww_buf_grp (hww_buf_grp),
  .m_wdptr_tseq_full (m_wdptr_tseq_full),
  .m_wdptr_tseq_din (m_wdptr_tseq_din),
  .m_wdptr_tseq_push (m_wdptr_tseq_push),
  .mwp_cryp_tseq_full (mwp_cryp_tseq_full),
  .mwp_cryp_tseq_din (mwp_cryp_tseq_din),
  .mwp_cryp_tseq_push (mwp_cryp_tseq_push),
  .mwp_addr_tseq_full (mwp_addr_tseq_full),
  .mwp_addr_tseq_din (mwp_addr_tseq_din),
  .mwp_addr_tseq_push (mwp_addr_tseq_push),
  .mwp_buserr_tseq_full (mwp_buserr_tseq_full),
  .mwp_buserr_tseq_din (mwp_buserr_tseq_din),
  .mwp_buserr_tseq_push (mwp_buserr_tseq_push),
  .mwp_ptrerr_tseq_full (mwp_ptrerr_tseq_full),
  .mwp_ptrerr_tseq_din (mwp_ptrerr_tseq_din),
  .mwp_ptrerr_tseq_push (mwp_ptrerr_tseq_push),
  .mwp_abdn_tseq_full (mwp_abdn_tseq_full),
  .mwp_abdn_tseq_din (mwp_abdn_tseq_din),
  .mwp_abdn_tseq_push (mwp_abdn_tseq_push),
  .mwp_wdup_tseq_full (mwp_wdup_tseq_full),
  .mwp_wdup_tseq_din (mwp_wdup_tseq_din),
  .mwp_wdup_tseq_push (mwp_wdup_tseq_push),
  .x_h_cmd_index (),
  .x_a_cmd_wr_host (1'b0),
  .x_m_scfg_buf_grp0_base (csr_buf_grp0_base[47:6]),
  .x_m_scfg_buf_grp1_base (csr_buf_grp1_base[47:6]),
  .x_m_scfg_buf_grp2_base (csr_buf_grp2_base[47:6]),
  .x_m_scfg_buf_grp3_base (csr_buf_grp3_base[47:6])
);


nvmc_dma_addr_engine_m2h u_addr_engine_m2h (
  .hwp_cmd_ctrl_id_h (hwp_cmd_ctrl_id),
  .hwp_cmd_ctrl_id_a (hwp_cmd_ctrl_id),
  .hwp_rslt_dblk_addr_h (hwp_rslt_dblk_addr),
  .hwp_rslt_dblk_addr_a (hwp_rslt_dblk_addr),
  .hwp_rslt_dblk_size_h (hwp_rslt_dblk_size),
  .hwp_rslt_dblk_size_a (hwp_rslt_dblk_size),
  .hwp_rslt_dblk_axcmb_h (hwp_rslt_dblk_axcmb),
  .hwp_rslt_dblk_axcmb_a (hwp_rslt_dblk_axcmb),
  .hwp_rslt_dblk_vld_h (hwp_rslt_dblk_vld),
  .hwp_rslt_dblk_vld_a (hwp_rslt_dblk_vld),
  .hwp_rslt_mblk_addr_h (hwp_rslt_mblk_addr),
  .hwp_rslt_mblk_addr_a (hwp_rslt_mblk_addr),
  .hwp_rslt_mblk_size_h (hwp_rslt_mblk_size),
  .hwp_rslt_mblk_size_a (hwp_rslt_mblk_size),
  .hwp_rslt_mblk_axcmb_h (hwp_rslt_mblk_axcmb),
  .hwp_rslt_mblk_axcmb_a (hwp_rslt_mblk_axcmb),
  .hwp_rslt_mblk_vld_h (hwp_rslt_mblk_vld),
  .hwp_rslt_mblk_vld_a (hwp_rslt_mblk_vld),
  .h_wdptr_tseq_full (h_wdptr_tseq_full),
  .h_wdptr_tseq_din (h_wdptr_tseq_din),
  .h_wdptr_tseq_push (h_wdptr_tseq_push),
  .csr_nvmrd_suspd_ack (csr_nvmrd_suspd_ack),
  .hwp_addr_tseq_full (hwp_addr_tseq_full),
  .hwp_addr_tseq_din (hwp_addr_tseq_din),
  .hwp_addr_tseq_push (hwp_addr_tseq_push),
  .hwp_buserr_tseq_full (hwp_buserr_tseq_full),
  .hwp_buserr_tseq_din (hwp_buserr_tseq_din),
  .hwp_buserr_tseq_push (hwp_buserr_tseq_push),
  .hwp_ptrerr_tseq_full (hwp_ptrerr_tseq_full),
  .hwp_ptrerr_tseq_din (hwp_ptrerr_tseq_din),
  .hwp_ptrerr_tseq_push (hwp_ptrerr_tseq_push),
  .hwp_ptrdone_dmacid (hwp_ptrdone_dmacid),
  .hwp_ptrdone_set (hwp_ptrdone_set),
  .hwp_abdn_tseq_full (hwp_abdn_tseq_full),
  .hwp_abdn_tseq_din (hwp_abdn_tseq_din),
  .hwp_abdn_tseq_push (hwp_abdn_tseq_push),
  .hwp_wdup_tseq_full (hwp_wdup_tseq_full),
  .hwp_wdup_tseq_din (hwp_wdup_tseq_din),
  .hwp_wdup_tseq_push (hwp_wdup_tseq_push),
  .hwp_scfg_lkup_addr (hwp_scfg_lkup_addr),
  .hwp_scfg_lkup_req (hwp_scfg_lkup_req),
  .hwp_scfg_lkup_ack (hwp_scfg_lkup_ack),
  .scfg_lkupx_mps (scfg_lkupx_mps),
  .scfg_lkupx_sgls8b (scfg_lkupx_sgls8b),
  .scfg_lkupx_cmbsa (scfg_lkupx_cmbsa),
  .scfg_lkupx_cmbea (scfg_lkupx_cmbea),
  .scfg_lkupx_cmbifo (scfg_lkupx_cmbifo),
  .scfg_lkupx_pmrsa (scfg_lkupx_pmrsa),
  .scfg_lkupx_pmrea (scfg_lkupx_pmrea),
  .scfg_lkupx_pmrifo (scfg_lkupx_pmrifo),
  .clk (clk),
  .rst_n (rst_n),
  .hwp_bus_rd_req (hwp_bus_rd_req),
  .hwp_bus_rd_ack (hwp_bus_rd_ack),
  .hwp_bus_rd_addr (hwp_bus_rd_addr),
  .hwp_bus_rd_size (hwp_bus_rd_size),
  .hwp_bus_rd_intid (hwp_bus_rd_intid),
  .hwp_bus_rd_aruser (hwp_bus_rd_aruser),
  .hwp_bus_rd_avail (hwp_bus_rd_avail),
  .hwp_bus_rd_cnsum (hwp_bus_rd_cnsum),
  .hwp_bus_rd_ruser (hwp_bus_rd_ruser),
  .hwp_bus_rd_data (hwp_bus_rd_data),
  .hwp_bus_rd_parity (hwp_bus_rd_parity),
  .hwp_bus_rd_resp (hwp_bus_rd_resp),
  .hwp_bus_rd_retid (hwp_bus_rd_retid),
  .hwp_bus_rd_eop (hwp_bus_rd_eop),
  .hwp_dptr_sram_we (hwp_dptr_sram_we),
  .hwp_dptr_sram_waddr (hwp_dptr_sram_waddr),
  .hwp_dptr_sram_wbe (hwp_dptr_sram_wbe),
  .hwp_dptr_sram_wdata (hwp_dptr_sram_wdata),
  .hwp_dptr_sram_re (hwp_dptr_sram_re),
  .hwp_dptr_sram_raddr (hwp_dptr_sram_raddr),
  .hwp_dptr_sram_rdata (hwp_dptr_sram_rdata),
  .hwp_dptr_sram_ecc_error (hwp_dptr_sram_ecc_error),
  .hwp_mptr_sram_we (hwp_mptr_sram_we),
  .hwp_mptr_sram_waddr (hwp_mptr_sram_waddr),
  .hwp_mptr_sram_wbe (hwp_mptr_sram_wbe),
  .hwp_mptr_sram_wdata (hwp_mptr_sram_wdata),
  .hwp_mptr_sram_re (hwp_mptr_sram_re),
  .hwp_mptr_sram_raddr (hwp_mptr_sram_raddr),
  .hwp_mptr_sram_rdata (hwp_mptr_sram_rdata),
  .hwp_mptr_sram_ecc_error (hwp_mptr_sram_ecc_error),
  .mrp_bus_rd_addr (mrp_bus_rd_addr),
  .mrp_bus_rd_size (mrp_bus_rd_size),
  .mrp_bus_rd_intid (mrp_bus_rd_intid),
  .mrp_bus_rd_aruser (mrp_bus_rd_aruser),
  .mrp_bus_rd_req (mrp_bus_rd_req),
  .mrp_bus_rd_ack (mrp_bus_rd_ack),
  .mrp_bus_rd_data (mrp_bus_rd_data),
  .mrp_bus_rd_parity (mrp_bus_rd_parity),
  .mrp_bus_rd_resp (mrp_bus_rd_resp),
  .mrp_bus_rd_retid (mrp_bus_rd_retid),
  .mrp_bus_rd_eop (mrp_bus_rd_eop),
  .mrp_bus_rd_avail (mrp_bus_rd_avail),
  .mrp_bus_rd_cnsum (mrp_bus_rd_cnsum),
  .m_rdptr_tseq_full (m_rdptr_tseq_full),
  .m_rdptr_tseq_din (m_rdptr_tseq_din),
  .m_rdptr_tseq_push (m_rdptr_tseq_push),
  .mrp_cryp_tseq_full (mrp_cryp_tseq_full),
  .mrp_cryp_tseq_din (mrp_cryp_tseq_din),
  .mrp_cryp_tseq_push (mrp_cryp_tseq_push),
  .mrp_addr_tseq_full (mrp_addr_tseq_full),
  .mrp_addr_tseq_din (mrp_addr_tseq_din),
  .mrp_addr_tseq_push (mrp_addr_tseq_push),
  .mrp_buserr_tseq_full (mrp_buserr_tseq_full),
  .mrp_buserr_tseq_din (mrp_buserr_tseq_din),
  .mrp_buserr_tseq_push (mrp_buserr_tseq_push),
  .mrp_ptrerr_tseq_full (mrp_ptrerr_tseq_full),
  .mrp_ptrerr_tseq_din (mrp_ptrerr_tseq_din),
  .mrp_ptrerr_tseq_push (mrp_ptrerr_tseq_push),
  .mrp_abdn_tseq_full (mrp_abdn_tseq_full),
  .mrp_abdn_tseq_din (mrp_abdn_tseq_din),
  .mrp_abdn_tseq_push (mrp_abdn_tseq_push),
  .mrp_wdup_tseq_full (mrp_wdup_tseq_full),
  .mrp_wdup_tseq_din (mrp_wdup_tseq_din),
  .mrp_wdup_tseq_push (mrp_wdup_tseq_push),
  .x_h_cmd_index (),
  .x_a_cmd_wr_host (1'b1),
  .x_m_hww_buf_req_id (),
  .x_m_hww_buf_req (),
  .x_m_hww_buf_ack (1'b0),
  .x_m_hww_buf_bid (16'h0),
  .x_m_hww_buf_num (8'h0),
  .x_m_hww_buf_grp (2'h0),
  .x_m_scfg_buf_grp0_base (csr_buf_grp0_base[47:6]),
  .x_m_scfg_buf_grp1_base (csr_buf_grp1_base[47:6]),
  .x_m_scfg_buf_grp2_base (csr_buf_grp2_base[47:6]),
  .x_m_scfg_buf_grp3_base (csr_buf_grp3_base[47:6])
);




nvmc_dma_h2m_datapath #(
  .BUSR_INTIDW (HRBUS_INTIDW),
  .BUSW_INTIDW (MWBUS_INTIDW),
  .BUSR_USERW  (HRBUS_USERW ),
  .BUSW_USERW  (MWBUS_USERW )
) h2m_datapath (
  .amst_rd_addr   (host_amst_rd_addr  ),
  .amst_rd_size   (host_amst_rd_size  ),
  .amst_rd_intid  (host_amst_rd_intid ),
  .amst_rd_aruser (host_amst_rd_aruser),
  .amst_rd_req    (host_amst_rd_req   ),
  .amst_rd_ack    (host_amst_rd_ack   ),
  .amst_rd_data   (host_amst_rd_data  ),
  .amst_rd_parity         ({(DATAW/8){1'b0}}          ),
  .amst_rd_resp            (host_amst_rd_resp          ),
  .amst_rd_retid           (host_amst_rd_retid         ),
  .amst_rd_avail           (host_amst_rd_avail         ),
  .amst_rd_cnsum           (host_amst_rd_ready         ),
  .amst_wr_addr            (msub_amst_wr_addr          ),
  .amst_wr_size            (msub_amst_wr_size          ),
  .amst_wr_intid           (msub_amst_wr_intid         ),
  .amst_wr_wuser           (msub_amst_wr_wuser         ),
  .amst_wr_data            (msub_amst_wr_data          ),
  .amst_wr_parity          (),
  .amst_wr_req             (msub_amst_wr_req           ),
  .amst_wr_ack             (msub_amst_wr_ack           ),
  .amst_wr_bretid          (msub_amst_wr_bretid        ),
  .amst_wr_bresp           (msub_amst_wr_bresp         ),
  .amst_wr_bvalid          (msub_amst_wr_bvalid        ),
  .amst_wr_bready          (msub_amst_wr_bready        ),
  .raddr_tseq_full         (hrp_addr_tseq_full         ),
  .raddr_tseq_din          (hrp_addr_tseq_din          ),
  .raddr_tseq_push         (hrp_addr_tseq_push         ),
  .secu_tseq_full          (h2m_secu_tseq_full         ),
  .secu_tseq_din           (h2m_secu_tseq_din          ),
  .secu_tseq_push          (h2m_secu_tseq_push         ),
  .cryp_tseq_full          (mwp_cryp_tseq_full         ),
  .cryp_tseq_din           (mwp_cryp_tseq_din          ),
  .cryp_tseq_push          (mwp_cryp_tseq_push         ),
  .waddr_tseq_full         (mwp_addr_tseq_full         ),
  .waddr_tseq_din          (mwp_addr_tseq_din          ),
  .waddr_tseq_push         (mwp_addr_tseq_push         ),
  .done_tseq_full          (h2m_done_tseq_full         ),
  .done_tseq_din           (h2m_done_tseq_din          ),
  .done_tseq_push          (h2m_done_tseq_push         ),
  .flow_tseq_suspd         (csr_nvmwr_suspd_ack        ),
  .rbuserr_tseq_full       (hrd_buserr_tseq_full       ),
  .rbuserr_tseq_din        (hrd_buserr_tseq_din        ),
  .rbuserr_tseq_push       (hrd_buserr_tseq_push       ),
  .pierr_tseq_full         (h2m_pierr_tseq_full        ),
  .pierr_tseq_din          (h2m_pierr_tseq_din         ),
  .pierr_tseq_push         (h2m_pierr_tseq_push        ),
  .wbuserr_tseq_full       (mwd_buserr_tseq_full       ),
  .wbuserr_tseq_din        (mwd_buserr_tseq_din        ),
  .wbuserr_tseq_push       (mwd_buserr_tseq_push       ),
  .rsmecc_tseq_full        (1'b0                       ),
  .rsmecc_tseq_din         (h2m_rsmecc_tseq_din        ),
  .rsmecc_tseq_push        (h2m_rsmecc_tseq_push       ),
  .wsmecc_tseq_full        (1'b0                       ),
  .wsmecc_tseq_din         (h2m_wsmecc_tseq_din        ),
  .wsmecc_tseq_push        (h2m_wsmecc_tseq_push       ),
  .rabdn_tseq_full         (hrd_abdn_tseq_full         ),
  .rabdn_tseq_din          (hrd_abdn_tseq_din          ),
  .rabdn_tseq_push         (hrd_abdn_tseq_push         ),
  .pabdn_tseq_full         (h2m_abdn_tseq_full         ),
  .pabdn_tseq_din          (h2m_abdn_tseq_din          ),
  .pabdn_tseq_push         (h2m_abdn_tseq_push         ),
  .wabdn_tseq_full         (mwd_abdn_tseq_full         ),
  .wabdn_tseq_din          (mwd_abdn_tseq_din          ),
  .wabdn_tseq_push         (mwd_abdn_tseq_push         ),
  .cryp_arb_req            (h2m_cryp_arb_req           ),
  .cryp_arb_ack            (h2m_cryp_arb_ack           ),
  .cryp_hwcfg_data         (h2m_cryp_hwcfg_data        ),
  .cryp_hwcfg_req          (h2m_cryp_hwcfg_req         ),
  .cryp_hwcfg_ack          (h2m_cryp_hwcfg_ack         ),
  .cryp_drv_data           (h2m_cryp_drv_data          ),
  .cryp_drv_vld            (h2m_cryp_drv_vld           ),
  .cryp_drv_rdy            (h2m_cryp_drv_rdy           ),
  .cryp_load_data          (h2m_cryp_load_data         ),
  .cryp_load_vld           (h2m_cryp_load_vld          ),
  .cryp_load_rdy           (h2m_cryp_load_rdy          ),
  .cryp_tw_data            (h2m_cryp_tw_data           ),
  .cryp_tw_mem_id          (h2m_cryp_tw_mem_id         ),
  .cryp_tw_algo            (h2m_cryp_tw_algo           ),
  .cryp_tw_key_id          (h2m_cryp_tw_key_id         ),
  .cryp_tw_push            (h2m_cryp_tw_push           ),
  .pichk_arb_req           (h2m_pichk_arb_req          ),
  .pichk_arb_ack           (h2m_pichk_arb_ack          ),
  .pichk_cfg_data          (h2m_pichk_cfg_data         ),
  .pichk_cfg_req           (h2m_pichk_cfg_req          ),
  .pichk_cfg_ack           (h2m_pichk_cfg_ack          ),
  .pichk_drv_data          (h2m_pichk_drv_data         ),
  .pichk_drv_ismt          (h2m_pichk_drv_ismt         ),
  .pichk_drv_vld           (h2m_pichk_drv_vld          ),
  .pichk_drv_rdy           (h2m_pichk_drv_rdy          ),
  .pichk_load_data         (h2m_pichk_load_data        ),
  .pichk_load_ismt         (h2m_pichk_load_ismt        ),
  .pichk_load_vld          (h2m_pichk_load_vld         ),
  .pichk_load_rdy          (h2m_pichk_load_rdy         ),
  .pichk_stat_data         (h2m_pichk_stat_data        ),
  .pichk_stat_vld          (h2m_pichk_stat_vld         ),
  .pichk_stat_rdy          (h2m_pichk_stat_rdy         ),
  .impt_rbuf_pop_arb_req   (copy_wbuf_pop_arb_req      ),
  .impt_rbuf_pop_arb_ack   (copy_wbuf_pop_arb_ack      ),
  .impt_rbuf_pop_seg       (copy_wbuf_pop_seg          ),
  .impt_rbuf_pop_en        (copy_wbuf_pop_en           ),
  .impt_rbuf_pop_data      (m2h_expt_wbuf_pop_data     ),
  .impt_rbuf_pop_parity    (m2h_expt_wbuf_pop_parity   ),
  .impt_rbuf_pop_eccsts    (m2h_expt_wbuf_pop_eccsts   ),
  .impt_rbuf_pop_dvld      (copy_wbuf_pop_dvld         ),
  .impt_rbuf_pop_ord_sel   (copy_wbuf_pop_ord_sel      ),
  .impt_rbuf_pop_ord_empty (m2h_expt_wbuf_pop_ord_empty),
  .impt_rbuf_seg_rls_idx   (copy_wbuf_seg_rls_idx      ),
  .impt_rbuf_seg_rls_en    (copy_wbuf_seg_rls_en       ),
  .impt_wbuf_tseq_full     (copy_wbuf_tseq_full        ),
  .impt_wbuf_tseq_din      (m2h_expt_wbuf_tseq_din     ),
  .impt_wbuf_tseq_lbaidx   (m2h_expt_wbuf_tseq_lbaidx  ),
  .impt_wbuf_tseq_lbasz    (m2h_expt_wbuf_tseq_lbasz   ),
  .impt_wbuf_tseq_push     (copy_wbuf_tseq_push        ),
  .impt_wbuf_tseq_cnfm     (copy_wbuf_tseq_cnfm        ),
  .expt_wbuf_tseq_full1    (cmpr_hbuf_tseq_full        ),
  .expt_wbuf_tseq_din      (h2m_expt_wbuf_tseq_din     ),
  .expt_wbuf_tseq_lbaidx   (h2m_expt_wbuf_tseq_lbaidx  ),
  .expt_wbuf_tseq_lbasz    (h2m_expt_wbuf_tseq_lbasz   ),
  .expt_wbuf_tseq_push1    (cmpr_hbuf_tseq_push        ),
  .expt_wbuf_tseq_cnfm1    (cmpr_hbuf_tseq_cnfm        ),
  .expt_wbuf_pop_arb_req   (cmpr_hbuf_pop_arb_req      ),
  .expt_wbuf_pop_arb_ack   (cmpr_hbuf_pop_arb_ack      ),
  .expt_wbuf_pop_seg       (cmpr_hbuf_pop_seg          ),
  .expt_wbuf_pop_en        (cmpr_hbuf_pop_en           ),
  .expt_wbuf_pop_data      (h2m_expt_wbuf_pop_data     ),
  .expt_wbuf_pop_parity    (h2m_expt_wbuf_pop_parity   ),
  .expt_wbuf_pop_eccsts    (h2m_expt_wbuf_pop_eccsts   ),
  .expt_wbuf_pop_dvld      (cmpr_hbuf_pop_dvld         ),
  .expt_wbuf_pop_ord_sel   (cmpr_hbuf_pop_ord_sel      ),
  .expt_wbuf_pop_ord_empty (h2m_expt_wbuf_pop_ord_empty),
  .expt_wbuf_seg_rls_idx   (cmpr_hbuf_seg_rls_idx      ),
  .expt_wbuf_seg_rls_en    (cmpr_hbuf_seg_rls_en       ),
  .rbuf_sram_waddr         (h2m_rbuf_sram_waddr        ),
  .rbuf_sram_wdata         (h2m_rbuf_sram_wdata        ),
  .rbuf_sram_we            (h2m_rbuf_sram_we           ),
  .rbuf_sram_raddr         (h2m_rbuf_sram_raddr        ),
  .rbuf_sram_re            (h2m_rbuf_sram_re           ),
  .rbuf_sram_rdata         (h2m_rbuf_sram_rdata        ),
  .rbuf_sram_ecc_error     (h2m_rbuf_sram_ecc_error    ),
  .wbuf_sram_waddr         (h2m_wbuf_sram_waddr        ),
  .wbuf_sram_wdata         (h2m_wbuf_sram_wdata        ),
  .wbuf_sram_we            (h2m_wbuf_sram_we           ),
  .wbuf_sram_raddr         (h2m_wbuf_sram_raddr        ),
  .wbuf_sram_re            (h2m_wbuf_sram_re           ),
  .wbuf_sram_rdata         (h2m_wbuf_sram_rdata        ),
  .wbuf_sram_ecc_error     (h2m_wbuf_sram_ecc_error    ),
  .sigmon_proc_ok_dmacid   (sigmon_h2m_proc_dmacid     ),
  .sigmon_proc_ok_lbaidx   (sigmon_h2m_proc_lbaidx     ),
  .scfg_max_burst_size_h   (csr_max_burst_size_h       ),
  .scfg_max_burst_size_m   (csr_max_burst_size_m       ),
  .clk                     (clk                        ),
  .rst_n                   (rst_n                      )
);

nvmc_dma_m2h_datapath #(
  .BUSR_INTIDW (MRBUS_INTIDW),
  .BUSW_INTIDW (HWBUS_INTIDW),
  .BUSR_USERW  (MRBUS_USERW ),
  .BUSW_USERW  (HWBUS_USERW )
) m2h_datapath (
  .amst_rd_addr   (msub_amst_rd_addr  ),
  .amst_rd_size   (msub_amst_rd_size  ),
  .amst_rd_intid  (msub_amst_rd_intid ),
  .amst_rd_aruser (msub_amst_rd_aruser),
  .amst_rd_req    (msub_amst_rd_req   ),
  .amst_rd_ack    (msub_amst_rd_ack   ),
  .amst_rd_data   (msub_amst_rd_data  ),
  .amst_rd_parity         ({(DATAW/8){1'b0}}          ),
  .amst_rd_resp            (msub_amst_rd_resp          ),
  .amst_rd_retid           (msub_amst_rd_retid         ),
  .amst_rd_avail           (msub_amst_rd_avail         ),
  .amst_rd_cnsum           (msub_amst_rd_ready         ),
  .amst_wr_addr            (host_amst_wr_addr          ),
  .amst_wr_size            (host_amst_wr_size          ),
  .amst_wr_intid           (host_amst_wr_intid         ),
  .amst_wr_wuser           (host_amst_wr_wuser         ),
  .amst_wr_data            (host_amst_wr_data          ),
  .amst_wr_parity          (),
  .amst_wr_req             (host_amst_wr_req           ),
  .amst_wr_ack             (host_amst_wr_ack           ),
  .amst_wr_bretid          (host_amst_wr_bretid        ),
  .amst_wr_bresp           (host_amst_wr_bresp         ),
  .amst_wr_bvalid          (host_amst_wr_bvalid        ),
  .amst_wr_bready          (host_amst_wr_bready        ),
  .raddr_tseq_full         (mrp_addr_tseq_full         ),
  .raddr_tseq_din          (mrp_addr_tseq_din          ),
  .raddr_tseq_push         (mrp_addr_tseq_push         ),
  .secu_tseq_full          (m2h_secu_tseq_full         ),
  .secu_tseq_din           (m2h_secu_tseq_din          ),
  .secu_tseq_push          (m2h_secu_tseq_push         ),
  .cryp_tseq_full          (mrp_cryp_tseq_full         ),
  .cryp_tseq_din           (mrp_cryp_tseq_din          ),
  .cryp_tseq_push          (mrp_cryp_tseq_push         ),
  .waddr_tseq_full         (hwp_addr_tseq_full         ),
  .waddr_tseq_din          (hwp_addr_tseq_din          ),
  .waddr_tseq_push         (hwp_addr_tseq_push         ),
  .done_tseq_full          (m2h_done_tseq_full         ),
  .done_tseq_din           (m2h_done_tseq_din          ),
  .done_tseq_push          (m2h_done_tseq_push         ),
  .flow_tseq_suspd         (csr_nvmrd_suspd_ack        ),
  .rbuserr_tseq_full       (mrd_buserr_tseq_full       ),
  .rbuserr_tseq_din        (mrd_buserr_tseq_din        ),
  .rbuserr_tseq_push       (mrd_buserr_tseq_push       ),
  .pierr_tseq_full         (m2h_pierr_tseq_full        ),
  .pierr_tseq_din          (m2h_pierr_tseq_din         ),
  .pierr_tseq_push         (m2h_pierr_tseq_push        ),
  .wbuserr_tseq_full       (hwd_buserr_tseq_full       ),
  .wbuserr_tseq_din        (hwd_buserr_tseq_din        ),
  .wbuserr_tseq_push       (hwd_buserr_tseq_push       ),
  .rsmecc_tseq_full        (1'b0                       ),
  .rsmecc_tseq_din         (m2h_rsmecc_tseq_din        ),
  .rsmecc_tseq_push        (m2h_rsmecc_tseq_push       ),
  .wsmecc_tseq_full        (1'b0                       ),
  .wsmecc_tseq_din         (m2h_wsmecc_tseq_din        ),
  .wsmecc_tseq_push        (m2h_wsmecc_tseq_push       ),
  .xsmecc_tseq_full        (1'b0                       ),
  .xsmecc_tseq_din         (m2h_xsmecc_tseq_din        ),
  .xsmecc_tseq_push        (m2h_xsmecc_tseq_push       ),
  .rabdn_tseq_full         (mrd_abdn_tseq_full         ),
  .rabdn_tseq_din          (mrd_abdn_tseq_din          ),
  .rabdn_tseq_push         (mrd_abdn_tseq_push         ),
  .pabdn_tseq_full         (m2h_abdn_tseq_full         ),
  .pabdn_tseq_din          (m2h_abdn_tseq_din          ),
  .pabdn_tseq_push         (m2h_abdn_tseq_push         ),
  .wabdn_tseq_full         (hwd_abdn_tseq_full         ),
  .wabdn_tseq_din          (hwd_abdn_tseq_din          ),
  .wabdn_tseq_push         (hwd_abdn_tseq_push         ),
  .cryp_arb_req            (m2h_cryp_arb_req           ),
  .cryp_arb_ack            (m2h_cryp_arb_ack           ),
  .cryp_hwcfg_data         (m2h_cryp_hwcfg_data        ),
  .cryp_hwcfg_req          (m2h_cryp_hwcfg_req         ),
  .cryp_hwcfg_ack          (m2h_cryp_hwcfg_ack         ),
  .cryp_drv_data           (m2h_cryp_drv_data          ),
  .cryp_drv_vld            (m2h_cryp_drv_vld           ),
  .cryp_drv_rdy            (m2h_cryp_drv_rdy           ),
  .cryp_load_data          (m2h_cryp_load_data         ),
  .cryp_load_vld           (m2h_cryp_load_vld          ),
  .cryp_load_rdy           (m2h_cryp_load_rdy          ),
  .cryp_tw_data            (m2h_cryp_tw_data           ),
  .cryp_tw_mem_id          (m2h_cryp_tw_mem_id         ),
  .cryp_tw_algo            (m2h_cryp_tw_algo           ),
  .cryp_tw_key_id          (m2h_cryp_tw_key_id         ),
  .cryp_tw_push            (m2h_cryp_tw_push           ),
  .pichk_arb_req           (m2h_pichk_arb_req          ),
  .pichk_arb_ack           (m2h_pichk_arb_ack          ),
  .pichk_cfg_data          (m2h_pichk_cfg_data         ),
  .pichk_cfg_req           (m2h_pichk_cfg_req          ),
  .pichk_cfg_ack           (m2h_pichk_cfg_ack          ),
  .pichk_drv_data          (m2h_pichk_drv_data         ),
  .pichk_drv_ismt          (m2h_pichk_drv_ismt         ),
  .pichk_drv_vld           (m2h_pichk_drv_vld          ),
  .pichk_drv_rdy           (m2h_pichk_drv_rdy          ),
  .pichk_load_data         (m2h_pichk_load_data        ),
  .pichk_load_ismt         (m2h_pichk_load_ismt        ),
  .pichk_load_vld          (m2h_pichk_load_vld         ),
  .pichk_load_rdy          (m2h_pichk_load_rdy         ),
  .pichk_stat_data         (m2h_pichk_stat_data        ),
  .pichk_stat_vld          (m2h_pichk_stat_vld         ),
  .pichk_stat_rdy          (m2h_pichk_stat_rdy         ),
  .expt_wbuf_tseq_full1    (cmpr_mbuf_tseq_full        ),
  .expt_wbuf_tseq_full2    (copy_wbuf_tseq_full        ),
  .expt_wbuf_tseq_din      (m2h_expt_wbuf_tseq_din     ),
  .expt_wbuf_tseq_lbaidx   (m2h_expt_wbuf_tseq_lbaidx  ),
  .expt_wbuf_tseq_lbasz    (m2h_expt_wbuf_tseq_lbasz   ),
  .expt_wbuf_tseq_push1    (cmpr_mbuf_tseq_push        ),
  .expt_wbuf_tseq_push2    (copy_wbuf_tseq_push        ),
  .expt_wbuf_tseq_cnfm1    (cmpr_mbuf_tseq_cnfm        ),
  .expt_wbuf_tseq_cnfm2    (copy_wbuf_tseq_cnfm        ),
  .expt_wbuf_pop_arb_req1  (cmpr_mbuf_pop_arb_req      ),
  .expt_wbuf_pop_arb_req2  (copy_wbuf_pop_arb_req      ),
  .expt_wbuf_pop_arb_ack1  (cmpr_mbuf_pop_arb_ack      ),
  .expt_wbuf_pop_arb_ack2  (copy_wbuf_pop_arb_ack      ),
  .expt_wbuf_pop_seg1      (cmpr_mbuf_pop_seg          ),
  .expt_wbuf_pop_seg2      (copy_wbuf_pop_seg          ),
  .expt_wbuf_pop_en1       (cmpr_mbuf_pop_en           ),
  .expt_wbuf_pop_en2       (copy_wbuf_pop_en           ),
  .expt_wbuf_pop_data      (m2h_expt_wbuf_pop_data     ),
  .expt_wbuf_pop_parity    (m2h_expt_wbuf_pop_parity   ),
  .expt_wbuf_pop_eccsts    (m2h_expt_wbuf_pop_eccsts   ),
  .expt_wbuf_pop_dvld1     (cmpr_mbuf_pop_dvld         ),
  .expt_wbuf_pop_dvld2     (copy_wbuf_pop_dvld         ),
  .expt_wbuf_pop_ord_sel1  (cmpr_mbuf_pop_ord_sel      ),
  .expt_wbuf_pop_ord_sel2  (copy_wbuf_pop_ord_sel      ),
  .expt_wbuf_pop_ord_empty (m2h_expt_wbuf_pop_ord_empty),
  .expt_wbuf_seg_rls_en1   (cmpr_mbuf_seg_rls_en       ),
  .expt_wbuf_seg_rls_en2   (copy_wbuf_seg_rls_en       ),
  .expt_wbuf_seg_rls_idx1  (cmpr_mbuf_seg_rls_idx      ),
  .expt_wbuf_seg_rls_idx2  (copy_wbuf_seg_rls_idx      ),
  .rbuf_sram_waddr         (m2h_rbuf_sram_waddr        ),
  .rbuf_sram_wdata         (m2h_rbuf_sram_wdata        ),
  .rbuf_sram_we            (m2h_rbuf_sram_we           ),
  .rbuf_sram_raddr         (m2h_rbuf_sram_raddr        ),
  .rbuf_sram_re            (m2h_rbuf_sram_re           ),
  .rbuf_sram_rdata         (m2h_rbuf_sram_rdata        ),
  .rbuf_sram_ecc_error     (m2h_rbuf_sram_ecc_error    ),
  .wbuf_sram_waddr         (m2h_wbuf_sram_waddr        ),
  .wbuf_sram_wdata         (m2h_wbuf_sram_wdata        ),
  .wbuf_sram_we            (m2h_wbuf_sram_we           ),
  .wbuf_sram_raddr         (m2h_wbuf_sram_raddr        ),
  .wbuf_sram_re            (m2h_wbuf_sram_re           ),
  .wbuf_sram_rdata         (m2h_wbuf_sram_rdata        ),
  .wbuf_sram_ecc_error     (m2h_wbuf_sram_ecc_error    ),
  .dixmt_sram_waddr        (m2h_dixmt_sram_waddr       ),
  .dixmt_sram_wdata        (m2h_dixmt_sram_wdata       ),
  .dixmt_sram_we           (m2h_dixmt_sram_we          ),
  .dixmt_sram_raddr        (m2h_dixmt_sram_raddr       ),
  .dixmt_sram_re           (m2h_dixmt_sram_re          ),
  .dixmt_sram_rdata        (m2h_dixmt_sram_rdata       ),
  .dixmt_sram_ecc_error    (m2h_dixmt_sram_ecc_error   ),
  .sigmon_proc_ok_dmacid   (sigmon_m2h_proc_dmacid     ),
  .sigmon_proc_ok_lbaidx   (sigmon_m2h_proc_lbaidx     ),
  .scfg_max_burst_size_h   (csr_max_burst_size_h       ),
  .scfg_max_burst_size_m   (csr_max_burst_size_m       ),
  .clk                     (clk                        ),
  .rst_n                   (rst_n                      )
);

nvmc_dma_dp_cmpr #(
  .IBUF_TSEQ_DEP (8)
) mvh_compare (
  .ibuf0_pop_arb_req   (cmpr_mbuf_pop_arb_req      ),
  .ibuf0_pop_arb_ack   (cmpr_mbuf_pop_arb_ack      ),
  .ibuf0_pop_seg       (cmpr_mbuf_pop_seg          ),
  .ibuf0_pop_en        (cmpr_mbuf_pop_en           ),
  .ibuf0_pop_data      (m2h_expt_wbuf_pop_data     ),
  .ibuf0_pop_parity    (m2h_expt_wbuf_pop_parity   ),
  .ibuf0_pop_eccsts    (m2h_expt_wbuf_pop_eccsts   ),
  .ibuf0_pop_dvld      (cmpr_mbuf_pop_dvld         ),
  .ibuf0_pop_ord_sel   (cmpr_mbuf_pop_ord_sel      ),
  .ibuf0_pop_ord_empty (m2h_expt_wbuf_pop_ord_empty),
  .ibuf0_seg_rls_idx   (cmpr_mbuf_seg_rls_idx      ),
  .ibuf0_seg_rls_en    (cmpr_mbuf_seg_rls_en       ),
  .ibuf1_pop_arb_req   (cmpr_hbuf_pop_arb_req      ),
  .ibuf1_pop_arb_ack   (cmpr_hbuf_pop_arb_ack      ),
  .ibuf1_pop_seg       (cmpr_hbuf_pop_seg          ),
  .ibuf1_pop_en        (cmpr_hbuf_pop_en           ),
  .ibuf1_pop_data      (h2m_expt_wbuf_pop_data     ),
  .ibuf1_pop_parity    (h2m_expt_wbuf_pop_parity   ),
  .ibuf1_pop_eccsts    (h2m_expt_wbuf_pop_eccsts   ),
  .ibuf1_pop_dvld      (cmpr_hbuf_pop_dvld         ),
  .ibuf1_pop_ord_sel   (cmpr_hbuf_pop_ord_sel      ),
  .ibuf1_pop_ord_empty (h2m_expt_wbuf_pop_ord_empty),
  .ibuf1_seg_rls_idx   (cmpr_hbuf_seg_rls_idx      ),
  .ibuf1_seg_rls_en    (cmpr_hbuf_seg_rls_en       ),
  .ibuf0_tseq_full     (cmpr_mbuf_tseq_full        ),
  .ibuf0_tseq_din      (m2h_expt_wbuf_tseq_din     ),
  .ibuf0_tseq_lbaidx   (m2h_expt_wbuf_tseq_lbaidx  ),
  .ibuf0_tseq_lbasz    (m2h_expt_wbuf_tseq_lbasz   ),
  .ibuf0_tseq_push     (cmpr_mbuf_tseq_push        ),
  .ibuf0_tseq_cnfm     (cmpr_mbuf_tseq_cnfm        ),
  .ibuf1_tseq_full     (cmpr_hbuf_tseq_full        ),
  .ibuf1_tseq_din      (h2m_expt_wbuf_tseq_din     ),
  .ibuf1_tseq_lbaidx   (h2m_expt_wbuf_tseq_lbaidx  ),
  .ibuf1_tseq_lbasz    (h2m_expt_wbuf_tseq_lbasz   ),
  .ibuf1_tseq_push     (cmpr_hbuf_tseq_push        ),
  .ibuf1_tseq_cnfm     (cmpr_hbuf_tseq_cnfm        ),
  .sm0ecc_tseq_full    (1'b0                       ),
  .sm0ecc_tseq_din     (mvh_sm0ecc_tseq_din        ),
  .sm0ecc_tseq_push    (mvh_sm0ecc_tseq_push       ),
  .sm1ecc_tseq_full    (1'b0                       ),
  .sm1ecc_tseq_din     (mvh_sm1ecc_tseq_din        ),
  .sm1ecc_tseq_push    (mvh_sm1ecc_tseq_push       ),
  .cmpr_tseq_full      (mvh_cmpr_tseq_full         ),
  .cmpr_tseq_din       (mvh_cmpr_tseq_din          ),
  .cmpr_tseq_push      (mvh_cmpr_tseq_push         ),
  .abdn_tseq_full      (mvh_abdn_tseq_full         ),
  .abdn_tseq_din       (mvh_abdn_tseq_din          ),
  .abdn_tseq_push      (mvh_abdn_tseq_push         ),
  .clk                 (clk                        ),
  .rst_n               (rst_n                      )
);

nvmc_dma_status_engine u_status_engine (
  .start_tseq_full (start_tseq_full),
  .start_tseq_push (start_tseq_push),
  .start_tseq_din (start_tseq_din),
  .start_onsite_cid (start_onsite_cid),
  .start_onsite_push (start_onsite_push),
  .start_ldma_busy (start_ldma_busy),
  .start_wcdma_busy (start_wcdma_busy),
  .vckerr_tseq_full (vckerr_tseq_full),
  .vckerr_tseq_push (vckerr_tseq_push),
  .vckerr_tseq_din (vckerr_tseq_din),
  .mrs_buserr_tseq_full (mrs_buserr_tseq_full),
  .mrs_buserr_tseq_push (mrs_buserr_tseq_push),
  .mrs_buserr_tseq_din (mrs_buserr_tseq_din),
  .mrs_buserr_fch_idx (mrs_buserr_fch_idx),
  .hrp_buserr_tseq_full (hrp_buserr_tseq_full),
  .hrp_buserr_tseq_push (hrp_buserr_tseq_push),
  .hrp_buserr_tseq_din (hrp_buserr_tseq_din),
  .hwp_buserr_tseq_full (hwp_buserr_tseq_full),
  .hwp_buserr_tseq_push (hwp_buserr_tseq_push),
  .hwp_buserr_tseq_din (hwp_buserr_tseq_din),
  .mrp_buserr_tseq_full (mrp_buserr_tseq_full),
  .mrp_buserr_tseq_push (mrp_buserr_tseq_push),
  .mrp_buserr_tseq_din (mrp_buserr_tseq_din),
  .mwp_buserr_tseq_full (mwp_buserr_tseq_full),
  .mwp_buserr_tseq_push (mwp_buserr_tseq_push),
  .mwp_buserr_tseq_din (mwp_buserr_tseq_din),
  .hrd_buserr_tseq_full (hrd_buserr_tseq_full),
  .hrd_buserr_tseq_push (hrd_buserr_tseq_push),
  .hrd_buserr_tseq_din (hrd_buserr_tseq_din),
  .mwd_buserr_tseq_full (mwd_buserr_tseq_full),
  .mwd_buserr_tseq_push (mwd_buserr_tseq_push),
  .mwd_buserr_tseq_din (mwd_buserr_tseq_din),
  .mrd_buserr_tseq_full (mrd_buserr_tseq_full),
  .mrd_buserr_tseq_push (mrd_buserr_tseq_push),
  .mrd_buserr_tseq_din (mrd_buserr_tseq_din),
  .hwd_buserr_tseq_full (hwd_buserr_tseq_full),
  .hwd_buserr_tseq_push (hwd_buserr_tseq_push),
  .hwd_buserr_tseq_din (hwd_buserr_tseq_din),
  .hrp_ptrerr_tseq_full (hrp_ptrerr_tseq_full),
  .hrp_ptrerr_tseq_push (hrp_ptrerr_tseq_push),
  .hrp_ptrerr_tseq_din (hrp_ptrerr_tseq_din),
  .hrp_ptrdone_set (hrp_ptrdone_set),
  .hrp_ptrdone_dmacid (hrp_ptrdone_dmacid),
  .hwp_ptrerr_tseq_full (hwp_ptrerr_tseq_full),
  .hwp_ptrerr_tseq_push (hwp_ptrerr_tseq_push),
  .hwp_ptrerr_tseq_din (hwp_ptrerr_tseq_din),
  .hwp_ptrdone_set (hwp_ptrdone_set),
  .hwp_ptrdone_dmacid (hwp_ptrdone_dmacid),
  .mrp_ptrerr_tseq_full (mrp_ptrerr_tseq_full),
  .mrp_ptrerr_tseq_push (mrp_ptrerr_tseq_push),
  .mrp_ptrerr_tseq_din (mrp_ptrerr_tseq_din),
  .mwp_ptrerr_tseq_full (mwp_ptrerr_tseq_full),
  .mwp_ptrerr_tseq_push (mwp_ptrerr_tseq_push),
  .mwp_ptrerr_tseq_din (mwp_ptrerr_tseq_din),
  .h2m_pierr_tseq_full (h2m_pierr_tseq_full),
  .h2m_pierr_tseq_push (h2m_pierr_tseq_push),
  .h2m_pierr_tseq_din (h2m_pierr_tseq_din),
  .m2h_pierr_tseq_full (m2h_pierr_tseq_full),
  .m2h_pierr_tseq_push (m2h_pierr_tseq_push),
  .m2h_pierr_tseq_din (m2h_pierr_tseq_din),
  .h2m_rsmecc_tseq_din (h2m_rsmecc_tseq_din),
  .h2m_rsmecc_tseq_push (h2m_rsmecc_tseq_push),
  .h2m_wsmecc_tseq_din (h2m_wsmecc_tseq_din),
  .h2m_wsmecc_tseq_push (h2m_wsmecc_tseq_push),
  .m2h_rsmecc_tseq_din (m2h_rsmecc_tseq_din),
  .m2h_rsmecc_tseq_push (m2h_rsmecc_tseq_push),
  .m2h_wsmecc_tseq_din (m2h_wsmecc_tseq_din),
  .m2h_wsmecc_tseq_push (m2h_wsmecc_tseq_push),
  .m2h_xsmecc_tseq_din (m2h_xsmecc_tseq_din),
  .m2h_xsmecc_tseq_push (m2h_xsmecc_tseq_push),
  .mvh_sm0ecc_tseq_din (mvh_sm0ecc_tseq_din),
  .mvh_sm0ecc_tseq_push (mvh_sm0ecc_tseq_push),
  .mvh_sm1ecc_tseq_din (mvh_sm1ecc_tseq_din),
  .mvh_sm1ecc_tseq_push (mvh_sm1ecc_tseq_push),
  .mvh_cmpr_tseq_full (mvh_cmpr_tseq_full),
  .mvh_cmpr_tseq_push (mvh_cmpr_tseq_push),
  .mvh_cmpr_tseq_din (mvh_cmpr_tseq_din),
  .h2m_done_tseq_full (h2m_done_tseq_full),
  .h2m_done_tseq_push (h2m_done_tseq_push),
  .h2m_done_tseq_din (h2m_done_tseq_din),
  .m2h_done_tseq_full (m2h_done_tseq_full),
  .m2h_done_tseq_push (m2h_done_tseq_push),
  .m2h_done_tseq_din (m2h_done_tseq_din),
  .csr_ctrlx_cc_en (csr_ctrlx_cc_en),
  .ctrlx_pmr_health_err (ctrlx_pmr_health_err),
  .hwp_pmr_target_push (hwp_pmr_target_push),
  .csr_nvme_sqx_en (csr_nvme_sqx_en),
  .nvmwr_err_ocurd (nvmwr_err_ocurd),
  .nvmwr_err_efsrc (nvmwr_err_efsrc),
  .nvmrd_err_ocurd (nvmrd_err_ocurd),
  .nvmrd_err_efsrc (nvmrd_err_efsrc),
  .hrp_abdn_tseq_full (hrp_abdn_tseq_full),
  .hrp_abdn_tseq_push (hrp_abdn_tseq_push),
  .hrp_abdn_tseq_din (hrp_abdn_tseq_din),
  .hwp_abdn_tseq_full (hwp_abdn_tseq_full),
  .hwp_abdn_tseq_push (hwp_abdn_tseq_push),
  .hwp_abdn_tseq_din (hwp_abdn_tseq_din),
  .mrp_abdn_tseq_full (mrp_abdn_tseq_full),
  .mrp_abdn_tseq_push (mrp_abdn_tseq_push),
  .mrp_abdn_tseq_din (mrp_abdn_tseq_din),
  .mwp_abdn_tseq_full (mwp_abdn_tseq_full),
  .mwp_abdn_tseq_push (mwp_abdn_tseq_push),
  .mwp_abdn_tseq_din (mwp_abdn_tseq_din),
  .hrd_abdn_tseq_full (hrd_abdn_tseq_full),
  .hrd_abdn_tseq_push (hrd_abdn_tseq_push),
  .hrd_abdn_tseq_din (hrd_abdn_tseq_din),
  .h2m_abdn_tseq_full (h2m_abdn_tseq_full),
  .h2m_abdn_tseq_push (h2m_abdn_tseq_push),
  .h2m_abdn_tseq_din (h2m_abdn_tseq_din),
  .mwd_abdn_tseq_full (mwd_abdn_tseq_full),
  .mwd_abdn_tseq_push (mwd_abdn_tseq_push),
  .mwd_abdn_tseq_din (mwd_abdn_tseq_din),
  .mrd_abdn_tseq_full (mrd_abdn_tseq_full),
  .mrd_abdn_tseq_push (mrd_abdn_tseq_push),
  .mrd_abdn_tseq_din (mrd_abdn_tseq_din),
  .m2h_abdn_tseq_full (m2h_abdn_tseq_full),
  .m2h_abdn_tseq_push (m2h_abdn_tseq_push),
  .m2h_abdn_tseq_din (m2h_abdn_tseq_din),
  .hwd_abdn_tseq_full (hwd_abdn_tseq_full),
  .hwd_abdn_tseq_push (hwd_abdn_tseq_push),
  .hwd_abdn_tseq_din (hwd_abdn_tseq_din),
  .mvh_abdn_tseq_full (mvh_abdn_tseq_full),
  .mvh_abdn_tseq_push (mvh_abdn_tseq_push),
  .mvh_abdn_tseq_din (mvh_abdn_tseq_din),
  .hrp_wdup_tseq_full (hrp_wdup_tseq_full),
  .hrp_wdup_tseq_push (hrp_wdup_tseq_push),
  .hrp_wdup_tseq_din (hrp_wdup_tseq_din),
  .hwp_wdup_tseq_full (hwp_wdup_tseq_full),
  .hwp_wdup_tseq_push (hwp_wdup_tseq_push),
  .hwp_wdup_tseq_din (hwp_wdup_tseq_din),
  .mrp_wdup_tseq_full (mrp_wdup_tseq_full),
  .mrp_wdup_tseq_push (mrp_wdup_tseq_push),
  .mrp_wdup_tseq_din (mrp_wdup_tseq_din),
  .mwp_wdup_tseq_full (mwp_wdup_tseq_full),
  .mwp_wdup_tseq_push (mwp_wdup_tseq_push),
  .mwp_wdup_tseq_din (mwp_wdup_tseq_din),
  .csr_rpt_nvmwrx_valid (csr_rpt_nvmwrx_valid),
  .csr_rpt_nvmwrx_more (csr_rpt_nvmwrx_more),
  .csr_rpt_nvmwrx_status (csr_rpt_nvmwrx_status),
  .csr_rpt_nvmwrx_dmacid (csr_rpt_nvmwrx_dmacid),
  .csr_rpt_nvmwrx_ready (csr_rpt_nvmwrx_ready),
  .csr_rpt_nvmwrx_clear (csr_rpt_nvmwrx_clear),
  .csr_rpt_nvmwrx_busy (csr_rpt_nvmwrx_busy),
  .csr_rpt_nvmrdx_valid (csr_rpt_nvmrdx_valid),
  .csr_rpt_nvmrdx_more (csr_rpt_nvmrdx_more),
  .csr_rpt_nvmrdx_status (csr_rpt_nvmrdx_status),
  .csr_rpt_nvmrdx_dmacid (csr_rpt_nvmrdx_dmacid),
  .csr_rpt_nvmrdx_ready (csr_rpt_nvmrdx_ready),
  .csr_rpt_nvmrdx_clear (csr_rpt_nvmrdx_clear),
  .csr_rpt_nvmrdx_busy (csr_rpt_nvmrdx_busy),
  .clk (clk),
  .rst_n (rst_n),
  .descr_amst_wr_req (descr_amst_wr_req),
  .descr_amst_wr_ack (descr_amst_wr_ack),
  .descr_amst_wr_addr (descr_amst_wr_addr),
  .descr_amst_wr_size (descr_amst_wr_size),
  .descr_amst_wr_intid (descr_amst_wr_intid),
  .descr_amst_wr_wuser (descr_amst_wr_wuser),
  .descr_amst_wr_data (descr_amst_wr_data),
  .descr_amst_wr_bvalid (descr_amst_wr_bvalid),
  .descr_amst_wr_bretid (descr_amst_wr_bretid),
  .descr_amst_wr_bresp (descr_amst_wr_bresp),
  .descr_amst_wr_bready (descr_amst_wr_bready),
  .retn_tseq_full (retn_tseq_full),
  .retn_tseq_push (retn_tseq_push),
  .retn_tseq_din (retn_tseq_din),
  .csr_nvmwr_suspd_ack (csr_nvmwr_suspd_ack),
  .csr_nvmrd_suspd_ack (csr_nvmrd_suspd_ack),
  .dmacq_full (dmacq_full),
  .dmacq_push (dmacq_push),
  .dmacq_info (dmacq_info),
  .dmacq_rls_info (dmacq_rls_info),
  .dmacq_rls_vld (dmacq_rls_vld),
  .dmacq_rls_rdy (dmacq_rls_rdy),
  .hww_stat_full (hww_stat_full),
  .hww_stat_push (hww_stat_push),
  .hww_stat_cmd_id (hww_stat_cmd_id),
  .hww_stat_push_data (hww_stat_push_data)
);


nvmc_dma_bus_rd_arb #(
  .INTIDW (HRBUS_INTIDW ),
  .USERW  (HPRPSGL_USERW),
  .DATAW  (DATAW        )
) arb_for_prpsgl_rbus (
  .aslv0_rd_req    (hrp_bus_rd_req       ),
  .aslv0_rd_ack    (hrp_bus_rd_ack       ),
  .aslv0_rd_addr   (hrp_bus_rd_addr      ),
  .aslv0_rd_size   (hrp_bus_rd_size      ),
  .aslv0_rd_intid  (hrp_bus_rd_intid     ),
  .aslv0_rd_aruser (hrp_bus_rd_aruser    ),
  .aslv0_rd_avail  (hrp_bus_rd_avail     ),
  .aslv0_rd_cnsum  (hrp_bus_rd_cnsum     ),
  .aslv0_rd_ruser  (hrp_bus_rd_ruser     ),
  .aslv0_rd_data   (hrp_bus_rd_data      ),
  .aslv0_rd_parity (hrp_bus_rd_parity    ),
  .aslv0_rd_resp   (hrp_bus_rd_resp      ),
  .aslv0_rd_retid  (hrp_bus_rd_retid     ),
  .aslv0_rd_eop    (hrp_bus_rd_eop       ),
  .aslv1_rd_req    (hwp_bus_rd_req       ),
  .aslv1_rd_ack    (hwp_bus_rd_ack       ),
  .aslv1_rd_addr   (hwp_bus_rd_addr      ),
  .aslv1_rd_size   (hwp_bus_rd_size      ),
  .aslv1_rd_intid  (hwp_bus_rd_intid     ),
  .aslv1_rd_aruser (hwp_bus_rd_aruser    ),
  .aslv1_rd_avail  (hwp_bus_rd_avail     ),
  .aslv1_rd_cnsum  (hwp_bus_rd_cnsum     ),
  .aslv1_rd_ruser  (hwp_bus_rd_ruser     ),
  .aslv1_rd_data   (hwp_bus_rd_data      ),
  .aslv1_rd_parity (hwp_bus_rd_parity    ),
  .aslv1_rd_resp   (hwp_bus_rd_resp      ),
  .aslv1_rd_retid  (hwp_bus_rd_retid     ),
  .aslv1_rd_eop    (hwp_bus_rd_eop       ),
  .amst_rd_req     (prpsgl_amst_rd_req   ),
  .amst_rd_ack     (prpsgl_amst_rd_ack   ),
  .amst_rd_addr    (prpsgl_amst_rd_addr  ),
  .amst_rd_size    (prpsgl_amst_rd_size  ),
  .amst_rd_intid   (prpsgl_amst_rd_intid ),
  .amst_rd_aruser  (prpsgl_amst_rd_aruser),
  .amst_rd_avail   (prpsgl_amst_rd_avail ),
  .amst_rd_cnsum   (prpsgl_amst_rd_ready ),
  .amst_rd_ruser   (prpsgl_amst_rd_ruser ),
  .amst_rd_data    (prpsgl_amst_rd_data  ),
  .amst_rd_parity   ({(DATAW/8){1'b0}}    ),
  .amst_rd_resp  (prpsgl_amst_rd_resp ),
  .amst_rd_retid (prpsgl_amst_rd_retid),
  .amst_rd_eop   (prpsgl_amst_rd_eop  ),
  .clk           (clk                 ),
  .rst_n         (rst_n               )
);

nvmc_dma_bus_rd_arb #(
  .INTIDW (MRBUS_INTIDW),
  .USERW  (MRBUS_USERW ),
  .DATAW  (DESCW       )
) arb_for_buflk_rbus (
  .aslv0_rd_req    (mrp_bus_rd_req      ),
  .aslv0_rd_ack    (mrp_bus_rd_ack      ),
  .aslv0_rd_addr   (mrp_bus_rd_addr     ),
  .aslv0_rd_size   (mrp_bus_rd_size     ),
  .aslv0_rd_intid  (mrp_bus_rd_intid    ),
  .aslv0_rd_aruser (mrp_bus_rd_aruser   ),
  .aslv0_rd_avail  (mrp_bus_rd_avail    ),
  .aslv0_rd_cnsum  (mrp_bus_rd_cnsum    ),
  .aslv0_rd_ruser  (),
  .aslv0_rd_data   (mrp_bus_rd_data     ),
  .aslv0_rd_parity (mrp_bus_rd_parity   ),
  .aslv0_rd_resp   (mrp_bus_rd_resp     ),
  .aslv0_rd_retid  (mrp_bus_rd_retid    ),
  .aslv0_rd_eop    (mrp_bus_rd_eop      ),
  .aslv1_rd_req    (mwp_bus_rd_req      ),
  .aslv1_rd_ack    (mwp_bus_rd_ack      ),
  .aslv1_rd_addr   (mwp_bus_rd_addr     ),
  .aslv1_rd_size   (mwp_bus_rd_size     ),
  .aslv1_rd_intid  (mwp_bus_rd_intid    ),
  .aslv1_rd_aruser (mwp_bus_rd_aruser   ),
  .aslv1_rd_avail  (mwp_bus_rd_avail    ),
  .aslv1_rd_cnsum  (mwp_bus_rd_cnsum    ),
  .aslv1_rd_ruser  (),
  .aslv1_rd_data   (mwp_bus_rd_data     ),
  .aslv1_rd_parity (mwp_bus_rd_parity   ),
  .aslv1_rd_resp   (mwp_bus_rd_resp     ),
  .aslv1_rd_retid  (mwp_bus_rd_retid    ),
  .aslv1_rd_eop    (mwp_bus_rd_eop      ),
  .amst_rd_req     (buflk_amst_rd_req   ),
  .amst_rd_ack     (buflk_amst_rd_ack   ),
  .amst_rd_addr    (buflk_amst_rd_addr  ),
  .amst_rd_size    (buflk_amst_rd_size  ),
  .amst_rd_intid   (buflk_amst_rd_intid ),
  .amst_rd_aruser  (buflk_amst_rd_aruser),
  .amst_rd_avail   (buflk_amst_rd_avail ),
  .amst_rd_cnsum   (buflk_amst_rd_ready ),
  .amst_rd_ruser   ({MRBUS_USERW{1'b0}} ),
  .amst_rd_data    (buflk_amst_rd_data  ),
  .amst_rd_parity   ({(DESCW/8){1'b0}}    ),
  .amst_rd_resp  (buflk_amst_rd_resp ),
  .amst_rd_retid (buflk_amst_rd_retid),
  .amst_rd_eop   (buflk_amst_rd_eop  ),
  .clk           (clk                ),
  .rst_n         (rst_n              )
);


`ifdef D_NVMC_DMA_VZ_FAKE_PROC

nvmc_dma_fake_proc_eng #(
  .CFGW       (PICHK_CFGW),
  .STATW      (5         ),
  .DATAW      (DATAW     ),
  .PIPE_DEPTH (2         )
) h2m_pichk_wrapper (
  .arb_req   (h2m_pichk_arb_req  ),
  .arb_ack   (h2m_pichk_arb_ack  ),
  .cfg_req   (h2m_pichk_cfg_req  ),
  .cfg_ack   (h2m_pichk_cfg_ack  ),
  .cfg_data  (h2m_pichk_cfg_data ),
  .drv_vld   (h2m_pichk_drv_vld  ),
  .drv_rdy   (h2m_pichk_drv_rdy  ),
  .drv_ismt  (h2m_pichk_drv_ismt ),
  .drv_data  (h2m_pichk_drv_data ),
  .load_vld  (h2m_pichk_load_vld ),
  .load_rdy  (h2m_pichk_load_rdy ),
  .load_ismt (h2m_pichk_load_ismt),
  .load_data (h2m_pichk_load_data),
  .stat_vld  (h2m_pichk_stat_vld ),
  .stat_rdy  (h2m_pichk_stat_rdy ),
  .stat_data (h2m_pichk_stat_data),
  .clk       (clk                ),
  .rst_n     (rst_n              )
);

`else


nvmc_pichk_top #(
  .DWIDTH (DATAW)
) h2m_pichk_wrapper (
  .pi_req_0          (h2m_pichk_arb_req  ),
  .pi_req_info_0     (h2m_pichk_cfg_data ),
  .pi_ack_0          (h2m_pichk_arb_ack  ),
  .pi_din_0          (h2m_pichk_drv_data ),
  .pi_din_vld_0      (h2m_pichk_drv_vld  ),
  .pi_din_rdy_0      (h2m_pichk_drv_rdy  ),
  .pi_dout_0         (h2m_pichk_load_data),
  .pi_dout_vld_0     (h2m_pichk_load_vld ),
  .pi_dout_rdy_0     (h2m_pichk_load_rdy ),
  .pi_dout_md_indr_0 (h2m_pichk_load_ismt),
  .pichk_sts_data_0  (h2m_pichk_stat_data),
  .pichk_sts_vld_0   (h2m_pichk_stat_vld ),
  .pichk_sts_rdy_0   (h2m_pichk_stat_rdy ),
  .pi_req_1          (1'b0               ),
  .pi_req_info_1     ({PICHK_CFGW{1'b0}} ),
  .pi_ack_1          (),
  .pi_din_1          ({DATAW{1'b0}}      ),
  .pi_din_vld_1      (1'b0               ),
  .pi_din_rdy_1      (),
  .pi_dout_1         (),
  .pi_dout_vld_1     (),
  .pi_dout_rdy_1     (1'b0               ),
  .pi_dout_md_indr_1 (),
  .pichk_sts_data_1  (),
  .pichk_sts_vld_1   (),
  .pichk_sts_rdy_1   (1'b0               ),
  .clk               (clk                ),
  .rst_n             (rst_n              )
);

`endif




nvmc_dma_sram_top sram_top (
  .h2m_rbuf_sram_we          (h2m_rbuf_sram_we         ),
  .h2m_rbuf_sram_waddr       (h2m_rbuf_sram_waddr      ),
  .h2m_rbuf_sram_wdata       (h2m_rbuf_sram_wdata      ),
  .h2m_rbuf_sram_re          (h2m_rbuf_sram_re         ),
  .h2m_rbuf_sram_raddr       (h2m_rbuf_sram_raddr      ),
  .h2m_rbuf_sram_rdata       (h2m_rbuf_sram_rdata      ),
  .h2m_rbuf_sram_ecc_par_in  (h2m_rbuf_sram_ecc_par_in ),
  .h2m_rbuf_sram_ecc_bypass  (h2m_rbuf_sram_ecc_bypass ),
  .h2m_rbuf_sram_ecc_error   (h2m_rbuf_sram_ecc_error  ),
  .h2m_wbuf_sram_we          (h2m_wbuf_sram_we         ),
  .h2m_wbuf_sram_waddr       (h2m_wbuf_sram_waddr      ),
  .h2m_wbuf_sram_wdata       (h2m_wbuf_sram_wdata      ),
  .h2m_wbuf_sram_re          (h2m_wbuf_sram_re         ),
  .h2m_wbuf_sram_raddr       (h2m_wbuf_sram_raddr      ),
  .h2m_wbuf_sram_rdata       (h2m_wbuf_sram_rdata      ),
  .h2m_wbuf_sram_ecc_par_in  (h2m_wbuf_sram_ecc_par_in ),
  .h2m_wbuf_sram_ecc_bypass  (h2m_wbuf_sram_ecc_bypass ),
  .h2m_wbuf_sram_ecc_error   (h2m_wbuf_sram_ecc_error  ),
  .m2h_rbuf_sram_we          (m2h_rbuf_sram_we         ),
  .m2h_rbuf_sram_waddr       (m2h_rbuf_sram_waddr      ),
  .m2h_rbuf_sram_wdata       (m2h_rbuf_sram_wdata      ),
  .m2h_rbuf_sram_re          (m2h_rbuf_sram_re         ),
  .m2h_rbuf_sram_raddr       (m2h_rbuf_sram_raddr      ),
  .m2h_rbuf_sram_rdata       (m2h_rbuf_sram_rdata      ),
  .m2h_rbuf_sram_ecc_par_in  (m2h_rbuf_sram_ecc_par_in ),
  .m2h_rbuf_sram_ecc_bypass  (m2h_rbuf_sram_ecc_bypass ),
  .m2h_rbuf_sram_ecc_error   (m2h_rbuf_sram_ecc_error  ),
  .m2h_wbuf_sram_we          (m2h_wbuf_sram_we         ),
  .m2h_wbuf_sram_waddr       (m2h_wbuf_sram_waddr      ),
  .m2h_wbuf_sram_wdata       (m2h_wbuf_sram_wdata      ),
  .m2h_wbuf_sram_re          (m2h_wbuf_sram_re         ),
  .m2h_wbuf_sram_raddr       (m2h_wbuf_sram_raddr      ),
  .m2h_wbuf_sram_rdata       (m2h_wbuf_sram_rdata      ),
  .m2h_wbuf_sram_ecc_par_in  (m2h_wbuf_sram_ecc_par_in ),
  .m2h_wbuf_sram_ecc_bypass  (m2h_wbuf_sram_ecc_bypass ),
  .m2h_wbuf_sram_ecc_error   (m2h_wbuf_sram_ecc_error  ),
  .m2h_dixmt_sram_we         (m2h_dixmt_sram_we        ),
  .m2h_dixmt_sram_waddr      (m2h_dixmt_sram_waddr     ),
  .m2h_dixmt_sram_wdata      (m2h_dixmt_sram_wdata     ),
  .m2h_dixmt_sram_re         (m2h_dixmt_sram_re        ),
  .m2h_dixmt_sram_raddr      (m2h_dixmt_sram_raddr     ),
  .m2h_dixmt_sram_rdata      (m2h_dixmt_sram_rdata     ),
  .m2h_dixmt_sram_ecc_par_in (m2h_dixmt_sram_ecc_par_in),
  .m2h_dixmt_sram_ecc_bypass (m2h_dixmt_sram_ecc_bypass),
  .m2h_dixmt_sram_ecc_error  (m2h_dixmt_sram_ecc_error ),
  .hrd_dptr_sram_we          (hrp_dptr_sram_we         ),
  .hrd_dptr_sram_waddr       (hrp_dptr_sram_waddr      ),
  .hrd_dptr_sram_wdata       (hrp_dptr_sram_wdata      ),
  .hrd_dptr_sram_wbe         (hrp_dptr_sram_wbe        ),
  .hrd_dptr_sram_re          (hrp_dptr_sram_re         ),
  .hrd_dptr_sram_raddr       (hrp_dptr_sram_raddr      ),
  .hrd_dptr_sram_rdata       (hrp_dptr_sram_rdata      ),
  .hrd_dptr_sram_ecc_par_in  (hrp_dptr_sram_ecc_par_in ),
  .hrd_dptr_sram_ecc_bypass  (hrp_dptr_sram_ecc_bypass ),
  .hrd_dptr_sram_ecc_error   (hrp_dptr_sram_ecc_error  ),
  .hwr_dptr_sram_we          (hwp_dptr_sram_we         ),
  .hwr_dptr_sram_waddr       (hwp_dptr_sram_waddr      ),
  .hwr_dptr_sram_wdata       (hwp_dptr_sram_wdata      ),
  .hwr_dptr_sram_wbe         (hwp_dptr_sram_wbe        ),
  .hwr_dptr_sram_re          (hwp_dptr_sram_re         ),
  .hwr_dptr_sram_raddr       (hwp_dptr_sram_raddr      ),
  .hwr_dptr_sram_rdata       (hwp_dptr_sram_rdata      ),
  .hwr_dptr_sram_ecc_par_in  (hwp_dptr_sram_ecc_par_in ),
  .hwr_dptr_sram_ecc_bypass  (hwp_dptr_sram_ecc_bypass ),
  .hwr_dptr_sram_ecc_error   (hwp_dptr_sram_ecc_error  ),
  .hrd_mptr_sram_we          (hrp_mptr_sram_we         ),
  .hrd_mptr_sram_waddr       (hrp_mptr_sram_waddr      ),
  .hrd_mptr_sram_wdata       (hrp_mptr_sram_wdata      ),
  .hrd_mptr_sram_wbe         (hrp_mptr_sram_wbe        ),
  .hrd_mptr_sram_re          (hrp_mptr_sram_re         ),
  .hrd_mptr_sram_raddr       (hrp_mptr_sram_raddr      ),
  .hrd_mptr_sram_rdata       (hrp_mptr_sram_rdata      ),
  .hrd_mptr_sram_ecc_par_in  (hrp_mptr_sram_ecc_par_in ),
  .hrd_mptr_sram_ecc_bypass  (hrp_mptr_sram_ecc_bypass ),
  .hrd_mptr_sram_ecc_error   (hrp_mptr_sram_ecc_error  ),
  .hwr_mptr_sram_we          (hwp_mptr_sram_we         ),
  .hwr_mptr_sram_waddr       (hwp_mptr_sram_waddr      ),
  .hwr_mptr_sram_wdata       (hwp_mptr_sram_wdata      ),
  .hwr_mptr_sram_wbe         (hwp_mptr_sram_wbe        ),
  .hwr_mptr_sram_re          (hwp_mptr_sram_re         ),
  .hwr_mptr_sram_raddr       (hwp_mptr_sram_raddr      ),
  .hwr_mptr_sram_rdata       (hwp_mptr_sram_rdata      ),
  .hwr_mptr_sram_ecc_par_in  (hwp_mptr_sram_ecc_par_in ),
  .hwr_mptr_sram_ecc_bypass  (hwp_mptr_sram_ecc_bypass ),
  .hwr_mptr_sram_ecc_error   (hwp_mptr_sram_ecc_error  ),
  .slp                       (sram_slp                 ),
  .sd                        (sram_sd                  ),
  .dslplv                    (sram_dslplv              ),
  .dft_scan_en               (sram_dft_scan_en         ),
  .dft_mbist_mode            (sram_dft_mbist_mode      ),
  .dft_scan_mode             (sram_dft_scan_mode       ),
  .uhd2prf_rtsel             (sram_uhd2prf_rtsel       ),
  .uhd2prf_wtsel             (sram_uhd2prf_wtsel       ),
  .uhd2prf_mtsel             (sram_uhd2prf_mtsel       ),
  .clk                       (clk                      )
);





endmodule
