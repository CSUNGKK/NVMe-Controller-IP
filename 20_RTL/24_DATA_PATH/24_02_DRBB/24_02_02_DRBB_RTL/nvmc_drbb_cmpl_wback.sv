module nvmc_drbb_cmpl_wback #
(
 parameter USRAM_DWID            = 96+11+1,
 parameter ERRSTS_DWID           = 12,
 parameter AXIM_CMD_WR_AID       = 14,
 parameter AXIM_CMD_WR_AWID      = 64,
 parameter AXIM_CMD_WR_USER_DWID = 8,
 parameter AXIM_CMD_WR_SIZE      = 3,
 parameter AXIM_CMD_WR_DWID      = 256
 )
(
  input                                    cq_req,
  input        [9+11-1:0]                  cq_req_info,
  output reg                               cq_ack,

  input                                    cfg_uid_en,
  input        [15:0]                      cfg_uid_nlb,
  input        [10:0]                      cfg_uid_data,
  input                                    cfg_uid_updcq,

  input        [10:0]                      uid_select_core0,
  output                                   [18:0] uid_sts_core0,
  input        [10:0]                      uid_select_core1,
  output                                   [18:0] uid_sts_core1,

  output                                   rls_uid_en,
  output       [10:0]                      rls_uid,

  input                                    clr_uid_en,
  input        [10:0]                      clr_uid,

  output reg                               wback_rd_usram_req,
  output reg   [10:0]                      wback_rd_usram_addr,
  input                                    wback_rd_usram_ack,
  input        [USRAM_DWID-1:0]            wback_rd_usram_data,

  input                                    drbb_cq_full,
  output                                   drbb_cq_push,
  output       [160-1:0]                   drbb_cq_push_data,
  input                                    drbb_cq_rls_vld,
  input        [2:0]                       drbb_cq_rls_info,
  output                                   drbb_cq_rls_rdy,

  output reg                               amst_cmd_wr_req,
  input                                    amst_cmd_wr_ack,
  output reg   [AXIM_CMD_WR_AID-1:0]       amst_cmd_wr_intid,
  output reg   [AXIM_CMD_WR_AWID-1:0]      amst_cmd_wr_addr,
  output       [AXIM_CMD_WR_USER_DWID-1:0] amst_cmd_wr_user,
  output       [AXIM_CMD_WR_SIZE-1:0]      amst_cmd_wr_size,
  output reg   [AXIM_CMD_WR_DWID-1:0]      amst_cmd_wr_data,
  input        [AXIM_CMD_WR_AID-1:0]       amst_cmd_wr_bretnid,
  input        [1:0]                       amst_cmd_wr_bresp,
  input                                    amst_cmd_wr_bvalid,
  output                                   amst_cmd_wr_bready,

  output reg   [10:0]                      wbsts_err_uid,
  input                                    wbsts_err_flush,
  input                                    wbsts_err_cnsm,
  output reg                               wbsts_err_vld,
  output reg                               wbsts_err_vld_de,
  output reg                               wbsts_err_more,
  output reg                               wbsts_err_more_de,
  input        [15:0]                      wbsts_buf_maxn,
  output       [15:0]                      wbsts_tail_0,
  output       [15:0]                      wbsts_tail_1,
  output       [15:0]                      wbsts_tail_2,
  output       [15:0]                      wbsts_tail_3,
  output       [15:0]                      wbsts_tail_4,
  output       [15:0]                      wbsts_tail_5,
  output       [15:0]                      wbsts_tail_6,
  output       [15:0]                      wbsts_tail_7,
  input        [15:0]                      wbsts_head_0,
  input        [15:0]                      wbsts_head_1,
  input        [15:0]                      wbsts_head_2,
  input        [15:0]                      wbsts_head_3,
  input        [15:0]                      wbsts_head_4,
  input        [15:0]                      wbsts_head_5,
  input        [15:0]                      wbsts_head_6,
  input        [15:0]                      wbsts_head_7,
  input        [31:0]                      wbsts_addr_l_0,
  input        [31:0]                      wbsts_addr_l_1,
  input        [31:0]                      wbsts_addr_l_2,
  input        [31:0]                      wbsts_addr_l_3,
  input        [31:0]                      wbsts_addr_l_4,
  input        [31:0]                      wbsts_addr_l_5,
  input        [31:0]                      wbsts_addr_l_6,
  input        [31:0]                      wbsts_addr_l_7,
  input        [31:0]                      wbsts_addr_h_0,
  input        [31:0]                      wbsts_addr_h_1,
  input        [31:0]                      wbsts_addr_h_2,
  input        [31:0]                      wbsts_addr_h_3,
  input        [31:0]                      wbsts_addr_h_4,
  input        [31:0]                      wbsts_addr_h_5,
  input        [31:0]                      wbsts_addr_h_6,
  input        [31:0]                      wbsts_addr_h_7,
  input        [10:0]                      errsts_rpt_uid,
  input                                    errsts_rpt_vld,

  input                                    test_mode,
  input                                    scan_en,

  input                                    clk,
  input                                    rst_n
 );

