`timescale 1ns/1ps
module tc01_sync_fifo_tb;
  reg clk;
  reg rst_n;
  reg flush;
  reg push;
  reg pop;
  reg [15:0] data_in;
  wire [15:0] data_out;
  wire full;
  wire empty;
  wire [1:0] avail;

  initial clk = 1'b0;
  always #5 clk = ~clk;

  nvmc_sync_fifo #(.WIDTH(16), .DEPTH(4)) dut (
    .clk(clk),
    .rst_n(rst_n),
    .data_in(data_in),
    .data_out(data_out),
    .full(full),
    .empty(empty),
    .avail(avail),
    .flush(flush),
    .push(push),
    .pop(pop)
  );

  task automatic check(input cond, input [8*64-1:0] msg);
    begin
      if (!cond) begin
        $display("TEST_FAIL %0s", msg);
        $finish;
      end
    end
  endtask

  task automatic push_word(input [15:0] value);
    begin
      @(negedge clk);
      data_in = value;
      push = 1'b1;
      pop = 1'b0;
      @(negedge clk);
      push = 1'b0;
    end
  endtask

  task automatic pop_expect(input [15:0] value);
    begin
      @(negedge clk);
      pop = 1'b1;
      push = 1'b0;
      #1;
      check(data_out === value, "pop data mismatch");
      @(negedge clk);
      pop = 1'b0;
    end
  endtask

  initial begin
    rst_n = 1'b0;
    flush = 1'b0;
    push = 1'b0;
    pop = 1'b0;
    data_in = 16'h0000;
    repeat (2) @(posedge clk);
    #1 rst_n = 1'b1;
    @(negedge clk);
    check(empty === 1'b1, "reset empty");
    check(full === 1'b0, "reset full");

    push_word(16'h1111);
    push_word(16'h2222);
    push_word(16'h3333);
    push_word(16'h4444);
    check(full === 1'b1, "full after four pushes");
    check(empty === 1'b0, "not empty after pushes");

    push_word(16'hDEAD);
    check(full === 1'b1, "full push ignored");

    pop_expect(16'h1111);
    pop_expect(16'h2222);
    pop_expect(16'h3333);
    pop_expect(16'h4444);
    check(empty === 1'b1, "empty after pops");
    check(full === 1'b0, "not full after pops");

    push_word(16'h5555);
    push_word(16'h6666);
    @(negedge clk);
    flush = 1'b1;
    @(negedge clk);
    flush = 1'b0;
    check(empty === 1'b1, "empty after flush");
    check(full === 1'b0, "not full after flush");

    $display("TEST_PASS tc01_sync_fifo");
    $finish;
  end
endmodule