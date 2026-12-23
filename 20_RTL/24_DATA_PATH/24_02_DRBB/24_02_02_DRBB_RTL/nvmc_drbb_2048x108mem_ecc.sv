module nvmc_drbb_2048x108mem_ecc #(
)(
  input        [108-1:0] bw_n_i,
  input                  slp_i,
  input                  sd_i,
  input        [1:0]     rtsel_hsspsram_i,
  input        [1:0]     wtsel_hsspsram_i,
  input                  dslplv_i,
  input                  csb_i,
  input                  wen_i,
  input                  dft_scan_en_i,
  input                  dft_mbist_mode_i,
  input                  dft_scan_mode_i,
  input        [11-1:0]  a_i,
  input        [108-1:0] d_i,
  output logic [108-1:0] q_o,
  input                  ecc_en_i,
  output logic [1:0]     ecc_err_type_o,
  input                  clk_i,
  input                  rst_n_i
);



assign ecc_err_type_o = 2'h0;

nvmc_drbb_spram_b_2048x108_wrapper u_drbb_usram_wrapper (
  .bw_n_i           (bw_n_i          ),
  .slp_i            (slp_i           ),
  .sd_i             (sd_i            ),
  .rst_n_i          (rst_n_i         ),
  .rtsel_hsspsram_i (rtsel_hsspsram_i),
  .wtsel_hsspsram_i (wtsel_hsspsram_i),
  .dslplv_i         (dslplv_i        ),
  .clk_i            (clk_i           ),
  .csb_i            (csb_i           ),
  .wen_i            (wen_i           ),
  .dft_scan_en_i    (dft_scan_en_i   ),
  .dft_mbist_mode_i (dft_mbist_mode_i),
  .dft_scan_mode_i  (dft_scan_mode_i ),
  .a_i              (a_i             ),
  .d_i              (d_i             ),
  .q_o              (q_o             )
);

endmodule