localparam CW_REQ_DW   = 11+9;
localparam CW_REQ_DEP  = 16;
localparam CW_REQ_LOG  = 4;
localparam CW_UID_DW   = 96+11+1+11;
localparam CW_UID_DEP  = 8;
localparam CW_UID_LOG  = 3;
localparam CW_PEND_DW  = 11+3+11;
localparam CW_PEND_DEP = 8;
localparam CW_PEND_LOG = 3;
localparam CW_STS_DW   = 3+3+11+11;
localparam CW_STS_DEP  = 4;
localparam CW_STS_LOG  = 2;
localparam CW_ERR_DW   = 11;
localparam CW_ERR_DEP  = 8;
localparam CW_ERR_LOG  = 3;


reg  [1:0]   cw_req_pipe;
reg          cw_req_push_q;
reg  [CW_REQ_DW-1:0] cw_req_info_q;
wire         cw_req_negedge;
wire         cw_ack_d;
wire         cw_req_fifo_push;
wire         cw_req_fifo_pop;
wire         cw_req_fifo_empty;
wire         cw_req_fifo_full;
wire [CW_REQ_DW-1:0] cw_req_fifo_din;
wire [CW_REQ_DW-1:0] cw_req_fifo_dout;
wire         cw_eng_req;
wire         cw_eng_ack;
wire [9+11-1:0] cw_eng_info;
wire [27:0]  cw_cfg_info;

wire         cw_uid_push;
wire         cw_uid_pop;
wire         cw_uid_empty;
wire         cw_uid_full;
wire [CW_UID_DW-1:0] cw_uid_din;
wire [CW_UID_DW-1:0] cw_uid_dout;
reg  [CW_UID_DW-1:0] cw_uid_dout_q;
reg          cw_uid_push_q;
wire [10:0]  cw_uid_sts;
wire         cw_uid_updcq;
wire         cw_uid_hwcfg;

wire         cw_pend_push;
wire         cw_pend_pop;
wire         cw_pend_empty;
wire         cw_pend_full;
reg          cw_pend_pop_q;
wire [CW_PEND_DW-1:0] cw_pend_din;
wire [CW_PEND_DW-1:0] cw_pend_dout;

wire         cw_sts_push;
wire         cw_sts_pop;
wire         cw_sts_empty;
wire         cw_sts_full;
wire [CW_STS_DW-1:0] cw_sts_din;
wire [CW_STS_DW-1:0] cw_sts_dout;
reg  [2:0]   cw_rls_info_q;
wire [2:0]   cw_core_id;
wire [10:0]  cw_sts_uid;

wire         cw_hwcfg_q;
wire [10:0]  cw_sts_bits_q;
wire [2:0]   cw_cq_sts_type;
wire [7:0]   cw_cq_sts_code;
reg          cw_cq_push_q;

wire         cw_amst_req_next;
reg          cw_amst_req_q;
wire [AXIM_CMD_WR_AID-1:0]  cw_amst_intid_d;
wire [AXIM_CMD_WR_AWID-1:0] cw_amst_addr_d;
wire [AXIM_CMD_WR_DWID-1:0] cw_amst_data_d;
wire [31:0]  cw_wback_status;
wire [AXIM_CMD_WR_DWID-1:0] cw_wback_status_ext;
wire         cw_bresp_ok;

wire         rd_usram_req;
wire [10:0]  rd_usram_addr;
wire         rd_usram_ack;
wire         cw_rd_req_d;
reg          cw_rd_req_q;
wire [10:0]  cw_rd_addr_d;
reg          cw_chk_en;
reg  [1:0]   cw_nohit_grp;
reg          cw_nohit_indr;
wire         cw_nohit_gvld;
wire         cw_nohit;
wire         cw_nohit_comb;
wire         cw_rept_nohit;
reg  [10:0]  cw_uid_addr_q;
reg  [USRAM_DWID-1:0] cw_uid_data_q;

