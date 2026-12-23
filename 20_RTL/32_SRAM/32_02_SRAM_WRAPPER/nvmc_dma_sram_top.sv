module nvmc_dma_sram_top #(
  parameter DPATH_RBUF_AW    = 9,
  parameter DPATH_RBUF_DW    = 512,
  parameter DPATH_RBUF_DEP   = 264,
  parameter DPATH_RBUF_ECCW  = 11,
  parameter DPATH_WBUF_AW    = 8,
  parameter DPATH_WBUF_DW    = 512,
  parameter DPATH_WBUF_DEP   = 132,
  parameter DPATH_WBUF_ECCW  = 11,
  parameter DPATH_DIXMT_AW   = 6,
  parameter DPATH_DIXMT_DW   = 512,
  parameter DPATH_DIXMT_DEP  = 64,
  parameter DPATH_DIXMT_ECCW = 11,
  parameter DPTR_AW          = 7,
  parameter DPTR_DW          = 512,
  parameter DPTR_DEP         = 68,
  parameter DPTR_ECCW        = 11,
  parameter MPTR_AW          = 3,
  parameter MPTR_DW          = 512,
  parameter MPTR_DEP         = 32,
  parameter MPTR_ECCW        = 11
) (
  input                         h2m_rbuf_sram_we,
  input  [DPATH_RBUF_AW-1:0]    h2m_rbuf_sram_waddr,
  input  [DPATH_RBUF_DW-1:0]    h2m_rbuf_sram_wdata,
  input                         h2m_rbuf_sram_re,
  input  [DPATH_RBUF_AW-1:0]    h2m_rbuf_sram_raddr,
  output [DPATH_RBUF_DW-1:0]    h2m_rbuf_sram_rdata,
  input  [DPATH_RBUF_ECCW-1:0]  h2m_rbuf_sram_ecc_par_in,
  input  [1:0]                  h2m_rbuf_sram_ecc_bypass,
  output [1:0]                  h2m_rbuf_sram_ecc_error,
  input                         h2m_wbuf_sram_we,
  input  [DPATH_WBUF_AW-1:0]    h2m_wbuf_sram_waddr,
  input  [DPATH_WBUF_DW-1:0]    h2m_wbuf_sram_wdata,
  input                         h2m_wbuf_sram_re,
  input  [DPATH_WBUF_AW-1:0]    h2m_wbuf_sram_raddr,
  output [DPATH_WBUF_DW-1:0]    h2m_wbuf_sram_rdata,
  input  [DPATH_WBUF_ECCW-1:0]  h2m_wbuf_sram_ecc_par_in,
  input  [1:0]                  h2m_wbuf_sram_ecc_bypass,
  output [1:0]                  h2m_wbuf_sram_ecc_error,
  input                         m2h_rbuf_sram_we,
  input  [DPATH_RBUF_AW-1:0]    m2h_rbuf_sram_waddr,
  input  [DPATH_RBUF_DW-1:0]    m2h_rbuf_sram_wdata,
  input                         m2h_rbuf_sram_re,
  input  [DPATH_RBUF_AW-1:0]    m2h_rbuf_sram_raddr,
  output [DPATH_RBUF_DW-1:0]    m2h_rbuf_sram_rdata,
  input  [DPATH_RBUF_ECCW-1:0]  m2h_rbuf_sram_ecc_par_in,
  input  [1:0]                  m2h_rbuf_sram_ecc_bypass,
  output [1:0]                  m2h_rbuf_sram_ecc_error,
  input                         m2h_wbuf_sram_we,
  input  [DPATH_WBUF_AW-1:0]    m2h_wbuf_sram_waddr,
  input  [DPATH_WBUF_DW-1:0]    m2h_wbuf_sram_wdata,
  input                         m2h_wbuf_sram_re,
  input  [DPATH_WBUF_AW-1:0]    m2h_wbuf_sram_raddr,
  output [DPATH_WBUF_DW-1:0]    m2h_wbuf_sram_rdata,
  input  [DPATH_WBUF_ECCW-1:0]  m2h_wbuf_sram_ecc_par_in,
  input  [1:0]                  m2h_wbuf_sram_ecc_bypass,
  output [1:0]                  m2h_wbuf_sram_ecc_error,
  input                         m2h_dixmt_sram_we,
  input  [DPATH_DIXMT_AW-1:0]   m2h_dixmt_sram_waddr,
  input  [DPATH_DIXMT_DW-1:0]   m2h_dixmt_sram_wdata,
  input                         m2h_dixmt_sram_re,
  input  [DPATH_DIXMT_AW-1:0]   m2h_dixmt_sram_raddr,
  output [DPATH_DIXMT_DW-1:0]   m2h_dixmt_sram_rdata,
  input  [DPATH_DIXMT_ECCW-1:0] m2h_dixmt_sram_ecc_par_in,
  input  [1:0]                  m2h_dixmt_sram_ecc_bypass,
  output [1:0]                  m2h_dixmt_sram_ecc_error,

  input                         hrd_dptr_sram_we,
  input  [DPTR_AW-1:0]          hrd_dptr_sram_waddr,
  input  [DPTR_DW-1:0]          hrd_dptr_sram_wdata,
  input  [DPTR_DW/8-1:0]        hrd_dptr_sram_wbe,
  input                         hrd_dptr_sram_re,
  input  [DPTR_AW-1:0]          hrd_dptr_sram_raddr,
  output [DPTR_DW-1:0]          hrd_dptr_sram_rdata,
  input  [DPTR_ECCW-1:0]        hrd_dptr_sram_ecc_par_in,
  input  [1:0]                  hrd_dptr_sram_ecc_bypass,
  output [1:0]                  hrd_dptr_sram_ecc_error,
  input                         hwr_dptr_sram_we,
  input  [DPTR_AW-1:0]          hwr_dptr_sram_waddr,
  input  [DPTR_DW-1:0]          hwr_dptr_sram_wdata,
  input  [DPTR_DW/8-1:0]        hwr_dptr_sram_wbe,
  input                         hwr_dptr_sram_re,
  input  [DPTR_AW-1:0]          hwr_dptr_sram_raddr,
  output [DPTR_DW-1:0]          hwr_dptr_sram_rdata,
  input  [DPTR_ECCW-1:0]        hwr_dptr_sram_ecc_par_in,
  input  [1:0]                  hwr_dptr_sram_ecc_bypass,
  output [1:0]                  hwr_dptr_sram_ecc_error,
  input                         hrd_mptr_sram_we,
  input  [MPTR_AW-1:0]          hrd_mptr_sram_waddr,
  input  [MPTR_DW-1:0]          hrd_mptr_sram_wdata,
  input  [MPTR_DW/8-1:0]        hrd_mptr_sram_wbe,
  input                         hrd_mptr_sram_re,
  input  [MPTR_AW-1:0]          hrd_mptr_sram_raddr,
  output [MPTR_DW-1:0]          hrd_mptr_sram_rdata,
  input  [MPTR_ECCW-1:0]        hrd_mptr_sram_ecc_par_in,
  input  [1:0]                  hrd_mptr_sram_ecc_bypass,
  output [1:0]                  hrd_mptr_sram_ecc_error,
  input                         hwr_mptr_sram_we,
  input  [MPTR_AW-1:0]          hwr_mptr_sram_waddr,
  input  [MPTR_DW-1:0]          hwr_mptr_sram_wdata,
  input  [MPTR_DW/8-1:0]        hwr_mptr_sram_wbe,
  input                         hwr_mptr_sram_re,
  input  [MPTR_AW-1:0]          hwr_mptr_sram_raddr,
  output [MPTR_DW-1:0]          hwr_mptr_sram_rdata,
  input  [MPTR_ECCW-1:0]        hwr_mptr_sram_ecc_par_in,
  input  [1:0]                  hwr_mptr_sram_ecc_bypass,
  output [1:0]                  hwr_mptr_sram_ecc_error,

  input                         slp,
  input                         sd,
  input                         dslplv,
  input                         dft_scan_en,
  input                         dft_mbist_mode,
  input                         dft_scan_mode,
  input  [2:0]                  uhd2prf_rtsel,
  input  [2:0]                  uhd2prf_wtsel,
  input  [1:0]                  uhd2prf_mtsel,

  input                         clk
);


  logic               h2m_rbuf_sram_web;
  logic               h2m_rbuf_sram_reb;
  logic               h2m_rbuf_sram_slp;
  logic               h2m_rbuf_sram_sd;
  logic               h2m_rbuf_sram_dslplv;
  logic               h2m_rbuf_sram_scan_en;
  logic               h2m_rbuf_sram_mbist_mode;
  logic               h2m_rbuf_sram_scan_mode;
  logic [2:0]         h2m_rbuf_sram_rtsel;
  logic [2:0]         h2m_rbuf_sram_wtsel;
  logic [1:0]         h2m_rbuf_sram_mtsel;

  logic               h2m_wbuf_sram_web;
  logic               h2m_wbuf_sram_reb;
  logic               h2m_wbuf_sram_slp;
  logic               h2m_wbuf_sram_sd;
  logic               h2m_wbuf_sram_dslplv;
  logic               h2m_wbuf_sram_scan_en;
  logic               h2m_wbuf_sram_mbist_mode;
  logic               h2m_wbuf_sram_scan_mode;
  logic [2:0]         h2m_wbuf_sram_rtsel;
  logic [2:0]         h2m_wbuf_sram_wtsel;
  logic [1:0]         h2m_wbuf_sram_mtsel;

  logic               m2h_rbuf_sram_web;
  logic               m2h_rbuf_sram_reb;
  logic               m2h_rbuf_sram_slp;
  logic               m2h_rbuf_sram_sd;
  logic               m2h_rbuf_sram_dslplv;
  logic               m2h_rbuf_sram_scan_en;
  logic               m2h_rbuf_sram_mbist_mode;
  logic               m2h_rbuf_sram_scan_mode;
  logic [2:0]         m2h_rbuf_sram_rtsel;
  logic [2:0]         m2h_rbuf_sram_wtsel;
  logic [1:0]         m2h_rbuf_sram_mtsel;

  logic               m2h_wbuf_sram_web;
  logic               m2h_wbuf_sram_reb;
  logic               m2h_wbuf_sram_slp;
  logic               m2h_wbuf_sram_sd;
  logic               m2h_wbuf_sram_dslplv;
  logic               m2h_wbuf_sram_scan_en;
  logic               m2h_wbuf_sram_mbist_mode;
  logic               m2h_wbuf_sram_scan_mode;
  logic [2:0]         m2h_wbuf_sram_rtsel;
  logic [2:0]         m2h_wbuf_sram_wtsel;
  logic [1:0]         m2h_wbuf_sram_mtsel;

  logic               m2h_dixmt_sram_web;
  logic               m2h_dixmt_sram_reb;
  logic               m2h_dixmt_sram_slp;
  logic               m2h_dixmt_sram_sd;
  logic               m2h_dixmt_sram_dslplv;
  logic               m2h_dixmt_sram_scan_en;
  logic               m2h_dixmt_sram_mbist_mode;
  logic               m2h_dixmt_sram_scan_mode;
  logic [2:0]         m2h_dixmt_sram_rtsel;
  logic [2:0]         m2h_dixmt_sram_wtsel;
  logic [1:0]         m2h_dixmt_sram_mtsel;

  logic [DPTR_DW-1:0] hrd_dptr_sram_bw_n;
  logic               hrd_dptr_sram_web;
  logic               hrd_dptr_sram_reb;
  logic               hrd_dptr_sram_slp;
  logic               hrd_dptr_sram_sd;
  logic               hrd_dptr_sram_dslplv;
  logic               hrd_dptr_sram_scan_en;
  logic               hrd_dptr_sram_mbist_mode;
  logic               hrd_dptr_sram_scan_mode;
  logic [2:0]         hrd_dptr_sram_rtsel;
  logic [2:0]         hrd_dptr_sram_wtsel;
  logic [1:0]         hrd_dptr_sram_mtsel;

  logic [DPTR_DW-1:0] hwr_dptr_sram_bw_n;
  logic               hwr_dptr_sram_web;
  logic               hwr_dptr_sram_reb;
  logic               hwr_dptr_sram_slp;
  logic               hwr_dptr_sram_sd;
  logic               hwr_dptr_sram_dslplv;
  logic               hwr_dptr_sram_scan_en;
  logic               hwr_dptr_sram_mbist_mode;
  logic               hwr_dptr_sram_scan_mode;
  logic [2:0]         hwr_dptr_sram_rtsel;
  logic [2:0]         hwr_dptr_sram_wtsel;
  logic [1:0]         hwr_dptr_sram_mtsel;

  logic [MPTR_DW-1:0] hrd_mptr_sram_bw_n;
  logic               hrd_mptr_sram_web;
  logic               hrd_mptr_sram_reb;
  logic               hrd_mptr_sram_slp;
  logic               hrd_mptr_sram_sd;
  logic               hrd_mptr_sram_dslplv;
  logic               hrd_mptr_sram_scan_en;
  logic               hrd_mptr_sram_mbist_mode;
  logic               hrd_mptr_sram_scan_mode;
  logic [2:0]         hrd_mptr_sram_rtsel;
  logic [2:0]         hrd_mptr_sram_wtsel;
  logic [1:0]         hrd_mptr_sram_mtsel;

  logic [MPTR_DW-1:0] hwr_mptr_sram_bw_n;
  logic               hwr_mptr_sram_web;
  logic               hwr_mptr_sram_reb;
  logic               hwr_mptr_sram_slp;
  logic               hwr_mptr_sram_sd;
  logic               hwr_mptr_sram_dslplv;
  logic               hwr_mptr_sram_scan_en;
  logic               hwr_mptr_sram_mbist_mode;
  logic               hwr_mptr_sram_scan_mode;
  logic [2:0]         hwr_mptr_sram_rtsel;
  logic [2:0]         hwr_mptr_sram_wtsel;
  logic [1:0]         hwr_mptr_sram_mtsel;

  genvar byte_i;

  assign h2m_rbuf_sram_web         = ~h2m_rbuf_sram_we;
  assign h2m_rbuf_sram_reb         = ~h2m_rbuf_sram_re;
  assign h2m_rbuf_sram_slp         = slp;
  assign h2m_rbuf_sram_sd          = sd;
  assign h2m_rbuf_sram_dslplv      = dslplv;
  assign h2m_rbuf_sram_scan_en     = dft_scan_en;
  assign h2m_rbuf_sram_mbist_mode  = dft_mbist_mode;
  assign h2m_rbuf_sram_scan_mode   = dft_scan_mode;
  assign h2m_rbuf_sram_rtsel       = uhd2prf_rtsel;
  assign h2m_rbuf_sram_wtsel       = uhd2prf_wtsel;
  assign h2m_rbuf_sram_mtsel       = uhd2prf_mtsel;
  assign h2m_rbuf_sram_ecc_error   = 2'b0;

  assign h2m_wbuf_sram_web         = ~h2m_wbuf_sram_we;
  assign h2m_wbuf_sram_reb         = ~h2m_wbuf_sram_re;
  assign h2m_wbuf_sram_slp         = slp;
  assign h2m_wbuf_sram_sd          = sd;
  assign h2m_wbuf_sram_dslplv      = dslplv;
  assign h2m_wbuf_sram_scan_en     = dft_scan_en;
  assign h2m_wbuf_sram_mbist_mode  = dft_mbist_mode;
  assign h2m_wbuf_sram_scan_mode   = dft_scan_mode;
  assign h2m_wbuf_sram_rtsel       = uhd2prf_rtsel;
  assign h2m_wbuf_sram_wtsel       = uhd2prf_wtsel;
  assign h2m_wbuf_sram_mtsel       = uhd2prf_mtsel;
  assign h2m_wbuf_sram_ecc_error   = 2'b0;

  assign m2h_rbuf_sram_web         = ~m2h_rbuf_sram_we;
  assign m2h_rbuf_sram_reb         = ~m2h_rbuf_sram_re;
  assign m2h_rbuf_sram_slp         = slp;
  assign m2h_rbuf_sram_sd          = sd;
  assign m2h_rbuf_sram_dslplv      = dslplv;
  assign m2h_rbuf_sram_scan_en     = dft_scan_en;
  assign m2h_rbuf_sram_mbist_mode  = dft_mbist_mode;
  assign m2h_rbuf_sram_scan_mode   = dft_scan_mode;
  assign m2h_rbuf_sram_rtsel       = uhd2prf_rtsel;
  assign m2h_rbuf_sram_wtsel       = uhd2prf_wtsel;
  assign m2h_rbuf_sram_mtsel       = uhd2prf_mtsel;
  assign m2h_rbuf_sram_ecc_error   = 2'b0;

  assign m2h_wbuf_sram_web         = ~m2h_wbuf_sram_we;
  assign m2h_wbuf_sram_reb         = ~m2h_wbuf_sram_re;
  assign m2h_wbuf_sram_slp         = slp;
  assign m2h_wbuf_sram_sd          = sd;
  assign m2h_wbuf_sram_dslplv      = dslplv;
  assign m2h_wbuf_sram_scan_en     = dft_scan_en;
  assign m2h_wbuf_sram_mbist_mode  = dft_mbist_mode;
  assign m2h_wbuf_sram_scan_mode   = dft_scan_mode;
  assign m2h_wbuf_sram_rtsel       = uhd2prf_rtsel;
  assign m2h_wbuf_sram_wtsel       = uhd2prf_wtsel;
  assign m2h_wbuf_sram_mtsel       = uhd2prf_mtsel;
  assign m2h_wbuf_sram_ecc_error   = 2'b0;

  assign m2h_dixmt_sram_web        = ~m2h_dixmt_sram_we;
  assign m2h_dixmt_sram_reb        = ~m2h_dixmt_sram_re;
  assign m2h_dixmt_sram_slp        = slp;
  assign m2h_dixmt_sram_sd         = sd;
  assign m2h_dixmt_sram_dslplv     = dslplv;
  assign m2h_dixmt_sram_scan_en    = dft_scan_en;
  assign m2h_dixmt_sram_mbist_mode = dft_mbist_mode;
  assign m2h_dixmt_sram_scan_mode  = dft_scan_mode;
  assign m2h_dixmt_sram_rtsel      = uhd2prf_rtsel;
  assign m2h_dixmt_sram_wtsel      = uhd2prf_wtsel;
  assign m2h_dixmt_sram_mtsel      = uhd2prf_mtsel;
  assign m2h_dixmt_sram_ecc_error  = 2'b0;

  generate for(byte_i=0; byte_i<(DPTR_DW/8); byte_i=byte_i+1) begin: EACH_BYTE_DPTR_SRAM_IO
  assign hrd_dptr_sram_bw_n[byte_i*8 +:8] = {8{~hrd_dptr_sram_wbe[byte_i]}};
  assign hwr_dptr_sram_bw_n[byte_i*8 +:8] = {8{~hwr_dptr_sram_wbe[byte_i]}};
  end
  endgenerate

  assign hrd_dptr_sram_web        = ~hrd_dptr_sram_we;
  assign hrd_dptr_sram_reb        = ~hrd_dptr_sram_re;
  assign hrd_dptr_sram_slp        = slp;
  assign hrd_dptr_sram_sd         = sd;
  assign hrd_dptr_sram_dslplv     = dslplv;
  assign hrd_dptr_sram_scan_en    = dft_scan_en;
  assign hrd_dptr_sram_mbist_mode = dft_mbist_mode;
  assign hrd_dptr_sram_scan_mode  = dft_scan_mode;
  assign hrd_dptr_sram_rtsel      = uhd2prf_rtsel;
  assign hrd_dptr_sram_wtsel      = uhd2prf_wtsel;
  assign hrd_dptr_sram_mtsel      = uhd2prf_mtsel;
  assign hrd_dptr_sram_ecc_error  = 2'b0;

  assign hwr_dptr_sram_web        = ~hwr_dptr_sram_we;
  assign hwr_dptr_sram_reb        = ~hwr_dptr_sram_re;
  assign hwr_dptr_sram_slp        = slp;
  assign hwr_dptr_sram_sd         = sd;
  assign hwr_dptr_sram_dslplv     = dslplv;
  assign hwr_dptr_sram_scan_en    = dft_scan_en;
  assign hwr_dptr_sram_mbist_mode = dft_mbist_mode;
  assign hwr_dptr_sram_scan_mode  = dft_scan_mode;
  assign hwr_dptr_sram_rtsel      = uhd2prf_rtsel;
  assign hwr_dptr_sram_wtsel      = uhd2prf_wtsel;
  assign hwr_dptr_sram_mtsel      = uhd2prf_mtsel;
  assign hwr_dptr_sram_ecc_error  = 2'b0;

  generate for(byte_i=0; byte_i<(MPTR_DW/8); byte_i=byte_i+1) begin: EACH_BYTE_MPTR_SRAM_IO
  assign hrd_mptr_sram_bw_n[byte_i*8 +:8] = {8{~hrd_mptr_sram_wbe[byte_i]}};
  assign hwr_mptr_sram_bw_n[byte_i*8 +:8] = {8{~hwr_mptr_sram_wbe[byte_i]}};
  end
  endgenerate

  assign hrd_mptr_sram_web        = ~hrd_mptr_sram_we;
  assign hrd_mptr_sram_reb        = ~hrd_mptr_sram_re;
  assign hrd_mptr_sram_slp        = slp;
  assign hrd_mptr_sram_sd         = sd;
  assign hrd_mptr_sram_dslplv     = dslplv;
  assign hrd_mptr_sram_scan_en    = dft_scan_en;
  assign hrd_mptr_sram_mbist_mode = dft_mbist_mode;
  assign hrd_mptr_sram_scan_mode  = dft_scan_mode;
  assign hrd_mptr_sram_rtsel      = uhd2prf_rtsel;
  assign hrd_mptr_sram_wtsel      = uhd2prf_wtsel;
  assign hrd_mptr_sram_mtsel      = uhd2prf_mtsel;
  assign hrd_mptr_sram_ecc_error  = 2'b0;

  assign hwr_mptr_sram_web        = ~hwr_mptr_sram_we;
  assign hwr_mptr_sram_reb        = ~hwr_mptr_sram_re;
  assign hwr_mptr_sram_slp        = slp;
  assign hwr_mptr_sram_sd         = sd;
  assign hwr_mptr_sram_dslplv     = dslplv;
  assign hwr_mptr_sram_scan_en    = dft_scan_en;
  assign hwr_mptr_sram_mbist_mode = dft_mbist_mode;
  assign hwr_mptr_sram_scan_mode  = dft_scan_mode;
  assign hwr_mptr_sram_rtsel      = uhd2prf_rtsel;
  assign hwr_mptr_sram_wtsel      = uhd2prf_wtsel;
  assign hwr_mptr_sram_mtsel      = uhd2prf_mtsel;
  assign hwr_mptr_sram_ecc_error  = 2'b0;


