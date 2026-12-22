`timescale 1ns/1ps
module tc21_top_arch_bringup_tb;
  reg clk;
  reg sys_rst_n;
  reg media_aes_secure_rst_n;
  reg apb_psel;
  reg apb_penable;
  reg apb_pwrite;
  reg [27:0] apb_paddr;
  reg [31:0] apb_pwdata;
  wire apb_pready;
  wire [31:0] apb_prdata;
  wire apb_pslverr;
  reg media_aes_cfg_we;
  reg [4:0] media_aes_cfg_idx;
  reg [241:0] media_aes_cfg_wdata;
  reg media_aes_cfg_lock;
  reg media_aes_cfg_ren;
  reg [7:0] media_aes_cfg_raddr;
  wire [31:0] media_aes_cfg_rdata;
  wire media_aes_cfg_locked;
  wire media_aes_cfg_parity_err;
  reg [11:0] media_aes_apb_paddr;
  reg media_aes_apb_psel;
  reg media_aes_apb_penable;
  reg media_aes_apb_pwrite;
  reg [31:0] media_aes_apb_pwdata;
  reg [2:0] media_aes_apb_pprot;
  reg [3:0] media_aes_apb_pstrb;
  wire [31:0] media_aes_apb_prdata;
  wire media_aes_apb_pready;
  wire media_aes_apb_pslverr;
  reg media_aes_cfg_parity_err_clr;
  wire media_aes_cfg_range_err;
  wire media_aes_cfg_fatal;
  reg pcie0_aer_in;
  reg pcie1_aer_in;
  reg pcie0_flr_req;
  reg pcie1_flr_req;
  reg pcie0_flr_done;
  reg pcie1_flr_done;
  wire pcie0_aer_out;
  wire pcie1_aer_out;
  wire pcie0_flr_ack;
  wire pcie1_flr_ack;
  reg [15:0] nvmc_fatal_w1c;
  wire [15:0] nvmc_fatal_status;
  wire nvmc_fatal_summary;
  wire nvmc_intr;
  reg slp_i;
  reg dslp_i;
  reg sd_i;
  reg [31:0] rdata;
  reg slverr;
  reg [31:0] word_data;
  reg [241:0] entry0;
  reg [241:0] entry1;
  integer i;

  initial clk = 1'b0;
  always #5 clk = ~clk;

  nvmc_top dut (
    .clk(clk),
    .sys_rst_n(sys_rst_n),
    .apb_sl_paddr(apb_paddr),
    .apb_sl_psel(apb_psel),
    .apb_sl_penable(apb_penable),
    .apb_sl_pwrite(apb_pwrite),
    .apb_sl_pwdata(apb_pwdata),
    .apb_sl_pready(apb_pready),
    .apb_sl_prdata(apb_prdata),
    .apb_sl_pslverr(apb_pslverr),
    .media_aes_secure_rst_n(media_aes_secure_rst_n),
    .media_aes_cfg_we(media_aes_cfg_we),
    .media_aes_cfg_idx(media_aes_cfg_idx),
    .media_aes_cfg_wdata(media_aes_cfg_wdata),
    .media_aes_cfg_lock(media_aes_cfg_lock),
    .media_aes_cfg_ren(media_aes_cfg_ren),
    .media_aes_cfg_raddr(media_aes_cfg_raddr),
    .media_aes_cfg_rdata(media_aes_cfg_rdata),
    .media_aes_cfg_locked(media_aes_cfg_locked),
    .media_aes_cfg_parity_err(media_aes_cfg_parity_err),
    .media_aes_apb_paddr(media_aes_apb_paddr),
    .media_aes_apb_psel(media_aes_apb_psel),
    .media_aes_apb_penable(media_aes_apb_penable),
    .media_aes_apb_pwrite(media_aes_apb_pwrite),
    .media_aes_apb_pwdata(media_aes_apb_pwdata),
    .media_aes_apb_pprot(media_aes_apb_pprot),
    .media_aes_apb_pstrb(media_aes_apb_pstrb),
    .media_aes_apb_prdata(media_aes_apb_prdata),
    .media_aes_apb_pready(media_aes_apb_pready),
    .media_aes_apb_pslverr(media_aes_apb_pslverr),
    .media_aes_cfg_parity_err_clr(media_aes_cfg_parity_err_clr),
    .media_aes_cfg_range_err(media_aes_cfg_range_err),
    .media_aes_cfg_fatal(media_aes_cfg_fatal),
    .pcie0_aer_in(pcie0_aer_in),
    .pcie1_aer_in(pcie1_aer_in),
    .pcie0_flr_req(pcie0_flr_req),
    .pcie1_flr_req(pcie1_flr_req),
    .pcie0_flr_done(pcie0_flr_done),
    .pcie1_flr_done(pcie1_flr_done),
    .pcie0_aer_out(pcie0_aer_out),
    .pcie1_aer_out(pcie1_aer_out),
    .pcie0_flr_ack(pcie0_flr_ack),
    .pcie1_flr_ack(pcie1_flr_ack),
    .nvmc_fatal_w1c(nvmc_fatal_w1c),
    .nvmc_fatal_status(nvmc_fatal_status),
    .nvmc_fatal_summary(nvmc_fatal_summary),
    .nvmc_intr(nvmc_intr),
    .slp_i(slp_i),
    .dslp_i(dslp_i),
    .sd_i(sd_i)
  );

  task automatic check(input cond, input [8*80-1:0] msg);
    begin
      if (!cond) begin
        $display("TEST_FAIL %0s", msg);
        $finish;
      end
    end
  endtask

  task automatic csr_write(input [27:0] addr, input [31:0] data);
    begin
      @(negedge clk);
      apb_paddr = addr;
      apb_pwdata = data;
      apb_pwrite = 1'b1;
      apb_psel = 1'b1;
      apb_penable = 1'b0;
      @(negedge clk);
      apb_penable = 1'b1;
      @(posedge clk);
      while (!apb_pready) @(posedge clk);
      #1;
      slverr = apb_pslverr;
      @(negedge clk);
      apb_psel = 1'b0;
      apb_penable = 1'b0;
      apb_pwrite = 1'b0;
    end
  endtask

  task automatic csr_read(input [27:0] addr, output [31:0] data);
    begin
      @(negedge clk);
      apb_paddr = addr;
      apb_pwrite = 1'b0;
      apb_psel = 1'b1;
      apb_penable = 1'b0;
      @(negedge clk);
      apb_penable = 1'b1;
      @(posedge clk);
      while (!apb_pready) @(posedge clk);
      #1;
      data = apb_prdata;
      slverr = apb_pslverr;
      @(negedge clk);
      apb_psel = 1'b0;
      apb_penable = 1'b0;
    end
  endtask

  task automatic maes_write(input [11:0] addr, input [31:0] data);
    begin
      @(negedge clk);
      media_aes_apb_paddr = addr;
      media_aes_apb_pwdata = data;
      media_aes_apb_pwrite = 1'b1;
      media_aes_apb_psel = 1'b1;
      media_aes_apb_penable = 1'b0;
      media_aes_apb_pprot = 3'b001;
      media_aes_apb_pstrb = 4'hF;
      @(negedge clk);
      media_aes_apb_penable = 1'b1;
      @(posedge clk);
      #1;
      slverr = media_aes_apb_pslverr;
      @(negedge clk);
      media_aes_apb_psel = 1'b0;
      media_aes_apb_penable = 1'b0;
      media_aes_apb_pwrite = 1'b0;
    end
  endtask

  task automatic maes_read(input [11:0] addr, output [31:0] data, output err);
    begin
      @(negedge clk);
      media_aes_apb_paddr = addr;
      media_aes_apb_pwrite = 1'b0;
      media_aes_apb_psel = 1'b1;
      media_aes_apb_penable = 1'b0;
      media_aes_apb_pprot = 3'b001;
      media_aes_apb_pstrb = 4'hF;
      @(negedge clk);
      media_aes_apb_penable = 1'b1;
      @(posedge clk);
      #1;
      data = media_aes_apb_prdata;
      err = media_aes_apb_pslverr;
      @(negedge clk);
      media_aes_apb_psel = 1'b0;
      media_aes_apb_penable = 1'b0;
    end
  endtask

  initial begin
    entry0 = {128'h00112233445566778899AABBCCDDEEFF, 64'd100, 32'd4, 8'h5A, 2'b10, 2'b01, 1'b0, 1'b1, 1'b1, 1'b1, 1'b0, 1'b1};
    entry1 = {128'h0, 64'd102, 32'd4, 8'h11, 2'b00, 2'b00, 1'b0, 1'b1, 1'b1, 1'b1, 1'b0, 1'b1};
    sys_rst_n = 1'b0;
    media_aes_secure_rst_n = 1'b0;
    apb_psel = 1'b0;
    apb_penable = 1'b0;
    apb_pwrite = 1'b0;
    apb_paddr = 28'h0;
    apb_pwdata = 32'h0;
    media_aes_cfg_we = 1'b0;
    media_aes_cfg_idx = 5'h0;
    media_aes_cfg_wdata = 242'h0;
    media_aes_cfg_lock = 1'b0;
    media_aes_cfg_ren = 1'b0;
    media_aes_cfg_raddr = 8'h0;
    media_aes_apb_paddr = 12'h0;
    media_aes_apb_psel = 1'b0;
    media_aes_apb_penable = 1'b0;
    media_aes_apb_pwrite = 1'b0;
    media_aes_apb_pwdata = 32'h0;
    media_aes_apb_pprot = 3'b001;
    media_aes_apb_pstrb = 4'hF;
    media_aes_cfg_parity_err_clr = 1'b0;
    pcie0_aer_in = 1'b0;
    pcie1_aer_in = 1'b0;
    pcie0_flr_req = 1'b0;
    pcie1_flr_req = 1'b0;
    pcie0_flr_done = 1'b0;
    pcie1_flr_done = 1'b0;
    nvmc_fatal_w1c = 16'h0;
    slp_i = 1'b0;
    dslp_i = 1'b0;
    sd_i = 1'b0;
    repeat (4) @(posedge clk);
    #1 sys_rst_n = 1'b1;
    media_aes_secure_rst_n = 1'b1;
    repeat (4) @(posedge clk);

    check(nvmc_fatal_status === 16'h0, "fatal status reset");
    check(nvmc_fatal_summary === 1'b0, "fatal summary reset");
    check(pcie0_flr_ack === 1'b0, "flr0 ack reset");
    check(pcie1_flr_ack === 1'b0, "flr1 ack reset");
    check(nvmc_intr === 1'b0, "interrupt idle reset");

    csr_read(28'h0000000, rdata);
    check(slverr === 1'b0, "cap low read no error");
    check(rdata == 32'h0, "cap low reset value");
    csr_read(28'h0000004, rdata);
    check(slverr === 1'b0, "cap high read no error");
    check(rdata == 32'h0000_0000, "cap high reset value");
    csr_read(28'h0000008, rdata);
    check(slverr === 1'b0, "version read no error");
    check(rdata == 32'h0002_0300, "version register value");

    csr_write(28'h0000024, 32'h0020_001F);
    check(slverr === 1'b0, "aqa write no error");
    csr_read(28'h0000024, rdata);
    check((rdata & 32'h0FFF_0FFF) == 32'h0020_001F, "aqa readback");

    csr_write(28'h0000014, 32'h0046_0000);
    check(slverr === 1'b0, "cc write no error");
    csr_read(28'h0000014, rdata);
    check((rdata & 32'h01FF_FFF1) == 32'h0046_0000, "cc readback");

    check(media_aes_cfg_fatal === 1'b0, "media aes fatal reset");
    check(media_aes_cfg_locked === 1'b0, "media aes unlocked reset");
    maes_read(12'h404, rdata, slverr);
    check(slverr === 1'b0, "media aes id read no error");
    check(rdata == 32'h4D41_4553, "media aes id value");
    maes_read(12'h400, rdata, slverr);
    check(slverr === 1'b0, "media aes control read no error");
    check(rdata[18:0] == 19'h0, "media aes control reset");

    @(negedge clk);
    media_aes_cfg_idx = 5'd0;
    media_aes_cfg_wdata = entry0;
    media_aes_cfg_we = 1'b1;
    @(negedge clk);
    media_aes_cfg_we = 1'b0;
    #1;
    check(media_aes_cfg_range_err === 1'b0, "direct entry0 accepted");
    check(media_aes_cfg_fatal === 1'b0, "direct entry0 no fatal");

    media_aes_cfg_ren = 1'b1;
    media_aes_cfg_raddr = 8'd0;
    #1;
    check(media_aes_cfg_rdata == entry0[31:0], "direct readback word0");
    media_aes_cfg_raddr = 8'd5;
    #1;
    check(media_aes_cfg_rdata == entry0[191:160], "direct readback word5");
    media_aes_cfg_ren = 1'b0;
    #1;
    check(media_aes_cfg_rdata == 32'h0, "direct readback gated");

    for (i = 0; i < 8; i = i + 1) begin
      if (i == 7)
        word_data = {14'h0, entry1[241:224]};
      else
        word_data = entry1[i*32 +: 32];
      maes_write(12'h020 + i*4, word_data);
      check(slverr === 1'b0, "media aes stage write accepted");
    end
    maes_read(12'h400, rdata, slverr);
    check(slverr === 1'b0, "media aes staged control read");
    check(rdata[3] === 1'b1, "media aes stage dirty");
    check(rdata[2] === 1'b1, "media aes stage complete");
    check(rdata[8:4] == 5'd1, "media aes stage entry index");

    maes_write(12'h400, 32'h1);
    check(slverr === 1'b1, "media aes overlap commit rejected");
    #1;
    check(media_aes_cfg_range_err === 1'b1, "media aes range error sticky");
    check(media_aes_cfg_fatal === 1'b1, "media aes range fatal");
    maes_read(12'h400, rdata, slverr);
    check(slverr === 1'b0, "media aes control read during fatal");
    check(rdata[17] === 1'b1, "media aes control range status");
    check(rdata[18] === 1'b0, "media aes control fatal status");

    maes_write(12'h400, 32'h4);
    check(slverr === 1'b0, "media aes clear accepted");
    #1;
    check(media_aes_cfg_range_err === 1'b0, "media aes range error cleared");
    check(media_aes_cfg_fatal === 1'b0, "media aes fatal cleared");

    @(negedge clk);
    nvmc_fatal_w1c = 16'hFFFF;
    @(posedge clk);
    #1;
    check(nvmc_fatal_status === 16'h0, "fatal status w1c clear");
    check(nvmc_fatal_summary === 1'b0, "fatal summary w1c clear");
    @(negedge clk);
    nvmc_fatal_w1c = 16'h0;

    maes_write(12'h400, 32'h2);
    check(slverr === 1'b0, "media aes lock accepted");
    #1;
    check(media_aes_cfg_locked === 1'b1, "media aes locked status");
    maes_write(12'h020, 32'h1234_5678);
    check(slverr === 1'b1, "media aes locked write rejected");
    maes_read(12'h400, rdata, slverr);
    check(slverr === 1'b0, "media aes locked control read");
    check(rdata[0] === 1'b1, "media aes control locked bit");

    @(negedge clk);
    pcie0_flr_req = 1'b1;
    pcie0_flr_done = 1'b0;
    @(posedge clk);
    #1;
    check(pcie0_flr_ack === 1'b0, "flr0 ack waits done");
    @(negedge clk);
    pcie0_flr_done = 1'b1;
    @(posedge clk);
    #1;
    check(pcie0_flr_ack === 1'b1, "flr0 ack asserted");
    @(negedge clk);
    pcie0_flr_req = 1'b0;
    pcie0_flr_done = 1'b0;
    @(posedge clk);
    #1;
    check(pcie0_flr_ack === 1'b0, "flr0 ack released");

    @(negedge clk);
    pcie1_flr_req = 1'b1;
    pcie1_flr_done = 1'b1;
    @(posedge clk);
    #1;
    check(pcie1_flr_ack === 1'b1, "flr1 ack asserted");
    @(negedge clk);
    pcie1_flr_req = 1'b0;
    pcie1_flr_done = 1'b0;
    @(posedge clk);
    #1;
    check(pcie1_flr_ack === 1'b0, "flr1 ack released");

    @(negedge clk);
    pcie0_aer_in = 1'b1;
    pcie1_aer_in = 1'b0;
    #1;
    check(pcie0_aer_out === 1'b1, "aer0 forward high");
    check(pcie1_aer_out === 1'b0, "aer1 forward low");
    @(negedge clk);
    pcie0_aer_in = 1'b0;
    pcie1_aer_in = 1'b1;
    #1;
    check(pcie0_aer_out === 1'b0, "aer0 forward low");
    check(pcie1_aer_out === 1'b1, "aer1 forward high");
    @(negedge clk);
    pcie1_aer_in = 1'b0;

    check(apb_pslverr === 1'b0, "chip apb response idle");
    check(media_aes_apb_pslverr === 1'b0, "media aes apb response idle");
    $display("TEST_PASS tc21_top_arch_bringup");
    $finish;
  end
endmodule