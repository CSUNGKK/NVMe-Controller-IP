`timescale 1ns/1ps
module tc13_arch_plp_powerfail_tb;
  reg clk;
  reg rst_n;
  reg pwr_fail;
  reg pwr_good;
  reg energy_ok;
  reg recover_en;
  reg [1:0] drain_ack;
  reg [1:0] job_active;
  reg flush_ack;
  reg recovery_ack;
  wire stop_host;
  wire [1:0] drain_req;
  wire flush_busy;
  wire flush_done;
  wire flush_abort;
  wire [2:0] flush_region;
  wire flush_req;
  wire recovery_busy;
  wire recovery_done;
  wire [2:0] recovery_region;
  wire recovery_req;
  wire pwr_fail_latched;
  wire [2:0] state;

  initial clk = 1'b0;
  always #5 clk = ~clk;

  nvmc_plp #(
    .PORT_NUM(2),
    .TIMEOUT_W(4),
    .TIMEOUT_VAL(8),
    .REGION_NUM(2)
  ) dut (
    .clk(clk),
    .rst_n(rst_n),
    .pwr_fail(pwr_fail),
    .pwr_good(pwr_good),
    .energy_ok(energy_ok),
    .recover_en(recover_en),
    .drain_ack(drain_ack),
    .job_active(job_active),
    .flush_ack(flush_ack),
    .recovery_ack(recovery_ack),
    .stop_host(stop_host),
    .drain_req(drain_req),
    .flush_busy(flush_busy),
    .flush_done(flush_done),
    .flush_abort(flush_abort),
    .flush_region(flush_region),
    .flush_req(flush_req),
    .recovery_busy(recovery_busy),
    .recovery_done(recovery_done),
    .recovery_region(recovery_region),
    .recovery_req(recovery_req),
    .pwr_fail_latched(pwr_fail_latched),
    .state(state)
  );

  task automatic check(input cond, input [8*64-1:0] msg);
    begin
      if (!cond) begin
        $display("TEST_FAIL %0s", msg);
        $finish;
      end
    end
  endtask

  task automatic reset_dut;
    begin
      rst_n = 1'b0;
      repeat (3) @(posedge clk);
      #1 rst_n = 1'b1;
      repeat (4) @(posedge clk);
    end
  endtask

  task automatic pulse_flush_ack;
    begin
      @(negedge clk);
      flush_ack = 1'b1;
      @(negedge clk);
      flush_ack = 1'b0;
    end
  endtask

  task automatic pulse_recovery_ack;
    begin
      @(negedge clk);
      recovery_ack = 1'b1;
      @(negedge clk);
      recovery_ack = 1'b0;
    end
  endtask

  initial begin
    rst_n = 1'b0;
    pwr_fail = 1'b0;
    pwr_good = 1'b1;
    energy_ok = 1'b1;
    recover_en = 1'b0;
    drain_ack = 2'b00;
    job_active = 2'b11;
    flush_ack = 1'b0;
    recovery_ack = 1'b0;
    reset_dut;
    check(stop_host === 1'b0, "idle before failure");
    check(flush_req === 1'b0, "idle flush inactive");

    @(negedge clk);
    pwr_fail = 1'b1;
    wait (stop_host === 1'b1);
    @(negedge clk);
    check(state === 3'd1, "power fail drain state");
    check(pwr_fail_latched === 1'b1, "power fail latched");
    check(drain_req === 2'b11, "drain request both ports");
    check(flush_req === 1'b0, "flush waiting drain");
    drain_ack = 2'b11;
    @(negedge clk);
    drain_ack = 2'b00;
    wait (flush_req === 1'b1);
    @(negedge clk);
    check(state === 3'd2, "flush state");
    check(flush_busy === 1'b1, "flush busy");
    check(flush_region === 3'd0, "flush region0");
    pulse_flush_ack;
    check(flush_region === 3'd1, "flush region1");
    check(flush_req === 1'b1, "flush continues");
    pulse_flush_ack;
    wait (flush_done === 1'b1);
    #1;
    check(state === 3'd3, "flush done state");
    check(flush_req === 1'b0, "flush done request low");
    check(stop_host === 1'b1, "host stopped after flush");

    pwr_fail = 1'b0;
    reset_dut;
    check(state === 3'd0, "recovery idle state");
    @(negedge clk);
    recover_en = 1'b1;
    @(negedge clk);
    recover_en = 1'b0;
    wait (recovery_req === 1'b1);
    @(negedge clk);
    check(state === 3'd5, "recovery state");
    check(recovery_busy === 1'b1, "recovery busy");
    check(recovery_region === 3'd0, "recovery region0");
    pulse_recovery_ack;
    check(recovery_region === 3'd1, "recovery region1");
    check(recovery_req === 1'b1, "recovery continues");
    pulse_recovery_ack;
    wait (recovery_done === 1'b1);
    #1;
    check(state === 3'd0, "recovery done idle");
    check(recovery_req === 1'b0, "recovery request low");

    reset_dut;
    energy_ok = 1'b0;
    @(negedge clk);
    pwr_fail = 1'b1;
    wait (flush_abort === 1'b1);
    @(negedge clk);
    check(state === 3'd4, "abort state on energy loss");
    check(flush_req === 1'b0, "abort flush request low");
    check(stop_host === 1'b1, "abort host stopped");

    energy_ok = 1'b1;
    pwr_fail = 1'b0;
    reset_dut;
    @(negedge clk);
    pwr_fail = 1'b1;
    wait (flush_req === 1'b1);
    @(negedge clk);
    check(flush_busy === 1'b1, "timeout enters flush");
    check(drain_ack === 2'b00, "timeout without drain ack");

    $display("TEST_PASS tc13_arch_plp_powerfail");
    $finish;
  end
endmodule