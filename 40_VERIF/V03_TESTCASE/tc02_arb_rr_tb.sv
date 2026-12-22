`timescale 1ns/1ps
module tc02_arb_rr_tb;
  reg clk;
  reg rst_n;
  reg [7:0] req;
  reg upd;
  wire [7:0] gnt;
  wire [2:0] gnt_idx;
  wire gnt_vld;

  initial clk = 1'b0;
  always #5 clk = ~clk;

  nvmc_arb_rr #(.N(8), .IDX_W(3), .PTR_INIT(0)) dut (
    .clk(clk),
    .rst_n(rst_n),
    .req(req),
    .upd(upd),
    .gnt(gnt),
    .gnt_idx(gnt_idx),
    .gnt_vld(gnt_vld)
  );

  task automatic check(input cond, input [8*64-1:0] msg);
    begin
      if (!cond) begin
        $display("TEST_FAIL %0s", msg);
        $finish;
      end
    end
  endtask

  initial begin
    rst_n = 1'b0;
    req = 8'h00;
    upd = 1'b0;
    repeat (2) @(posedge clk);
    #1 rst_n = 1'b1;

    @(negedge clk);
    req = 8'b0010_0100;
    #1;
    check(gnt_vld === 1'b1, "grant valid");
    check(gnt_idx === 3'd2, "first grant index");
    check(gnt === 8'b0000_0100, "first grant vector");

    upd = 1'b1;
    @(negedge clk);
    upd = 1'b0;
    #1;
    check(gnt_idx === 3'd5, "rotated grant index");
    check(gnt === 8'b0010_0000, "rotated grant vector");

    upd = 1'b1;
    @(negedge clk);
    upd = 1'b0;
    #1;
    check(gnt_idx === 3'd2, "wrapped grant index");
    check(gnt === 8'b0000_0100, "wrapped grant vector");

    req = 8'h00;
    #1;
    check(gnt_vld === 1'b0, "no request valid");
    check(gnt === 8'h00, "no request grant");

    req = 8'b1000_0001;
    #1;
    check(gnt_idx === 3'd7, "pointer preserved");
    upd = 1'b1;
    @(negedge clk);
    upd = 1'b0;
    #1;
    check(gnt_idx === 3'd0, "wrapped request grant");

    $display("TEST_PASS tc02_arb_rr");
    $finish;
  end
endmodule