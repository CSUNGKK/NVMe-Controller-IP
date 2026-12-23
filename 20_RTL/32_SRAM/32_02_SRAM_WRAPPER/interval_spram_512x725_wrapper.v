`include "nvmc_sram_map.svh"

module interval_spram_512x725_wrapper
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

      input  [9-1:0]   a_i,
      input  [725-1:0] d_i,
      output [725-1:0] q_o
);

`NVMC_SRAM_SP #(
        .DEPTH  (512 ),
        .WIDTH  (725 ),
        .ADDR_W (9   )
    ) u_mem (
        .clk   (clk_i),
        .csb_n (csb_i),
        .wen_n (wen_i),
        .a     (a_i  ),
        .d     (d_i  ),
        .q     (q_o  )
    );

endmodule
