`timescale 1ns/1ps

module nvmc_p0_4ch_axis_top #(
    parameter DATA_W      = 512,
    parameter UID_W       = 16,
    parameter CH_W        = 2,
    parameter LEN_W       = 16,
    parameter DRBB_ADDR_W = 32,
    parameter CQ_CMD_W    = 128,
    parameter AXI_ID_W    = 12,
    parameter AXI_ADDR_W  = 64,
    parameter AXI_DATA_W  = 128,
    parameter CQ_VEC_W    = 11,
    parameter STATUS_W    = 12,
    parameter ERROR_W     = 16,
    parameter QUEUE_DEPTH = 16,
    parameter SEG_LEN     = 4096,
    parameter OFFSET_W    = 6,
    parameter ECC_W       = 8,
    parameter CREDIT_W    = 8,
    parameter RS_LV       = 0,
    parameter TUSER_W     = 16,
    parameter LEGACY_INFO_MODE = 0
) (
    input  wire                          clk,
    input  wire                          rst_n,


    input  wire [255:0]                  s_axis_be0_tdata,
    input  wire                          s_axis_be0_tvalid,
    output wire                          s_axis_be0_tready,
    input  wire                          s_axis_be0_tlast,
    input  wire [TUSER_W-1:0]            s_axis_be0_tuser,
    input  wire [255:0]                  s_axis_be1_tdata,
    input  wire                          s_axis_be1_tvalid,
    output wire                          s_axis_be1_tready,
    input  wire                          s_axis_be1_tlast,
    input  wire [TUSER_W-1:0]            s_axis_be1_tuser,
    input  wire [255:0]                  s_axis_be2_tdata,
    input  wire                          s_axis_be2_tvalid,
    output wire                          s_axis_be2_tready,
    input  wire                          s_axis_be2_tlast,
    input  wire [TUSER_W-1:0]            s_axis_be2_tuser,
    input  wire [255:0]                  s_axis_be3_tdata,
    input  wire                          s_axis_be3_tvalid,
    output wire                          s_axis_be3_tready,
    input  wire                          s_axis_be3_tlast,
    input  wire [TUSER_W-1:0]            s_axis_be3_tuser,


    output wire [AXI_ID_W-1:0]           m_axi_awid,
    output wire [AXI_ADDR_W-1:0]         m_axi_awaddr,
    output wire [7:0]                    m_axi_awlen,
    output wire [2:0]                    m_axi_awsize,
    output wire [1:0]                    m_axi_awburst,
    output wire                          m_axi_awlock,
    output wire [3:0]                    m_axi_awcache,
    output wire [2:0]                    m_axi_awprot,
    output wire                          m_axi_awvalid,
    input  wire                          m_axi_awready,
    output wire [AXI_DATA_W-1:0]         m_axi_wdata,
    output wire [AXI_DATA_W/8-1:0]       m_axi_wstrb,
    output wire                          m_axi_wlast,
    output wire                          m_axi_wvalid,
    input  wire                          m_axi_wready,
    input  wire [AXI_ID_W-1:0]           m_axi_bid,
    input  wire [1:0]                    m_axi_bresp,
    input  wire                          m_axi_bvalid,
    output wire                          m_axi_bready,


    output wire                          intr_valid,
    output wire [CQ_VEC_W-1:0]           intr_vector,
    output wire                          intr_level,
    input  wire                          status_clr,
    input  wire                          flush,
    output wire                          status_valid,
    output wire [7:0]                    status_code,
    output wire [ERROR_W-1:0]            error
);

wire [511:0] ch0_data;
wire         ch0_valid;
wire         ch0_ready;
wire         ch0_last;
wire [TUSER_W-1:0] ch0_user;
wire [511:0] ch1_data;
wire         ch1_valid;
wire         ch1_ready;
wire         ch1_last;
wire [TUSER_W-1:0] ch1_user;
wire [511:0] ch2_data;
wire         ch2_valid;
wire         ch2_ready;
wire         ch2_last;
wire [TUSER_W-1:0] ch2_user;
wire [511:0] ch3_data;
wire         ch3_valid;
wire         ch3_ready;
wire         ch3_last;
wire [TUSER_W-1:0] ch3_user;

wire         media_valid;
wire         media_ready;
wire [511:0] media_data;
wire         media_last;
wire [TUSER_W-1:0] media_user;

nvmc_axis256_to_512 u_be0_pack (
    .clk           (clk),
    .rst_n         (rst_n),
    .s_axis_tdata  (s_axis_be0_tdata),
    .s_axis_tvalid (s_axis_be0_tvalid),
    .s_axis_tready (s_axis_be0_tready),
    .s_axis_tlast  (s_axis_be0_tlast),
    .s_axis_tuser  (s_axis_be0_tuser),
    .m_axis_tvalid (ch0_valid),
    .m_axis_tready (ch0_ready),
    .m_axis_tdata  (ch0_data),
    .m_axis_tlast  (ch0_last),
    .m_axis_tuser  (ch0_user)
);

nvmc_axis256_to_512 u_be1_pack (
    .clk           (clk),
    .rst_n         (rst_n),
    .s_axis_tdata  (s_axis_be1_tdata),
    .s_axis_tvalid (s_axis_be1_tvalid),
    .s_axis_tready (s_axis_be1_tready),
    .s_axis_tlast  (s_axis_be1_tlast),
    .s_axis_tuser  (s_axis_be1_tuser),
    .m_axis_tvalid (ch1_valid),
    .m_axis_tready (ch1_ready),
    .m_axis_tdata  (ch1_data),
    .m_axis_tlast  (ch1_last),
    .m_axis_tuser  (ch1_user)
);

nvmc_axis256_to_512 u_be2_pack (
    .clk           (clk),
    .rst_n         (rst_n),
    .s_axis_tdata  (s_axis_be2_tdata),
    .s_axis_tvalid (s_axis_be2_tvalid),
    .s_axis_tready (s_axis_be2_tready),
    .s_axis_tlast  (s_axis_be2_tlast),
    .s_axis_tuser  (s_axis_be2_tuser),
    .m_axis_tvalid (ch2_valid),
    .m_axis_tready (ch2_ready),
    .m_axis_tdata  (ch2_data),
    .m_axis_tlast  (ch2_last),
    .m_axis_tuser  (ch2_user)
);

nvmc_axis256_to_512 u_be3_pack (
    .clk           (clk),
    .rst_n         (rst_n),
    .s_axis_tdata  (s_axis_be3_tdata),
    .s_axis_tvalid (s_axis_be3_tvalid),
    .s_axis_tready (s_axis_be3_tready),
    .s_axis_tlast  (s_axis_be3_tlast),
    .s_axis_tuser  (s_axis_be3_tuser),
    .m_axis_tvalid (ch3_valid),
    .m_axis_tready (ch3_ready),
    .m_axis_tdata  (ch3_data),
    .m_axis_tlast  (ch3_last),
    .m_axis_tuser  (ch3_user)
);

wire [UID_W-1:0] media_uid;
wire [9:0]       media_toffset;
wire             media_tdir;





generate
  if (LEGACY_INFO_MODE != 0) begin : g_legacy_info
    assign media_uid      = {5'h0, media_user[21:11]};
    assign media_toffset  = media_user[31:22];
    assign media_tdir     = media_user[10];
  end else begin : g_raw_uid
    assign media_uid      = media_user[UID_W-1:0];
    assign media_toffset  = 10'h0;
    assign media_tdir     = 1'b1;
  end
endgenerate

nvmc_p0_axis4_arb #(
    .USER_W (TUSER_W)
) u_ch_arb (
    .clk     (clk),
    .rst_n   (rst_n),
    .s_valid ({ch3_valid, ch2_valid, ch1_valid, ch0_valid}),
    .s_ready ({ch3_ready, ch2_ready, ch1_ready, ch0_ready}),
    .s_data0 (ch0_data),
    .s_data1 (ch1_data),
    .s_data2 (ch2_data),
    .s_data3 (ch3_data),
    .s_last0 (ch0_last),
    .s_last1 (ch1_last),
    .s_last2 (ch2_last),
    .s_last3 (ch3_last),
    .s_user0 (ch0_user),
    .s_user1 (ch1_user),
    .s_user2 (ch2_user),
    .s_user3 (ch3_user),
    .m_valid (media_valid),
    .m_ready (media_ready),
    .m_data  (media_data),
    .m_last  (media_last),
    .m_user  (media_user)
);

nvmc_p0_cluster #(
    .DATA_W      (DATA_W),
    .UID_W       (UID_W),
    .CH_W        (CH_W),
    .LEN_W       (LEN_W),
    .DRBB_ADDR_W (DRBB_ADDR_W),
    .CQ_CMD_W    (CQ_CMD_W),
    .AXI_ID_W    (AXI_ID_W),
    .AXI_ADDR_W  (AXI_ADDR_W),
    .AXI_DATA_W  (AXI_DATA_W),
    .CQ_VEC_W    (CQ_VEC_W),
    .STATUS_W    (STATUS_W),
    .ERROR_W     (ERROR_W),
    .QUEUE_DEPTH (QUEUE_DEPTH),
    .SEG_LEN     (SEG_LEN),
    .OFFSET_W    (10),
    .ECC_W       (ECC_W),
    .CREDIT_W    (CREDIT_W),
    .RS_LV       (RS_LV)
) u_p0_cluster (
    .clk             (clk),
    .rst_n           (rst_n),
    .s_media_tvalid  (media_valid),
    .s_media_tready  (media_ready),
    .s_media_tdata   (media_data),
    .s_media_tlast   (media_last),
    .s_media_tuser   (media_uid),
    .s_media_toffset (media_toffset),
    .s_media_tdir    (media_tdir),
    .m_axi_awid      (m_axi_awid),
    .m_axi_awaddr    (m_axi_awaddr),
    .m_axi_awlen     (m_axi_awlen),
    .m_axi_awsize    (m_axi_awsize),
    .m_axi_awburst   (m_axi_awburst),
    .m_axi_awlock    (m_axi_awlock),
    .m_axi_awcache   (m_axi_awcache),
    .m_axi_awprot    (m_axi_awprot),
    .m_axi_awvalid   (m_axi_awvalid),
    .m_axi_awready   (m_axi_awready),
    .m_axi_wdata     (m_axi_wdata),
    .m_axi_wstrb     (m_axi_wstrb),
    .m_axi_wlast     (m_axi_wlast),
    .m_axi_wvalid    (m_axi_wvalid),
    .m_axi_wready    (m_axi_wready),
    .m_axi_bid       (m_axi_bid),
    .m_axi_bresp     (m_axi_bresp),
    .m_axi_bvalid    (m_axi_bvalid),
    .m_axi_bready    (m_axi_bready),
    .intr_valid      (intr_valid),
    .intr_vector     (intr_vector),
    .intr_level      (intr_level),
    .status_clr      (status_clr),
    .flush           (flush),
    .status_valid    (status_valid),
    .status_code     (status_code),
    .error           (error)
);

endmodule
