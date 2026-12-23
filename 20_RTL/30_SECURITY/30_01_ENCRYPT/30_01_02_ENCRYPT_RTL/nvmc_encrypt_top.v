module nvmc_encrypt_top #(
  parameter DW          = 512,
  parameter KEY_NUM     = 16,
  parameter CFGW        = 32,
  parameter RND_PER_CLK = 1,
  parameter GCM_EN      = 1,
  parameter ARB_BYPASS  = 1,
  parameter RS_LV       = 0
) (

  input  wire                 clk,
  input  wire                 rst_n,
  input  wire                 test_mode,
  input  wire                 scan_en,
  input  wire                 ext_rst_n,
  input  wire                 clk_en,


  input  wire                 apb_psel,
  input  wire                 apb_penable,
  input  wire                 apb_pwrite,
  input  wire [12:0]          apb_paddr,
  input  wire [31:0]          apb_pwdata,
  output wire [31:0]          apb_prdata,
  output wire                 apb_pready,
  output wire                 apb_pslverr,


  input  wire                 c0_req,
  output wire                 c0_ack,
  input  wire [DW-1:0]        c0_din,
  input  wire                 c0_din_vld,
  output wire                 c0_din_rdy,
  output wire [DW-1:0]        c0_dout,
  output wire                 c0_dout_vld,
  input  wire                 c0_dout_rdy,
  input  wire                 c0_hwcfg_req,
  input  wire [CFGW-1:0]      c0_hwcfg_data,
  output wire                 c0_hwcfg_ack,
  input  wire                 c0_xts_tw_push,
  input  wire [127:0]         c0_xts_tw_data,
  input  wire [2:0]           c0_xts_tw_mem_id,
  input  wire [4:0]           c0_xts_tw_ext_id,


  input  wire                 c1_req,
  output wire                 c1_ack,
  input  wire [DW-1:0]        c1_din,
  input  wire                 c1_din_vld,
  output wire                 c1_din_rdy,
  output wire [DW-1:0]        c1_dout,
  output wire                 c1_dout_vld,
  input  wire                 c1_dout_rdy,
  input  wire                 c1_hwcfg_req,
  input  wire [CFGW-1:0]      c1_hwcfg_data,
  output wire                 c1_hwcfg_ack,
  input  wire                 c1_xts_tw_push,
  input  wire [127:0]         c1_xts_tw_data,
  input  wire [2:0]           c1_xts_tw_mem_id,
  input  wire [4:0]           c1_xts_tw_ext_id,


  input  wire                 c2_req,
  output wire                 c2_ack,
  input  wire [DW-1:0]        c2_din,
  input  wire                 c2_din_vld,
  output wire                 c2_din_rdy,
  output wire [DW-1:0]        c2_dout,
  output wire                 c2_dout_vld,
  input  wire                 c2_dout_rdy,
  input  wire                 c2_hwcfg_req,
  input  wire [CFGW-1:0]      c2_hwcfg_data,
  output wire                 c2_hwcfg_ack,
  input  wire                 c2_xts_tw_push,
  input  wire [127:0]         c2_xts_tw_data,
  input  wire [2:0]           c2_xts_tw_mem_id,
  input  wire [4:0]           c2_xts_tw_ext_id,


  output wire                 intr_e0,
  output wire                 intr_e1
);






wire                apb2eng0_psel;
wire                apb2eng1_psel;
wire [11:0]         apb2eng_addr;
wire                apb2eng_penable;
wire                apb2eng_pwrite;
wire [31:0]         apb2eng_pwdata;
wire [31:0]         eng2apb0_prdata;
wire [31:0]         eng2apb1_prdata;
wire                eng2apb0_pready;
wire                eng2apb1_pready;
wire                eng2apb0_pslverr;
wire                eng2apb1_pslverr;


wire                arb2eng_req;
wire                arb2eng_ack;
wire                eng1_busy;
wire                eng0_busy;
wire [DW-1:0]       arb2eng_din;
wire                arb2eng_din_vld;
wire                arb2eng_din_rdy;
wire [DW-1:0]       arb2eng_dout;
wire                arb2eng_dout_vld;
wire                arb2eng_dout_rdy;
wire                arb2eng_hwcfg_req;
wire [CFGW-1:0]     arb2eng_hwcfg_data;
wire                arb2eng_hwcfg_ack;
wire                arb2eng_xts_tw_push;
wire [127:0]        arb2eng_xts_tw_data;
wire [2:0]          arb2eng_xts_tw_mem_id;
wire [4:0]          arb2eng_xts_tw_ext_id;







