module nvmc_pmr_health_decode (
  input  logic       pmr_nrdy,
  input  logic [7:0] pmr_err,
  input  logic [2:0] pmr_hsts,
  output logic       pmr_health_err
);



  assign pmr_health_err = pmr_nrdy | (|pmr_err) | (pmr_hsts >= 3'd2);

endmodule
