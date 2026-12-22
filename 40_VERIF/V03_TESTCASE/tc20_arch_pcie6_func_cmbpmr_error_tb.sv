`timescale 1ns/1ps
module tc20_arch_pcie6_func_cmbpmr_error_tb;
  reg clk;
  reg rst_n;

  reg [6:0] vf_func_id;
  wire vf_port_id;
  wire [5:0] vf_local_id;
  wire [10:0] vf_io_q_base;
  wire [4:0] vf_io_q_count;
  reg [10:0] io_q_id;
  wire io_q_port_id;
  wire [6:0] io_q_func_id;
  wire [3:0] io_q_index;
  wire io_q_valid;
  reg [11:0] queue_id;
  wire queue_is_io;
  wire queue_is_vf_admin;
  wire queue_is_pf_admin;
  wire queue_port_id;
  wire [6:0] queue_func_id;
  wire [3:0] queue_io_index;

  reg cfg_wr;
  reg cfg_port;
  reg [2:0] cfg_fld;
  reg [63:0] cfg_data;
  wire [63:0] r_cmb_base [1:0];
  wire [63:0] r_cmb_end [1:0];
  wire [63:0] r_pmr_base [1:0];
  wire [63:0] r_pmr_end [1:0];
  wire [1:0] r_cmb_win_en;
  wire [1:0] r_pmr_win_en;

  reg [63:0] g_cmb_base [0:1];
  reg [63:0] g_cmb_end [0:1];
  reg [63:0] g_pmr_base [0:1];
  reg [63:0] g_pmr_end [0:1];
  reg [6:0] func_id;
  reg cmb_req;
  reg pmr_req;
  reg [63:0] addr;
  wire is_pf;
  wire is_vf;
  wire cmb_allowed;
  wire pmr_allowed;
  wire vf_block;
  wire cmb_hit;
  wire pmr_hit;

  reg [15:0] src_status;
  reg [15:0] w1c_clear;
  reg [1:0] aer_in;
  reg [1:0] flr_req;
  reg [1:0] flr_done;
  wire [15:0] status;
  wire fatal_summary;
  wire [1:0] aer_out;
  wire [1:0] flr_ack;

  initial clk = 1'b0;
  always #5 clk = ~clk;

  always @(*) begin
    g_cmb_base[0] = r_cmb_base[0];
    g_cmb_base[1] = r_cmb_base[1];
    g_cmb_end[0] = r_cmb_end[0];
    g_cmb_end[1] = r_cmb_end[1];
    g_pmr_base[0] = r_pmr_base[0];
    g_pmr_base[1] = r_pmr_base[1];
    g_pmr_end[0] = r_pmr_end[0];
    g_pmr_end[1] = r_pmr_end[1];
  end

  nvmc_pcie6_function_map #(
    .PORTS(2),
    .VF_PER_PORT(64),
    .IO_PER_VF(16)
  ) u_map (
    .vf_func_id(vf_func_id),
    .vf_port_id(vf_port_id),
    .vf_local_id(vf_local_id),
    .vf_io_q_base(vf_io_q_base),
    .vf_io_q_count(vf_io_q_count),
    .io_q_id(io_q_id),
    .io_q_port_id(io_q_port_id),
    .io_q_func_id(io_q_func_id),
    .io_q_index(io_q_index),
    .io_q_valid(io_q_valid),
    .queue_id(queue_id),
    .queue_is_io(queue_is_io),
    .queue_is_vf_admin(queue_is_vf_admin),
    .queue_is_pf_admin(queue_is_pf_admin),
    .queue_port_id(queue_port_id),
    .queue_func_id(queue_func_id),
    .queue_io_index(queue_io_index)
  );

  nvmc_pcie6_cmb_pmr_regs u_regs (
    .clk(clk),
    .rst_n(rst_n),
    .cfg_wr(cfg_wr),
    .cfg_port(cfg_port),
    .cfg_fld(cfg_fld),
    .cfg_data(cfg_data),
    .cmb_base(r_cmb_base),
    .cmb_end(r_cmb_end),
    .pmr_base(r_pmr_base),
    .pmr_end(r_pmr_end),
    .cmb_win_en(r_cmb_win_en),
    .pmr_win_en(r_pmr_win_en)
  );

  nvmc_pcie6_cmb_pmr_guard u_guard (
    .func_id(func_id),
    .cmb_req(cmb_req),
    .pmr_req(pmr_req),
    .cmb_win_en(r_cmb_win_en),
    .pmr_win_en(r_pmr_win_en),
    .addr(addr),
    .cmb_base(g_cmb_base),
    .cmb_end(g_cmb_end),
    .pmr_base(g_pmr_base),
    .pmr_end(g_pmr_end),
    .is_pf(is_pf),
    .is_vf(is_vf),
    .cmb_allowed(cmb_allowed),
    .pmr_allowed(pmr_allowed),
    .vf_block(vf_block),
    .cmb_hit(cmb_hit),
    .pmr_hit(pmr_hit)
  );

  nvmc_pcie6_error u_err (
    .clk(clk),
    .rst_n(rst_n),
    .src_status(src_status),
    .w1c_clear(w1c_clear),
    .aer_in(aer_in),
    .flr_req(flr_req),
    .flr_done(flr_done),
    .status(status),
    .fatal_summary(fatal_summary),
    .aer_out(aer_out),
    .flr_ack(flr_ack)
  );

  task automatic check(input cond, input [8*64-1:0] msg);
    begin
      if (!cond) begin
        $display("TEST_FAIL %0s", msg);
        $finish;
      end
    end
  endtask

  task automatic cfg_write(input port, input [2:0] fld, input [63:0] data);
    begin
      @(negedge clk);
      cfg_wr = 1'b1;
      cfg_port = port;
      cfg_fld = fld;
      cfg_data = data;
      @(negedge clk);
      cfg_wr = 1'b0;
    end
  endtask

  initial begin
    rst_n = 1'b0;
    vf_func_id = 7'd0;
    io_q_id = 11'd0;
    queue_id = 12'd0;
    cfg_wr = 1'b0;
    cfg_port = 1'b0;
    cfg_fld = 3'd0;
    cfg_data = 64'd0;
    func_id = 7'd0;
    cmb_req = 1'b0;
    pmr_req = 1'b0;
    addr = 64'd0;
    src_status = 16'd0;
    w1c_clear = 16'd0;
    aer_in = 2'b00;
    flr_req = 2'b00;
    flr_done = 2'b00;
    repeat (2) @(posedge clk);
    #1 rst_n = 1'b1;
    @(negedge clk);
    #1;
    check(r_cmb_win_en === 2'b00, "cmb window reset disabled");
    check(r_pmr_win_en === 2'b00, "pmr window reset disabled");
    check(status === 16'd0, "error status reset");
    check(aer_out === 2'b00, "aer reset");
    check(flr_ack === 2'b00, "flr ack reset");

    vf_func_id = 7'd3;
    #1;
    check(vf_port_id === 1'b0, "vf port0 decode");
    check(vf_local_id === 6'd3, "vf local id3");
    check(vf_io_q_base === 11'h030, "vf port0 io queue base");
    check(vf_io_q_count === 5'd16, "vf io queue count");
    vf_func_id = 7'd67;
    #1;
    check(vf_port_id === 1'b1, "vf port1 decode");
    check(vf_local_id === 6'd3, "vf port1 local id3");
    check(vf_io_q_base === 11'h430, "vf port1 io queue base");

    io_q_id = 11'h035;
    #1;
    check(io_q_port_id === 1'b0, "io queue port0");
    check(io_q_func_id === 7'd3, "io queue function3");
    check(io_q_index === 4'd5, "io queue index5");
    check(io_q_valid === 1'b1, "io queue valid");
    io_q_id = 11'h7FF;
    #1;
    check(io_q_port_id === 1'b1, "io queue max port1");
    check(io_q_func_id === 7'h7F, "io queue max function");
    check(io_q_index === 4'hF, "io queue max index");
    check(io_q_valid === 1'b1, "io queue max valid");

    queue_id = 12'h035;
    #1;
    check(queue_is_io === 1'b1, "queue is io");
    check(queue_is_vf_admin === 1'b0, "io queue not vf admin");
    check(queue_is_pf_admin === 1'b0, "io queue not pf admin");
    check(queue_port_id === 1'b0, "io queue port0 decode");
    check(queue_func_id === 7'd3, "io queue func3 decode");
    check(queue_io_index === 4'd5, "io queue idx5 decode");
    queue_id = 12'h843;
    #1;
    check(queue_is_io === 1'b0, "vf admin not io");
    check(queue_is_vf_admin === 1'b1, "queue is vf admin");
    check(queue_port_id === 1'b1, "vf admin port1");
    check(queue_func_id === 7'd67, "vf admin func67");
    check(queue_io_index === 4'd0, "vf admin io index zero");
    queue_id = 12'h880;
    #1;
    check(queue_is_pf_admin === 1'b1, "queue is pf admin");
    check(queue_port_id === 1'b0, "pf admin port0");
    check(queue_func_id === 7'd0, "pf admin func0");
    queue_id = 12'h881;
    #1;
    check(queue_is_pf_admin === 1'b1, "queue is pf admin port1");
    check(queue_port_id === 1'b1, "pf admin port1 decode");

    cfg_write(1'b0, 3'd0, 64'h1000);
    cfg_write(1'b0, 3'd1, 64'h1FFF);
    cfg_write(1'b0, 3'd2, 64'h1800);
    cfg_write(1'b0, 3'd3, 64'h18FF);
    cfg_write(1'b0, 3'd4, 64'd1);
    cfg_write(1'b0, 3'd5, 64'd1);
    cfg_write(1'b1, 3'd0, 64'h3000);
    cfg_write(1'b1, 3'd1, 64'h3FFF);
    cfg_write(1'b1, 3'd2, 64'h2800);
    cfg_write(1'b1, 3'd3, 64'h28FF);
    cfg_write(1'b1, 3'd4, 64'd1);
    cfg_write(1'b1, 3'd5, 64'd1);
    #1;
    check(r_cmb_base[0] === 64'h1000, "port0 cmb base programmed");
    check(r_cmb_end[0] === 64'h1FFF, "port0 cmb end programmed");
    check(r_pmr_base[0] === 64'h1800, "port0 pmr base programmed");
    check(r_pmr_end[0] === 64'h18FF, "port0 pmr end programmed");
    check(r_cmb_base[1] === 64'h3000, "port1 cmb base programmed");
    check(r_cmb_win_en === 2'b11, "cmb windows enabled both");

    func_id = 7'd0;
    cmb_req = 1'b1;
    pmr_req = 1'b0;
    addr = 64'h1000;
    #1;
    check(is_pf === 1'b1, "pf port0 from func id0");
    check(cmb_allowed === 1'b1, "pf port0 cmb allowed");
    check(cmb_hit === 1'b1, "pf port0 cmb start hit");
    check(vf_block === 1'b0, "pf port0 no vf block");
    addr = 64'h1FFF;
    #1;
    check(cmb_hit === 1'b1, "pf port0 cmb end hit");
    addr = 64'h2000;
    #1;
    check(cmb_hit === 1'b0, "pf port0 cmb miss above");
    cmb_req = 1'b0;
    pmr_req = 1'b1;
    addr = 64'h1800;
    #1;
    check(pmr_allowed === 1'b1, "pf port0 pmr allowed");
    check(pmr_hit === 1'b1, "pf port0 pmr hit");
    addr = 64'h1900;
    #1;
    check(pmr_hit === 1'b0, "pf port0 pmr miss");

    func_id = 7'd64;
    cmb_req = 1'b1;
    pmr_req = 1'b0;
    addr = 64'h3000;
    #1;
    check(is_pf === 1'b1, "pf port1 from func id64");
    check(cmb_hit === 1'b1, "pf port1 cmb hit configured window");
    addr = 64'h2FFF;
    #1;
    check(cmb_hit === 1'b0, "pf port1 cmb miss");

    func_id = 7'd3;
    cmb_req = 1'b1;
    pmr_req = 1'b1;
    addr = 64'h1000;
    #1;
    check(is_vf === 1'b1, "vf func3 detected");
    check(vf_block === 1'b1, "vf cmb pmr request blocked");
    check(cmb_allowed === 1'b0, "vf cmb not allowed");
    check(pmr_allowed === 1'b0, "vf pmr not allowed");
    check(cmb_hit === 1'b0, "vf cmb no hit");
    check(pmr_hit === 1'b0, "vf pmr no hit");

    cfg_write(1'b0, 3'd4, 64'd0);
    func_id = 7'd0;
    cmb_req = 1'b1;
    pmr_req = 1'b1;
    addr = 64'h1800;
    #1;
    check(cmb_allowed === 1'b0, "cmb window0 disabled");
    check(pmr_allowed === 1'b1, "pmr window0 still enabled");
    check(cmb_hit === 1'b0, "cmb disabled no hit");
    check(pmr_hit === 1'b1, "pmr still hits");
    cfg_write(1'b0, 3'd4, 64'd1);

    @(negedge clk);
    src_status = 16'h0024;
    @(negedge clk);
    src_status = 16'd0;
    #1;
    check(status === 16'h0024, "error status sticky capture");
    check(fatal_summary === 1'b1, "fatal summary asserted");
    check(aer_out === 2'b11, "aer out follows fatal");
    @(negedge clk);
    aer_in = 2'b01;
    w1c_clear = 16'h0004;
    @(negedge clk);
    w1c_clear = 16'd0;
    #1;
    check(status === 16'h0020, "error w1c partial clear");
    check(fatal_summary === 1'b1, "fatal summary remains");
    check(aer_out === 2'b11, "aer remains on fatal");
    @(negedge clk);
    w1c_clear = 16'h0020;
    @(negedge clk);
    w1c_clear = 16'd0;
    #1;
    check(status === 16'h0000, "error w1c full clear");
    check(fatal_summary === 1'b0, "fatal summary clears");
    check(aer_out === 2'b01, "aer out passes input when clear");
    aer_in = 2'b00;

    @(negedge clk);
    flr_req = 2'b01;
    @(negedge clk);
    #1;
    check(flr_ack === 2'b00, "flr ack waits done");
    flr_req = 2'b00;
    flr_done = 2'b01;
    @(negedge clk);
    #1;
    check(flr_ack === 2'b01, "flr ack pulse port0");
    flr_done = 2'b00;
    @(negedge clk);
    #1;
    check(flr_ack === 2'b00, "flr ack clears");

    @(negedge clk);
    flr_req = 2'b10;
    @(negedge clk);
    flr_req = 2'b00;
    flr_done = 2'b11;
    @(negedge clk);
    #1;
    check(flr_ack === 2'b10, "flr ack port1 isolated");
    flr_done = 2'b00;

    $display("TEST_PASS tc20_arch_pcie6_func_cmbpmr_error");
    $finish;
  end
endmodule