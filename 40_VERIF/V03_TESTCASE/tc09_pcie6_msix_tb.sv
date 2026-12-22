`timescale 1ns/1ps
module tc09_pcie6_msix_tb;
  reg clk;
  reg rst_n;
  reg [5:0] s_awid;
  reg [63:0] s_awaddr;
  reg [7:0] s_awlen;
  reg [2:0] s_awsize;
  reg [1:0] s_awburst;
  reg s_awvalid;
  wire s_awready;
  reg [127:0] s_wdata;
  reg [15:0] s_wstrb;
  reg s_wlast;
  reg s_wvalid;
  wire s_wready;
  wire [5:0] s_bid;
  wire [1:0] s_bresp;
  wire s_bvalid;
  reg s_bready;
  reg [5:0] s_arid;
  reg [63:0] s_araddr;
  reg [7:0] s_arlen;
  reg [2:0] s_arsize;
  reg [1:0] s_arburst;
  reg s_arvalid;
  wire s_arready;
  wire [5:0] s_rid;
  wire [127:0] s_rdata;
  wire [1:0] s_rresp;
  wire s_rlast;
  wire s_rvalid;
  reg s_rready;
  reg [10:0] rd_vec;
  reg rd_port;
  wire [127:0] rd_data;
  reg [1:0] set_pending;
  reg [10:0] set_vec;
  reg [1:0] clr_pending;
  reg [10:0] clr_vec;
  wire [1:0] pending;

  reg [127:0] data0;
  reg [127:0] data1;

  initial clk = 1'b0;
  always #5 clk = ~clk;

  nvmc_pcie6_msix_2178 #(
    .PORTS(2),
    .VEC_PER_PORT(8),
    .ADDRW(64),
    .DATAW(128),
    .IDW(6)
  ) dut (
    .clk(clk),
    .rst_n(rst_n),
    .s_awid(s_awid),
    .s_awaddr(s_awaddr),
    .s_awlen(s_awlen),
    .s_awsize(s_awsize),
    .s_awburst(s_awburst),
    .s_awvalid(s_awvalid),
    .s_awready(s_awready),
    .s_wdata(s_wdata),
    .s_wstrb(s_wstrb),
    .s_wlast(s_wlast),
    .s_wvalid(s_wvalid),
    .s_wready(s_wready),
    .s_bid(s_bid),
    .s_bresp(s_bresp),
    .s_bvalid(s_bvalid),
    .s_bready(s_bready),
    .s_arid(s_arid),
    .s_araddr(s_araddr),
    .s_arlen(s_arlen),
    .s_arsize(s_arsize),
    .s_arburst(s_arburst),
    .s_arvalid(s_arvalid),
    .s_arready(s_arready),
    .s_rid(s_rid),
    .s_rdata(s_rdata),
    .s_rresp(s_rresp),
    .s_rlast(s_rlast),
    .s_rvalid(s_rvalid),
    .s_rready(s_rready),
    .rd_vec(rd_vec),
    .rd_port(rd_port),
    .rd_data(rd_data),
    .set_pending(set_pending),
    .set_vec(set_vec),
    .clr_pending(clr_pending),
    .clr_vec(clr_vec),
    .pending(pending)
  );

  task automatic check(input cond, input [8*64-1:0] msg);
    begin
      if (!cond) begin
        $display("TEST_FAIL %0s", msg);
        $finish;
      end
    end
  endtask

  task automatic axi_write(input [5:0] id, input [63:0] addr, input [127:0] data);
    begin
      @(negedge clk);
      s_awid = id;
      s_awaddr = addr;
      s_awlen = 8'd0;
      s_awsize = 3'd4;
      s_awburst = 2'b01;
      s_awvalid = 1'b1;
      s_wdata = data;
      s_wstrb = 16'hFFFF;
      s_wlast = 1'b1;
      s_wvalid = 1'b1;
      @(negedge clk);
      s_awvalid = 1'b0;
      s_wvalid = 1'b0;
      #1;
    end
  endtask

  task automatic axi_read(input [5:0] id, input [63:0] addr);
    begin
      @(negedge clk);
      s_arid = id;
      s_araddr = addr;
      s_arlen = 8'd0;
      s_arsize = 3'd4;
      s_arburst = 2'b01;
      s_arvalid = 1'b1;
      @(negedge clk);
      s_arvalid = 1'b0;
      #1;
    end
  endtask

  initial begin
    rst_n = 1'b0;
    s_awid = 6'd0;
    s_awaddr = 64'd0;
    s_awlen = 8'd0;
    s_awsize = 3'd0;
    s_awburst = 2'd0;
    s_awvalid = 1'b0;
    s_wdata = 128'd0;
    s_wstrb = 16'd0;
    s_wlast = 1'b0;
    s_wvalid = 1'b0;
    s_bready = 1'b1;
    s_arid = 6'd0;
    s_araddr = 64'd0;
    s_arlen = 8'd0;
    s_arsize = 3'd0;
    s_arburst = 2'd0;
    s_arvalid = 1'b0;
    s_rready = 1'b1;
    rd_vec = 11'd0;
    rd_port = 1'b0;
    set_pending = 2'b00;
    set_vec = 11'd0;
    clr_pending = 2'b00;
    clr_vec = 11'd0;
    data0 = 128'h0123_4567_89AB_CDEF_FEDC_BA98_7654_3210;
    data1 = 128'hCAFE_BABE_DEAD_BEEF_1111_2222_3333_4444;
    repeat (2) @(posedge clk);
    #1 rst_n = 1'b1;

    axi_write(6'h11, 64'h30, data0);
    check(s_bvalid === 1'b1, "table write response valid");
    check(s_bid === 6'h11, "table write response id");
    check(s_bresp === 2'b00, "table write response ok");
    rd_port = 1'b0;
    rd_vec = 11'd3;
    #1;
    check(rd_data === data0, "table port0 readback");

    axi_write(6'h12, 64'h10020, data1);
    check(s_bvalid === 1'b1, "port1 table response valid");
    check(s_bid === 6'h12, "port1 table response id");
    check(s_bresp === 2'b00, "port1 table response ok");
    rd_port = 1'b1;
    rd_vec = 11'd2;
    #1;
    check(rd_data === data1, "table port1 readback");

    axi_write(6'h13, 64'h300, data0);
    check(s_bvalid === 1'b1, "invalid write response valid");
    check(s_bresp === 2'b10, "invalid write response error");

    @(negedge clk);
    set_pending = 2'b01;
    set_vec = 11'd5;
    @(negedge clk);
    set_pending = 2'b00;
    #1;
    check(pending[0] === 1'b1, "pending set port0");
    check(pending[1] === 1'b0, "pending port1 idle");

    axi_read(6'h21, 64'h80);
    check(s_rvalid === 1'b1, "pba read valid");
    check(s_rlast === 1'b1, "pba read last");
    check(s_rid === 6'h21, "pba read id");
    check(s_rresp === 2'b00, "pba read response ok");
    check(s_rdata[5] === 1'b1, "pba read bit5");

    @(negedge clk);
    clr_pending = 2'b01;
    clr_vec = 11'd5;
    @(negedge clk);
    clr_pending = 2'b00;
    #1;
    check(pending[0] === 1'b0, "pending clear port0");

    @(negedge clk);
    set_pending = 2'b10;
    set_vec = 11'd6;
    @(negedge clk);
    set_pending = 2'b00;
    #1;
    check(pending[1] === 1'b1, "pending set port1");

    $display("TEST_PASS tc09_pcie6_msix");
    $finish;
  end
endmodule