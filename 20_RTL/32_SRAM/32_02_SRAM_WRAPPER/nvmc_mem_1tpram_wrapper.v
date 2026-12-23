module nvmc_mem_1tpram_wrapper#(
  parameter MAX_DEPTH  = 8,
  parameter ADDR_WIDTH = 10,
  parameter DATA_WIDTH = 32
  ) (

       input                   slp,
       input                   sd,
       input                   clk,
       input                   ren,
       input                   wen,
       input                   dft_scan_en,
       input                   dft_mbist_mode,
       input                   dft_scan_mode,
       input  [ADDR_WIDTH-1:0] aa,
       input  [ADDR_WIDTH-1:0] ab,
       input  [DATA_WIDTH-1:0] d,
       output [DATA_WIDTH-1:0] q,
       input  [2:0]            uhd2prf_rtsel,
       input  [2:0]            uhd2prf_wtsel,
       input  [1:0]            uhd2prf_mtsel

 );

`include "nvmc_sram_map.svh"

`NVMC_SRAM_1RW1R #(
        .DEPTH      (MAX_DEPTH ),
        .WIDTH      (DATA_WIDTH),
        .ADDR_W     (ADDR_WIDTH),
        .ACTIVE_LOW (0         )
    ) u_mem (
        .clk (clk),
        .wen (wen),
        .ren (ren),
        .aa  (aa ),
        .ab  (ab ),
        .d   (d  ),
        .q   (q  )
    );

endmodule
