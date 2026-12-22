`timescale 1ns/1ps
module tc05_port_reset_tb;
  reg clk;
  reg rst_n;
  reg perst_n;
  reg flr_req;
  reg drain_ack;
  wire port_rst_n;
  wire drain_req;
  wire isolate;
  wire reset_busy;
  wire reset_done;
  wire drain_timeout;

  initial clk = 1'b0;
  always #5 clk = ~clk;

  nvmc_port_reset #(.DRAIN_TMOUT_W(3)) dut (
    .clk(clk),
    .rst_n(rst_n),
    .perst_n(perst_n),
    .flr_req(flr_req),
    .drain_ack(drain_ack),
    .port_rst_n(port_rst_n),
    .drain_req(drain_req),
    .isolate(isolate),
    .reset_busy(reset_busy),
    .reset_done(reset_done),
    .drain_timeout(drain_timeout)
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
    perst_n = 1'b1;
    flr_req = 1'b0;
    drain_ack = 1'b0;
    repeat (2) @(posedge clk);
    #1 rst_n = 1'b1;
    repeat (2) @(posedge clk);
    @(negedge clk);
    check(port_rst_n === 1'b1, "reset released");
    check(reset_busy === 1'b0, "idle not busy");

    @(negedge clk);
    flr_req = 1'b1;
    @(negedge clk);
    flr_req = 1'b0;
    wait (reset_busy === 1'b1);
    @(negedge clk);
    check(drain_req === 1'b1, "flr drain request");
    check(isolate === 1'b1, "flr isolate");
    check(port_rst_n === 1'b0, "flr port reset");
    drain_ack = 1'b1;
    @(negedge clk);
    drain_ack = 1'b0;
    wait (reset_done === 1'b1);
    #1;
    check(port_rst_n === 1'b1, "flr reset done release");
    check(reset_busy === 1'b0, "flr reset done idle");

    @(negedge clk);
    flr_req = 1'b1;
    @(negedge clk);
    flr_req = 1'b0;
    wait (reset_busy === 1'b1);
    wait (drain_timeout === 1'b1);
    check(drain_timeout === 1'b1, "drain timeout flag");
    wait (reset_done === 1'b1);
    #1;
    check(port_rst_n === 1'b1, "timeout reset done");

    @(negedge clk);
    perst_n = 1'b0;
    wait (reset_busy === 1'b1);
    @(negedge clk);
    check(drain_req === 1'b1, "perst drain request");
    check(isolate === 1'b1, "perst isolate");
    perst_n = 1'b1;
    drain_ack = 1'b1;
    @(negedge clk);
    drain_ack = 1'b0;
    repeat (3) @(posedge clk);
    wait (reset_done === 1'b1);
    #1;
    check(port_rst_n === 1'b1, "perst reset done");

    $display("TEST_PASS tc05_port_reset");
    $finish;
  end
endmodule