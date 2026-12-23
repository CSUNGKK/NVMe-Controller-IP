`include "nvmc_sram_map.svh"

module nvmc_1tpram_b_128x128_wrapper(
   input  [128-1:0] bw_n_i,
   input            slp_i,
   input            sd_i,

   input  [7-1:0]   aa_i,
   input  [128-1:0] d_i,
   input  [7-1:0]   ab_i,
   output [128-1:0] q_o,
   input            wen_i,
   input            ren_i,
   input            clk_i,

   input            dslplv_i,
   input            dft_scan_en_i,
   input            dft_mbist_mode_i,
   input            dft_scan_mode_i,
   input  [2:0]     uhd2prf_rtsel_i,
   input  [2:0]     uhd2prf_wtsel_i,
   input  [1:0]     uhd2prf_mtsel_i
);

`NVMC_SRAM_1RW1R_BE #(
        .DEPTH  (128),
        .WIDTH  (128),
        .ADDR_W (7  )
    ) u_mem (
        .clk   (clk_i ),
        .wen_n (wen_i ),
        .ren_n (ren_i ),
        .aa    (aa_i  ),
        .ab    (ab_i  ),
        .d     (d_i   ),
        .bw_n  (bw_n_i),
        .q     (q_o   )
    );

endmodule