nvmc_1tpram_264x512_wrapper h2m_rbuf_sram (
  .slp_i            (h2m_rbuf_sram_slp       ),
  .sd_i             (h2m_rbuf_sram_sd        ),
  .aa_i             (h2m_rbuf_sram_waddr     ),
  .d_i              (h2m_rbuf_sram_wdata     ),
  .ab_i             (h2m_rbuf_sram_raddr     ),
  .q_o              (h2m_rbuf_sram_rdata     ),
  .wen_i            (h2m_rbuf_sram_web       ),
  .ren_i            (h2m_rbuf_sram_reb       ),
  .clk_i            (clk                     ),
  .dslplv_i         (h2m_rbuf_sram_dslplv    ),
  .dft_scan_en_i    (h2m_rbuf_sram_scan_en   ),
  .dft_mbist_mode_i (h2m_rbuf_sram_mbist_mode),
  .dft_scan_mode_i  (h2m_rbuf_sram_scan_mode ),
  .uhd2prf_rtsel_i  (h2m_rbuf_sram_rtsel     ),
  .uhd2prf_wtsel_i  (h2m_rbuf_sram_wtsel     ),
  .uhd2prf_mtsel_i  (h2m_rbuf_sram_mtsel     )
);

nvmc_1tpram_132x512_wrapper h2m_wbuf_sram (
  .slp_i            (h2m_wbuf_sram_slp       ),
  .sd_i             (h2m_wbuf_sram_sd        ),
  .aa_i             (h2m_wbuf_sram_waddr     ),
  .d_i              (h2m_wbuf_sram_wdata     ),
  .ab_i             (h2m_wbuf_sram_raddr     ),
  .q_o              (h2m_wbuf_sram_rdata     ),
  .wen_i            (h2m_wbuf_sram_web       ),
  .ren_i            (h2m_wbuf_sram_reb       ),
  .clk_i            (clk                     ),
  .dslplv_i         (h2m_wbuf_sram_dslplv    ),
  .dft_scan_en_i    (h2m_wbuf_sram_scan_en   ),
  .dft_mbist_mode_i (h2m_wbuf_sram_mbist_mode),
  .dft_scan_mode_i  (h2m_wbuf_sram_scan_mode ),
  .uhd2prf_rtsel_i  (h2m_wbuf_sram_rtsel     ),
  .uhd2prf_wtsel_i  (h2m_wbuf_sram_wtsel     ),
  .uhd2prf_mtsel_i  (h2m_wbuf_sram_mtsel     )
);

