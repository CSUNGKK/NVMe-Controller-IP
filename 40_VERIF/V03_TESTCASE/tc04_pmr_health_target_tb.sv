`timescale 1ns/1ps
module tc04_pmr_health_target_tb;
  reg h_nrdy;
  reg [7:0] h_err;
  reg [2:0] h_hsts;
  wire health_err;
  reg d_vld;
  reg [63:0] d_addr;
  reg [31:0] d_size;
  reg [1:0] d_axcmb;
  reg m_vld;
  reg [63:0] m_addr;
  reg [31:0] m_size;
  reg [1:0] m_axcmb;
  reg pmr_en;
  reg [63:0] pmr_sadr;
  reg [63:0] pmr_eadr;
  wire pmr_target;

  nvmc_pmr_health_decode u_health (
    .pmr_nrdy(h_nrdy),
    .pmr_err(h_err),
    .pmr_hsts(h_hsts),
    .pmr_health_err(health_err)
  );

  nvmc_dma_pmr_target u_target (
    .dblk_vld(d_vld),
    .dblk_addr(d_addr),
    .dblk_size(d_size),
    .dblk_axcmb(d_axcmb),
    .mblk_vld(m_vld),
    .mblk_addr(m_addr),
    .mblk_size(m_size),
    .mblk_axcmb(m_axcmb),
    .pmr_en(pmr_en),
    .pmr_sadr(pmr_sadr),
    .pmr_eadr(pmr_eadr),
    .pmr_target(pmr_target)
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
    h_nrdy = 1'b0;
    h_err = 8'h00;
    h_hsts = 3'd0;
    #1;
    check(health_err === 1'b0, "health ok");
    h_nrdy = 1'b1;
    #1;
    check(health_err === 1'b1, "health not ready");
    h_nrdy = 1'b0;
    h_err = 8'h08;
    #1;
    check(health_err === 1'b1, "health error bit");
    h_err = 8'h00;
    h_hsts = 3'd2;
    #1;
    check(health_err === 1'b1, "health status error");
    h_hsts = 3'd1;
    #1;
    check(health_err === 1'b0, "health status ok");

    d_vld = 1'b0;
    d_addr = 64'h1000;
    d_size = 32'h0;
    d_axcmb = 2'b00;
    m_vld = 1'b0;
    m_addr = 64'h1800;
    m_size = 32'h0;
    m_axcmb = 2'b00;
    pmr_en = 1'b1;
    pmr_sadr = 64'h1000;
    pmr_eadr = 64'h1FFF;
    #1;
    check(pmr_target === 1'b0, "target idle");

    d_vld = 1'b1;
    d_size = 32'h1000;
    #1;
    check(pmr_target === 1'b1, "target data inside");
    d_size = 32'h1001;
    #1;
    check(pmr_target === 1'b0, "target data overflow");
    d_size = 32'h1000;
    d_axcmb = 2'b10;
    d_addr = 64'h1800;
    #1;
    check(pmr_target === 1'b1, "target data axcmb");

    d_vld = 1'b0;
    d_axcmb = 2'b00;
    m_vld = 1'b1;
    m_size = 32'h800;
    m_addr = 64'h1800;
    #1;
    check(pmr_target === 1'b1, "target meta inside");
    m_size = 32'h801;
    #1;
    check(pmr_target === 1'b0, "target meta overflow");
    m_size = 32'h1;
    m_axcmb = 2'b10;
    #1;
    check(pmr_target === 1'b1, "target meta axcmb");
    m_axcmb = 2'b00;
    pmr_en = 1'b0;
    #1;
    check(pmr_target === 1'b0, "target disabled");
    pmr_en = 1'b1;
    m_size = 32'h0;
    #1;
    check(pmr_target === 1'b0, "target zero size");

    $display("TEST_PASS tc04_pmr_health_target");
    $finish;
  end
endmodule