`timescale 1ns/1ps
module tc14_arch_media_quota_tb;
  reg clk;
  reg rst_n;
  reg port_rst_n0;
  reg port_rst_n1;
  reg alloc0;
  reg alloc1;
  reg free0;
  reg free1;
  reg [7:0] quota0;
  reg [7:0] quota1;
  reg [7:0] shared_max;
  wire [7:0] used0;
  wire [7:0] used1;
  wire [7:0] shared_by0;
  wire [7:0] shared_by1;
  wire [7:0] shared_used;
  wire credit_ok0;
  wire credit_ok1;
  wire overflow0;
  wire overflow1;

  initial clk = 1'b0;
  always #5 clk = ~clk;

  nvmc_media_quota #(.CNT_W(8)) dut (
    .clk(clk),
    .rst_n(rst_n),
    .port_rst_n0(port_rst_n0),
    .port_rst_n1(port_rst_n1),
    .alloc0(alloc0),
    .alloc1(alloc1),
    .free0(free0),
    .free1(free1),
    .quota0(quota0),
    .quota1(quota1),
    .shared_max(shared_max),
    .used0(used0),
    .used1(used1),
    .shared_by0(shared_by0),
    .shared_by1(shared_by1),
    .shared_used(shared_used),
    .credit_ok0(credit_ok0),
    .credit_ok1(credit_ok1),
    .overflow0(overflow0),
    .overflow1(overflow1)
  );

  task automatic check(input cond, input [8*64-1:0] msg);
    begin
      if (!cond) begin
        $display("TEST_FAIL %0s", msg);
        $finish;
      end
    end
  endtask

  task automatic pulse_alloc0;
    begin
      @(negedge clk);
      alloc0 = 1'b1;
      @(negedge clk);
      alloc0 = 1'b0;
    end
  endtask

  task automatic pulse_alloc1;
    begin
      @(negedge clk);
      alloc1 = 1'b1;
      @(negedge clk);
      alloc1 = 1'b0;
    end
  endtask

  initial begin
    rst_n = 1'b0;
    port_rst_n0 = 1'b1;
    port_rst_n1 = 1'b1;
    alloc0 = 1'b0;
    alloc1 = 1'b0;
    free0 = 1'b0;
    free1 = 1'b0;
    quota0 = 8'd2;
    quota1 = 8'd2;
    shared_max = 8'd3;
    repeat (2) @(posedge clk);
    #1 rst_n = 1'b1;
    @(negedge clk);
    check(used0 === 8'd0, "reset used0");
    check(used1 === 8'd0, "reset used1");
    check(credit_ok0 === 1'b1, "reset credit0");
    check(credit_ok1 === 1'b1, "reset credit1");

    pulse_alloc0;
    pulse_alloc0;
    check(used0 === 8'd2, "port0 local quota used");
    check(shared_by0 === 8'd0, "port0 local quota only");
    check(credit_ok0 === 1'b1, "port0 shared credit available");
    pulse_alloc0;
    check(used0 === 8'd3, "port0 shared quota used");
    check(shared_by0 === 8'd1, "port0 shared counter");
    check(shared_used === 8'd1, "shared used after port0");

    pulse_alloc1;
    pulse_alloc1;
    check(used1 === 8'd2, "port1 local quota used");
    check(shared_by1 === 8'd0, "port1 local quota only");
    pulse_alloc1;
    check(used1 === 8'd3, "port1 shared quota used");
    check(shared_by1 === 8'd1, "port1 shared counter");
    check(shared_used === 8'd2, "shared used after port1");
    check(credit_ok0 === 1'b1, "shared credit still available");
    check(credit_ok1 === 1'b1, "shared credit still available port1");

    pulse_alloc0;
    check(used0 === 8'd4, "shared maximum consumed");
    check(shared_by0 === 8'd2, "shared counter port0 two");
    check(shared_used === 8'd3, "shared maximum reached");
    check(credit_ok0 === 1'b0, "port0 credit exhausted");
    check(credit_ok1 === 1'b0, "port1 credit exhausted");

    pulse_alloc1;
    check(overflow1 === 1'b1, "port1 overflow flag");
    check(used1 === 8'd3, "port1 overflow no increment");
    check(shared_by1 === 8'd1, "port1 shared no overflow increment");
    pulse_alloc0;
    check(overflow0 === 1'b1, "port0 overflow flag");
    check(used0 === 8'd4, "port0 overflow no increment");

    @(negedge clk);
    free0 = 1'b1;
    @(negedge clk);
    free0 = 1'b0;
    #1;
    check(used0 === 8'd3, "free reduces used0");
    check(shared_by0 === 8'd1, "free reduces shared0");
    check(shared_used === 8'd2, "free releases shared credit");
    check(credit_ok0 === 1'b1, "credit restored after free");

    @(negedge clk);
    port_rst_n0 = 1'b0;
    @(negedge clk);
    port_rst_n0 = 1'b1;
    #1;
    check(used0 === 8'd0, "port reset clears used0");
    check(shared_by0 === 8'd0, "port reset clears shared0");
    check(overflow0 === 1'b0, "port reset clears overflow0");
    check(used1 === 8'd3, "port reset isolates port1");
    check(shared_used === 8'd1, "port reset releases shared usage");
    check(credit_ok1 === 1'b1, "port1 credit after peer reset");

    @(negedge clk);
    free1 = 1'b1;
    @(negedge clk);
    free1 = 1'b0;
    #1;
    check(used1 === 8'd2, "free reduces used1");
    check(shared_by1 === 8'd0, "free reduces shared1");
    check(shared_used === 8'd0, "shared usage empty");

    $display("TEST_PASS tc14_arch_media_quota");
    $finish;
  end
endmodule