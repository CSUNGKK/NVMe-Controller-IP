`timescale 1ns/1ps
module tc08_pcie6_cq_csr_tb;
  reg clk;
  reg rst_n;
  reg cfg_wr;
  reg [2:0] cfg_qid;
  reg [2:0] cfg_fld;
  reg [63:0] cfg_data;
  reg [2:0] rd_qid;
  reg [2:0] rd_fld;
  wire [63:0] rd_data;
  wire [7:0] q_en_vec;
  wire [7:0] q_intr_en_vec;
  wire [7:0] q_contiguous_vec;
  wire [63:0] base_vec [0:7];
  wire [15:0] size_vec [0:7];
  wire [15:0] vector_vec [0:7];
  wire [6:0] ctrl_id_vec [0:7];
  wire [12:0] almost_full_thr_vec [0:7];

  initial clk = 1'b0;
  always #5 clk = ~clk;

  nvmc_pcie6_cq_csr_2048 #(.QUEUES(8), .QIDW(3)) dut (
    .clk(clk),
    .rst_n(rst_n),
    .cfg_wr(cfg_wr),
    .cfg_qid(cfg_qid),
    .cfg_fld(cfg_fld),
    .cfg_data(cfg_data),
    .rd_qid(rd_qid),
    .rd_fld(rd_fld),
    .rd_data(rd_data),
    .q_en_vec(q_en_vec),
    .q_intr_en_vec(q_intr_en_vec),
    .q_contiguous_vec(q_contiguous_vec),
    .base_vec(base_vec),
    .size_vec(size_vec),
    .vector_vec(vector_vec),
    .ctrl_id_vec(ctrl_id_vec),
    .almost_full_thr_vec(almost_full_thr_vec)
  );

  task automatic check(input cond, input [8*64-1:0] msg);
    begin
      if (!cond) begin
        $display("TEST_FAIL %0s", msg);
        $finish;
      end
    end
  endtask

  task automatic cfg_write(input [2:0] qid, input [2:0] fld, input [63:0] data);
    begin
      @(negedge clk);
      cfg_qid = qid;
      cfg_fld = fld;
      cfg_data = data;
      cfg_wr = 1'b1;
      @(negedge clk);
      cfg_wr = 1'b0;
    end
  endtask

  initial begin
    rst_n = 1'b0;
    cfg_wr = 1'b0;
    cfg_qid = 3'd0;
    cfg_fld = 3'd0;
    cfg_data = 64'd0;
    rd_qid = 3'd0;
    rd_fld = 3'd0;
    repeat (2) @(posedge clk);
    #1 rst_n = 1'b1;
    @(negedge clk);
    check(q_en_vec === 8'h00, "reset queue enable");
    check(q_intr_en_vec === 8'h00, "reset interrupt enable");
    check(q_contiguous_vec === 8'h00, "reset contiguous");

    cfg_write(3'd3, 3'd0, 64'h1234_5678_9ABC_DEF0);
    cfg_write(3'd3, 3'd1, 64'h0000_0000_0000_0055);
    cfg_write(3'd3, 3'd2, 64'h0000_0000_0000_0066);
    cfg_write(3'd3, 3'd3, 64'h0000_0000_0000_0025);
    cfg_write(3'd3, 3'd4, 64'h0000_0000_0000_0123);
    cfg_write(3'd3, 3'd5, 64'h0000_0000_0000_0001);
    cfg_write(3'd3, 3'd6, 64'h0000_0000_0000_0001);
    cfg_write(3'd3, 3'd7, 64'h0000_0000_0000_0001);

    check(base_vec[3] === 64'h1234_5678_9ABC_DEF0, "base field");
    check(size_vec[3] === 16'h0055, "size field");
    check(vector_vec[3] === 16'h0066, "vector field");
    check(ctrl_id_vec[3] === 7'h25, "ctrl id field");
    check(almost_full_thr_vec[3] === 13'h0123, "threshold field");
    check(q_en_vec[3] === 1'b1, "queue enable field");
    check(q_intr_en_vec[3] === 1'b1, "interrupt enable field");
    check(q_contiguous_vec[3] === 1'b1, "contiguous field");

    rd_qid = 3'd3;
    rd_fld = 3'd0;
    #1;
    check(rd_data === 64'h1234_5678_9ABC_DEF0, "read base");
    rd_fld = 3'd1;
    #1;
    check(rd_data === 64'h0000_0000_0000_0055, "read size");
    rd_fld = 3'd2;
    #1;
    check(rd_data === 64'h0000_0000_0000_0066, "read vector");
    rd_fld = 3'd3;
    #1;
    check(rd_data === 64'h0000_0000_0000_0025, "read ctrl id");
    rd_fld = 3'd4;
    #1;
    check(rd_data === 64'h0000_0000_0000_0123, "read threshold");
    rd_fld = 3'd5;
    #1;
    check(rd_data === 64'h0000_0000_0000_0001, "read queue enable");
    rd_fld = 3'd6;
    #1;
    check(rd_data === 64'h0000_0000_0000_0001, "read interrupt enable");
    rd_fld = 3'd7;
    #1;
    check(rd_data === 64'h0000_0000_0000_0001, "read contiguous");

    rd_qid = 3'd0;
    rd_fld = 3'd5;
    #1;
    check(rd_data === 64'h0, "unconfigured queue enable");

    $display("TEST_PASS tc08_pcie6_cq_csr");
    $finish;
  end
endmodule