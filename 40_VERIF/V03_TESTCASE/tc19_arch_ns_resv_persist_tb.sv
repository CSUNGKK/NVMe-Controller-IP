`timescale 1ns/1ps
module tc19_arch_ns_resv_persist_tb;
  reg clk;
  reg ns_rst_n;
  reg store_rst_n;

  reg owner_cfg_wr;
  reg [7:0] owner_cfg_nsid;
  reg [1:0] owner_cfg_owner;
  reg owner_cfg_boot;
  reg ana_cfg_wr;
  reg [7:0] ana_cfg_nsid;
  reg [2:0] ana_cfg_state;
  reg [2:0] ana_cfg_group;
  reg [7:0] lookup_nsid;
  reg [1:0] lookup_port;
  wire [1:0] ns_owner;
  wire ns_valid;
  wire ns_boot;
  wire ns_visible;
  wire [2:0] ns_ana_state;
  wire [2:0] ns_ana_group;
  wire ns_accessible;
  reg cmd_valid;
  reg [2:0] cmd_op;
  reg [7:0] cmd_nsid;
  reg [1:0] cmd_port;
  reg [63:0] cmd_key;
  reg [63:0] cmd_victim_key;
  reg [2:0] cmd_type;
  wire cmd_reject;
  wire [1:0] cmd_status;
  wire abort_port_vld;
  wire [1:0] abort_port;
  wire [2:0] rpt_type;
  wire [31:0] rpt_gen;
  wire [1:0] rpt_holder;
  wire [63:0] rpt_key0;
  wire [63:0] rpt_key1;
  wire [1:0] rpt_reg;
  wire persist_req;
  wire [7:0] persist_nsid;
  wire [2:0] persist_type;
  wire [31:0] persist_gen;
  wire [1:0] persist_holder;
  wire [1:0] persist_reg;
  wire [63:0] persist_key0;
  wire [63:0] persist_key1;
  reg replay_start;
  wire [175:0] replay_data;
  wire replay_valid;
  wire replay_last;
  wire replay_ready;
  wire replay_busy;
  wire replay_done;
  wire [15:0] replay_err_cnt;
  wire cfg_err;

  reg rd_start;
  wire rd_busy;
  wire rd_done;
  wire [175:0] rd_data;
  wire rd_valid;
  wire rd_last;
  wire rd_crc_err;
  wire [15:0] rd_crc_err_cnt;
  wire [15:0] wr_count;
  wire wr_overflow;
  wire [15:0] wr_drop_cnt;
  wire [15:0] rd_count;
  reg saw_rd_done;
  reg saw_replay_done;

  always @(posedge clk) begin
    if (rd_done)
      saw_rd_done <= 1'b1;
    if (replay_done)
      saw_replay_done <= 1'b1;
  end

  initial clk = 1'b0;
  always #5 clk = ~clk;

  nvmc_ns_subsys #(
    .NSID_W(8),
    .NS_NUM(128),
    .PORT_NUM(2),
    .KEY_W(64),
    .GEN_W(32),
    .RESV_TYPE_W(3),
    .ANA_ST_W(3),
    .ANA_GRP_W(3)
  ) u_ns (
    .clk(clk),
    .rst_n(ns_rst_n),
    .owner_cfg_wr(owner_cfg_wr),
    .owner_cfg_nsid(owner_cfg_nsid),
    .owner_cfg_owner(owner_cfg_owner),
    .owner_cfg_boot(owner_cfg_boot),
    .ana_cfg_wr(ana_cfg_wr),
    .ana_cfg_nsid(ana_cfg_nsid),
    .ana_cfg_state(ana_cfg_state),
    .ana_cfg_group(ana_cfg_group),
    .lookup_nsid(lookup_nsid),
    .lookup_port(lookup_port),
    .ns_owner(ns_owner),
    .ns_valid(ns_valid),
    .ns_boot(ns_boot),
    .ns_visible(ns_visible),
    .ns_ana_state(ns_ana_state),
    .ns_ana_group(ns_ana_group),
    .ns_accessible(ns_accessible),
    .cmd_valid(cmd_valid),
    .cmd_op(cmd_op),
    .cmd_nsid(cmd_nsid),
    .cmd_port(cmd_port),
    .cmd_key(cmd_key),
    .cmd_victim_key(cmd_victim_key),
    .cmd_type(cmd_type),
    .cmd_reject(cmd_reject),
    .cmd_status(cmd_status),
    .abort_port_vld(abort_port_vld),
    .abort_port(abort_port),
    .rpt_type(rpt_type),
    .rpt_gen(rpt_gen),
    .rpt_holder(rpt_holder),
    .rpt_key0(rpt_key0),
    .rpt_key1(rpt_key1),
    .rpt_reg(rpt_reg),
    .persist_req(persist_req),
    .persist_nsid(persist_nsid),
    .persist_type(persist_type),
    .persist_gen(persist_gen),
    .persist_holder(persist_holder),
    .persist_reg(persist_reg),
    .persist_key0(persist_key0),
    .persist_key1(persist_key1),
    .replay_start(replay_start),
    .replay_data(replay_data),
    .replay_valid(replay_valid),
    .replay_last(replay_last),
    .replay_err(1'b0),
    .replay_ready(replay_ready),
    .replay_busy(replay_busy),
    .replay_done(replay_done),
    .replay_err_cnt(replay_err_cnt),
    .cfg_err(cfg_err)
  );

  nvmc_resv_persist_store #(
    .NSID_W(8),
    .PORT_NUM(2),
    .KEY_W(64),
    .GEN_W(32),
    .RESV_TYPE_W(3),
    .DEPTH(16),
    .AW(4)
  ) u_store (
    .clk(clk),
    .rst_n(store_rst_n),
    .wr_req(persist_req),
    .wr_nsid(persist_nsid),
    .wr_type(persist_type),
    .wr_gen(persist_gen),
    .wr_holder(persist_holder),
    .wr_reg(persist_reg),
    .wr_key0(persist_key0),
    .wr_key1(persist_key1),
    .wr_count(wr_count),
    .wr_overflow(wr_overflow),
    .wr_drop_cnt(wr_drop_cnt),
    .rd_start(rd_start),
    .rd_busy(rd_busy),
    .rd_done(rd_done),
    .rd_data(rd_data),
    .rd_valid(rd_valid),
    .rd_last(rd_last),
    .rd_ready(replay_ready),
    .rd_count(rd_count),
    .rd_crc_err(rd_crc_err),
    .rd_crc_err_cnt(rd_crc_err_cnt)
  );

  assign replay_data = rd_data;
  assign replay_valid = rd_valid;
  assign replay_last = rd_last;

  task automatic check(input cond, input [8*64-1:0] msg);
    begin
      if (!cond) begin
        $display("TEST_FAIL %0s", msg);
        $finish;
      end
    end
  endtask

  task automatic owner_cfg(input [7:0] nsid, input [1:0] owner, input boot);
    begin
      @(negedge clk);
      owner_cfg_wr = 1'b1;
      owner_cfg_nsid = nsid;
      owner_cfg_owner = owner;
      owner_cfg_boot = boot;
      @(negedge clk);
      owner_cfg_wr = 1'b0;
    end
  endtask

  task automatic ana_cfg(input [7:0] nsid, input [2:0] state, input [2:0] group);
    begin
      @(negedge clk);
      ana_cfg_wr = 1'b1;
      ana_cfg_nsid = nsid;
      ana_cfg_state = state;
      ana_cfg_group = group;
      @(negedge clk);
      ana_cfg_wr = 1'b0;
    end
  endtask

  task automatic resv_cmd(input [2:0] op, input [1:0] port,
                          input [63:0] key, input [63:0] victim, input [2:0] typ);
    begin
      @(negedge clk);
      cmd_valid = 1'b1;
      cmd_nsid = 8'd1;
      cmd_op = op;
      cmd_port = port;
      cmd_key = key;
      cmd_victim_key = victim;
      cmd_type = typ;
      #1;
      check(cmd_reject === 1'b0, "reservation command accepted namespace");
      check(cmd_status === 2'd0, "reservation command ok");
      @(negedge clk);
      cmd_valid = 1'b0;
    end
  endtask

  task automatic wait_done_check;
    begin
      while (!(saw_rd_done && saw_replay_done)) begin
        @(posedge clk);
      end
      @(negedge clk);
      #1;
    end
  endtask

  initial begin
    ns_rst_n = 1'b0;
    store_rst_n = 1'b0;
    owner_cfg_wr = 1'b0;
    owner_cfg_nsid = 8'd0;
    owner_cfg_owner = 2'b00;
    owner_cfg_boot = 1'b0;
    ana_cfg_wr = 1'b0;
    ana_cfg_nsid = 8'd0;
    ana_cfg_state = 3'd1;
    ana_cfg_group = 3'd0;
    lookup_nsid = 8'd0;
    lookup_port = 2'b01;
    cmd_valid = 1'b0;
    cmd_op = 3'd0;
    cmd_nsid = 8'd1;
    cmd_port = 2'b01;
    cmd_key = 64'd0;
    cmd_victim_key = 64'd0;
    cmd_type = 3'd0;
    replay_start = 1'b0;
    rd_start = 1'b0;
    saw_rd_done = 1'b0;
    saw_replay_done = 1'b0;

    repeat (3) @(posedge clk);
    #1;
    ns_rst_n = 1'b1;
    store_rst_n = 1'b1;
    repeat (4) @(posedge clk);

    owner_cfg(8'd1, 2'b01, 1'b0);
    owner_cfg(8'd2, 2'b01, 1'b1);
    lookup_nsid = 8'd1;
    lookup_port = 2'b01;
    #1;
    check(ns_valid === 1'b1, "ns1 valid");
    check(ns_owner === 2'b01, "ns1 owner port0");
    check(ns_boot === 1'b0, "ns1 non-boot");
    check(ns_visible === 1'b1, "ns1 visible");
    check(ns_accessible === 1'b1, "ns1 accessible default");
    lookup_port = 2'b10;
    #1;
    check(ns_accessible === 1'b1, "ns1 shared visible port1");

    lookup_nsid = 8'd2;
    lookup_port = 2'b01;
    #1;
    check(ns_boot === 1'b1, "ns2 boot namespace");
    check(ns_visible === 1'b1, "ns2 visible owner port0");
    check(ns_accessible === 1'b1, "ns2 accessible owner port0");
    check(ns_ana_state === 3'd1, "ns2 boot state opt");
    lookup_port = 2'b10;
    #1;
    check(ns_visible === 1'b0, "ns2 hidden from peer");
    check(ns_accessible === 1'b0, "ns2 peer inaccessible");
    check(ns_ana_state === 3'd3, "ns2 peer state inaccessible");

    @(negedge clk);
    owner_cfg_wr = 1'b1;
    owner_cfg_nsid = 8'd3;
    owner_cfg_owner = 2'b11;
    owner_cfg_boot = 1'b1;
    #1;
    check(cfg_err === 1'b1, "boot owner onehot error");
    @(negedge clk);
    owner_cfg_wr = 1'b0;

    @(negedge clk);
    owner_cfg_wr = 1'b1;
    owner_cfg_nsid = 8'd200;
    owner_cfg_owner = 2'b01;
    owner_cfg_boot = 1'b0;
    #1;
    check(cfg_err === 1'b1, "owner namespace index error");
    @(negedge clk);
    owner_cfg_wr = 1'b0;

    ana_cfg(8'd1, 3'd3, 3'd5);
    lookup_nsid = 8'd1;
    lookup_port = 2'b01;
    #1;
    check(ns_accessible === 1'b0, "ns1 inaccessible state blocks");
    check(ns_ana_state === 3'd3, "ns1 state readback inaccessible");
    check(ns_ana_group === 3'd5, "ns1 group readback");
    ana_cfg(8'd1, 3'd1, 3'd2);
    #1;
    check(ns_accessible === 1'b1, "ns1 optional state accessible");
    check(ns_ana_state === 3'd1, "ns1 state readback optional");
    check(ns_ana_group === 3'd2, "ns1 group readback updated");

    @(negedge clk);
    ana_cfg_wr = 1'b1;
    ana_cfg_nsid = 8'd1;
    ana_cfg_state = 3'd0;
    #1;
    check(cfg_err === 1'b1, "ana invalid state error");
    @(negedge clk);
    ana_cfg_wr = 1'b0;

    cmd_nsid = 8'd1;
    cmd_port = 2'b01;
    lookup_nsid = 8'd1;
    ana_cfg(8'd1, 3'd3, 3'd2);
    @(negedge clk);
    cmd_valid = 1'b1;
    cmd_op = 3'd0;
    cmd_key = 64'h1111;
    #1;
    check(cmd_reject === 1'b1, "reservation command rejected inaccessible ns");
    @(negedge clk);
    cmd_valid = 1'b0;
    ana_cfg(8'd1, 3'd1, 3'd2);

    resv_cmd(3'd0, 2'b01, 64'h1111, 64'd0, 3'd0);
    resv_cmd(3'd0, 2'b10, 64'h2222, 64'd0, 3'd0);
    cmd_valid = 1'b1;
    cmd_op = 3'd5;
    cmd_port = 2'b01;
    cmd_key = 64'd0;
    #1;
    check(cmd_status === 2'd0, "report command ok");
    check(rpt_reg === 2'b11, "report both ports registered");
    check(rpt_key0 === 64'h1111, "report key0");
    check(rpt_key1 === 64'h2222, "report key1");
    check(rpt_holder === 2'b00, "report no holder");
    @(negedge clk);
    cmd_valid = 1'b0;

    resv_cmd(3'd1, 2'b01, 64'h1111, 64'd0, 3'd1);
    cmd_valid = 1'b1;
    cmd_op = 3'd5;
    #1;
    check(rpt_holder === 2'b01, "report holder port0");
    check(rpt_type === 3'd1, "report type one");
    check(rpt_gen === 32'd1, "report gen one");
    @(negedge clk);
    cmd_valid = 1'b0;

    @(negedge clk);
    cmd_valid = 1'b1;
    cmd_op = 3'd1;
    cmd_port = 2'b10;
    cmd_key = 64'h2222;
    cmd_type = 3'd2;
    #1;
    check(cmd_status === 2'd2, "acquire conflict holder state error");
    @(negedge clk);
    cmd_valid = 1'b0;

    @(negedge clk);
    cmd_valid = 1'b1;
    cmd_op = 3'd0;
    cmd_port = 2'b10;
    cmd_key = 64'h1111;
    #1;
    check(cmd_status === 2'd1, "duplicate key registration error");
    @(negedge clk);
    cmd_valid = 1'b0;

    resv_cmd(3'd3, 2'b10, 64'h2222, 64'h1111, 3'd0);
    cmd_valid = 1'b1;
    cmd_op = 3'd5;
    cmd_port = 2'b01;
    #1;
    check(rpt_reg === 2'b10, "preempt clears victim port0");
    check(rpt_holder === 2'b00, "preempt clears victim holder");
    check(rpt_type === 3'd0, "preempt clears reservation type");
    check(rpt_key0 === 64'h0, "preempt clears key0");
    check(rpt_key1 === 64'h2222, "preempt keeps winner key1");
    check(rpt_gen === 32'd2, "preempt increments gen");
    @(negedge clk);
    cmd_valid = 1'b0;

    resv_cmd(3'd0, 2'b01, 64'h1111, 64'd0, 3'd0);
    resv_cmd(3'd1, 2'b10, 64'h2222, 64'd0, 3'd3);
    @(negedge clk);
    cmd_valid = 1'b1;
    cmd_op = 3'd4;
    cmd_port = 2'b01;
    cmd_key = 64'h1111;
    cmd_victim_key = 64'h2222;
    cmd_type = 3'd0;
    #1;
    check(cmd_status === 2'd0, "preempt abort command ok");
    check(abort_port_vld === 1'b1, "preempt abort pulse valid");
    check(abort_port === 2'b10, "preempt abort targets port1");
    @(negedge clk);
    cmd_valid = 1'b0;
    #1;
    check(abort_port_vld === 1'b0, "preempt abort pulse clears");
    cmd_valid = 1'b1;
    cmd_op = 3'd5;
    cmd_port = 2'b01;
    #1;
    check(rpt_reg === 2'b01, "abort clears victim port1");
    check(rpt_key1 === 64'h0, "abort clears key1");
    check(rpt_gen === 32'd4, "abort increments gen");
    @(negedge clk);
    cmd_valid = 1'b0;

    resv_cmd(3'd1, 2'b01, 64'h1111, 64'd0, 3'd2);
    resv_cmd(3'd2, 2'b01, 64'h1111, 64'd0, 3'd0);
    @(posedge clk);
    @(negedge clk);
    #1;
    check(wr_count === 16'd9, "persist store record count");
    check(wr_overflow === 1'b0, "persist store no overflow");
    check(wr_drop_cnt === 16'd0, "persist store no drop");
    check(rpt_holder === 2'b00, "release clears holder");
    check(rpt_gen === 32'd6, "release increments final gen");
    check(rpt_key0 === 64'h1111, "release keeps registered key0");
    check(rpt_reg === 2'b01, "release keeps registration");

    @(negedge clk);
    ns_rst_n = 1'b0;
    repeat (3) @(posedge clk);
    #1;
    ns_rst_n = 1'b1;
    repeat (4) @(posedge clk);
    @(negedge clk);
    cmd_valid = 1'b1;
    cmd_op = 3'd5;
    cmd_nsid = 8'd1;
    cmd_port = 2'b01;
    #1;
    check(rpt_holder === 2'b00, "namespace reset clears holder");
    check(rpt_gen === 32'd0, "namespace reset clears gen");
    check(rpt_reg === 2'b00, "namespace reset clears registration");
    @(negedge clk);
    cmd_valid = 1'b0;

    @(negedge clk);
    saw_rd_done = 1'b0;
    saw_replay_done = 1'b0;
    replay_start = 1'b1;
    rd_start = 1'b1;
    @(negedge clk);
    replay_start = 1'b0;
    rd_start = 1'b0;
    wait_done_check;
    check(replay_busy === 1'b0, "replay complete busy low");
    check(rd_busy === 1'b0, "persist read complete busy low");
    check(replay_err_cnt === 16'd0, "replay no errors");
    check(rd_crc_err_cnt === 16'd0, "persist read no crc errors");
    check(rd_count === 16'd9, "persist read record count");
    check(rd_valid === 1'b0, "persist read valid low after done");

    cmd_valid = 1'b1;
    cmd_op = 3'd5;
    cmd_nsid = 8'd1;
    cmd_port = 2'b01;
    #1;
    check(rpt_reg === 2'b01, "replayed registration");
    check(rpt_holder === 2'b00, "replayed holder released");
    check(rpt_type === 3'd0, "replayed type released");
    check(rpt_gen === 32'd6, "replayed final gen");
    check(rpt_key0 === 64'h1111, "replayed key0");
    check(rpt_key1 === 64'h0, "replayed key1");
    @(negedge clk);
    cmd_valid = 1'b0;

    $display("TEST_PASS tc19_arch_ns_resv_persist");
    $finish;
  end
endmodule