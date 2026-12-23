module host_q_list_sram_wraper(
    input           clk,

    input  [5:0]    rd_addr,
    input           rd_en,
    output [32-1:0] rd_data,

    input  [5:0]    wr_addr,
    input           wr_en,
    input  [32-1:0] wr_be,
    input  [32-1:0] wr_data,

    input           slp_i,
    input           sd_i,
    input           dslplv_i,
    input           dft_scan_en_i,
    input           dft_mbist_mode_i,
    input           dft_scan_mode_i,
    input  [2:0]    uhd2prf_rtsel_i,
    input  [2:0]    uhd2prf_wtsel_i,
    input  [1:0]    uhd2prf_mtsel_i

);


    nvmc_1tpram_b_64x32_wrapper u_qlist_mem(
        .bw_n_i           (~wr_be          ),
        .clk_i            (clk             ),

        .ab_i             (rd_addr         ),
        .ren_i            (~rd_en          ),
        .q_o              (rd_data         ),

        .aa_i             (wr_addr         ),
        .wen_i            (~wr_en          ),
        .d_i              (wr_data         ),
        .slp_i            (slp_i           ),
        .sd_i             (sd_i            ),
        .dslplv_i         (dslplv_i        ),
        .dft_scan_en_i    (dft_scan_en_i   ),
        .dft_mbist_mode_i (dft_mbist_mode_i),
        .dft_scan_mode_i  (dft_scan_mode_i ),
        .uhd2prf_rtsel_i  (uhd2prf_rtsel_i ),
        .uhd2prf_wtsel_i  (uhd2prf_wtsel_i ),
        .uhd2prf_mtsel_i  (uhd2prf_mtsel_i )
    );

endmodule