nvmc_1tpram_264x512_wrapper m2h_rbuf_sram (
  .slp_i            (m2h_rbuf_sram_slp       ),
  .sd_i             (m2h_rbuf_sram_sd        ),
  .aa_i             (m2h_rbuf_sram_waddr     ),
  .d_i              (m2h_rbuf_sram_wdata     ),
  .ab_i             (m2h_rbuf_sram_raddr     ),
  .q_o              (m2h_rbuf_sram_rdata     ),
  .wen_i            (m2h_rbuf_sram_web       ),
  .ren_i            (m2h_rbuf_sram_reb       ),
  .clk_i            (clk                     ),
  .dslplv_i         (m2h_rbuf_sram_dslplv    ),
  .dft_scan_en_i    (m2h_rbuf_sram_scan_en   ),
  .dft_mbist_mode_i (m2h_rbuf_sram_mbist_mode),
  .dft_scan_mode_i  (m2h_rbuf_sram_scan_mode ),
  .uhd2prf_rtsel_i  (m2h_rbuf_sram_rtsel     ),
  .uhd2prf_wtsel_i  (m2h_rbuf_sram_wtsel     ),
  .uhd2prf_mtsel_i  (m2h_rbuf_sram_mtsel     )
);

nvmc_1tpram_132x512_wrapper m2h_wbuf_sram (
  .slp_i            (m2h_wbuf_sram_slp       ),
  .sd_i             (m2h_wbuf_sram_sd        ),
  .aa_i             (m2h_wbuf_sram_waddr     ),
  .d_i              (m2h_wbuf_sram_wdata     ),
  .ab_i             (m2h_wbuf_sram_raddr     ),
  .q_o              (m2h_wbuf_sram_rdata     ),
  .wen_i            (m2h_wbuf_sram_web       ),
  .ren_i            (m2h_wbuf_sram_reb       ),
  .clk_i            (clk                     ),
  .dslplv_i         (m2h_wbuf_sram_dslplv    ),
  .dft_scan_en_i    (m2h_wbuf_sram_scan_en   ),
  .dft_mbist_mode_i (m2h_wbuf_sram_mbist_mode),
  .dft_scan_mode_i  (m2h_wbuf_sram_scan_mode ),
  .uhd2prf_rtsel_i  (m2h_wbuf_sram_rtsel     ),
  .uhd2prf_wtsel_i  (m2h_wbuf_sram_wtsel     ),
  .uhd2prf_mtsel_i  (m2h_wbuf_sram_mtsel     )
);

