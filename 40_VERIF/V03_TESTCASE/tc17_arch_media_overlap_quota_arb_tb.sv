`timescale 1ns/1ps
module tc17_arch_media_overlap_quota_arb_tb;
  reg clk;
  reg rst_n;

  reg [1:0] push_vld;
  reg [63:0] push_start0;
  reg [63:0] push_start1;
  reg [31:0] push_len0;
  reg [31:0] push_len1;
  reg push_write0;
  reg push_write1;
  reg [31:0] push_seq0;
  reg [31:0] push_seq1;
  wire [1:0] accept;
  wire accept_vld;
  wire [1:0] accept_port;
  wire [15:0] alloc_idx;
  wire [1:0] hit_vld;
  wire [15:0] hit_idx0;
  wire [15:0] hit_idx1;
  wire [1:0] hit_port0;
  wire [1:0] hit_port1;
  wire [31:0] hit_seq0;
  wire [31:0] hit_seq1;
  wire [1:0] result0;
  wire [1:0] result1;
  reg rel_vld;
  reg [15:0] rel_idx;
  reg [1:0] port_rst_n;
  wire table_full;
  wire table_empty;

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

  reg [3:0] wt0;
  reg [3:0] wt1;
  reg [1:0] req;
  reg [1:0] credit_ok;
  wire [1:0] grant;
  wire grant_vld;
  wire [1:0] grant_port;
  wire [1:0] blocked;
  wire cfg_err;

  integer i;

  initial clk = 1'b0;
  always #5 clk = ~clk;

  nvmc_media_ovlp #(
    .PORT_NUM(2),
    .TBL_DEPTH(8),
    .LBA_W(64),
    .LEN_W(32),
    .SEQ_W(32)
  ) u_ovlp (
    .clk(clk),
    .rst_n(rst_n),
    .push_vld(push_vld),
    .push_start0(push_start0),
    .push_start1(push_start1),
    .push_len0(push_len0),
    .push_len1(push_len1),
    .push_write0(push_write0),
    .push_write1(push_write1),
    .push_seq0(push_seq0),
    .push_seq1(push_seq1),
    .accept(accept),
    .accept_vld(accept_vld),
    .accept_port(accept_port),
    .alloc_idx(alloc_idx),
    .hit_vld(hit_vld),
    .hit_idx0(hit_idx0),
    .hit_idx1(hit_idx1),
    .hit_port0(hit_port0),
    .hit_port1(hit_port1),
    .hit_seq0(hit_seq0),
    .hit_seq1(hit_seq1),
    .result0(result0),
    .result1(result1),
    .rel_vld(rel_vld),
    .rel_idx(rel_idx),
    .port_rst_n(port_rst_n),
    .table_full(table_full),
    .table_empty(table_empty)
  );

  nvmc_media_quota #(.CNT_W(8)) u_quota (
    .clk(clk),
    .rst_n(rst_n),
    .port_rst_n0(port_rst_n[0]),
    .port_rst_n1(port_rst_n[1]),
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

  nvmc_media_arb #(.PORT_NUM(2), .WT_W(4), .SUM_W(5)) u_arb (
    .clk(clk),
    .rst_n(rst_n),
    .wt0(wt0),
    .wt1(wt1),
    .req(req),
    .credit_ok(credit_ok),
    .grant(grant),
    .grant_vld(grant_vld),
    .grant_port(grant_port),
    .blocked(blocked),
    .cfg_err(cfg_err)
  );

  task automatic check(input cond, input [8*64-1:0] msg);
    begin
      if (!cond) begin
        $display("TEST_FAIL %0s", msg);
        $finish;
      end
    end
  endtask

  task automatic push_port0(input [63:0] s, input [31:0] l, input w, input [31:0] seq);
    begin
      @(negedge clk);
      push_vld = 2'b01;
      push_start0 = s;
      push_len0 = l;
      push_write0 = w;
      push_seq0 = seq;
      @(negedge clk);
      push_vld = 2'b00;
    end
  endtask

  initial begin
    rst_n = 1'b0;
    push_vld = 2'b00;
    push_start0 = 64'd0;
    push_start1 = 64'd0;
    push_len0 = 32'd0;
    push_len1 = 32'd0;
    push_write0 = 1'b0;
    push_write1 = 1'b0;
    push_seq0 = 32'd0;
    push_seq1 = 32'd0;
    rel_vld = 1'b0;
    rel_idx = 16'd0;
    port_rst_n = 2'b11;
    alloc0 = 1'b0;
    alloc1 = 1'b0;
    free0 = 1'b0;
    free1 = 1'b0;
    quota0 = 8'd2;
    quota1 = 8'd2;
    shared_max = 8'd3;
    wt0 = 4'd2;
    wt1 = 4'd1;
    req = 2'b00;
    credit_ok = 2'b11;
    repeat (2) @(posedge clk);
    #1 rst_n = 1'b1;
    @(negedge clk);
    #1;
    check(table_empty === 1'b1, "media overlap reset empty");
    check(table_full === 1'b0, "media overlap reset not full");
    check(credit_ok0 === 1'b1, "quota credit0 reset");
    check(credit_ok1 === 1'b1, "quota credit1 reset");
    check(grant_vld === 1'b0, "arb idle");

    @(negedge clk);
    push_vld = 2'b01;
    push_start0 = 64'h100;
    push_len0 = 32'h10;
    push_write0 = 1'b1;
    push_seq0 = 32'd5;
    alloc0 = 1'b1;
    #1;
    check(accept === 2'b01, "accept first media request");
    check(accept_vld === 1'b1, "accept valid first request");
    check(alloc_idx === 16'd0, "first allocation index");
    check(result0 === 2'd0, "first request pass");
    @(negedge clk);
    push_vld = 2'b00;
    alloc0 = 1'b0;
    #1;
    check(table_empty === 1'b0, "table non-empty after push");
    check(used0 === 8'd1, "quota consumed after accept");

    @(negedge clk);
    push_vld = 2'b10;
    push_start1 = 64'h108;
    push_len1 = 32'h10;
    push_write1 = 1'b0;
    push_seq1 = 32'd6;
    #1;
    check(hit_vld === 2'b10, "read overlap with write detected");
    check(hit_idx1 === 16'd0, "overlap index port1");
    check(hit_port1 === 2'b01, "overlap owner port0");
    check(hit_seq1 === 32'd5, "overlap sequence port0");
    check(result1 === 2'd1, "overlap wait result");
    check(accept_vld === 1'b0, "overlap request not accepted");
    @(negedge clk);
    push_vld = 2'b00;

    @(negedge clk);
    push_vld = 2'b10;
    push_start1 = 64'h200;
    push_len1 = 32'h10;
    push_write1 = 1'b0;
    push_seq1 = 32'd7;
    alloc1 = 1'b1;
    #1;
    check(hit_vld === 2'b00, "non-overlap request no hit");
    check(accept === 2'b10, "port1 request accepted");
    check(result1 === 2'd0, "port1 request pass");
    @(negedge clk);
    push_vld = 2'b00;
    alloc1 = 1'b0;
    #1;
    check(used1 === 8'd1, "port1 quota consumed");

    @(negedge clk);
    push_vld = 2'b01;
    push_start0 = 64'h208;
    push_len0 = 32'h8;
    push_write0 = 1'b0;
    push_seq0 = 32'd8;
    alloc0 = 1'b1;
    #1;
    check(hit_vld === 2'b00, "read read overlap allowed");
    check(accept === 2'b01, "read read request accepted");
    @(negedge clk);
    push_vld = 2'b00;
    alloc0 = 1'b0;
    #1;
    check(used0 === 8'd2, "port0 quota two used");

    @(negedge clk);
    push_vld = 2'b01;
    push_start0 = 64'h100;
    push_len0 = 32'h4;
    push_write0 = 1'b1;
    push_seq0 = 32'd4;
    alloc0 = 1'b1;
    #1;
    check(hit_vld === 2'b00, "older sequence bypasses wait");
    check(accept === 2'b01, "older sequence accepted");
    @(negedge clk);
    push_vld = 2'b00;
    alloc0 = 1'b0;
    #1;
    check(used0 === 8'd3, "port0 shared quota used");

    @(negedge clk);
    push_vld = 2'b10;
    push_start1 = 64'h100;
    push_len1 = 32'h4;
    push_write1 = 1'b1;
    push_seq1 = 32'd9;
    #1;
    check(hit_vld === 2'b10, "newer write waits on older entry");
    check(result1 === 2'd1, "newer write wait result");
    check(accept_vld === 1'b0, "newer write not accepted");
    @(negedge clk);
    push_vld = 2'b00;

    @(negedge clk);
    rel_vld = 1'b1;
    rel_idx = 16'd0;
    @(negedge clk);
    rel_vld = 1'b0;
    port_rst_n = 2'b10;
    @(negedge clk);
    port_rst_n = 2'b01;
    @(negedge clk);
    #1;
    check(table_empty === 1'b1, "port reset clears media table");

    port_rst_n = 2'b11;
    for (i = 0; i < 8; i = i + 1) begin
      @(negedge clk);
      push_vld = 2'b01;
      push_start0 = 64'h1000 + i * 64'h20;
      push_len0 = 32'h4;
      push_write0 = 1'b0;
      push_seq0 = 32'd10 + i;
    end
    @(negedge clk);
    push_vld = 2'b00;
    #1;
    check(table_full === 1'b1, "media table full");

    @(negedge clk);
    push_vld = 2'b01;
    push_start0 = 64'h2000;
    push_len0 = 32'h4;
    push_write0 = 1'b0;
    push_seq0 = 32'd100;
    #1;
    check(result0 === 2'd2, "full table abort result");
    check(accept_vld === 1'b0, "full table rejects request");
    @(negedge clk);
    push_vld = 2'b00;
    port_rst_n = 2'b10;
    @(negedge clk);
    port_rst_n = 2'b11;
    #1;
    check(table_empty === 1'b1, "port reset clears full table");

    @(negedge clk);
    #1;
    check(used0 === 8'd0, "quota port0 reset clears usage");
    check(used1 === 8'd0, "quota port1 reset clears usage");
    check(shared_used === 8'd0, "quota port reset clears shared");

    @(negedge clk);
    alloc0 = 1'b1;
    @(negedge clk);
    alloc0 = 1'b0;
    @(negedge clk);
    alloc0 = 1'b1;
    @(negedge clk);
    alloc0 = 1'b0;
    @(negedge clk);
    alloc1 = 1'b1;
    @(negedge clk);
    alloc1 = 1'b0;
    @(negedge clk);
    alloc1 = 1'b1;
    @(negedge clk);
    alloc1 = 1'b0;
    @(negedge clk);
    alloc0 = 1'b1;
    @(negedge clk);
    alloc0 = 1'b0;
    @(negedge clk);
    alloc1 = 1'b1;
    @(negedge clk);
    alloc1 = 1'b0;
    @(negedge clk);
    alloc0 = 1'b1;
    @(negedge clk);
    alloc0 = 1'b0;
    #1;
    check(used0 === 8'd4, "quota port0 uses shared after local");
    check(used1 === 8'd3, "quota port1 uses shared after local");
    check(shared_used === 8'd3, "quota shared maximum reached");
    check(credit_ok0 === 1'b0, "quota credit0 exhausted");
    check(credit_ok1 === 1'b0, "quota credit1 exhausted");
    check(overflow0 === 1'b0, "quota no overflow before extra alloc0");
    @(negedge clk);
    alloc0 = 1'b1;
    @(negedge clk);
    alloc0 = 1'b0;
    #1;
    check(overflow0 === 1'b1, "quota overflow0 on shared limit");
    check(used0 === 8'd4, "quota overflow0 no increment");
    @(negedge clk);
    alloc1 = 1'b1;
    @(negedge clk);
    alloc1 = 1'b0;
    #1;
    check(overflow1 === 1'b1, "quota overflow1 on shared limit");
    check(used1 === 8'd3, "quota overflow1 no increment");

    @(negedge clk);
    free1 = 1'b1;
    @(negedge clk);
    free1 = 1'b0;
    #1;
    check(used1 === 8'd2, "quota free1 reduces usage");
    check(shared_used === 8'd2, "quota free1 releases shared");
    check(credit_ok1 === 1'b1, "quota port1 credit restored");
    check(overflow1 === 1'b0, "quota overflow1 clears on release");
    @(negedge clk);
    free0 = 1'b1;
    @(negedge clk);
    free0 = 1'b0;
    #1;
    check(used0 === 8'd3, "quota free0 reduces usage");
    check(shared_used === 8'd1, "quota free0 releases shared");
    check(overflow0 === 1'b0, "quota overflow0 clears on release");

    req = 2'b11;
    credit_ok = 2'b11;
    #1;
    check(grant === 2'b01, "arb weighted grant slot0");
    check(grant_vld === 1'b1, "arb grant valid slot0");
    @(negedge clk);
    #1;
    check(grant === 2'b01, "arb weighted grant slot1");
    @(negedge clk);
    #1;
    check(grant === 2'b10, "arb weighted grant slot2 port1");
    @(negedge clk);
    #1;
    check(grant === 2'b01, "arb weighted grant wrap port0");
    @(negedge clk);
    #1;
    check(grant === 2'b01, "arb weighted grant second port0");
    @(negedge clk);
    #1;
    check(grant === 2'b10, "arb weighted grant second port1");

    credit_ok = 2'b10;
    #1;
    check(grant === 2'b10, "arb credit blocked port0 grants port1");
    check(blocked === 2'b01, "arb blocked port0 flag");
    credit_ok = 2'b00;
    #1;
    check(grant_vld === 1'b0, "arb no credit no grant");
    check(blocked === 2'b11, "arb both blocked");
    credit_ok = 2'b11;
    wt0 = 4'd0;
    wt1 = 4'd0;
    #1;
    check(cfg_err === 1'b1, "arb zero weights error");
    check(grant_vld === 1'b0, "arb error no grant");

    $display("TEST_PASS tc17_arch_media_overlap_quota_arb");
    $finish;
  end
endmodule