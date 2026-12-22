`timescale 1ns/1ps
module tc07_pcie6_cq_map_tb;
  reg clk;
  reg rst_n;
  reg [7:0] cq_en_vec;
  reg [15:0] cq_size_vec [0:7];
  reg db_wr;
  reg [2:0] db_qid;
  reg [15:0] db_tail;
  wire [7:0] db_pulse_vec;
  wire [7:0] hdbl_wr_vec;
  wire [15:0] tail_vec [0:7];
  wire inv_valid;
  wire [2:0] inv_qid;
  wire [2:0] inv_err;

  integer i;

  initial clk = 1'b0;
  always #5 clk = ~clk;

  nvmc_pcie6_cq_map_2048 #(.QUEUES(8), .QIDW(3)) dut (
    .clk(clk),
    .rst_n(rst_n),
    .cq_en_vec(cq_en_vec),
    .cq_size_vec(cq_size_vec),
    .db_wr(db_wr),
    .db_qid(db_qid),
    .db_tail(db_tail),
    .db_pulse_vec(db_pulse_vec),
    .hdbl_wr_vec(hdbl_wr_vec),
    .tail_vec(tail_vec),
    .inv_valid(inv_valid),
    .inv_qid(inv_qid),
    .inv_err(inv_err)
  );

  task automatic check(input cond, input [8*64-1:0] msg);
    begin
      if (!cond) begin
        $display("TEST_FAIL %0s", msg);
        $finish;
      end
    end
  endtask

  task automatic db_write(input [2:0] qid, input [15:0] tail);
    begin
      @(negedge clk);
      db_qid = qid;
      db_tail = tail;
      db_wr = 1'b1;
      @(negedge clk);
      db_wr = 1'b0;
    end
  endtask

  initial begin
    rst_n = 1'b0;
    cq_en_vec = 8'b0000_0101;
    for (i = 0; i < 8; i = i + 1)
      cq_size_vec[i] = 16'd16;
    db_wr = 1'b0;
    db_qid = 3'd0;
    db_tail = 16'd0;
    repeat (2) @(posedge clk);
    #1 rst_n = 1'b1;
    @(negedge clk);
    for (i = 0; i < 8; i = i + 1)
      check(tail_vec[i] === 16'd0, "reset tail");

    db_write(3'd2, 16'd5);
    check(db_pulse_vec === 8'b0000_0100, "valid db pulse");
    check(hdbl_wr_vec === 8'b0000_0100, "valid hdbl write");
    check(tail_vec[2] === 16'd5, "valid tail update");
    check(inv_valid === 1'b0, "valid no error");

    db_write(3'd2, 16'd5);
    check(db_pulse_vec === 8'b0000_0000, "same tail no pulse");
    check(inv_valid === 1'b1, "same tail invalid");
    check(inv_qid === 3'd2, "same tail qid");
    check(inv_err === 3'b100, "same tail error code");

    db_write(3'd1, 16'd3);
    check(db_pulse_vec === 8'b0000_0000, "disabled queue no pulse");
    check(inv_valid === 1'b1, "disabled queue invalid");
    check(inv_qid === 3'd1, "disabled queue qid");
    check(inv_err === 3'b001, "disabled queue error code");

    db_write(3'd0, 16'd16);
    check(inv_valid === 1'b1, "tail range invalid");
    check(inv_qid === 3'd0, "tail range qid");
    check(inv_err === 3'b010, "tail range error code");

    db_write(3'd0, 16'd15);
    check(db_pulse_vec === 8'b0000_0001, "second queue pulse");
    check(tail_vec[0] === 16'd15, "second queue tail");
    check(tail_vec[2] === 16'd5, "independent tail");
    check(inv_valid === 1'b0, "second queue valid");

    $display("TEST_PASS tc07_pcie6_cq_map");
    $finish;
  end
endmodule