nvmc_nobe_1tpram_64x512_wrapper m2h_dixmt_sram (
  .slp_i            (m2h_dixmt_sram_slp       ),
  .sd_i             (m2h_dixmt_sram_sd        ),
  .aa_i             (m2h_dixmt_sram_waddr     ),
  .d_i              (m2h_dixmt_sram_wdata     ),
  .ab_i             (m2h_dixmt_sram_raddr     ),
  .q_o              (m2h_dixmt_sram_rdata     ),
  .wen_i            (m2h_dixmt_sram_web       ),
  .ren_i            (m2h_dixmt_sram_reb       ),
  .clk_i            (clk                      ),
  .dslplv_i         (m2h_dixmt_sram_dslplv    ),
  .dft_scan_en_i    (m2h_dixmt_sram_scan_en   ),
  .dft_mbist_mode_i (m2h_dixmt_sram_mbist_mode),
  .dft_scan_mode_i  (m2h_dixmt_sram_scan_mode ),
  .uhd2prf_rtsel_i  (m2h_dixmt_sram_rtsel     ),
  .uhd2prf_wtsel_i  (m2h_dixmt_sram_wtsel     ),
  .uhd2prf_mtsel_i  (m2h_dixmt_sram_mtsel     )
);




nvmc_1tpram_b_68x512_wrapper hrd_dptr_sram (
  .bw_n_i           (hrd_dptr_sram_bw_n      ),
  .slp_i            (hrd_dptr_sram_slp       ),
  .sd_i             (hrd_dptr_sram_sd        ),
  .aa_i             (hrd_dptr_sram_waddr     ),
  .d_i              (hrd_dptr_sram_wdata     ),
  .ab_i             (hrd_dptr_sram_raddr     ),
  .q_o              (hrd_dptr_sram_rdata     ),
  .wen_i            (hrd_dptr_sram_web       ),
  .ren_i            (hrd_dptr_sram_reb       ),
  .clk_i            (clk                     ),
  .dslplv_i         (hrd_dptr_sram_dslplv    ),
  .dft_scan_en_i    (hrd_dptr_sram_scan_en   ),
  .dft_mbist_mode_i (hrd_dptr_sram_mbist_mode),
  .dft_scan_mode_i  (hrd_dptr_sram_scan_mode ),
  .uhd2prf_rtsel_i  (hrd_dptr_sram_rtsel     ),
  .uhd2prf_wtsel_i  (hrd_dptr_sram_wtsel     ),
  .uhd2prf_mtsel_i  (hrd_dptr_sram_mtsel     )
);

