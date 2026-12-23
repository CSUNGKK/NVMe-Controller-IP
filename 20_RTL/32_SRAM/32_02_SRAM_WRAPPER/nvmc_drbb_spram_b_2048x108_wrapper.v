`include "nvmc_sram_map.svh"

module nvmc_drbb_spram_b_2048x108_wrapper
(
      input  [108-1:0] bw_n_i,
      input            slp_i,
      input            sd_i,

      input            rst_n_i,
      input  [1:0]     rtsel_hsspsram_i,
      input  [1:0]     wtsel_hsspsram_i,
      input            dslplv_i,
      input            clk_i,
      input            csb_i,
      input            wen_i,

      input            dft_scan_en_i,
      input            dft_mbist_mode_i,
      input            dft_scan_mode_i,

      input  [11-1:0]  a_i,
      input  [108-1:0] d_i,
      output [108-1:0] q_o
);

`NVMC_SRAM_SP_BE #(
        .DEPTH  (2048),
        .WIDTH  (108 ),
        .ADDR_W (11  )
    ) u_mem (
        .clk   (clk_i ),
        .csb_n (csb_i ),
        .wen_n (wen_i ),
        .a     (a_i   ),
        .d     (d_i   ),
        .bw_n  (bw_n_i),
        .q     (q_o   )
    );

endmodule
