`timescale 1ns/1ps
module tc11_arch_io_read_encrypt_pmr_tb;
  reg clk;
  reg rst_n;
  reg sec_rst_n;
  reg cfg_prog_en;
  reg cfg_we;
  reg [4:0] cfg_idx;
  reg [241:0] cfg_wdata;
  reg cfg_lock;
  reg cfg_ren;
  reg [7:0] cfg_raddr;
  reg cfg_parity_err_clr;
  reg [63:0] lba_rd;
  reg req_rd;
  reg [63:0] lba_wr;
  reg req_wr;
  wire [31:0] cfg_rdata;
  wire cfg_locked;
  wire cfg_parity_err;
  wire cfg_range_bad;
  wire cfg_range_err;
  wire cfg_fatal;
  wire hit_rd;
  wire en_rd;
  wire aes_rd;
  wire sm4_rd;
  wire [7:0] key_rd;
  wire [1:0] mode_rd;
  wire [1:0] type_rd;
  wire hit_wr;
  wire en_wr;
  wire aes_wr;
  wire sm4_wr;
  wire [7:0] key_wr;
  wire [1:0] mode_wr;
  wire [1:0] type_wr;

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

  wire io_path_ok;

  reg [241:0] entry0;

  initial clk = 1'b0;
  always #5 clk = ~clk;

  nvmc_media_aes_cfg #(.ENTRIES(32), .IDX_W(5), .CFG_W(242)) u_aes (
    .clk(clk),
    .rst_n(rst_n),
    .sec_rst_n(sec_rst_n),
    .cfg_prog_en(cfg_prog_en),
    .cfg_we(cfg_we),
    .cfg_idx(cfg_idx),
    .cfg_wdata(cfg_wdata),
    .cfg_lock(cfg_lock),
    .cfg_ren(cfg_ren),
    .cfg_raddr(cfg_raddr),
    .cfg_rdata(cfg_rdata),
    .cfg_locked(cfg_locked),
    .cfg_parity_err(cfg_parity_err),
    .cfg_parity_err_clr(cfg_parity_err_clr),
    .cfg_range_bad(cfg_range_bad),
    .cfg_range_err(cfg_range_err),
    .cfg_fatal(cfg_fatal),
    .lba_rd(lba_rd),
    .req_rd(req_rd),
    .hit_rd(hit_rd),
    .en_rd(en_rd),
    .aes_rd(aes_rd),
    .sm4_rd(sm4_rd),
    .key_rd(key_rd),
    .mode_rd(mode_rd),
    .type_rd(type_rd),
    .lba_wr(lba_wr),
    .req_wr(req_wr),
    .hit_wr(hit_wr),
    .en_wr(en_wr),
    .aes_wr(aes_wr),
    .sm4_wr(sm4_wr),
    .key_wr(key_wr),
    .mode_wr(mode_wr),
    .type_wr(type_wr)
  );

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

  assign io_path_ok = hit_rd && en_rd && aes_rd && pmr_target && !health_err;

  task automatic check(input cond, input [8*64-1:0] msg);
    begin
      if (!cond) begin
        $display("TEST_FAIL %0s", msg);
        $finish;
      end
    end
  endtask

  initial begin
    entry0 = {128'h0102030405060708090A0B0C0D0E0F10, 64'd100, 32'd4, 8'h3C, 2'b01, 2'b10, 1'b0, 1'b1, 1'b0, 1'b1, 1'b0, 1'b1};
    rst_n = 1'b0;
    sec_rst_n = 1'b0;
    cfg_prog_en = 1'b1;
    cfg_we = 1'b0;
    cfg_idx = 5'd0;
    cfg_wdata = 242'h0;
    cfg_lock = 1'b0;
    cfg_ren = 1'b0;
    cfg_raddr = 8'd0;
    cfg_parity_err_clr = 1'b0;
    lba_rd = 64'd102;
    req_rd = 1'b0;
    lba_wr = 64'd102;
    req_wr = 1'b0;
    h_nrdy = 1'b0;
    h_err = 8'h00;
    h_hsts = 3'd0;
    d_vld = 1'b1;
    d_addr = 64'h1000;
    d_size = 32'h1000;
    d_axcmb = 2'b00;
    m_vld = 1'b0;
    m_addr = 64'h1800;
    m_size = 32'h800;
    m_axcmb = 2'b00;
    pmr_en = 1'b1;
    pmr_sadr = 64'h1000;
    pmr_eadr = 64'h1FFF;

    repeat (2) @(posedge clk);
    #1 rst_n = 1'b1;
    sec_rst_n = 1'b1;
    @(negedge clk);
    cfg_idx = 5'd0;
    cfg_wdata = entry0;
    cfg_we = 1'b1;
    @(negedge clk);
    cfg_we = 1'b0;
    req_rd = 1'b1;
    #1;
    check(hit_rd === 1'b1, "encryption range hit");
    check(aes_rd === 1'b1, "aes algorithm selected");
    check(sm4_rd === 1'b0, "sm4 not selected");
    check(key_rd === 8'h3C, "key field selected");
    check(mode_rd === 2'b10, "mode field selected");
    check(type_rd === 2'b01, "type field selected");
    check(pmr_target === 1'b1, "pmr target hit");
    check(health_err === 1'b0, "pmr health ok");
    check(io_path_ok === 1'b1, "io path ready");

    lba_rd = 64'd99;
    #1;
    check(hit_rd === 1'b0, "lba below encryption range");
    check(io_path_ok === 1'b0, "io path blocked outside range");
    lba_rd = 64'd104;
    #1;
    check(hit_rd === 1'b0, "lba above encryption range");
    lba_rd = 64'd103;
    #1;
    check(hit_rd === 1'b1, "lba range end inclusive");

    d_size = 32'h1001;
    #1;
    check(pmr_target === 1'b0, "data block beyond pmr");
    check(io_path_ok === 1'b0, "io path blocked outside pmr");
    d_size = 32'h1000;
    d_addr = 64'h1800;
    d_axcmb = 2'b10;
    #1;
    check(pmr_target === 1'b1, "axcmb bypass target");
    check(io_path_ok === 1'b1, "io path axcmb ready");
    d_addr = 64'h1000;
    d_axcmb = 2'b00;

    h_nrdy = 1'b1;
    #1;
    check(health_err === 1'b1, "pmr health not ready");
    check(io_path_ok === 1'b0, "io path blocked by health");
    h_nrdy = 1'b0;

    h_err = 8'h04;
    #1;
    check(health_err === 1'b1, "pmr health error");
    check(io_path_ok === 1'b0, "io path blocked by error");
    h_err = 8'h00;

    req_rd = 1'b0;
    #1;
    check(io_path_ok === 1'b0, "io path request gated");
    req_rd = 1'b1;
    #1;
    check(io_path_ok === 1'b1, "io path restored");

    $display("TEST_PASS tc11_arch_io_read_encrypt_pmr");
    $finish;
  end
endmodule