nvmc_1tpram_b_8x512_wrapper hrd_mptr_sram (
  .bw_n_i           (hrd_mptr_sram_bw_n      ),
  .slp_i            (hrd_mptr_sram_slp       ),
  .sd_i             (hrd_mptr_sram_sd        ),
  .aa_i             (hrd_mptr_sram_waddr     ),
  .d_i              (hrd_mptr_sram_wdata     ),
  .ab_i             (hrd_mptr_sram_raddr     ),
  .q_o              (hrd_mptr_sram_rdata     ),
  .wen_i            (hrd_mptr_sram_web       ),
  .ren_i            (hrd_mptr_sram_reb       ),
  .clk_i            (clk                     ),
  .dslplv_i         (hrd_mptr_sram_dslplv    ),
  .dft_scan_en_i    (hrd_mptr_sram_scan_en   ),
  .dft_mbist_mode_i (hrd_mptr_sram_mbist_mode),
  .dft_scan_mode_i  (hrd_mptr_sram_scan_mode ),
  .uhd2prf_rtsel_i  (hrd_mptr_sram_rtsel     ),
  .uhd2prf_wtsel_i  (hrd_mptr_sram_wtsel     ),
  .uhd2prf_mtsel_i  (hrd_mptr_sram_mtsel     )
);

