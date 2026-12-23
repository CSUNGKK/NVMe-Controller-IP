module nvmc_drbb_arb16 (
  input                 clk,
  input                 rst_n,
  output reg  [15:0] req_sel,
  input                 req_0,
  input                 req_1,
  input                 req_2,
  input                 req_3,
  input                 req_4,
  input                 req_5,
  input                 req_6,
  input                 req_7,
  input                 req_8,
  input                 req_9,
  input                 req_10,
  input                 req_11,
  input                 req_12,
  input                 req_13,
  input                 req_14,
  input                 req_15,
  input                 arb_en
);

  wire [15:0] req_vec;

  assign req_vec = {req_15, req_14, req_13, req_12, req_11, req_10, req_9, req_8, req_7, req_6, req_5, req_4, req_3, req_2, req_1, req_0};

  nvmc_arb_rot #(
    .N        (16),
    .IDX_W    (4)
  ) u_arb_rot (
    .clk      (clk),
    .rst_n    (rst_n),
    .req      (req_vec),
    .arb_en   (arb_en),
    .owner    (req_sel)
  );

endmodule
