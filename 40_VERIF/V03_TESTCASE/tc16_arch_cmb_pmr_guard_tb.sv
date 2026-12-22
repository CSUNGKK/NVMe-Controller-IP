`timescale 1ns/1ps
module tc16_arch_cmb_pmr_guard_tb;
  reg [6:0] func_id;
  reg cmb_req;
  reg pmr_req;
  reg [1:0] cmb_win_en;
  reg [1:0] pmr_win_en;
  reg [63:0] addr;
  reg [63:0] cmb_base [0:1];
  reg [63:0] cmb_end [0:1];
  reg [63:0] pmr_base [0:1];
  reg [63:0] pmr_end [0:1];
  wire is_pf;
  wire is_vf;
  wire cmb_allowed;
  wire pmr_allowed;
  wire vf_block;
  wire cmb_hit;
  wire pmr_hit;

  nvmc_pcie6_cmb_pmr_guard dut (
    .func_id(func_id),
    .cmb_req(cmb_req),
    .pmr_req(pmr_req),
    .cmb_win_en(cmb_win_en),
    .pmr_win_en(pmr_win_en),
    .addr(addr),
    .cmb_base(cmb_base),
    .cmb_end(cmb_end),
    .pmr_base(pmr_base),
    .pmr_end(pmr_end),
    .is_pf(is_pf),
    .is_vf(is_vf),
    .cmb_allowed(cmb_allowed),
    .pmr_allowed(pmr_allowed),
    .vf_block(vf_block),
    .cmb_hit(cmb_hit),
    .pmr_hit(pmr_hit)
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
    func_id = 7'd0;
    cmb_req = 1'b0;
    pmr_req = 1'b0;
    cmb_win_en = 2'b11;
    pmr_win_en = 2'b11;
    addr = 64'h0;
    cmb_base[0] = 64'h1000;
    cmb_end[0] = 64'h1FFF;
    cmb_base[1] = 64'h2000;
    cmb_end[1] = 64'h2FFF;
    pmr_base[0] = 64'h1800;
    pmr_end[0] = 64'h18FF;
    pmr_base[1] = 64'h2800;
    pmr_end[1] = 64'h28FF;

    func_id = 7'd0;
    cmb_req = 1'b1;
    addr = 64'h1000;
    #1;
    check(is_pf === 1'b1, "port0 pf");
    check(is_vf === 1'b0, "port0 not vf");
    check(cmb_allowed === 1'b1, "port0 cmb allowed");
    check(cmb_hit === 1'b1, "port0 cmb start hit");
    check(vf_block === 1'b0, "port0 vf block low");
    addr = 64'h1FFF;
    #1;
    check(cmb_hit === 1'b1, "port0 cmb end inclusive");
    addr = 64'h2000;
    #1;
    check(cmb_hit === 1'b0, "port0 cmb outside upper");
    addr = 64'h0FFF;
    #1;
    check(cmb_hit === 1'b0, "port0 cmb outside lower");

    cmb_req = 1'b0;
    pmr_req = 1'b1;
    addr = 64'h1800;
    #1;
    check(pmr_allowed === 1'b1, "port0 pmr allowed");
    check(pmr_hit === 1'b1, "port0 pmr hit");
    addr = 64'h1900;
    #1;
    check(pmr_hit === 1'b0, "port0 pmr miss");

    func_id = 7'd64;
    cmb_req = 1'b1;
    pmr_req = 1'b0;
    addr = 64'h2000;
    #1;
    check(is_pf === 1'b1, "port1 pf");
    check(cmb_hit === 1'b1, "port1 cmb hit");
    addr = 64'h2FFF;
    #1;
    check(cmb_hit === 1'b1, "port1 cmb end inclusive");

    func_id = 7'd3;
    cmb_req = 1'b1;
    pmr_req = 1'b1;
    addr = 64'h1000;
    #1;
    check(is_pf === 1'b0, "vf is not pf");
    check(is_vf === 1'b1, "vf detected");
    check(cmb_allowed === 1'b0, "vf cmb not allowed");
    check(pmr_allowed === 1'b0, "vf pmr not allowed");
    check(vf_block === 1'b1, "vf request blocked");
    check(cmb_hit === 1'b0, "vf cmb not hit");
    check(pmr_hit === 1'b0, "vf pmr not hit");

    func_id = 7'd0;
    cmb_req = 1'b1;
    pmr_req = 1'b1;
    addr = 64'h1000;
    cmb_win_en = 2'b10;
    pmr_win_en = 2'b10;
    #1;
    check(cmb_allowed === 1'b0, "port0 cmb window disabled");
    check(pmr_allowed === 1'b0, "port0 pmr window disabled");
    check(cmb_hit === 1'b0, "port0 cmb disabled no hit");
    check(pmr_hit === 1'b0, "port0 pmr disabled no hit");

    cmb_win_en = 2'b01;
    pmr_win_en = 2'b01;
    #1;
    check(cmb_allowed === 1'b1, "port0 cmb window enabled");
    check(pmr_allowed === 1'b1, "port0 pmr window enabled");

    $display("TEST_PASS tc16_arch_cmb_pmr_guard");
    $finish;
  end
endmodule