nvmc_1tpram_b_68x512_wrapper hwr_dptr_sram (
  .bw_n_i           (hwr_dptr_sram_bw_n      ),
  .slp_i            (hwr_dptr_sram_slp       ),
  .sd_i             (hwr_dptr_sram_sd        ),
  .aa_i             (hwr_dptr_sram_waddr     ),
  .d_i              (hwr_dptr_sram_wdata     ),
  .ab_i             (hwr_dptr_sram_raddr     ),
  .q_o              (hwr_dptr_sram_rdata     ),
  .wen_i            (hwr_dptr_sram_web       ),
  .ren_i            (hwr_dptr_sram_reb       ),
  .clk_i            (clk                     ),
  .dslplv_i         (hwr_dptr_sram_dslplv    ),
  .dft_scan_en_i    (hwr_dptr_sram_scan_en   ),
  .dft_mbist_mode_i (hwr_dptr_sram_mbist_mode),
  .dft_scan_mode_i  (hwr_dptr_sram_scan_mode ),
  .uhd2prf_rtsel_i  (hwr_dptr_sram_rtsel     ),
  .uhd2prf_wtsel_i  (hwr_dptr_sram_wtsel     ),
  .uhd2prf_mtsel_i  (hwr_dptr_sram_mtsel     )
);