wire [127:0] cw_head_bus;
reg  [127:0] cw_tail_q;
wire [127:0] cw_tail_next;
wire [511:0] cw_base_bus;
wire [511:0] cw_curr_bus;
reg  [63:0]  cw_curr_addr;
wire [16:0]  cw_maxn_p1;
wire [16:0]  cw_maxn_m1;
wire [135:0] cw_tail_inc;
wire [7:0]   cw_buf_full;
wire [7:0]   cw_resp_hit;
wire [7:0]   cw_resp_lane;
wire         cw_buf_full_head;
wire         cw_otd_full;

wire         cw_err_push;
wire         cw_err_pop;
wire         cw_err_flush;
wire         cw_err_full;
wire         cw_err_empty;
wire [CW_ERR_DW-1:0] cw_err_din;
wire [CW_ERR_DW-1:0] cw_err_dout;




assign cw_req_negedge   = ~cw_req_pipe[0] & cw_req_pipe[1];
assign cw_ack_d         = cw_req_negedge ? 1'b0 :
                          (~cw_req_fifo_full & ~cw_req_push_q) ? 1'b1 : cq_ack;
assign cw_req_fifo_push = cw_req_push_q & ~cw_req_fifo_full;
assign cw_req_fifo_din  = cw_req_info_q;
assign cw_req_fifo_pop  = cw_eng_req & cw_eng_ack;
assign cw_cfg_info      = {cfg_uid_updcq, cfg_uid_nlb, cfg_uid_data};

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    cw_req_pipe <= 2'b00;
  end else begin
    cw_req_pipe <= {cw_req_pipe[0], cq_req};
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    cq_ack <= 1'b0;
  end else begin
    cq_ack <= cw_ack_d;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    cw_req_push_q <= 1'b0;
  end else if (cw_req_fifo_push) begin
    cw_req_push_q <= 1'b0;
  end else if (cq_req & cq_ack) begin
    cw_req_push_q <= 1'b1;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    cw_req_info_q <= {CW_REQ_DW{1'b0}};
  end else if (cq_req & cq_ack) begin
    cw_req_info_q <= cq_req_info;
  end
end

assign cw_eng_req  = ~cw_req_fifo_empty;
assign cw_eng_info = cw_req_fifo_dout;




assign cw_uid_hwcfg = cw_uid_dout[96];
assign cw_uid_updcq = cw_uid_dout[73];
assign cw_uid_sts   = {11{cw_uid_hwcfg}} & cw_uid_dout[107:97];
assign cw_uid_pop   = ~cw_uid_empty &
                      ((cw_uid_updcq & ~cw_pend_full & ~drbb_cq_full & ~cw_cq_push_q) |
                       (~cw_uid_updcq & ~cw_sts_full));

assign cw_pend_push = cw_uid_pop & cw_uid_updcq;
assign cw_pend_din  = {cw_uid_dout[118:108], cw_uid_dout[77:75], cw_uid_sts};
assign cw_pend_pop  = cw_pend_pop_q & ~cw_pend_empty & ~cw_sts_full &
                      ~(cw_uid_pop & ~cw_uid_updcq);

