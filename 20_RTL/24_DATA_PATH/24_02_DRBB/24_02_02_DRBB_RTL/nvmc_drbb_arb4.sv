module nvmc_drbb_arb4 (
  input                 clk,
  input                 rst_n,
  output reg  [3:0] req_sel,
  input                 a_req,
  input                 b_req,
  input                 c_req,
  input                 d_req,
  input                 arb_en
);

  wire [3:0] req_vec;

  assign req_vec = {d_req, c_req, b_req, a_req};

  nvmc_arb_rot #(
    .N        (4),
    .IDX_W    (2)
  ) u_arb_rot (
    .clk      (clk),
    .rst_n    (rst_n),
    .req      (req_vec),
    .arb_en   (arb_en),
    .owner    (req_sel)
  );

endmodule