assign apb2eng0_psel    =  apb_paddr[12] & apb_psel;
assign apb2eng1_psel    = ~apb_paddr[12] & apb_psel;
assign apb2eng_addr     =  apb_paddr[11:0];
assign apb2eng_penable  =  apb_penable;
assign apb2eng_pwrite   =  apb_pwrite;
assign apb2eng_pwdata   =  apb_pwdata;



assign apb_prdata       = ({32{apb2eng0_psel}} & eng2apb0_prdata ) |
                          ({32{apb2eng1_psel}} & eng2apb1_prdata );
assign apb_pready       = (apb2eng0_psel & eng2apb0_pready ) |
                          (apb2eng1_psel & eng2apb1_pready );
assign apb_pslverr      = (apb2eng0_psel & eng2apb0_pslverr) |
                          (apb2eng1_psel & eng2apb1_pslverr);






enc_engine #(
  .DW          (DW),
  .KEY_NUM     (KEY_NUM),
  .CFGW        (CFGW),
  .RND_PER_CLK (RND_PER_CLK),
  .GCM_EN      (GCM_EN),
  .RS_LV       (RS_LV)
) u_eng0 (
  .clk            (clk),
  .rst_n          (rst_n),
  .test_mode      (test_mode),
  .scan_en        (scan_en),
  .ext_rst_n      (ext_rst_n),
  .clk_en         (clk_en),
  .cfg_psel       (apb2eng0_psel),
  .cfg_penable    (apb2eng_penable),
  .cfg_pwrite     (apb2eng_pwrite),
  .cfg_paddr      (apb2eng_addr),
  .cfg_pwdata     (apb2eng_pwdata),
  .cfg_prdata     (eng2apb0_prdata),
  .cfg_pready     (eng2apb0_pready),
  .cfg_pslverr    (eng2apb0_pslverr),
  .job_req        (c0_req),
  .job_ack        (c0_ack),
  .job_busy       (eng0_busy),
  .din            (c0_din),
  .din_vld        (c0_din_vld),
  .din_rdy        (c0_din_rdy),
  .dout           (c0_dout),
  .dout_vld       (c0_dout_vld),
  .dout_rdy       (c0_dout_rdy),
  .hwcfg_req      (c0_hwcfg_req),
  .hwcfg_data     (c0_hwcfg_data),
  .hwcfg_ack      (c0_hwcfg_ack),
  .xts_tw_push    (c0_xts_tw_push),
  .xts_tw_data    (c0_xts_tw_data),
  .xts_tw_mem_id  (c0_xts_tw_mem_id),
  .xts_tw_ext_id  (c0_xts_tw_ext_id),
  .intr           (intr_e0)
);