assign cw_core_id   = cw_sts_dout[13:11];
assign cw_sts_uid   = cw_sts_din[24:14];
assign cw_sts_push  = ((cw_uid_pop & ~cw_uid_updcq) | cw_pend_pop) & ~cw_sts_full;
assign cw_sts_din   = (cw_uid_pop & ~cw_uid_updcq) ?
                      {3'h0, cw_uid_dout[118:108], cw_uid_dout[77:75], cw_uid_sts} :
                      cw_pend_pop ? {cw_rls_info_q, cw_pend_dout} : {CW_STS_DW{1'b0}};
assign cw_sts_pop   = ~cw_sts_empty & ~amst_cmd_wr_req & ~cw_amst_req_q &
                      ~cw_buf_full_head & ~cw_otd_full;

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    cw_pend_pop_q <= 1'b0;
  end else if (cw_pend_pop) begin
    cw_pend_pop_q <= 1'b0;
  end else if (drbb_cq_rls_vld & drbb_cq_rls_rdy) begin
    cw_pend_pop_q <= 1'b1;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    cw_rls_info_q <= 3'b000;
  end else if (drbb_cq_rls_vld & drbb_cq_rls_rdy) begin
    cw_rls_info_q <= drbb_cq_rls_info;
  end
end




assign cw_hwcfg_q    = cw_uid_dout_q[96];
assign cw_sts_bits_q = cw_uid_dout_q[107:97];
assign cw_cq_sts_type = ~cw_hwcfg_q ? 3'h0 :
                        cw_sts_bits_q[2] ? 3'h1 :
                        (cw_sts_bits_q[3] | cw_sts_bits_q[4] |
                         cw_sts_bits_q[5] | cw_sts_bits_q[6]) ? 3'h2 : 3'h0;
assign cw_cq_sts_code = ~cw_hwcfg_q ? 8'h00 :
                        cw_sts_bits_q[2] ? 8'h81 :
                        cw_sts_bits_q[3] ? 8'h82 :
                        cw_sts_bits_q[4] ? 8'h83 :
                        cw_sts_bits_q[5] ? 8'h84 :
                        cw_sts_bits_q[6] ? 8'h88 :
                        cw_sts_bits_q[7] ? 8'h12 :
                        cw_sts_bits_q[8] ? 8'h04 :
                        cw_sts_bits_q[9] ? 8'h02 :
                        (cw_sts_bits_q[10] | cw_sts_bits_q[1]) ? 8'h06 :
                        cw_sts_bits_q[0] ? 8'h04 : 8'h00;

assign drbb_cq_push = cw_cq_push_q & ~drbb_cq_full;
assign drbb_cq_push_data = {
  cw_uid_dout_q[72],
  cw_uid_dout_q[70:64],
  3'b000,
  1'b1,
  1'b0,
  1'b0,
  1'b0,
  1'b0,
  cw_uid_dout_q[47:32],
  cw_uid_dout_q[63:48],
  1'b0,
  1'b0,
  1'b0,
  2'b00,
  cw_cq_sts_type,
  cw_cq_sts_code,
  cw_uid_dout_q[31:16],
  cw_uid_dout_q[15:0],
  32'h0,
  32'h0
};
assign drbb_cq_rls_rdy = ~cw_sts_full & ~cw_pend_pop_q;

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    cw_cq_push_q <= 1'b0;
  end else if (drbb_cq_push) begin
    cw_cq_push_q <= 1'b0;
  end else if (cw_pend_push) begin
    cw_cq_push_q <= 1'b1;
  end
end




assign cw_amst_req_next = amst_cmd_wr_ack ? 1'b0 :
                          cw_sts_pop ? 1'b1 : amst_cmd_wr_req;
assign cw_amst_intid_d = cw_sts_pop ?
                         {cw_sts_dout[13:11], cw_sts_dout[24:14]} : amst_cmd_wr_intid;
assign amst_cmd_wr_size = {{(AXIM_CMD_WR_SIZE-3){1'b0}}, 3'h4};
assign cw_amst_addr_d = cw_sts_pop ? cw_curr_addr : amst_cmd_wr_addr;
assign amst_cmd_wr_user = {AXIM_CMD_WR_USER_DWID{1'b0}};
assign cw_amst_data_d = cw_sts_pop ? cw_wback_status_ext : amst_cmd_wr_data;
assign cw_wback_status = {4'h0, cw_sts_dout[24:14],
                          2'h0, cw_sts_dout[27:25],
                          cw_sts_dout[10:0], 1'b1};
assign cw_wback_status_ext = {224'h0, cw_wback_status} <<
                             {cw_curr_addr[4:2], 5'b00000};
assign cw_bresp_ok = amst_cmd_wr_bvalid & amst_cmd_wr_bready &
                     (amst_cmd_wr_bresp == 2'b00);

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    amst_cmd_wr_req <= 1'b0;
  end else begin
    amst_cmd_wr_req <= cw_amst_req_next;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    cw_amst_req_q <= 1'b0;
  end else begin
    cw_amst_req_q <= amst_cmd_wr_req;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    amst_cmd_wr_intid <= {AXIM_CMD_WR_AID{1'b0}};
  end else begin
    amst_cmd_wr_intid <= cw_amst_intid_d;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    amst_cmd_wr_addr <= {AXIM_CMD_WR_AWID{1'b0}};
  end else begin
    amst_cmd_wr_addr <= cw_amst_addr_d;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    amst_cmd_wr_data <= {AXIM_CMD_WR_DWID{1'b0}};
  end else begin
    amst_cmd_wr_data <= cw_amst_data_d;
  end
end




assign cw_rd_req_d = (wback_rd_usram_req & wback_rd_usram_ack) ? 1'b0 :
                     (rd_usram_req & ~rd_usram_ack & cw_nohit_comb &
                      ~cw_uid_full) ? 1'b1 : wback_rd_usram_req;
assign cw_rd_addr_d = rd_usram_req ? rd_usram_addr : wback_rd_usram_addr;
assign rd_usram_ack = rd_usram_req & wback_rd_usram_ack;
assign cw_rept_nohit = ~errsts_rpt_vld |
                       (errsts_rpt_vld & (errsts_rpt_uid != rd_usram_addr));
assign cw_nohit_gvld = &cw_nohit_grp[1:0];
assign cw_nohit = cw_nohit_gvld;
assign cw_nohit_comb = cw_nohit | cw_nohit_indr;

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    cw_rd_req_q <= 1'b0;
  end else begin
    cw_rd_req_q <= rd_usram_req;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    cw_chk_en <= 1'b0;
  end else if (rd_usram_req & ~cw_rd_req_q & ~rd_usram_ack) begin
    cw_chk_en <= 1'b1;
  end else if (cw_nohit) begin
    cw_chk_en <= 1'b0;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    cw_nohit_grp <= 2'b00;
  end else if (cw_chk_en) begin
    cw_nohit_grp <= {cw_nohit_grp[0], cw_rept_nohit};
  end else if (cw_nohit) begin
    cw_nohit_grp <= 2'b00;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    cw_nohit_indr <= 1'b0;
  end else if (cw_nohit) begin
    cw_nohit_indr <= 1'b1;
  end else if (wback_rd_usram_req) begin
    cw_nohit_indr <= 1'b0;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    wback_rd_usram_req <= 1'b0;
  end else begin
    wback_rd_usram_req <= cw_rd_req_d;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    wback_rd_usram_addr <= 11'h0;
  end else begin
    wback_rd_usram_addr <= cw_rd_addr_d;
  end
end

assign cw_uid_din  = {cw_uid_addr_q, cw_uid_data_q};
assign cw_uid_push = ~cw_uid_full & cw_uid_push_q;

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    cw_uid_push_q <= 1'b0;
  end else if (cw_uid_push) begin
    cw_uid_push_q <= 1'b0;
  end else if (wback_rd_usram_req & wback_rd_usram_ack) begin
    cw_uid_push_q <= 1'b1;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    cw_uid_addr_q <= 11'h0;
  end else if (wback_rd_usram_req & wback_rd_usram_ack) begin
    cw_uid_addr_q <= wback_rd_usram_addr;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    cw_uid_data_q <= {USRAM_DWID{1'b0}};
  end else if (wback_rd_usram_req & wback_rd_usram_ack) begin
    cw_uid_data_q <= wback_rd_usram_data;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    cw_uid_dout_q <= {CW_UID_DW{1'b0}};
  end else if (cw_uid_pop) begin
    cw_uid_dout_q <= cw_uid_dout;
  end
end




assign cw_head_bus = {wbsts_head_7, wbsts_head_6, wbsts_head_5, wbsts_head_4,
                      wbsts_head_3, wbsts_head_2, wbsts_head_1, wbsts_head_0};
assign cw_base_bus = {wbsts_addr_h_7, wbsts_addr_l_7,
                      wbsts_addr_h_6, wbsts_addr_l_6,
                      wbsts_addr_h_5, wbsts_addr_l_5,
                      wbsts_addr_h_4, wbsts_addr_l_4,
                      wbsts_addr_h_3, wbsts_addr_l_3,
                      wbsts_addr_h_2, wbsts_addr_l_2,
                      wbsts_addr_h_1, wbsts_addr_l_1,
                      wbsts_addr_h_0, wbsts_addr_l_0};
assign cw_maxn_p1 = {1'b0, wbsts_buf_maxn + 16'd1};
assign cw_maxn_m1 = cw_maxn_p1 - 17'd1;
assign cw_resp_lane = cw_bresp_ok ? (8'b00000001 << amst_cmd_wr_bretnid[13:11]) : 8'h00;
assign cw_otd_full = 1'b0;

assign wbsts_tail_0 = cw_tail_q[15:0];
assign wbsts_tail_1 = cw_tail_q[31:16];
assign wbsts_tail_2 = cw_tail_q[47:32];
assign wbsts_tail_3 = cw_tail_q[63:48];
assign wbsts_tail_4 = cw_tail_q[79:64];
assign wbsts_tail_5 = cw_tail_q[95:80];
assign wbsts_tail_6 = cw_tail_q[111:96];
assign wbsts_tail_7 = cw_tail_q[127:112];

genvar gi;
generate
  for (gi = 0; gi < 8; gi = gi + 1) begin : g_wbsts_lane
    assign cw_resp_hit[gi] = cw_resp_lane[gi];
    assign cw_tail_inc[gi*17 +: 17] =
      ({1'b0, cw_tail_q[gi*16 +: 16]} == cw_maxn_m1) ? 17'h0 :
      {1'b0, cw_tail_q[gi*16 +: 16] + 16'd1};
    assign cw_buf_full[gi] = (cw_tail_inc[gi*17 +: 16] ==
                              cw_head_bus[gi*16 +: 16]);
    assign cw_tail_next[gi*16 +: 16] = cw_buf_full[gi] ?
      cw_tail_q[gi*16 +: 16] :
      (cw_resp_hit[gi] & ({1'b0, cw_tail_q[gi*16 +: 16]} == cw_maxn_m1)) ?
      16'h0 : cw_resp_hit[gi] ? (cw_tail_q[gi*16 +: 16] + 16'd1) :
      cw_tail_q[gi*16 +: 16];
    assign cw_curr_bus[gi*64 +: 64] = cw_base_bus[gi*64 +: 64] +
                                      {{46{1'b0}}, cw_tail_q[gi*16 +: 16], 2'b00};
  end
endgenerate

assign cw_buf_full_head = cw_sts_empty ? 1'b0 : cw_buf_full[cw_core_id];

always @* begin
  cw_curr_addr = 64'h0;
  if (!cw_sts_empty) begin
    case (cw_core_id)
      3'd0: cw_curr_addr = cw_curr_bus[63:0];
      3'd1: cw_curr_addr = cw_curr_bus[127:64];
      3'd2: cw_curr_addr = cw_curr_bus[191:128];
      3'd3: cw_curr_addr = cw_curr_bus[255:192];
      3'd4: cw_curr_addr = cw_curr_bus[319:256];
      3'd5: cw_curr_addr = cw_curr_bus[383:320];
      3'd6: cw_curr_addr = cw_curr_bus[447:384];
      3'd7: cw_curr_addr = cw_curr_bus[511:448];
      default: cw_curr_addr = 64'h0;
    endcase
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    cw_tail_q <= 128'h0;
  end else begin
    cw_tail_q <= cw_tail_next;
  end
end




assign cw_err_push = amst_cmd_wr_bvalid & amst_cmd_wr_bready &
                     (amst_cmd_wr_bresp != 2'b00);
assign cw_err_din  = amst_cmd_wr_bretnid[10:0];
assign amst_cmd_wr_bready = (amst_cmd_wr_bresp == 2'b00) | ~cw_err_full;
assign cw_err_pop  = ~cw_err_empty & ~wbsts_err_vld;
assign cw_err_flush = wbsts_err_flush;

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    wbsts_err_vld <= 1'b0;
  end else if (wbsts_err_flush) begin
    wbsts_err_vld <= 1'b0;
  end else if (cw_err_pop) begin
    wbsts_err_vld <= 1'b1;
  end else if (wbsts_err_cnsm) begin
    wbsts_err_vld <= 1'b0;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    wbsts_err_vld_de <= 1'b0;
  end else begin
    wbsts_err_vld_de <= (cw_err_pop & ~wbsts_err_flush) |
                        wbsts_err_flush | wbsts_err_cnsm;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    wbsts_err_more <= 1'b0;
  end else if (wbsts_err_flush) begin
    wbsts_err_more <= 1'b0;
  end else if (wbsts_err_cnsm) begin
    wbsts_err_more <= 1'b0;
  end else if (~cw_err_empty & wbsts_err_vld) begin
    wbsts_err_more <= 1'b1;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    wbsts_err_more_de <= 1'b0;
  end else begin
    wbsts_err_more_de <= (~cw_err_empty & wbsts_err_vld &
                          ~wbsts_err_cnsm & ~wbsts_err_flush &
                          ~wbsts_err_more) |
                         wbsts_err_flush | wbsts_err_cnsm;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    wbsts_err_uid <= 11'h0;
  end else if (cw_err_pop) begin
    wbsts_err_uid <= cw_err_dout;
  end
end




nvmc_sync_fifo #(
  .WIDTH   (CW_REQ_DW),
  .DEPTH   (CW_REQ_DEP),
  .DEPTHLOG(CW_REQ_LOG)
) cw_req_fifo (
  .clk     (clk),
  .rst_n   (rst_n),
  .push    (cw_req_fifo_push),
  .pop     (cw_req_fifo_pop),
  .flush   (1'b0),
  .data_in (cw_req_fifo_din),
  .data_out(cw_req_fifo_dout),
  .empty   (cw_req_fifo_empty),
  .full    (cw_req_fifo_full),
  .avail   ()
);

nvmc_sync_fifo #(
  .WIDTH   (CW_UID_DW),
  .DEPTH   (CW_UID_DEP),
  .DEPTHLOG(CW_UID_LOG)
) cw_uid_fifo (
  .clk     (clk),
  .rst_n   (rst_n),
  .push    (cw_uid_push),
  .pop     (cw_uid_pop),
  .flush   (1'b0),
  .data_in (cw_uid_din),
  .data_out(cw_uid_dout),
  .empty   (cw_uid_empty),
  .full    (cw_uid_full),
  .avail   ()
);

nvmc_sync_fifo #(
  .WIDTH   (CW_STS_DW),
  .DEPTH   (CW_STS_DEP),
  .DEPTHLOG(CW_STS_LOG)
) cw_sts_fifo (
  .clk     (clk),
  .rst_n   (rst_n),
  .push    (cw_sts_push),
  .pop     (cw_sts_pop),
  .flush   (1'b0),
  .data_in (cw_sts_din),
  .data_out(cw_sts_dout),
  .empty   (cw_sts_empty),
  .full    (cw_sts_full),
  .avail   ()
);

nvmc_sync_fifo #(
  .WIDTH   (CW_PEND_DW),
  .DEPTH   (CW_PEND_DEP),
  .DEPTHLOG(CW_PEND_LOG)
) cw_pend_fifo (
  .clk     (clk),
  .rst_n   (rst_n),
  .push    (cw_pend_push),
  .pop     (cw_pend_pop),
  .flush   (1'b0),
  .data_in (cw_pend_din),
  .data_out(cw_pend_dout),
  .empty   (cw_pend_empty),
  .full    (cw_pend_full),
  .avail   ()
);

nvmc_sync_fifo #(
  .WIDTH   (CW_ERR_DW),
  .DEPTH   (CW_ERR_DEP),
  .DEPTHLOG(CW_ERR_LOG)
) cw_err_fifo (
  .clk     (clk),
  .rst_n   (rst_n),
  .push    (cw_err_push),
  .pop     (cw_err_pop),
  .flush   (cw_err_flush),
  .data_in (cw_err_din),
  .data_out(cw_err_dout),
  .empty   (cw_err_empty),
  .full    (cw_err_full),
  .avail   ()
);

nvmc_drbb_uidlen_mgr cw_uidlen_mgr (
  .eng_cq_req      (cw_eng_req),
  .eng_cq_req_info (cw_eng_info),
  .eng_cq_ack      (cw_eng_ack),
  .cfg_uid_en      (cfg_uid_en),
  .cfg_uid_prtinfo (cw_cfg_info),
  .rls_uid_en      (rls_uid_en),
  .rls_uid         (rls_uid),
  .clr_uid_en      (clr_uid_en),
  .clr_uid         (clr_uid),
  .hwrls_uid_en    (cw_sts_push),
  .hwrls_uid       (cw_sts_uid),
  .uid_select_core0(uid_select_core0),
  .uid_sts_core0   (uid_sts_core0),
  .uid_select_core1(uid_select_core1),
  .uid_sts_core1   (uid_sts_core1),
  .rd_uidinfo_req  (rd_usram_req),
  .rd_uidinfo_uid  (rd_usram_addr),
  .rd_uidinfo_ack  (rd_usram_ack),
  .test_mode       (test_mode),
  .scan_en         (scan_en),
  .clk             (clk),
  .rst_n           (rst_n)
);

endmodule
