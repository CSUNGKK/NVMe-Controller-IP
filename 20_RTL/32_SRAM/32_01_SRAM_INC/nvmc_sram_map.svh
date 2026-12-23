`ifndef NVMC_SRAM_MAP_SVH
`define NVMC_SRAM_MAP_SVH

`ifdef USE_FPGA_DESIGN
  `define NVMC_SRAM_1RW1R_BE nvmc_sram_fpga_1rw1r_be
  `define NVMC_SRAM_1RW1R    nvmc_sram_fpga_1rw1r
  `define NVMC_SRAM_SP_BE    nvmc_sram_fpga_sp_be
  `define NVMC_SRAM_SP       nvmc_sram_fpga_sp
`else
  `define NVMC_SRAM_1RW1R_BE nvmc_sram_model_1rw1r_be
  `define NVMC_SRAM_1RW1R    nvmc_sram_model_1rw1r
  `define NVMC_SRAM_SP_BE    nvmc_sram_model_sp_be
  `define NVMC_SRAM_SP       nvmc_sram_model_sp
`endif

`endif
