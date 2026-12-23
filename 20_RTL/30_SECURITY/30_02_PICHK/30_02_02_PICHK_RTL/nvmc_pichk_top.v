module nvmc_pichk_top #(
  parameter DWIDTH    = 512,
  parameter INFO_DWID = 216,
  parameter RS_LV     = 0
) (
  input  wire                  clk,
  input  wire                  rst_n,

  input  wire                  pi_req_0,
  input  wire [INFO_DWID-1:0]  pi_req_info_0,
  output wire                  pi_ack_0,
  input  wire [DWIDTH-1:0]     pi_din_0,
  input  wire                  pi_din_vld_0,
  output wire                  pi_din_rdy_0,
  output wire [DWIDTH-1:0]     pi_dout_0,
  output wire                  pi_dout_vld_0,
  input  wire                  pi_dout_rdy_0,
  output wire                  pi_dout_md_indr_0,
  output wire [4:0]            pichk_sts_data_0,
  output wire                  pichk_sts_vld_0,
  input  wire                  pichk_sts_rdy_0,

  input  wire                  pi_req_1,
  input  wire [INFO_DWID-1:0]  pi_req_info_1,
  output wire                  pi_ack_1,
  input  wire [DWIDTH-1:0]     pi_din_1,
  input  wire                  pi_din_vld_1,
  output wire                  pi_din_rdy_1,
  output wire [DWIDTH-1:0]     pi_dout_1,
  output wire                  pi_dout_vld_1,
  input  wire                  pi_dout_rdy_1,
  output wire                  pi_dout_md_indr_1,
  output wire [4:0]            pichk_sts_data_1,
  output wire                  pichk_sts_vld_1,
  input  wire                  pichk_sts_rdy_1
);


  wire [1:0]            req_v   = {pi_req_1, pi_req_0};
  wire [1:0]            ack_v;
  wire [1:0]            din_vld = {pi_din_vld_1, pi_din_vld_0};
  wire [1:0]            din_rdy;
  wire [1:0]            dout_rdy = {pi_dout_rdy_1, pi_dout_rdy_0};
  wire [1:0]            sts_rdy  = {pichk_sts_rdy_1, pichk_sts_rdy_0};
  wire [1:0]            dout_vld;
  wire [1:0]            md_indr;
  wire [1:0]            sts_vld;

  wire                  arb_req;
  wire [INFO_DWID-1:0]  arb_info;
  wire                  arb_src;
  wire [DWIDTH-1:0]     arb_din;
  wire                  arb_din_vld;
  wire                  arb_din_rdy;

  wire [2:0]            crc_poly;
  wire [2:0]            crc_len;
  wire                  crc_en;
  wire                  crc_load;
  wire                  crc_clr;
  wire [DWIDTH-1:0]     crc_data;
  wire [63:0]           crc_out;

  wire [DWIDTH-1:0]     sch_dout;
  wire                  sch_dout_vld;
  wire                  sch_dout_rdy;
  wire                  sch_md_indr;
  wire [4:0]            sch_sts;
  wire                  sch_sts_vld;
  wire                  sch_sts_rdy;
  wire                  sch_done;

  pichk_arb #(
    .DWIDTH    (DWIDTH),
    .INFO_DWID (INFO_DWID),
    .RS_LV     (RS_LV)
  ) u_arb (
    .clk        (clk),
    .rst_n      (rst_n),
    .s_req      (req_v),
    .s_info_0   (pi_req_info_0),
    .s_info_1   (pi_req_info_1),
    .a_ack      (ack_v),
    .s_din_0    (pi_din_0),
    .s_din_1    (pi_din_1),
    .s_din_vld  (din_vld),
    .s_din_rdy  (din_rdy),
    .s_done     (sch_done),
    .m_req      (arb_req),
    .m_info     (arb_info),
    .m_src      (arb_src),
    .m_din      (arb_din),
    .m_din_vld  (arb_din_vld),
    .m_din_rdy  (arb_din_rdy)
  );

  pichk_sched #(
    .DWIDTH    (DWIDTH),
    .INFO_DWID (INFO_DWID),
    .RS_LV     (RS_LV)
  ) u_sched (
    .clk            (clk),
    .rst_n          (rst_n),
    .s_req          (arb_req),
    .s_info         (arb_info),
    .s_src          (arb_src),
    .s_din          (arb_din),
    .s_din_vld      (arb_din_vld),
    .s_din_rdy      (arb_din_rdy),
    .m_crc_poly     (crc_poly),
    .m_crc_len      (crc_len),
    .m_crc_en       (crc_en),
    .m_crc_load     (crc_load),
    .m_crc_clr      (crc_clr),
    .m_crc_data     (crc_data),
    .s_crc_out      (crc_out),
    .m_dout         (sch_dout),
    .m_dout_vld     (sch_dout_vld),
    .m_dout_rdy     (sch_dout_rdy),
    .m_dout_md_indr (sch_md_indr),
    .m_sts_data     (sch_sts),
    .m_sts_vld      (sch_sts_vld),
    .m_sts_rdy      (sch_sts_rdy),
    .m_done         (sch_done)
  );

  nvmc_crc_engine #(
    .DW       (DWIDTH),
    .RS_LV    (RS_LV)
  ) u_crc (
    .clk        (clk),
    .rst_n      (rst_n),
    .s_crc_poly (crc_poly),
    .s_crc_len  (crc_len),
    .s_crc_en   (crc_en),
    .s_crc_load (crc_load),
    .s_crc_clr  (crc_clr),
    .s_crc_seed (64'd0),
    .s_crc_data (crc_data),
    .m_crc_out  (crc_out)
  );



  assign pi_ack_0          = ack_v[0];
  assign pi_ack_1          = ack_v[1];
  assign pi_din_rdy_0      = din_rdy[0];
  assign pi_din_rdy_1      = din_rdy[1];

  assign pi_dout_0         = sch_dout;
  assign pi_dout_1         = sch_dout;
  assign dout_vld[0]       = sch_dout_vld & ~arb_src;
  assign dout_vld[1]       = sch_dout_vld &  arb_src;
  assign md_indr[0]        = sch_md_indr & ~arb_src;
  assign md_indr[1]        = sch_md_indr &  arb_src;

  assign pi_dout_vld_0     = dout_vld[0];
  assign pi_dout_vld_1     = dout_vld[1];
  assign pi_dout_md_indr_0 = md_indr[0];
  assign pi_dout_md_indr_1 = md_indr[1];

  assign pichk_sts_data_0  = sch_sts;
  assign pichk_sts_data_1  = sch_sts;
  assign sts_vld[0]        = sch_sts_vld & ~arb_src;
  assign sts_vld[1]        = sch_sts_vld &  arb_src;
  assign pichk_sts_vld_0   = sts_vld[0];
  assign pichk_sts_vld_1   = sts_vld[1];

  assign sch_dout_rdy = arb_src ? dout_rdy[1] : dout_rdy[0];
  assign sch_sts_rdy  = arb_src ? sts_rdy[1]  : sts_rdy[0];

endmodule
