module nvmc_reg_bank_clk_gate (
  input  wire clk_i,
  input  wire rst_ni,
  input  wire access_i,
  input  wire hw_update_i,
  input  wire scan_en_i,
  output wire clk_o,
  output wire active_o
);

  assign active_o = access_i | hw_update_i;

  stdcc_clkicg u_icg (
    .clk     (clk_i),
    .en      (active_o),
    .scan_en (scan_en_i | ~rst_ni),
    .gclk    (clk_o)
  );

endmodule
