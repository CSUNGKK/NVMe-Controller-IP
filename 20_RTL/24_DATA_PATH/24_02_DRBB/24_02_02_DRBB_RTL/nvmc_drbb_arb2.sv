module nvmc_drbb_arb2 (
  input                 clk,
  input                 rst_n,
  output reg  [1:0] req_sel,
  input                 a_req,
  input                 b_req,
  input                 arb_en
);

  wire [1:0] req_vec;

  assign req_vec = {b_req, a_req};

  nvmc_arb_rot #(
    .N        (2),
    .IDX_W    (1)
  ) u_arb_rot (
    .clk      (clk),
    .rst_n    (rst_n),
    .req      (req_vec),
    .arb_en   (arb_en),
    .owner    (req_sel)
  );

endmodule
