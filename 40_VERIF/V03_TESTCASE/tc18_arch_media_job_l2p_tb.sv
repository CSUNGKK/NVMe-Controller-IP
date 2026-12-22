`timescale 1ns/1ps
module tc18_arch_media_job_l2p_tb;
  reg clk;
  reg rst_n;

  reg [1:0] port_rst_n;
  reg alloc_vld;
  reg [1:0] alloc_port;
  reg [15:0] alloc_idx;
  reg [1:0] done;
  wire [1:0] full;
  wire [1:0] done_err;
  wire [2:0] used0;
  wire [2:0] used1;
  wire rel_vld;
  wire [15:0] rel_idx;
  wire [1:0] rel_port;

  reg [1:0] upd_req;
  reg [63:0] upd_lba0;
  reg [63:0] upd_lba1;
  reg [63:0] upd_ppn0;
  reg [63:0] upd_ppn1;
  reg [31:0] upd_seq0;
  reg [31:0] upd_seq1;
  reg l2p_ack;
  wire [1:0] upd_ready;
  wire [1:0] upd_accept;
  wire [1:0] upd_stall;
  wire l2p_wr_en;
  wire [63:0] l2p_wr_lba;
  wire [63:0] l2p_wr_ppn;
  wire [1:0] l2p_wr_port;
  wire [31:0] l2p_wr_seq;
  wire l2p_busy;
  wire [1:0] l2p_owner_port;
  wire [1:0] l2p_full;

  integer i;

  initial clk = 1'b0;
  always #5 clk = ~clk;

  nvmc_job_track #(
    .PORT_NUM(2),
    .DEPTH(4),
    .IDX_W(16),
    .CNT_W(3)
  ) u_job (
    .clk(clk),
    .rst_n(rst_n),
    .port_rst_n(port_rst_n),
    .alloc_vld(alloc_vld),
    .alloc_port(alloc_port),
    .alloc_idx(alloc_idx),
    .done(done),
    .full(full),
    .done_err(done_err),
    .used0(used0),
    .used1(used1),
    .rel_vld(rel_vld),
    .rel_idx(rel_idx),
    .rel_port(rel_port)
  );

  nvmc_l2p_owner #(
    .DEPTH(4),
    .LBA_W(64),
    .PPN_W(64),
    .SEQ_W(32)
  ) u_l2p (
    .clk(clk),
    .rst_n(rst_n),
    .upd_req(upd_req),
    .upd_lba0(upd_lba0),
    .upd_lba1(upd_lba1),
    .upd_ppn0(upd_ppn0),
    .upd_ppn1(upd_ppn1),
    .upd_seq0(upd_seq0),
    .upd_seq1(upd_seq1),
    .port_rst_n(port_rst_n),
    .l2p_ack(l2p_ack),
    .upd_ready(upd_ready),
    .upd_accept(upd_accept),
    .upd_stall(upd_stall),
    .l2p_wr_en(l2p_wr_en),
    .l2p_wr_lba(l2p_wr_lba),
    .l2p_wr_ppn(l2p_wr_ppn),
    .l2p_wr_port(l2p_wr_port),
    .l2p_wr_seq(l2p_wr_seq),
    .l2p_busy(l2p_busy),
    .l2p_owner_port(l2p_owner_port),
    .full(l2p_full)
  );

  task automatic check(input cond, input [8*64-1:0] msg);
    begin
      if (!cond) begin
        $display("TEST_FAIL %0s", msg);
        $finish;
      end
    end
  endtask

  task automatic alloc_one(input [1:0] port, input [15:0] idx);
    begin
      @(negedge clk);
      alloc_vld = 1'b1;
      alloc_port = port;
      alloc_idx = idx;
      @(negedge clk);
      alloc_vld = 1'b0;
    end
  endtask

  task automatic l2p_push0(input [63:0] lba, input [63:0] ppn, input [31:0] seq);
    begin
      @(negedge clk);
      upd_req = 2'b01;
      upd_lba0 = lba;
      upd_ppn0 = ppn;
      upd_seq0 = seq;
      @(negedge clk);
      upd_req = 2'b00;
    end
  endtask

  initial begin
    rst_n = 1'b0;
    port_rst_n = 2'b11;
    alloc_vld = 1'b0;
    alloc_port = 2'b00;
    alloc_idx = 16'd0;
    done = 2'b00;
    upd_req = 2'b00;
    upd_lba0 = 64'd0;
    upd_lba1 = 64'd0;
    upd_ppn0 = 64'd0;
    upd_ppn1 = 64'd0;
    upd_seq0 = 32'd0;
    upd_seq1 = 32'd0;
    l2p_ack = 1'b0;
    repeat (2) @(posedge clk);
    #1 rst_n = 1'b1;
    @(negedge clk);
    #1;
    check(used0 === 3'd0, "job reset used0");
    check(used1 === 3'd0, "job reset used1");
    check(full === 2'b00, "job reset not full");
    check(rel_vld === 1'b0, "job reset no release");
    check(l2p_wr_en === 1'b0, "l2p reset idle");
    check(upd_ready === 2'b11, "l2p reset ready");

    @(negedge clk);
    done = 2'b01;
    #1;
    check(done_err === 2'b01, "job done without live error");
    @(negedge clk);
    done = 2'b00;

    alloc_one(2'b01, 16'h0010);
    alloc_one(2'b01, 16'h0011);
    alloc_one(2'b10, 16'h0020);
    alloc_one(2'b10, 16'h0021);
    #1;
    check(used0 === 3'd2, "job port0 allocated two");
    check(used1 === 3'd2, "job port1 allocated two");
    check(full === 2'b00, "job not full at two");

    @(negedge clk);
    done = 2'b01;
    @(negedge clk);
    done = 2'b00;
    #1;
    check(rel_vld === 1'b1, "job port0 release valid");
    check(rel_port === 2'b01, "job port0 release port");
    check(rel_idx === 16'h0010, "job port0 release index");
    @(negedge clk);
    #1;
    check(used0 === 3'd1, "job port0 release consumed");
    check(rel_vld === 1'b0, "job release idle after consume");

    @(negedge clk);
    done = 2'b10;
    @(negedge clk);
    done = 2'b00;
    #1;
    check(rel_vld === 1'b1, "job port1 release valid");
    check(rel_port === 2'b10, "job port1 release port");
    check(rel_idx === 16'h0020, "job port1 release index");
    @(negedge clk);
    #1;
    check(used1 === 3'd1, "job port1 release consumed");

    alloc_one(2'b01, 16'h0012);
    alloc_one(2'b10, 16'h0022);
    @(negedge clk);
    done = 2'b11;
    @(negedge clk);
    done = 2'b00;
    #1;
    check(rel_vld === 1'b1, "job dual release valid");
    check(rel_port === 2'b01, "job round robin port0 first");
    check(rel_idx === 16'h0011, "job round robin index port0");
    @(negedge clk);
    #1;
    check(rel_vld === 1'b1, "job dual release second valid");
    check(rel_port === 2'b10, "job round robin port1 second");
    check(rel_idx === 16'h0021, "job round robin index port1");
    @(negedge clk);
    #1;
    check(rel_vld === 1'b0, "job dual release drained");
    check(used0 === 3'd1, "job port0 one live");
    check(used1 === 3'd1, "job port1 one live");

    alloc_one(2'b01, 16'h0013);
    alloc_one(2'b01, 16'h0014);
    alloc_one(2'b01, 16'h0015);
    #1;
    check(used0 === 3'd4, "job port0 full depth");
    check(full === 2'b01, "job port0 full flag");
    alloc_one(2'b01, 16'h0016);
    #1;
    check(used0 === 3'd4, "job full ignores allocation");
    @(negedge clk);
    port_rst_n = 2'b01;
    @(negedge clk);
    port_rst_n = 2'b11;
    #1;
    check(used1 === 3'd0, "job port1 reset isolates");
    check(used0 === 3'd4, "job port0 unaffected by peer reset");
    @(negedge clk);
    port_rst_n = 2'b10;
    @(negedge clk);
    port_rst_n = 2'b11;
    #1;
    check(used0 === 3'd0, "job port0 reset clears");
    check(full === 2'b00, "job full cleared after reset");

    @(negedge clk);
    upd_req = 2'b01;
    upd_lba0 = 64'h100;
    upd_ppn0 = 64'h1000;
    upd_seq0 = 32'd1;
    #1;
    check(upd_accept === 2'b01, "l2p accept port0");
    check(l2p_wr_en === 1'b0, "l2p not active before enqueue");
    @(negedge clk);
    upd_req = 2'b00;
    #1;
    check(l2p_busy === 1'b1, "l2p busy after enqueue");
    check(l2p_wr_en === 1'b1, "l2p write enable after enqueue");
    check(l2p_wr_lba === 64'h100, "l2p lba port0");
    check(l2p_wr_ppn === 64'h1000, "l2p ppn port0");
    check(l2p_wr_port === 2'b01, "l2p port0 owner");
    check(l2p_wr_seq === 32'd1, "l2p seq port0");
    check(l2p_owner_port === 2'b01, "l2p owner port0 output");

    @(negedge clk);
    upd_req = 2'b10;
    upd_lba1 = 64'h200;
    upd_ppn1 = 64'h2000;
    upd_seq1 = 32'd2;
    #1;
    check(upd_accept === 2'b10, "l2p accept port1");
    @(negedge clk);
    upd_req = 2'b00;
    #1;
    check(l2p_wr_port === 2'b01, "l2p remains port0 before ack");
    check(l2p_owner_port === 2'b01, "l2p owner port0 before ack");

    @(negedge clk);
    l2p_ack = 1'b1;
    @(negedge clk);
    #1;
    check(l2p_wr_en === 1'b1, "l2p switches to port1");
    check(l2p_wr_port === 2'b10, "l2p port1 owner after ack");
    check(l2p_wr_lba === 64'h200, "l2p lba port1");
    check(l2p_wr_ppn === 64'h2000, "l2p ppn port1");
    check(l2p_wr_seq === 32'd2, "l2p seq port1");
    check(l2p_owner_port === 2'b10, "l2p owner port1 output");
    @(negedge clk);
    l2p_ack = 1'b0;
    #1;
    check(l2p_busy === 1'b0, "l2p drained busy low");
    check(l2p_wr_en === 1'b0, "l2p drained write low");

    for (i = 0; i < 4; i = i + 1) begin
      l2p_push0(64'h300 + i, 64'h3000 + i, 32'd10 + i);
    end
    #1;
    check(l2p_full === 2'b10, "l2p port0 full");
    check(upd_ready === 2'b10, "l2p port0 not ready when full");
    @(negedge clk);
    upd_req = 2'b01;
    upd_lba0 = 64'h400;
    upd_ppn0 = 64'h4000;
    upd_seq0 = 32'd20;
    #1;
    check(upd_accept === 2'b00, "l2p full rejects port0");
    check(upd_stall === 2'b01, "l2p full stalls port0");
    @(negedge clk);
    upd_req = 2'b00;

    @(negedge clk);
    port_rst_n = 2'b10;
    @(negedge clk);
    port_rst_n = 2'b11;
    #1;
    check(l2p_full === 2'b00, "l2p port0 reset clears full");
    check(upd_ready === 2'b11, "l2p port0 reset restores ready");
    check(l2p_busy === 1'b0, "l2p empty after port reset");

    upd_req = 2'b10;
    upd_lba1 = 64'h500;
    upd_ppn1 = 64'h5000;
    upd_seq1 = 32'd30;
    @(negedge clk);
    upd_req = 2'b00;
    #1;
    check(l2p_busy === 1'b1, "l2p port1 entry pending");
    @(negedge clk);
    port_rst_n = 2'b01;
    @(negedge clk);
    port_rst_n = 2'b11;
    #1;
    check(l2p_busy === 1'b0, "l2p port1 reset clears entry");

    $display("TEST_PASS tc18_arch_media_job_l2p");
    $finish;
  end
endmodule