`timescale 1ns/1ps

module nvmc_p0_cluster #(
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
    parameter RS_LV       = 0
) (
    input  wire                          clk,
    input  wire                          rst_n,


    input  wire                          s_media_tvalid,
    output wire                          s_media_tready,
    input  wire [DATA_W-1:0]             s_media_tdata,
    input  wire                          s_media_tlast,
    input  wire [UID_W-1:0]              s_media_tuser,
    input  wire [OFFSET_W-1:0]           s_media_toffset,
    input  wire                          s_media_tdir,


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





wire                          stream2rx_tvalid;
wire                          stream2rx_tready;
wire [DATA_W-1:0]             stream2rx_tdata;
wire                          stream2rx_tlast;
wire [UID_W-1:0]              stream2rx_tuser;

wire                          rx2parse_valid;
wire                          rx2parse_ready;
wire [DATA_W-1:0]             rx2parse_data;
wire                          rx2parse_last;
wire [UID_W-1:0]              rx2parse_uid;
wire [CH_W-1:0]               rx2parse_channel;
wire [3:0]                    rx2parse_error;

wire [CREDIT_W-1:0]           parse2rx_credit;
wire                          parse2rx_release;

wire                          rx2len_valid;
wire                          rx2len_ready;
wire [LEN_W-1:0]              rx2len_len;
wire [UID_W-1:0]              rx2len_uid;
wire [CH_W-1:0]               rx2len_channel;
wire                          rx2len_last;

wire                          parse2len_valid;
wire                          parse2len_ready;
wire [LEN_W-1:0]              parse2len_len;
wire [UID_W-1:0]              parse2len_uid;
wire [CH_W-1:0]               parse2len_channel;
wire                          parse2len_last;

wire                          len2mem_valid;
wire                          len2mem_ready;
wire                          len2mem_shell_ready;
wire [DRBB_ADDR_W-1:0]        len2mem_addr;
wire [LEN_W-1:0]              len2mem_len;
wire [UID_W-1:0]              len2mem_uid;
wire [CH_W-1:0]               len2mem_channel;
wire [2:0]                    len2mem_op;


localparam integer MEM_PAYLOAD_DEPTH = 8;
reg  [DATA_W-1:0]             mem_payload [0:MEM_PAYLOAD_DEPTH-1];
reg  [2:0]                    mem_payload_wr;
reg  [2:0]                    mem_payload_rd;
reg  [3:0]                    mem_payload_count;
wire                          mem_payload_empty;
wire                          mem_payload_full;
wire                          stream2rx_raw_ready;

wire                          memraw_valid;
wire                          memraw_ready;
wire [DATA_W-1:0]             memraw_data;
wire [UID_W-1:0]              memraw_uid;
wire [CH_W-1:0]               memraw_channel;
wire [ECC_W-1:0]              memraw_ecc;
wire                          memraw_last;

wire                          mem2cq_valid;
wire                          mem2cq_ready;
wire [DATA_W-1:0]             mem2cq_data;
wire [UID_W-1:0]              mem2cq_uid;
wire [CH_W-1:0]               mem2cq_channel;
wire [ECC_W-1:0]              mem2cq_ecc;
wire                          mem2cq_last;

wire                          parse2cq_valid;
wire                          parse2cq_ready;
wire [CQ_CMD_W-1:0]           parse2cq_cmd;
wire [UID_W-1:0]              parse2cq_uid;
wire [CH_W-1:0]               parse2cq_channel;

wire                          cq2queue_valid;
wire                          cq2queue_ready;
wire [DATA_W-1:0]             cq2queue_data;
wire [UID_W-1:0]              cq2queue_uid;
wire [CH_W-1:0]               cq2queue_channel;
wire [AXI_ADDR_W-1:0]         cq2queue_addr;
wire [AXI_ID_W-1:0]           cq2queue_id;
wire                          cq2queue_last;

wire                          queue2axi_valid;
wire                          queue2axi_ready;
wire [AXI_DATA_W-1:0]         queue2axi_data;
wire [AXI_ADDR_W-1:0]         queue2axi_addr;
wire [AXI_ID_W-1:0]           queue2axi_id;
wire                          queue2axi_last;

wire                          axi2cq_bvalid;
wire [AXI_ID_W-1:0]           axi2cq_bid;
wire [1:0]                    axi2cq_bresp;

wire                          cq2intr_valid;
wire [CQ_VEC_W-1:0]           cq2intr_vector;
wire                          cq2intr_level;
wire                          intr2cq_ack;

wire [STATUS_W-1:0]           stream_status;
wire [STATUS_W-1:0]           rx_status;
wire [STATUS_W-1:0]           parse_status;
wire [STATUS_W-1:0]           len_status;
wire [STATUS_W-1:0]           mem_status;
wire [STATUS_W-1:0]           cq_status;
wire [STATUS_W-1:0]           queue_status;
wire [STATUS_W-1:0]           axi_status;
wire [STATUS_W-1:0]           intr_status;







nvmc_stream_pipe #(
    .DATA_W   (DATA_W),
    .UID_W    (UID_W),
    .SEG_LEN  (SEG_LEN),
    .OFFSET_W (OFFSET_W),
    .STATUS_W (STATUS_W),
    .RS_LV    (RS_LV)
) u_stream_pipe (
    .clk             (clk),
    .rst_n           (rst_n),
    .s_media_tvalid  (s_media_tvalid),
    .s_media_tready  (s_media_tready),
    .s_media_tdata   (s_media_tdata),
    .s_media_tlast   (s_media_tlast),
    .s_media_tuser   (s_media_tuser),
    .s_media_toffset (s_media_toffset),
    .s_media_tdir    (s_media_tdir),
    .m_axis_tvalid   (stream2rx_tvalid),
    .m_axis_tready   (stream2rx_tready),
    .m_axis_tdata    (stream2rx_tdata),
    .m_axis_tlast    (stream2rx_tlast),
    .m_axis_tuser    (stream2rx_tuser),
    .status_clr      (status_clr),
    .status_o        (stream_status)
);


nvmc_drbb_rx_engine #(
    .DATA_W   (DATA_W),
    .UID_W    (UID_W),
    .CH_W     (CH_W),
    .LEN_W    (LEN_W),
    .CREDIT_W (CREDIT_W),
    .STATUS_W (STATUS_W),
    .RS_LV    (RS_LV)
) u_drbb_rx_engine (
    .clk              (clk),
    .rst_n            (rst_n),
    .s_axis_tvalid    (stream2rx_tvalid),
    .s_axis_tready    (stream2rx_raw_ready),
    .s_axis_tdata     (stream2rx_tdata),
    .s_axis_tlast     (stream2rx_tlast),
    .s_axis_tuser     (stream2rx_tuser),
    .m_parse_valid    (rx2parse_valid),
    .m_parse_ready    (rx2parse_ready),
    .m_parse_data     (rx2parse_data),
    .m_parse_last     (rx2parse_last),
    .m_parse_uid      (rx2parse_uid),
    .m_parse_channel  (rx2parse_channel),
    .m_parse_error    (rx2parse_error),
    .m_len_valid      (rx2len_valid),
    .m_len_ready      (rx2len_ready),
    .m_len_len        (rx2len_len),
    .m_len_uid        (rx2len_uid),
    .m_len_channel    (rx2len_channel),
    .m_len_last       (rx2len_last),
    .s_parse_credit   (parse2rx_credit),
    .s_parse_release  (parse2rx_release),
    .status_o         (rx_status)
);


nvmc_drbb_parse_engine #(
    .DATA_W   (DATA_W),
    .UID_W    (UID_W),
    .CH_W     (CH_W),
    .LEN_W    (LEN_W),
    .CQ_CMD_W (CQ_CMD_W),
    .CREDIT_W (CREDIT_W),
    .STATUS_W (STATUS_W),
    .RS_LV    (RS_LV)
) u_drbb_parse_engine (
    .clk              (clk),
    .rst_n            (rst_n),
    .s_rx_valid       (rx2parse_valid),
    .s_rx_ready       (rx2parse_ready),
    .s_rx_data        (rx2parse_data),
    .s_rx_last        (rx2parse_last),
    .s_rx_uid         (rx2parse_uid),
    .s_rx_channel     (rx2parse_channel),
    .s_rx_error       (rx2parse_error),
    .m_len_valid      (parse2len_valid),
    .m_len_ready      (parse2len_ready),
    .m_len_len        (parse2len_len),
    .m_len_uid        (parse2len_uid),
    .m_len_channel    (parse2len_channel),
    .m_len_last       (parse2len_last),
    .m_cq_valid       (parse2cq_valid),
    .m_cq_ready       (parse2cq_ready),
    .m_cq_cmd         (parse2cq_cmd),
    .m_cq_uid         (parse2cq_uid),
    .m_cq_channel     (parse2cq_channel),
    .m_rx_credit      (parse2rx_credit),
    .m_rx_release     (parse2rx_release),
    .status_o         (parse_status)
);


nvmc_drbb_len_uid_engine #(
    .UID_W       (UID_W),
    .CH_W        (CH_W),
    .LEN_W       (LEN_W),
    .DRBB_ADDR_W (DRBB_ADDR_W),
    .STATUS_W    (STATUS_W),
    .RS_LV       (RS_LV)
) u_drbb_len_uid_engine (
    .clk              (clk),
    .rst_n            (rst_n),
    .flush            (flush),
    .s_rx_valid       (rx2len_valid),
    .s_rx_ready       (rx2len_ready),
    .s_rx_len         (rx2len_len),
    .s_rx_uid         (rx2len_uid),
    .s_rx_channel     (rx2len_channel),
    .s_rx_last        (rx2len_last),
    .s_parse_valid    (parse2len_valid),
    .s_parse_ready    (parse2len_ready),
    .s_parse_len      (parse2len_len),
    .s_parse_uid      (parse2len_uid),
    .s_parse_channel  (parse2len_channel),
    .s_parse_last     (parse2len_last),
    .m_mem_valid      (len2mem_valid),
    .m_mem_ready      (len2mem_ready),
    .m_mem_addr       (len2mem_addr),
    .m_mem_len        (len2mem_len),
    .m_mem_uid        (len2mem_uid),
    .m_mem_channel    (len2mem_channel),
    .m_mem_op         (len2mem_op),
    .status_o         (len_status)
);


nvmc_drbb_mem_shell #(
    .DATA_W      (DATA_W),
    .UID_W       (UID_W),
    .CH_W        (CH_W),
    .LEN_W       (LEN_W),
    .DRBB_ADDR_W (DRBB_ADDR_W),
    .ECC_W       (ECC_W),
    .STATUS_W    (STATUS_W),
    .RS_LV       (RS_LV)
) u_drbb_mem_shell (
    .clk              (clk),
    .rst_n            (rst_n),
    .s_len_valid      (len2mem_valid && !mem_payload_empty),
    .s_len_ready      (len2mem_shell_ready),
    .s_len_addr       (len2mem_addr),
    .s_len_len        (len2mem_len),
    .s_len_uid        (len2mem_uid),
    .s_len_channel    (len2mem_channel),
    .s_len_op         (len2mem_op),
    .s_len_wdata      (mem_payload[mem_payload_rd]),
    .m_cq_valid       (memraw_valid),
    .m_cq_ready       (memraw_ready),
    .m_cq_data        (memraw_data),
    .m_cq_uid         (memraw_uid),
    .m_cq_channel     (memraw_channel),
    .m_cq_ecc         (memraw_ecc),
    .m_cq_last        (memraw_last),
    .status_o         (mem_status)
);


reg [1:0]              top_rst_sync;
wire                   top_rst_n_sync;
localparam integer     MEMHOLD_DEPTH = 4;
reg [DATA_W-1:0]       memhold_data [0:MEMHOLD_DEPTH-1];
reg [UID_W-1:0]        memhold_uid [0:MEMHOLD_DEPTH-1];
reg [CH_W-1:0]         memhold_channel [0:MEMHOLD_DEPTH-1];
reg [ECC_W-1:0]        memhold_ecc [0:MEMHOLD_DEPTH-1];
reg                    memhold_last [0:MEMHOLD_DEPTH-1];
reg [1:0]              memhold_wr;
reg [1:0]              memhold_rd;
reg [3:0]              memhold_count;
wire                   memhold_empty;
wire                   memhold_full;
reg [5:0]              mem_alloc_credit;

generate
    if (RS_LV == 0) begin : g_top_rst_low
        always @(posedge clk or negedge rst_n) begin
            if (!rst_n)
                top_rst_sync <= 2'b00;
            else
                top_rst_sync <= {top_rst_sync[0], 1'b1};
        end
    end else begin : g_top_rst_high
        always @(posedge clk or posedge rst_n) begin
            if (rst_n)
                top_rst_sync <= 2'b00;
            else
                top_rst_sync <= {top_rst_sync[0], 1'b1};
        end
    end
endgenerate

assign top_rst_n_sync = top_rst_sync[1];



assign stream2rx_tready = stream2rx_raw_ready && !mem_payload_full;
assign mem_payload_empty = (mem_payload_count == 4'd0);
assign mem_payload_full  = (mem_payload_count == 4'd8);
assign len2mem_ready     = len2mem_shell_ready && !mem_payload_empty;

wire len2mem_fire = len2mem_valid && len2mem_ready;
wire media_push   = stream2rx_tvalid && stream2rx_tready;

integer mp;
always @(posedge clk) begin
    if (!top_rst_n_sync) begin
        mem_payload_wr    <= 3'd0;
        mem_payload_rd    <= 3'd0;
        mem_payload_count <= 4'd0;
        for (mp = 0; mp < MEM_PAYLOAD_DEPTH; mp = mp + 1)
            mem_payload[mp] <= {DATA_W{1'b0}};
    end else begin
        if (media_push) begin
            mem_payload[mem_payload_wr] <= stream2rx_tdata;
            mem_payload_wr <= mem_payload_wr + 1'b1;
        end
        if (len2mem_fire)
            mem_payload_rd <= mem_payload_rd + 1'b1;
        if (media_push && !len2mem_fire)
            mem_payload_count <= mem_payload_count + 1'b1;
        else if (!media_push && len2mem_fire)
            mem_payload_count <= mem_payload_count - 1'b1;
    end
end

wire parse_fire = parse2cq_valid && parse2cq_ready;
wire mem_capture = memraw_valid && memraw_ready;
wire mem_fire = mem2cq_valid && mem2cq_ready;

assign memhold_empty = (memhold_count == 4'd0);
assign memhold_full  = (memhold_count == MEMHOLD_DEPTH);
assign memraw_ready  = top_rst_n_sync && !memhold_full;
assign mem2cq_valid  = !memhold_empty && (mem_alloc_credit != 6'd0);
assign mem2cq_data   = memhold_data[memhold_rd];
assign mem2cq_uid    = memhold_uid[memhold_rd];
assign mem2cq_channel= memhold_channel[memhold_rd];
assign mem2cq_ecc    = memhold_ecc[memhold_rd];
assign mem2cq_last   = memhold_last[memhold_rd];

always @(posedge clk) begin
    if (!top_rst_n_sync) begin
        memhold_wr        <= 2'd0;
        memhold_rd        <= 2'd0;
        memhold_count     <= 4'd0;
        mem_alloc_credit  <= 6'd0;
    end else begin
        if (mem_capture) begin
            memhold_data[memhold_wr]    <= memraw_data;
            memhold_uid[memhold_wr]     <= memraw_uid;
            memhold_channel[memhold_wr] <= memraw_channel;
            memhold_ecc[memhold_wr]     <= memraw_ecc;
            memhold_last[memhold_wr]    <= memraw_last;
            memhold_wr <= memhold_wr + 2'd1;
        end
        if (mem_fire)
            memhold_rd <= memhold_rd + 2'd1;

        if (mem_capture && !mem_fire)
            memhold_count <= memhold_count + 1'b1;
        else if (!mem_capture && mem_fire)
            memhold_count <= memhold_count - 1'b1;

        if (parse_fire && !mem_fire)
            mem_alloc_credit <= mem_alloc_credit + 1'b1;
        else if (!parse_fire && mem_fire)
            mem_alloc_credit <= mem_alloc_credit - 1'b1;
    end
end


nvmc_cq_ring_engine #(
    .DATA_W      (DATA_W),
    .UID_W       (UID_W),
    .CH_W        (CH_W),
    .CQ_CMD_W    (CQ_CMD_W),
    .AXI_ID_W    (AXI_ID_W),
    .AXI_ADDR_W  (AXI_ADDR_W),
    .CQ_VEC_W    (CQ_VEC_W),
    .ECC_W       (ECC_W),
    .QUEUE_DEPTH (QUEUE_DEPTH),
    .STATUS_W    (STATUS_W),
    .RS_LV       (RS_LV)
) u_cq_ring_engine (
    .clk              (clk),
    .rst_n            (rst_n),
    .s_parse_valid    (parse2cq_valid),
    .s_parse_ready    (parse2cq_ready),
    .s_parse_cmd      (parse2cq_cmd),
    .s_parse_uid      (parse2cq_uid),
    .s_parse_channel  (parse2cq_channel),
    .s_mem_valid      (mem2cq_valid),
    .s_mem_ready      (mem2cq_ready),
    .s_mem_data       (mem2cq_data),
    .s_mem_uid        (mem2cq_uid),
    .s_mem_channel    (mem2cq_channel),
    .s_mem_ecc        (mem2cq_ecc),
    .s_mem_last       (mem2cq_last),
    .s_axi_bvalid     (axi2cq_bvalid),
    .s_axi_bid        (axi2cq_bid),
    .s_axi_bresp      (axi2cq_bresp),
    .m_queue_valid    (cq2queue_valid),
    .m_queue_ready    (cq2queue_ready),
    .m_queue_data     (cq2queue_data),
    .m_queue_uid      (cq2queue_uid),
    .m_queue_channel  (cq2queue_channel),
    .m_queue_addr     (cq2queue_addr),
    .m_queue_id       (cq2queue_id),
    .m_queue_last     (cq2queue_last),
    .m_intr_valid     (cq2intr_valid),
    .m_intr_vector    (cq2intr_vector),
    .m_intr_level     (cq2intr_level),
    .s_intr_ack       (intr2cq_ack),
    .status_o         (cq_status)
);


nvmc_queue_engine #(
    .DATA_W      (DATA_W),
    .UID_W       (UID_W),
    .CH_W        (CH_W),
    .AXI_DATA_W  (AXI_DATA_W),
    .AXI_ADDR_W  (AXI_ADDR_W),
    .AXI_ID_W    (AXI_ID_W),
    .QUEUE_DEPTH (QUEUE_DEPTH),
    .STATUS_W    (STATUS_W),
    .RS_LV       (RS_LV)
) u_queue_engine (
    .clk              (clk),
    .rst_n            (rst_n),
    .s_cq_valid       (cq2queue_valid),
    .s_cq_ready       (cq2queue_ready),
    .s_cq_data        (cq2queue_data),
    .s_cq_uid         (cq2queue_uid),
    .s_cq_channel     (cq2queue_channel),
    .s_cq_addr        (cq2queue_addr),
    .s_cq_id          (cq2queue_id),
    .s_cq_last        (cq2queue_last),
    .s_flush          (flush),
    .m_axi_valid      (queue2axi_valid),
    .m_axi_ready      (queue2axi_ready),
    .m_axi_data       (queue2axi_data),
    .m_axi_addr       (queue2axi_addr),
    .m_axi_id         (queue2axi_id),
    .m_axi_last       (queue2axi_last),
    .status_o         (queue_status)
);


nvmc_intr_engine #(
    .CQ_VEC_W (CQ_VEC_W),
    .STATUS_W (STATUS_W),
    .RS_LV    (RS_LV)
) u_intr_engine (
    .clk              (clk),
    .rst_n            (rst_n),
    .s_cq_valid       (cq2intr_valid),
    .s_cq_vector      (cq2intr_vector),
    .s_cq_level       (cq2intr_level),
    .s_cq_ack         (intr2cq_ack),
    .m_intr_valid     (intr_valid),
    .m_intr_vector    (intr_vector),
    .m_intr_level     (intr_level),
    .status_o         (intr_status)
);


nvmc_axi_channel_engine #(
    .AXI_ID_W   (AXI_ID_W),
    .AXI_ADDR_W (AXI_ADDR_W),
    .AXI_DATA_W (AXI_DATA_W),
    .AXI_STRB_W (AXI_DATA_W/8),
    .STATUS_W   (STATUS_W),
    .RS_LV      (RS_LV)
) u_axi_channel_engine (
    .clk              (clk),
    .rst_n            (rst_n),
    .s_queue_valid    (queue2axi_valid),
    .s_queue_ready    (queue2axi_ready),
    .s_queue_data     (queue2axi_data),
    .s_queue_addr     (queue2axi_addr),
    .s_queue_id       (queue2axi_id),
    .s_queue_last     (queue2axi_last),
    .m_axi_awid       (m_axi_awid),
    .m_axi_awaddr     (m_axi_awaddr),
    .m_axi_awlen      (m_axi_awlen),
    .m_axi_awsize     (m_axi_awsize),
    .m_axi_awburst    (m_axi_awburst),
    .m_axi_awlock     (m_axi_awlock),
    .m_axi_awcache    (m_axi_awcache),
    .m_axi_awprot     (m_axi_awprot),
    .m_axi_awvalid    (m_axi_awvalid),
    .m_axi_awready    (m_axi_awready),
    .m_axi_wdata      (m_axi_wdata),
    .m_axi_wstrb      (m_axi_wstrb),
    .m_axi_wlast      (m_axi_wlast),
    .m_axi_wvalid     (m_axi_wvalid),
    .m_axi_wready     (m_axi_wready),
    .m_axi_bid        (m_axi_bid),
    .m_axi_bresp      (m_axi_bresp),
    .m_axi_bvalid     (m_axi_bvalid),
    .m_axi_bready     (m_axi_bready),
    .m_cq_bvalid      (axi2cq_bvalid),
    .m_cq_bid         (axi2cq_bid),
    .m_cq_bresp       (axi2cq_bresp),
    .status_o         (axi_status)
);


nvmc_status_aggregator #(
    .STATUS_W (STATUS_W),
    .ERROR_W  (ERROR_W),
    .RS_LV    (RS_LV)
) u_status_aggregator (
    .clk              (clk),
    .rst_n            (rst_n),
    .status_clr       (status_clr),
    .stream_status_i  (stream_status),
    .rx_status_i      (rx_status),
    .parse_status_i   (parse_status),
    .len_status_i     (len_status),
    .mem_status_i     (mem_status),
    .cq_status_i      (cq_status),
    .queue_status_i   (queue_status),
    .axi_status_i     (axi_status),
    .intr_status_i    (intr_status),
    .status_valid_o   (status_valid),
    .status_code_o    (status_code),
    .error_o          (error)
);

endmodule