nvmc_1tpram_b_8x512_wrapper hwr_mptr_sram (
  .bw_n_i           (hwr_mptr_sram_bw_n      ),
  .slp_i            (hwr_mptr_sram_slp       ),
  .sd_i             (hwr_mptr_sram_sd        ),
  .aa_i             (hwr_mptr_sram_waddr     ),
  .d_i              (hwr_mptr_sram_wdata     ),
  .ab_i             (hwr_mptr_sram_raddr     ),
  .q_o              (hwr_mptr_sram_rdata     ),
  .wen_i            (hwr_mptr_sram_web       ),
  .ren_i            (hwr_mptr_sram_reb       ),
  .clk_i            (clk                     ),
  .dslplv_i         (hwr_mptr_sram_dslplv    ),
  .dft_scan_en_i    (hwr_mptr_sram_scan_en   ),
  .dft_mbist_mode_i (hwr_mptr_sram_mbist_mode),
  .dft_scan_mode_i  (hwr_mptr_sram_scan_mode ),
  .uhd2prf_rtsel_i  (hwr_mptr_sram_rtsel     ),
  .uhd2prf_wtsel_i  (hwr_mptr_sram_wtsel     ),
  .uhd2prf_mtsel_i  (hwr_mptr_sram_mtsel     )
);








endmodule