generate
if (ARB_BYPASS) begin : g_arb_bypass

  assign arb2eng_req           = c1_req;
  assign c1_ack                = arb2eng_ack;
  assign arb2eng_din           = c1_din;
  assign arb2eng_din_vld       = c1_din_vld;
  assign c1_din_rdy            = arb2eng_din_rdy;
  assign c1_dout               = arb2eng_dout;
  assign c1_dout_vld           = arb2eng_dout_vld;
  assign arb2eng_dout_rdy      = c1_dout_rdy;
  assign arb2eng_hwcfg_req     = c1_hwcfg_req;
  assign arb2eng_hwcfg_data    = c1_hwcfg_data;
  assign c1_hwcfg_ack          = arb2eng_hwcfg_ack;
  assign arb2eng_xts_tw_push   = c1_xts_tw_push;
  assign arb2eng_xts_tw_data   = c1_xts_tw_data;
  assign arb2eng_xts_tw_mem_id = c1_xts_tw_mem_id;
  assign arb2eng_xts_tw_ext_id = c1_xts_tw_ext_id;


  assign c2_ack                = 1'b0;
  assign c2_din_rdy            = 1'b0;
  assign c2_dout               = {DW{1'b0}};
  assign c2_dout_vld           = 1'b0;
  assign c2_hwcfg_ack          = 1'b0;

end else begin : g_arb



  enc_arb #(
    .DW   (DW),
    .CFGW (CFGW),
    .RS_LV(RS_LV)
  ) u_enc_arb (
    .clk            (clk),
    .rst_n          (rst_n),
    .a_req          (c1_req),
    .a_ack          (c1_ack),
    .a_din          (c1_din),
    .a_din_vld      (c1_din_vld),
    .a_din_rdy      (c1_din_rdy),
    .a_dout         (c1_dout),
    .a_dout_vld     (c1_dout_vld),
    .a_dout_rdy     (c1_dout_rdy),
    .a_hwcfg_req    (c1_hwcfg_req),
    .a_hwcfg_data   (c1_hwcfg_data),
    .a_hwcfg_ack    (c1_hwcfg_ack),
    .a_xts_tw_push  (c1_xts_tw_push),
    .a_xts_tw_data  (c1_xts_tw_data),
    .a_xts_tw_mem_id(c1_xts_tw_mem_id),
    .a_xts_tw_ext_id(c1_xts_tw_ext_id),
    .b_req          (c2_req),
    .b_ack          (c2_ack),
    .b_din          (c2_din),
    .b_din_vld      (c2_din_vld),
    .b_din_rdy      (c2_din_rdy),
    .b_dout         (c2_dout),
    .b_dout_vld     (c2_dout_vld),
    .b_dout_rdy     (c2_dout_rdy),
    .b_hwcfg_req    (c2_hwcfg_req),
    .b_hwcfg_data   (c2_hwcfg_data),
    .b_hwcfg_ack    (c2_hwcfg_ack),
    .b_xts_tw_push  (c2_xts_tw_push),
    .b_xts_tw_data  (c2_xts_tw_data),
    .b_xts_tw_mem_id(c2_xts_tw_mem_id),
    .b_xts_tw_ext_id(c2_xts_tw_ext_id),
    .m_req          (arb2eng_req),
    .m_ack          (arb2eng_ack),
    .m_busy         (eng1_busy),
    .m_din          (arb2eng_din),
    .m_din_vld      (arb2eng_din_vld),
    .m_din_rdy      (arb2eng_din_rdy),
    .m_dout         (arb2eng_dout),
    .m_dout_vld     (arb2eng_dout_vld),
    .m_dout_rdy     (arb2eng_dout_rdy),
    .m_hwcfg_req    (arb2eng_hwcfg_req),
    .m_hwcfg_data   (arb2eng_hwcfg_data),
    .m_hwcfg_ack    (arb2eng_hwcfg_ack),
    .m_xts_tw_push  (arb2eng_xts_tw_push),
    .m_xts_tw_data  (arb2eng_xts_tw_data),
    .m_xts_tw_mem_id(arb2eng_xts_tw_mem_id),
    .m_xts_tw_ext_id(arb2eng_xts_tw_ext_id)
  );

end
endgenerate

enc_engine #(
  .DW          (DW),
  .KEY_NUM     (KEY_NUM),
  .CFGW        (CFGW),
  .RND_PER_CLK (RND_PER_CLK),
  .GCM_EN      (GCM_EN),
  .RS_LV       (RS_LV)
) u_eng1 (
  .clk            (clk),
  .rst_n          (rst_n),
  .test_mode      (test_mode),
  .scan_en        (scan_en),
  .ext_rst_n      (ext_rst_n),
  .clk_en         (clk_en),
  .cfg_psel       (apb2eng1_psel),
  .cfg_penable    (apb2eng_penable),
  .cfg_pwrite     (apb2eng_pwrite),
  .cfg_paddr      (apb2eng_addr),
  .cfg_pwdata     (apb2eng_pwdata),
  .cfg_prdata     (eng2apb1_prdata),
  .cfg_pready     (eng2apb1_pready),
  .cfg_pslverr    (eng2apb1_pslverr),
  .job_req        (arb2eng_req),
  .job_ack        (arb2eng_ack),
  .job_busy       (eng1_busy),
  .din            (arb2eng_din),
  .din_vld        (arb2eng_din_vld),
  .din_rdy        (arb2eng_din_rdy),
  .dout           (arb2eng_dout),
  .dout_vld       (arb2eng_dout_vld),
  .dout_rdy       (arb2eng_dout_rdy),
  .hwcfg_req      (arb2eng_hwcfg_req),
  .hwcfg_data     (arb2eng_hwcfg_data),
  .hwcfg_ack      (arb2eng_hwcfg_ack),
  .xts_tw_push    (arb2eng_xts_tw_push),
  .xts_tw_data    (arb2eng_xts_tw_data),
  .xts_tw_mem_id  (arb2eng_xts_tw_mem_id),
  .xts_tw_ext_id  (arb2eng_xts_tw_ext_id),
  .intr           (intr_e1)
);

endmodule
