module sram_fifo_sram_wraper#(
    parameter WIDTH     = 512,
    parameter DEPTH     = 128,
    parameter DEPTH_LOG = $clog2(DEPTH)
)(
    input                  clk,

    input  [DEPTH_LOG-1:0] rd_addr,
    input                  rd_en,
    output [WIDTH-1:0]     rd_data,

    input  [DEPTH_LOG-1:0] wr_addr,
    input                  wr_en,
    input  [WIDTH-1:0]     wr_data,

    input                  slp_i,
    input                  sd_i,
    input                  dslplv_i,
    input                  dft_scan_en_i,
    input                  dft_mbist_mode_i,
    input                  dft_scan_mode_i,
    input  [2:0]           uhd2prf_rtsel_i,
    input  [2:0]           uhd2prf_wtsel_i,
    input  [1:0]           uhd2prf_mtsel_i

);




    `define NVMC_SRAM_FIFO_MAP(MACRO, INST) \
        MACRO INST ( \
            .bw_n_i           ({WIDTH{1'b0}}   ), \
            .clk_i            (clk             ), \
            .ab_i             (rd_addr         ), \
            .ren_i            (~rd_en          ), \
            .q_o              (rd_data         ), \
            .aa_i             (wr_addr         ), \
            .wen_i            (~wr_en          ), \
            .d_i              (wr_data         ), \
            .slp_i            (slp_i           ), \
            .sd_i             (sd_i            ), \
            .dslplv_i         (dslplv_i        ), \
            .dft_scan_en_i    (dft_scan_en_i   ), \
            .dft_mbist_mode_i (dft_mbist_mode_i), \
            .dft_scan_mode_i  (dft_scan_mode_i ), \
            .uhd2prf_rtsel_i  (uhd2prf_rtsel_i ), \
            .uhd2prf_wtsel_i  (uhd2prf_wtsel_i ), \
            .uhd2prf_mtsel_i  (uhd2prf_mtsel_i ) \
        );

    generate
        if (DEPTH == 128 && WIDTH == 512) begin : g_file_q
            `NVMC_SRAM_FIFO_MAP(nvmc_1tpram_b_128x512_wrapper, u_fifo_mem)
        end else if (DEPTH == 16 && WIDTH == 512) begin : g_axi_rd_512
            `NVMC_SRAM_FIFO_MAP(nvmc_1tpram_b_16x512_wrapper, u_fifo_mem)
        end else if (DEPTH == 256 && WIDTH == 256) begin : g_axi_wr_256
            `NVMC_SRAM_FIFO_MAP(nvmc_1tpram_b_256x256_wrapper, u_fifo_mem)
        end else if (DEPTH == 16 && WIDTH == 256) begin : g_axi_rd_256
            `NVMC_SRAM_FIFO_MAP(nvmc_1tpram_b_16x256_wrapper, u_fifo_mem)
        end
    endgenerate

    `undef NVMC_SRAM_FIFO_MAP

endmodule
