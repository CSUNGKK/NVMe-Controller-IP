`include "nvmc_sram_map.svh"

module interval_spram_1024x414_wrapper
(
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

      input  [10-1:0]  a_i,
      input  [414-1:0] d_i,
      output [414-1:0] q_o
);

`NVMC_SRAM_SP #(
        .DEPTH  (1024),
        .WIDTH  (414 ),
        .ADDR_W (10  )
    ) u_mem (
        .clk   (clk_i),
        .csb_n (csb_i),
        .wen_n (wen_i),
        .a     (a_i  ),
        .d     (d_i  ),
        .q     (q_o  )
    );

endmodule
