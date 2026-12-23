module nvmc_drbb_160x512mem_ecc #(
)(
  input                  slp_i,
  input                  sd_i,
  input        [8-1:0]   aa_i,
  input        [512-1:0] d_i,
  input        [8-1:0]   ab_i,
  output logic [512-1:0] q_o,
  input                  wen_i,
  input                  ren_i,
  input                  dslplv_i,
  input                  dft_scan_en_i,
  input                  dft_mbist_mode_i,
  input                  dft_scan_mode_i,
  input        [2:0]     uhd2prf_rtsel_i,
  input        [2:0]     uhd2prf_wtsel_i,
  input        [1:0]     uhd2prf_mtsel_i,
  input                  ecc_en_i,
  output logic [1:0]     ecc_err_type_o,
  input                  clk_i
);



assign ecc_err_type_o = 2'h0;

nvmc_drbb_1tpram_160x512_wrapper u_drbb_160x512mem_wrapper (
  .slp_i            (slp_i           ),
  .sd_i             (sd_i            ),
  .aa_i             (aa_i            ),
  .d_i              (d_i             ),
  .ab_i             (ab_i            ),
  .q_o              (q_o             ),
  .wen_i            (wen_i           ),
  .ren_i            (ren_i           ),
  .clk_i            (clk_i           ),
  .dslplv_i         (dslplv_i        ),
  .dft_scan_en_i    (dft_scan_en_i   ),
  .dft_mbist_mode_i (dft_mbist_mode_i),
  .dft_scan_mode_i  (dft_scan_mode_i ),
  .uhd2prf_rtsel_i  (uhd2prf_rtsel_i ),
  .uhd2prf_wtsel_i  (uhd2prf_wtsel_i ),
  .uhd2prf_mtsel_i  (uhd2prf_mtsel_i )
);

endmodule
