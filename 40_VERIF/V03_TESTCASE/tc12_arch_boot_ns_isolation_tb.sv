`timescale 1ns/1ps
module tc12_arch_boot_ns_isolation_tb;
  reg clk;
  reg rst_n;
  reg [1:0] cfg_wr;
  reg [7:0] cfg_nsid0;
  reg [7:0] cfg_nsid1;
  reg [63:0] cfg_base0;
  reg [63:0] cfg_base1;
  reg [31:0] cfg_size0;
  reg [31:0] cfg_size1;
  reg [1:0] cfg_en;
  reg [1:0] chk_vld;
  reg [7:0] chk_nsid0;
  reg [7:0] chk_nsid1;
  reg [63:0] chk_lba0;
  reg [63:0] chk_lba1;
  reg [31:0] chk_len0;
  reg [31:0] chk_len1;
  reg [1:0] port_rst_n;
  wire [1:0] chk_ok;
  wire [1:0] chk_deny;
  wire [1:0] chk_peer;
  wire cfg_err;
  wire [7:0] boot_nsid0;
  wire [7:0] boot_nsid1;

  initial clk = 1'b0;
  always #5 clk = ~clk;

  nvmc_boot_ns #(.PORT_NUM(2), .NSID_W(8), .LBA_W(64), .LEN_W(32)) dut (
    .clk(clk),
    .rst_n(rst_n),
    .cfg_wr(cfg_wr),
    .cfg_nsid0(cfg_nsid0),
    .cfg_nsid1(cfg_nsid1),
    .cfg_base0(cfg_base0),
    .cfg_base1(cfg_base1),
    .cfg_size0(cfg_size0),
    .cfg_size1(cfg_size1),
    .cfg_en(cfg_en),
    .chk_vld(chk_vld),
    .chk_nsid0(chk_nsid0),
    .chk_nsid1(chk_nsid1),
    .chk_lba0(chk_lba0),
    .chk_lba1(chk_lba1),
    .chk_len0(chk_len0),
    .chk_len1(chk_len1),
    .port_rst_n(port_rst_n),
    .chk_ok(chk_ok),
    .chk_deny(chk_deny),
    .chk_peer(chk_peer),
    .cfg_err(cfg_err),
    .boot_nsid0(boot_nsid0),
    .boot_nsid1(boot_nsid1)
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
    cfg_wr = 2'b00;
    cfg_nsid0 = 8'd0;
    cfg_nsid1 = 8'd0;
    cfg_base0 = 64'd0;
    cfg_base1 = 64'd0;
    cfg_size0 = 32'd0;
    cfg_size1 = 32'd0;
    cfg_en = 2'b11;
    chk_vld = 2'b00;
    chk_nsid0 = 8'd0;
    chk_nsid1 = 8'd0;
    chk_lba0 = 64'd0;
    chk_lba1 = 64'd0;
    chk_len0 = 32'd0;
    chk_len1 = 32'd0;
    port_rst_n = 2'b11;
    repeat (2) @(posedge clk);
    #1 rst_n = 1'b1;
    @(negedge clk);

    cfg_wr = 2'b01;
    cfg_nsid0 = 8'd1;
    cfg_base0 = 64'h100;
    cfg_size0 = 32'h100;
    cfg_nsid1 = 8'd2;
    cfg_base1 = 64'h200;
    cfg_size1 = 32'h100;
    @(negedge clk);
    cfg_wr = 2'b10;
    @(negedge clk);
    cfg_wr = 2'b00;
    #1;
    check(boot_nsid0 === 8'd1, "port0 boot namespace");
    check(boot_nsid1 === 8'd2, "port1 boot namespace");
    check(cfg_err === 1'b0, "non-overlap configuration valid");

    chk_vld = 2'b01;
    chk_nsid0 = 8'd1;
    chk_lba0 = 64'h100;
    chk_len0 = 32'h100;
    #1;
    check(chk_ok[0] === 1'b1, "port0 range ok");
    check(chk_deny[0] === 1'b0, "port0 range not denied");
    check(chk_peer[0] === 1'b0, "port0 namespace owner");

    chk_lba0 = 64'h1F0;
    chk_len0 = 32'h20;
    #1;
    check(chk_deny[0] === 1'b1, "port0 cross end denied");
    chk_lba0 = 64'h100;
    chk_len0 = 32'h0;
    #1;
    check(chk_deny[0] === 1'b1, "port0 zero length denied");

    chk_lba0 = 64'h100;
    chk_len0 = 32'h100;
    chk_nsid0 = 8'd2;
    #1;
    check(chk_peer[0] === 1'b1, "port0 peer namespace detected");
    check(chk_ok[0] === 1'b0, "port0 peer namespace rejected");
    check(chk_deny[0] === 1'b1, "port0 peer namespace denied");

    chk_vld = 2'b10;
    chk_nsid1 = 8'd2;
    chk_lba1 = 64'h200;
    chk_len1 = 32'h100;
    #1;
    check(chk_ok[1] === 1'b1, "port1 range ok");
    check(chk_peer[1] === 1'b0, "port1 namespace owner");
    chk_lba1 = 64'h2F0;
    chk_len1 = 32'h20;
    #1;
    check(chk_deny[1] === 1'b1, "port1 cross end denied");

    @(negedge clk);
    cfg_wr = 2'b10;
    cfg_base1 = 64'h180;
    cfg_size1 = 32'h100;
    @(negedge clk);
    cfg_wr = 2'b00;
    #1;
    check(cfg_err === 1'b1, "overlap configuration error");
    @(negedge clk);
    cfg_wr = 2'b10;
    cfg_base1 = 64'h200;
    cfg_size1 = 32'h0;
    @(negedge clk);
    cfg_wr = 2'b00;
    #1;
    check(cfg_err === 1'b1, "zero size configuration error");

    $display("TEST_PASS tc12_arch_boot_ns_isolation");
    $finish;
  end
endmodule