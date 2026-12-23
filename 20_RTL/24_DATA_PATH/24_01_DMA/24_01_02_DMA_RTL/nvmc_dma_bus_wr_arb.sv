module nvmc_dma_bus_wr_arb #(
  parameter ARB_NUM_LOG2 = 2,
  parameter SDBD_NEED    = 1,
  parameter SDBD_W       = (SDBD_NEED? 64: 1)
) (
  input        [2**ARB_NUM_LOG2-1:0] arb_req_vec,
  output reg   [2**ARB_NUM_LOG2-1:0] arb_ack_vec,
  output reg   [ARB_NUM_LOG2-1:0]    arb_sel_idx,
  input                              arb_sel_rls,
  input        [SDBD_W-1:0]          sdbd_din_arr[2**ARB_NUM_LOG2-1:0],
  output reg   [SDBD_W-1:0]          sdbd_dout,
  input                              clk,
  input                              rst_n
);
  localparam ARB_NUM = (2**ARB_NUM_LOG2);


  genvar ri;
  wire                   arb_raise;
  reg                    arb_busy;
  reg                    arb_busy_nxt;
  wire [ARB_NUM-1:0]     arb_req_wait;
  wire [ARB_NUM-1:0]     arb_req_raise;
  wire [ARB_NUM-1:0]     arb_req_fall;
  wire [ARB_NUM-1:0]     arb_gnt_oh;
  wire                   arb_gnt_vld;
  wire [ARB_NUM_LOG2-1:0] arb_gnt_idx;

  assign arb_raise = (~arb_busy) & (|arb_req_wait);

  nvmc_arb_rr #(
    .N        (ARB_NUM),
    .IDX_W    (ARB_NUM_LOG2),
    .PTR_INIT (0)
  ) u_rr_arb (
    .clk     (clk),
    .rst_n   (rst_n),
    .req     (arb_req_vec),
    .upd     (arb_raise),
    .gnt     (arb_gnt_oh),
    .gnt_idx (arb_gnt_idx),
    .gnt_vld (arb_gnt_vld)
  );

  always @(*) begin
    arb_busy_nxt = arb_busy;
    if ((arb_raise == 1'b1) || ((|arb_req_fall) == 1'b1)) begin
      arb_busy_nxt = arb_raise;
    end
  end

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      arb_busy <= 1'b0;
    end else begin
      arb_busy <= arb_busy_nxt;
    end
  end

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      arb_sel_idx <= {ARB_NUM_LOG2{1'b0}};
    end else if (arb_raise == 1'b1) begin
      arb_sel_idx <= arb_gnt_idx;
    end
  end

generate for (ri = 0; ri < ARB_NUM; ri = ri + 1) begin: FOREACH_REQ
  if (SDBD_NEED) begin: PORT_RLS_SEL
    assign arb_req_fall[ri] = arb_sel_rls;
  end else begin: REQ_RLS_SEL
    assign arb_req_fall[ri] = arb_ack_vec[ri] & (~arb_req_vec[ri]);
  end
  assign arb_req_wait[ri]  = arb_req_vec[ri] & (~arb_ack_vec[ri]);
  assign arb_req_raise[ri] = arb_req_wait[ri] & arb_raise;

  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      arb_ack_vec[ri] <= 1'b0;
    end else if ((arb_req_raise[ri] | arb_req_fall[ri]) == 1'b1) begin
      arb_ack_vec[ri] <= arb_req_raise[ri] & (arb_gnt_idx == ri[ARB_NUM_LOG2-1:0]);
    end
  end
end
endgenerate

generate if (SDBD_NEED[0]) begin: WHEN_WITH_SDBD
  always @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      sdbd_dout <= {SDBD_W{1'b0}};
    end else if (arb_raise == 1'b1) begin
      sdbd_dout <= sdbd_din_arr[arb_gnt_idx];
    end
  end
end else begin: WHEN_NO_SDBD
  always @(*) begin
    sdbd_dout = {SDBD_W{1'b0}};
  end
end
endgenerate

endmodule
