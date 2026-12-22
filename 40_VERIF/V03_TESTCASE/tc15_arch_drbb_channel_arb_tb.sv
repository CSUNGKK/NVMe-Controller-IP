`timescale 1ns/1ps
module tc15_arch_drbb_channel_arb_tb;
  reg clk;
  reg rst_n;
  reg [15:0] req_v;
  reg arb_en;
  wire [15:0] req_sel;

  initial clk = 1'b0;
  always #5 clk = ~clk;

  nvmc_drbb_arb16 dut (
    .clk(clk),
    .rst_n(rst_n),
    .req_sel(req_sel),
    .req_0(req_v[0]),
    .req_1(req_v[1]),
    .req_2(req_v[2]),
    .req_3(req_v[3]),
    .req_4(req_v[4]),
    .req_5(req_v[5]),
    .req_6(req_v[6]),
    .req_7(req_v[7]),
    .req_8(req_v[8]),
    .req_9(req_v[9]),
    .req_10(req_v[10]),
    .req_11(req_v[11]),
    .req_12(req_v[12]),
    .req_13(req_v[13]),
    .req_14(req_v[14]),
    .req_15(req_v[15]),
    .arb_en(arb_en)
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
    req_v = 16'h0000;
    arb_en = 1'b0;
    repeat (2) @(posedge clk);
    #1 rst_n = 1'b1;
    @(negedge clk);
    check(req_sel === 16'h8000, "reset owner init");

    req_v = 16'h0024;
    arb_en = 1'b1;
    @(negedge clk);
    #1;
    check(req_sel === 16'h0004, "grant channel2");
    @(negedge clk);
    #1;
    check(req_sel === 16'h0020, "grant channel5 after rotation");
    @(negedge clk);
    #1;
    check(req_sel === 16'h0004, "grant wraps to channel2");

    req_v = 16'h0000;
    @(negedge clk);
    #1;
    check(req_sel === 16'h0004, "owner holds without request");

    req_v = 16'h8000;
    @(negedge clk);
    #1;
    check(req_sel === 16'h8000, "grant channel15");

    arb_en = 1'b0;
    req_v = 16'h0003;
    @(negedge clk);
    #1;
    check(req_sel === 16'h8000, "disabled arbitration holds owner");

    arb_en = 1'b1;
    @(negedge clk);
    #1;
    check(req_sel === 16'h0001, "grant channel0 when enabled");
    @(negedge clk);
    #1;
    check(req_sel === 16'h0002, "grant channel1 after rotation");

    $display("TEST_PASS tc15_arch_drbb_channel_arb");
    $finish;
  end
endmodule