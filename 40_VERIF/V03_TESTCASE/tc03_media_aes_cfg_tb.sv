`timescale 1ns/1ps
module tc03_media_aes_cfg_tb;
  reg clk;
  reg rst_n;
  reg sec_rst_n;
  reg cfg_prog_en;
  reg cfg_we;
  reg [4:0] cfg_idx;
  reg [241:0] cfg_wdata;
  reg cfg_lock;
  reg cfg_ren;
  reg [7:0] cfg_raddr;
  reg cfg_parity_err_clr;
  reg [63:0] lba_rd;
  reg req_rd;
  reg [63:0] lba_wr;
  reg req_wr;
  wire [31:0] cfg_rdata;
  wire cfg_locked;
  wire cfg_parity_err;
  wire cfg_range_bad;
  wire cfg_range_err;
  wire cfg_fatal;
  wire hit_rd;
  wire en_rd;
  wire aes_rd;
  wire sm4_rd;
  wire [7:0] key_rd;
  wire [1:0] mode_rd;
  wire [1:0] type_rd;
  wire hit_wr;
  wire en_wr;
  wire aes_wr;
  wire sm4_wr;
  wire [7:0] key_wr;
  wire [1:0] mode_wr;
  wire [1:0] type_wr;

  reg [241:0] entry0;
  reg [241:0] entry1;
  reg [241:0] entry2;

  initial clk = 1'b0;
  always #5 clk = ~clk;

  nvmc_media_aes_cfg #(.ENTRIES(32), .IDX_W(5), .CFG_W(242)) dut (
    .clk(clk),
    .rst_n(rst_n),
    .sec_rst_n(sec_rst_n),
    .cfg_prog_en(cfg_prog_en),
    .cfg_we(cfg_we),
    .cfg_idx(cfg_idx),
    .cfg_wdata(cfg_wdata),
    .cfg_lock(cfg_lock),
    .cfg_ren(cfg_ren),
    .cfg_raddr(cfg_raddr),
    .cfg_rdata(cfg_rdata),
    .cfg_locked(cfg_locked),
    .cfg_parity_err(cfg_parity_err),
    .cfg_parity_err_clr(cfg_parity_err_clr),
    .cfg_range_bad(cfg_range_bad),
    .cfg_range_err(cfg_range_err),
    .cfg_fatal(cfg_fatal),
    .lba_rd(lba_rd),
    .req_rd(req_rd),
    .hit_rd(hit_rd),
    .en_rd(en_rd),
    .aes_rd(aes_rd),
    .sm4_rd(sm4_rd),
    .key_rd(key_rd),
    .mode_rd(mode_rd),
    .type_rd(type_rd),
    .lba_wr(lba_wr),
    .req_wr(req_wr),
    .hit_wr(hit_wr),
    .en_wr(en_wr),
    .aes_wr(aes_wr),
    .sm4_wr(sm4_wr),
    .key_wr(key_wr),
    .mode_wr(mode_wr),
    .type_wr(type_wr)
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
    entry0 = {128'h00112233445566778899AABBCCDDEEFF, 64'd100, 32'd4, 8'h5A, 2'b10, 2'b01, 1'b0, 1'b1, 1'b1, 1'b1, 1'b0, 1'b1};
    entry1 = {128'h0, 64'd102, 32'd4, 8'h11, 2'b00, 2'b00, 1'b0, 1'b1, 1'b1, 1'b1, 1'b0, 1'b1};
    entry2 = {128'h0, 64'd500, 32'd2, 8'h22, 2'b00, 2'b00, 1'b0, 1'b1, 1'b1, 1'b1, 1'b0, 1'b1};

    rst_n = 1'b0;
    sec_rst_n = 1'b0;
    cfg_prog_en = 1'b1;
    cfg_we = 1'b0;
    cfg_idx = 5'd0;
    cfg_wdata = 242'h0;
    cfg_lock = 1'b0;
    cfg_ren = 1'b0;
    cfg_raddr = 8'h0;
    cfg_parity_err_clr = 1'b0;
    lba_rd = 64'h0;
    req_rd = 1'b0;
    lba_wr = 64'h0;
    req_wr = 1'b0;

    repeat (2) @(posedge clk);
    #1 rst_n = 1'b1;
    sec_rst_n = 1'b1;
    @(negedge clk);
    check(cfg_fatal === 1'b0, "reset fatal");

    @(negedge clk);
    cfg_idx = 5'd0;
    cfg_wdata = entry0;
    cfg_we = 1'b1;
    @(negedge clk);
    cfg_we = 1'b0;
    #1;
    check(cfg_range_bad === 1'b0, "entry0 range valid");

    lba_rd = 64'd100;
    req_rd = 1'b1;
    lba_wr = 64'd103;
    req_wr = 1'b1;
    #1;
    check(hit_rd === 1'b1, "read range start hit");
    check(en_rd === 1'b1, "read enable");
    check(aes_rd === 1'b1, "read aes enable");
    check(sm4_rd === 1'b0, "read sm4 disable");
    check(key_rd === 8'h5A, "read key");
    check(mode_rd === 2'b01, "read mode");
    check(type_rd === 2'b10, "read type");
    check(hit_wr === 1'b1, "write range end hit");
    check(en_wr === 1'b1, "write enable");
    check(key_wr === 8'h5A, "write key");

    lba_rd = 64'd99;
    #1;
    check(hit_rd === 1'b0, "read below range");
    lba_rd = 64'd104;
    #1;
    check(hit_rd === 1'b0, "read above range");

    req_rd = 1'b0;
    req_wr = 1'b0;
    #1;
    check(hit_rd === 1'b0, "read request gated");
    check(hit_wr === 1'b0, "write request gated");

    cfg_ren = 1'b1;
    cfg_raddr = 8'd0;
    #1;
    check(cfg_rdata === entry0[31:0], "cfg readback word0");
    cfg_ren = 1'b0;
    #1;
    check(cfg_rdata === 32'h0, "cfg readback gated");

    cfg_idx = 5'd1;
    cfg_wdata = entry1;
    #1;
    check(cfg_range_bad === 1'b1, "overlap detected");
    @(negedge clk);
    cfg_we = 1'b1;
    @(negedge clk);
    cfg_we = 1'b0;
    #1;
    check(cfg_range_err === 1'b1, "range error sticky");
    check(cfg_fatal === 1'b1, "range fatal");
    @(negedge clk);
    cfg_parity_err_clr = 1'b1;
    @(negedge clk);
    cfg_parity_err_clr = 1'b0;
    #1;
    check(cfg_range_err === 1'b0, "range error clear");
    check(cfg_fatal === 1'b0, "fatal clear");

    @(negedge clk);
    cfg_lock = 1'b1;
    @(negedge clk);
    cfg_lock = 1'b0;
    #1;
    check(cfg_locked === 1'b1, "config locked");

    cfg_idx = 5'd2;
    cfg_wdata = entry2;
    @(negedge clk);
    cfg_we = 1'b1;
    @(negedge clk);
    cfg_we = 1'b0;
    cfg_ren = 1'b1;
    cfg_raddr = 8'd16;
    #1;
    check(cfg_rdata === 32'h0, "locked write ignored");
    cfg_ren = 1'b0;

    $display("TEST_PASS tc03_media_aes_cfg");
    $finish;
  end
endmodule