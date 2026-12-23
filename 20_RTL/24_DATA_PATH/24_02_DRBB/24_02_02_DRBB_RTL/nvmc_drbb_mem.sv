`include "nvmc_drbb_def.svh"
module nvmc_drbb_mem #(
  parameter USRAM_DWID     = 108,
  parameter BUF0_SRAM_AWID = 8,
  parameter BUF0_SRAM_DWID = 512,
  parameter BUF1_SRAM_AWID = 8,
  parameter BUF1_SRAM_DWID = 512
)(
input                             slp,
input                             sd,
input                             dslp,
input                             dslplv,
input        [2:0]                rtsel,
input        [2:0]                wtsel,
input        [1:0]                mtsel,
input                             dft_scan_en,
input                             dft_scan_mode,
input                             dft_mbist_mode,
input        [USRAM_DWID-1:0]     usram_bweb_o,
input                             usram_csb_o,
input                             usram_web_o,
input        [10:0]               usram_addr,
input        [USRAM_DWID-1:0]     usram_wr_data,
output logic [USRAM_DWID-1:0]     usram_rd_data,
input                             buf00_sram_wen,
input        [BUF0_SRAM_AWID-1:0] buf00_sram_waddr,
input        [BUF0_SRAM_DWID-1:0] buf00_sram_wdata,
input                             buf00_sram_ren,
input        [BUF0_SRAM_AWID-1:0] buf00_sram_raddr,
output logic [BUF0_SRAM_DWID-1:0] buf00_sram_rdata,
input                             buf01_sram_wen,
input        [BUF0_SRAM_AWID-1:0] buf01_sram_waddr,
input        [BUF0_SRAM_DWID-1:0] buf01_sram_wdata,
input                             buf01_sram_ren,
input        [BUF0_SRAM_AWID-1:0] buf01_sram_raddr,
output logic [BUF0_SRAM_DWID-1:0] buf01_sram_rdata,
input                             buf02_sram_wen,
input        [BUF0_SRAM_AWID-1:0] buf02_sram_waddr,
input        [BUF0_SRAM_DWID-1:0] buf02_sram_wdata,
input                             buf02_sram_ren,
input        [BUF0_SRAM_AWID-1:0] buf02_sram_raddr,
output logic [BUF0_SRAM_DWID-1:0] buf02_sram_rdata,
input                             buf03_sram_wen,
input        [BUF0_SRAM_AWID-1:0] buf03_sram_waddr,
input        [BUF0_SRAM_DWID-1:0] buf03_sram_wdata,
input                             buf03_sram_ren,
input        [BUF0_SRAM_AWID-1:0] buf03_sram_raddr,
output logic [BUF0_SRAM_DWID-1:0] buf03_sram_rdata,
input                             buf1_sram_wen,
input        [BUF1_SRAM_AWID-1:0] buf1_sram_waddr,
input        [BUF1_SRAM_DWID-1:0] buf1_sram_wdata,
input                             buf1_sram_ren,
input        [BUF1_SRAM_AWID-1:0] buf1_sram_raddr,
output logic [BUF1_SRAM_DWID-1:0] buf1_sram_rdata,
input                             usram_ecc_en,
output logic [1:0]                usram_ecc_errtp,
input                             buf00_sram_ecc_en,
output logic [1:0]                buf00_sram_ecc_errtp,
input                             buf01_sram_ecc_en,
output logic [1:0]                buf01_sram_ecc_errtp,
input                             buf02_sram_ecc_en,
output logic [1:0]                buf02_sram_ecc_errtp,
input                             buf03_sram_ecc_en,
output logic [1:0]                buf03_sram_ecc_errtp,
input                             buf1_sram_ecc_en,
output logic [1:0]                buf1_sram_ecc_errtp,
input                             clk,
input                             rst_n
);



nvmc_drbb_2048x108mem_ecc u_drbb_usram (
  .bw_n_i           (usram_bweb_o   ),
  .slp_i            (slp            ),
  .sd_i             (sd             ),
  .rtsel_hsspsram_i (rtsel[1:0]     ),
  .wtsel_hsspsram_i (wtsel[1:0]     ),
  .dslplv_i         (dslplv         ),
  .csb_i            (usram_csb_o    ),
  .wen_i            (usram_web_o    ),
  .dft_scan_en_i    (dft_scan_en    ),
  .dft_mbist_mode_i (dft_mbist_mode ),
  .dft_scan_mode_i  (dft_scan_mode  ),
  .a_i              (usram_addr     ),
  .d_i              (usram_wr_data  ),
  .q_o              (usram_rd_data  ),
  .ecc_en_i         (usram_ecc_en   ),
  .ecc_err_type_o   (usram_ecc_errtp),
  .clk_i            (clk            ),
  .rst_n_i          (rst_n          )
);



wire [3:0]                   buf_wen;
wire [3:0]                   buf_ren;
wire [3:0]                   buf_ecc_en;
wire [4*BUF0_SRAM_AWID-1:0]  buf_wadr;
wire [4*BUF0_SRAM_AWID-1:0]  buf_radr;
wire [4*BUF0_SRAM_DWID-1:0]  buf_wdat;
wire [4*BUF0_SRAM_DWID-1:0]  buf_rdat;
wire [4*2-1:0]               buf_ecc_tp;

assign buf_wen    = {buf03_sram_wen,    buf02_sram_wen,    buf01_sram_wen,    buf00_sram_wen};
assign buf_ren    = {buf03_sram_ren,    buf02_sram_ren,    buf01_sram_ren,    buf00_sram_ren};
assign buf_ecc_en = {buf03_sram_ecc_en, buf02_sram_ecc_en, buf01_sram_ecc_en, buf00_sram_ecc_en};
assign buf_wadr   = {buf03_sram_waddr,  buf02_sram_waddr,  buf01_sram_waddr,  buf00_sram_waddr};
assign buf_radr   = {buf03_sram_raddr,  buf02_sram_raddr,  buf01_sram_raddr,  buf00_sram_raddr};
assign buf_wdat   = {buf03_sram_wdata,  buf02_sram_wdata,  buf01_sram_wdata,  buf00_sram_wdata};

assign buf00_sram_rdata     = buf_rdat[0*BUF0_SRAM_DWID +: BUF0_SRAM_DWID];
assign buf01_sram_rdata     = buf_rdat[1*BUF0_SRAM_DWID +: BUF0_SRAM_DWID];
assign buf02_sram_rdata     = buf_rdat[2*BUF0_SRAM_DWID +: BUF0_SRAM_DWID];
assign buf03_sram_rdata     = buf_rdat[3*BUF0_SRAM_DWID +: BUF0_SRAM_DWID];
assign buf00_sram_ecc_errtp = buf_ecc_tp[0*2 +: 2];
assign buf01_sram_ecc_errtp = buf_ecc_tp[1*2 +: 2];
assign buf02_sram_ecc_errtp = buf_ecc_tp[2*2 +: 2];
assign buf03_sram_ecc_errtp = buf_ecc_tp[3*2 +: 2];

genvar gi;
generate
  for (gi = 0; gi < 4; gi = gi + 1) begin : g_buf
    wire [BUF0_SRAM_DWID-1:0] rd_word;
    wire [1:0]                err_tp;

    nvmc_drbb_160x512mem_ecc u_mem (
      .slp_i            (slp                                       ),
      .sd_i             (sd                                        ),
      .aa_i             (buf_wadr[gi*BUF0_SRAM_AWID +: BUF0_SRAM_AWID]),
      .d_i              (buf_wdat[gi*BUF0_SRAM_DWID +: BUF0_SRAM_DWID]),
      .ab_i             (buf_radr[gi*BUF0_SRAM_AWID +: BUF0_SRAM_AWID]),
      .q_o              (rd_word                                   ),
      .wen_i            (buf_wen[gi]                               ),
      .ren_i            (buf_ren[gi]                               ),
      .dslplv_i         (dslp                                      ),
      .dft_scan_en_i    (dft_scan_en                               ),
      .dft_mbist_mode_i (dft_mbist_mode                            ),
      .dft_scan_mode_i  (dft_scan_mode                             ),
      .uhd2prf_rtsel_i  (rtsel                                     ),
      .uhd2prf_wtsel_i  (wtsel                                     ),
      .uhd2prf_mtsel_i  (mtsel                                     ),
      .ecc_en_i         (buf_ecc_en[gi]                            ),
      .ecc_err_type_o   (err_tp                                    ),
      .clk_i            (clk                                       )
    );

    assign buf_rdat[gi*BUF0_SRAM_DWID +: BUF0_SRAM_DWID] = rd_word;
    assign buf_ecc_tp[gi*2 +: 2] = err_tp;
  end
endgenerate


nvmc_drbb_160x512mem_ecc u_drbb_buf1_mem (
  .slp_i            (slp                         ),
  .sd_i             (sd                          ),
  .aa_i             (buf1_sram_waddr             ),
  .d_i              (buf1_sram_wdata             ),
  .ab_i             (buf1_sram_raddr             ),
  .q_o              (buf1_sram_rdata             ),
  .wen_i            (buf1_sram_wen               ),
  .ren_i            (buf1_sram_ren               ),
  .dslplv_i         (dslp                        ),
  .dft_scan_en_i    (dft_scan_en                 ),
  .dft_mbist_mode_i (dft_mbist_mode              ),
  .dft_scan_mode_i  (dft_scan_mode               ),
  .uhd2prf_rtsel_i  (rtsel                       ),
  .uhd2prf_wtsel_i  (wtsel                       ),
  .uhd2prf_mtsel_i  (mtsel                       ),
  .ecc_en_i         (buf1_sram_ecc_en            ),
  .ecc_err_type_o   (buf1_sram_ecc_errtp         ),
  .clk_i            (clk                         )
);

endmodule
