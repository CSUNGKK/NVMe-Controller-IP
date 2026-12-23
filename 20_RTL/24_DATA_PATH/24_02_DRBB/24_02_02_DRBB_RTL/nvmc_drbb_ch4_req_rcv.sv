module nvmc_drbb_ch4_req_rcv #(
  parameter NFC_INFO_DWID    = 32,
  parameter AXIM_CMD_RD_AID  = 6,
  parameter AXIM_CMD_RD_AWID = 64,
  parameter AXIM_CMD_RD_SIZE = 10,
  parameter AXIM_CMD_RD_DWID = 256,
  parameter LKFIFO_DEPLOG2   = 3,
  parameter LKFIFO_LENLOG2   = 1
)(
  input                               drbb_be_req,
  input        [NFC_INFO_DWID-1:0]    drbb_be_req_info,
  output reg                          drbb_be_ack,

  input                               rdlk_ack,
  output reg                          rdlk_req,
  output reg   [AXIM_CMD_RD_AWID-1:0] rdlk_req_addr,
  output reg   [AXIM_CMD_RD_SIZE-1:0] rdlk_req_size,
  output reg   [AXIM_CMD_RD_AID-1:0]  rdlk_reqid,
  input        [AXIM_CMD_RD_DWID-1:0] rdlk_data,
  input                               rdlk_valid,
  input        [AXIM_CMD_RD_AID-1:0]  rdlk_retnid,
  input                               rdlk_eop,
  input                               rdlk_resp_err_indr,

  output                              ch0_lkfifo_push,
  output       [LKFIFO_LENLOG2-1:0]   ch0_lkfifo_push_addr,
  output       [LKFIFO_LENLOG2-1:0]   ch0_lkfifo_push_size,
  input                               ch0_lkfifo_full,
  output       [AXIM_CMD_RD_DWID-1:0] ch0_lkfifo_din,
  input        [LKFIFO_DEPLOG2:0]     ch0_lkfifo_avail,
  output                              ch1_lkfifo_push,
  output       [LKFIFO_LENLOG2-1:0]   ch1_lkfifo_push_addr,
  output       [LKFIFO_LENLOG2-1:0]   ch1_lkfifo_push_size,
  input                               ch1_lkfifo_full,
  output       [AXIM_CMD_RD_DWID-1:0] ch1_lkfifo_din,
  input        [LKFIFO_DEPLOG2:0]     ch1_lkfifo_avail,
  output                              ch2_lkfifo_push,
  output       [LKFIFO_LENLOG2-1:0]   ch2_lkfifo_push_addr,
  output       [LKFIFO_LENLOG2-1:0]   ch2_lkfifo_push_size,
  input                               ch2_lkfifo_full,
  output       [AXIM_CMD_RD_DWID-1:0] ch2_lkfifo_din,
  input        [LKFIFO_DEPLOG2:0]     ch2_lkfifo_avail,
  output                              ch3_lkfifo_push,
  output       [LKFIFO_LENLOG2-1:0]   ch3_lkfifo_push_addr,
  output       [LKFIFO_LENLOG2-1:0]   ch3_lkfifo_push_size,
  input                               ch3_lkfifo_full,
  output       [AXIM_CMD_RD_DWID-1:0] ch3_lkfifo_din,
  input        [LKFIFO_DEPLOG2:0]     ch3_lkfifo_avail,

  input        [31:0]                 slk_base_addr_h,
  input        [31:0]                 slk_base_addr_l,
  input        [31:0]                 hlk_base_addr_h,
  input        [31:0]                 hlk_base_addr_l,

  output       [7:0]                  ch0_req_nlb_reg,
  output       [7:0]                  ch1_req_nlb_reg,
  output       [7:0]                  ch2_req_nlb_reg,
  output       [7:0]                  ch3_req_nlb_reg,
  output                              ch0_rtry_lst_reg,
  output                              ch1_rtry_lst_reg,
  output                              ch2_rtry_lst_reg,
  output                              ch3_rtry_lst_reg,
  output                              ch0_req_nlb_reg_vld,
  input                               ch0_req_nlb_reg_cnsm,
  output                              ch1_req_nlb_reg_vld,
  input                               ch1_req_nlb_reg_cnsm,
  output                              ch2_req_nlb_reg_vld,
  input                               ch2_req_nlb_reg_cnsm,
  output                              ch3_req_nlb_reg_vld,
  input                               ch3_req_nlb_reg_cnsm,

  output       [16*8-1:0]             ch0_ctrllk_reg,
  output       [16*8-1:0]             ch0_piflk_reg,
  output       [16*8-1:0]             ch0_pislk_reg,
  output                              ch0_baselk_reg_vld,
  input                               ch0_baselk_reg_cnsm,
  output       [16*8-1:0]             ch1_ctrllk_reg,
  output       [16*8-1:0]             ch1_piflk_reg,
  output       [16*8-1:0]             ch1_pislk_reg,
  output                              ch1_baselk_reg_vld,
  input                               ch1_baselk_reg_cnsm,
  output       [16*8-1:0]             ch2_ctrllk_reg,
  output       [16*8-1:0]             ch2_piflk_reg,
  output       [16*8-1:0]             ch2_pislk_reg,
  output                              ch2_baselk_reg_vld,
  input                               ch2_baselk_reg_cnsm,
  output       [16*8-1:0]             ch3_ctrllk_reg,
  output       [16*8-1:0]             ch3_piflk_reg,
  output       [16*8-1:0]             ch3_pislk_reg,
  output                              ch3_baselk_reg_vld,
  input                               ch3_baselk_reg_cnsm,

  input                               clk,
  input                               rst_n
);

localparam CH_REQIF_FIFO_WIDTH     = NFC_INFO_DWID - 2;
localparam CH_REQIF_FIFO_DEPTH     = 4;
localparam CH_REQIF_FIFO_DEPTHLOG2 = 2;
localparam RDLN_REQ_FIFO_WIDTH     = 6;
localparam RDLN_REQ_FIFO_DEPTH     = 8;
localparam RDLN_REQ_FIFO_DEPTHLOG2 = 3;
localparam LBA_DWID                = 13;
localparam META_DWID               = 8;

localparam [3:0] ST_IDLE          = 4'd0;
localparam [3:0] ST_P0_ARB        = 4'd1;
localparam [3:0] ST_P1_ARB        = 4'd2;
localparam [3:0] ST_P0_ARB_D1     = 4'd3;
localparam [3:0] ST_P0_ARB_D2     = 4'd4;
localparam [3:0] ST_P1_ARB_D1     = 4'd5;
localparam [3:0] ST_P1_ARB_D2     = 4'd6;
localparam [3:0] ST_P0_SPLIT_REQ  = 4'd7;
localparam [3:0] ST_P1_SPLIT_REQ  = 4'd8;
localparam [3:0] ST_REQ           = 4'd9;
localparam [3:0] ST_RESP          = 4'd10;
localparam [3:0] ST_DONE          = 4'd11;
localparam [3:0] ST_PIINFO_REQ    = 4'd12;
localparam [3:0] ST_INFO_DONE     = 4'd13;

wire [AXIM_CMD_RD_AWID-1:0] slk_base_addr;
wire [AXIM_CMD_RD_AWID-1:0] hlk_base_addr;


wire [3:0] in_lkfifo_full;
wire [LKFIFO_DEPLOG2:0] in_lkfifo_avail [0:3];
wire [3:0] in_nlb_cnsm;
wire [3:0] in_baselk_cnsm;


reg  [3:0] q_push_req_q;
reg  [3:0] pri0_req_q;
reg  [3:0] hwren_p1_q;
reg  [3:0] nlb_reg_vld_q;
reg  [3:0] baselk_vld_q;
reg  [3:0] baselk_await_q;
reg  [3:0] need_pi_p1_q;
reg  [3:0] baselk_reg_vld_q;
reg  [3:0] dlk_last_done_q;
reg  [3:0] last_lk_get_q;
reg  [3:0] resp_err_q;
reg  [3:0] last_pls_q;
reg  [3:0] last_pls_d_q;
reg  [3:0] lkfifo_push_q;

wire [3:0] q_full;
wire [3:0] q_empty;
wire [3:0] q_push;
wire [3:0] q_pop;
wire [3:0] pri0_req_next;
wire [3:0] pri1_req;
wire [3:0] pri0_vld;
wire [3:0] pri1_vld;
wire [3:0] minblk_vld;
wire [3:0] mindlk_vld;
wire [3:0] hwren_p0;
wire [3:0] hwren;
wire [3:0] pop_slkcnd;
wire [3:0] pop_hlkcnd;
wire [3:0] need_pi;

wire [29:0] q_din [0:3];
wire [29:0] q_dout [0:3];
reg  [29:0] q_dout_d [0:3];
wire [LKFIFO_DEPLOG2:0] lk_val_num [0:3];
reg  [LKFIFO_DEPLOG2:0] otlk_q [0:3];
wire [1:0] mindlk_num [0:3];
wire [2:0] minlk_num [0:3];
wire [AXIM_CMD_RD_SIZE-5:0] invld_tmp [0:3];
wire [1:0] invldlk_num [0:3];
reg  [2:0] min_tnum_q [0:3];
wire [AXIM_CMD_RD_AWID-1:0] slk_baddr [0:3];
wire [AXIM_CMD_RD_AWID-1:0] hlk_addr [0:3];
reg  [AXIM_CMD_RD_AWID-1:0] slk_addr_q [0:3];
reg  [AXIM_CMD_RD_AWID-1:0] rdlk_req_addr_q [0:3];
reg  [AXIM_CMD_RD_SIZE-1:0] rdlk_req_size_q [0:3];
wire [127:0] sctrlk [0:3];
wire [63:0] hlkpi_addr [0:3];
reg  [127:0] ctrllk_q [0:3];
reg  [127:0] piflk_q [0:3];
reg  [127:0] pislk_q [0:3];
reg  [AXIM_CMD_RD_DWID-1:0] lkfifo_din_q [0:3];
reg  [LKFIFO_LENLOG2-1:0] lkfifo_push_addr_q [0:3];
reg  [LKFIFO_LENLOG2-1:0] lkfifo_push_size_q [0:3];


reg  drbb_be_req_d1;
reg  drbb_be_req_d2;
reg  req_hold;
reg  drbb_be_req_hdshk_d;
reg  [31:0] reqinfo_q;
wire drbb_be_req_hdshk;
wire chn_reqif_fifo_vld;
wire [3:0] reqif_full_vec;


reg  [3:0] pri0_arb_sel_d;
reg  [3:0] pri1_arb_sel_d;
wire [3:0] pri0_arb_sel;
wire [3:0] pri1_arb_sel;
reg        pri0_arb_done;
reg        pri0_arb_done_d;
reg        pri1_arb_done;
reg        pri1_arb_done_d;
wire       pri0_arb_en;
wire       pri1_arb_en;
wire       pri0_req_any;
wire       pri1_req_any;
wire       pri0_4k_cross;
wire       pri1_4k_cross;
wire [AXIM_CMD_RD_AWID-1:0] pri0_start_addr;
wire [AXIM_CMD_RD_AWID-1:0] pri0_end_addr;
wire [AXIM_CMD_RD_AWID-1:0] pri1_start_addr;
wire [AXIM_CMD_RD_AWID-1:0] pri1_end_addr;
wire [AXIM_CMD_RD_SIZE-1:0] chn_pri0_req_size;
wire [AXIM_CMD_RD_SIZE-1:0] chn_pri1_req_size;
wire [1:0] chn_pri0_reqid;
wire [1:0] chn_pri1_reqid;
wire [63:0] chn_pri0_req_addr;
wire [63:0] chn_pri1_req_addr;
reg  [AXIM_CMD_RD_SIZE-1:0] pri0_size_d;
reg  [AXIM_CMD_RD_SIZE-1:0] pri1_size_d;
wire chn_req_hwren;
wire chn_need_pi;
wire [63:0] chn_rd_hlkpi_addr;
wire [11:0] chn_ctlk_lbaofs;
wire reqiff_pop_slkcnd;
wire reqiff_pop_hlkcnd;
reg  [3:0] dlk_last_done_d;


wire [2:0] rdlk_hlk_type;
wire [2:0] rdlk_llk_type;
wire rdlk_hlk_last;
wire rdlk_llk_last;
wire lk_actv_cond;
wire ctrllk_actv_cond;
wire ctrl_hlk_actv;
wire ctrl_llk_actv;
wire pif_hlk_actv;
wire pif_llk_actv;
wire pis_hlk_actv;
wire pis_llk_actv;
wire dtm_hlk_actv;
wire dtm_llk_actv;
wire ctrlk_actv;
wire dtmlk_actv;
wire bllk_actv;
wire bhlk_actv;
wire rdlk_dlk_last_actv;
wire dlk_fin_actv;
wire rdlk_req_fifo_pop;
wire rdlk_req_next_pos;
wire rdlk_valid_d1_pos;
wire rdlk_valid_d2_pos;
wire rdlk_valid_d2_neg;
wire rdlk_valid_d2n3;
wire [1:0] chn_minblk_num;
wire hlkfifo_push_cnd;
wire slkfifo_push_cnd;

reg  rdlk_valid_d1;
reg  rdlk_valid_d2;
reg  rdlk_valid_d3;
reg  [AXIM_CMD_RD_DWID-1:0] rdlk_data_d;
reg  [AXIM_CMD_RD_AID-1:0] rdlk_retnid_d1;
reg  [AXIM_CMD_RD_AID-1:0] rdlk_retnid_d2;
reg  [AXIM_CMD_RD_AID-1:0] rdlk_retnid_d3;
reg  rdlk_eop_d1;
reg  rdlk_eop_d2;
reg  [5:0] rdlk_req_strb_reg;
reg  [1:0] rdlk_req_strb_beatf;
reg  [1:0] rdlk_otsd_req_num;
reg  rdlk_req_fifo_pop_req;
reg  [5:0] rdlk_req_fifo_din;
wire [5:0] rdlk_req_fifo_dout;
wire rdlk_req_fifo_empty;
wire rdlk_req_fifo_full;
reg  rdlk_req_fifo_push;
reg  [5:0] beat_strb;

reg  [3:0] rdlk_state;
reg  [3:0] rdlk_state_next;
reg        rdlk_req_next;
reg  [AXIM_CMD_RD_AID-1:0] rdlk_reqid_next;
reg  [AXIM_CMD_RD_AWID-1:0] rdlk_req_addr_next;
reg  [AXIM_CMD_RD_SIZE-1:0] rdlk_req_size_next;


reg  [223:0] hlk_pi_reg;
reg  [511:0] hlk_reg;
wire [127:0] hlk_pif_reg;
wire [127:0] hlk_pis_reg;
wire [127:0] hctrlk_reg;
wire [127:0] hpiflk_reg;
wire [127:0] hpislk_reg;
wire [127:0] hdlk0_reg;
wire [127:0] hdlk1_reg;
wire [127:0] hmlk_reg;
reg  [10:0] hlk_uid;
reg  [9:0] hlk_lba_ofs;
reg  [8:0] hlk_req_nlb;
wire [63:0] hlk_slba;
wire [12:0] hlk_ud_size;
wire [12:0] hlk_lba_size;
wire [7:0] hlk_md_size;
wire [4:0] hdlk_tr_num;
wire [4:0] hmlk_tr_num;
wire hlk_req_8k;
wire [1:0] hlk_reg_psdt;
wire sgl_dblk_true;
wire hlk_strip_mode;
wire pi_md_eq;
wire hlk_reg_val;
wire hmlk_reg_actv;
wire hdlk0_reg_actv;
wire hdlk1_reg_actv;
wire hlk_reg_actv2;
wire [1:0] e2e_pt_fmt;
wire [1:0] e2e_pt_type;
wire [79:0] lbst_lbrt;
wire [6:0] e2e_sts;
wire [11:0] lba_ofs;
wire [79:0] calc_lbst_lbrt;


assign in_lkfifo_full = {ch3_lkfifo_full, ch2_lkfifo_full, ch1_lkfifo_full, ch0_lkfifo_full};
assign in_lkfifo_avail[0] = ch0_lkfifo_avail;
assign in_lkfifo_avail[1] = ch1_lkfifo_avail;
assign in_lkfifo_avail[2] = ch2_lkfifo_avail;
assign in_lkfifo_avail[3] = ch3_lkfifo_avail;
assign in_nlb_cnsm = {ch3_req_nlb_reg_cnsm, ch2_req_nlb_reg_cnsm,
                      ch1_req_nlb_reg_cnsm, ch0_req_nlb_reg_cnsm};
assign in_baselk_cnsm = {ch3_baselk_reg_cnsm, ch2_baselk_reg_cnsm,
                         ch1_baselk_reg_cnsm, ch0_baselk_reg_cnsm};

assign {ch3_lkfifo_push, ch2_lkfifo_push, ch1_lkfifo_push, ch0_lkfifo_push} = lkfifo_push_q;
assign {ch3_lkfifo_push_addr, ch2_lkfifo_push_addr, ch1_lkfifo_push_addr, ch0_lkfifo_push_addr} =
       {lkfifo_push_addr_q[3], lkfifo_push_addr_q[2], lkfifo_push_addr_q[1], lkfifo_push_addr_q[0]};
assign {ch3_lkfifo_push_size, ch2_lkfifo_push_size, ch1_lkfifo_push_size, ch0_lkfifo_push_size} =
       {lkfifo_push_size_q[3], lkfifo_push_size_q[2], lkfifo_push_size_q[1], lkfifo_push_size_q[0]};
assign {ch3_lkfifo_din, ch2_lkfifo_din, ch1_lkfifo_din, ch0_lkfifo_din} =
       {lkfifo_din_q[3], lkfifo_din_q[2], lkfifo_din_q[1], lkfifo_din_q[0]};
assign {ch3_req_nlb_reg, ch2_req_nlb_reg, ch1_req_nlb_reg, ch0_req_nlb_reg} =
       {q_dout_d[3][7:0], q_dout_d[2][7:0], q_dout_d[1][7:0], q_dout_d[0][7:0]};
assign {ch3_rtry_lst_reg, ch2_rtry_lst_reg, ch1_rtry_lst_reg, ch0_rtry_lst_reg} = 4'b0000;
assign {ch3_req_nlb_reg_vld, ch2_req_nlb_reg_vld, ch1_req_nlb_reg_vld, ch0_req_nlb_reg_vld} = nlb_reg_vld_q;
assign {ch3_ctrllk_reg, ch2_ctrllk_reg, ch1_ctrllk_reg, ch0_ctrllk_reg} =
       {ctrllk_q[3], ctrllk_q[2], ctrllk_q[1], ctrllk_q[0]};
assign {ch3_piflk_reg, ch2_piflk_reg, ch1_piflk_reg, ch0_piflk_reg} =
       {piflk_q[3], piflk_q[2], piflk_q[1], piflk_q[0]};
assign {ch3_pislk_reg, ch2_pislk_reg, ch1_pislk_reg, ch0_pislk_reg} =
       {pislk_q[3], pislk_q[2], pislk_q[1], pislk_q[0]};
assign {ch3_baselk_reg_vld, ch2_baselk_reg_vld, ch1_baselk_reg_vld, ch0_baselk_reg_vld} = baselk_reg_vld_q;

assign slk_base_addr = {slk_base_addr_h, slk_base_addr_l[31:4], 4'b0};
assign hlk_base_addr = {hlk_base_addr_h, hlk_base_addr_l[31:6], 6'b0};


assign reqif_full_vec = {q_full[3], q_full[2], q_full[1], q_full[0]};
assign chn_reqif_fifo_vld = ~reqif_full_vec[reqinfo_q[1:0]];
assign drbb_be_req_hdshk = drbb_be_req_d1 & drbb_be_ack;

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    drbb_be_req_d1 <= 1'b0;
    drbb_be_req_d2 <= 1'b0;
  end else begin
    drbb_be_req_d1 <= drbb_be_req;
    drbb_be_req_d2 <= drbb_be_req_d1;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    req_hold <= 1'b0;
  end else if (drbb_be_req_d1 & ~drbb_be_req_d2 & ~chn_reqif_fifo_vld) begin
    req_hold <= 1'b1;
  end else if (req_hold & chn_reqif_fifo_vld) begin
    req_hold <= 1'b0;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    drbb_be_ack <= 1'b0;
  end else if (~drbb_be_ack & ((drbb_be_req_d1 & ~drbb_be_req_d2) | req_hold) &
               chn_reqif_fifo_vld) begin
    drbb_be_ack <= 1'b1;
  end else if (drbb_be_ack & ~drbb_be_req_d1) begin
    drbb_be_ack <= 1'b0;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    drbb_be_req_hdshk_d <= 1'b0;
  end else begin
    drbb_be_req_hdshk_d <= drbb_be_req_hdshk;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    reqinfo_q <= 32'h0;
  end else begin
    reqinfo_q <= drbb_be_req_info;
  end
end



genvar g;
generate
  for (g = 0; g < 4; g = g + 1) begin : g_lane
    localparam [1:0] CH = g;

    nvmc_sync_fifo #(
      .WIDTH    (CH_REQIF_FIFO_WIDTH),
      .DEPTH    (CH_REQIF_FIFO_DEPTH),
      .DEPTHLOG (CH_REQIF_FIFO_DEPTHLOG2)
    ) u_reqif_fifo (
      .clk      (clk),
      .rst_n    (rst_n),
      .push     (q_push[g]),
      .pop      (q_pop[g]),
      .flush    (1'b0),
      .data_in  (q_din[g]),
      .data_out (q_dout[g]),
      .empty    (q_empty[g]),
      .full     (q_full[g]),
      .avail    ()
    );

    assign q_push[g] = q_push_req_q[g] & ~q_full[g];
    assign q_din[g] = (reqinfo_q[1:0] == CH) ? reqinfo_q[31:2] : 30'h0;

    assign pri0_req_next[g] = ~q_empty[g] & ~(baselk_vld_q[g] | baselk_await_q[g]) &
                              ~baselk_reg_vld_q[g] & pri0_vld[g] & ~need_pi[g];
    assign pri1_req[g] = baselk_vld_q[g] & ~dlk_last_done_q[g] & pri1_vld[g];
    assign lk_val_num[g] = in_lkfifo_avail[g] - otlk_q[g];
    assign pri0_vld[g] = hwren_p0[g] ?
                         (|lk_val_num[g][LKFIFO_DEPLOG2:2] |
                          (lk_val_num[g][0] & lk_val_num[g][1])) :
                         |lk_val_num[g][LKFIFO_DEPLOG2:0];
    assign pri1_vld[g] = |lk_val_num[g][LKFIFO_DEPLOG2:2];

    assign minblk_vld[g] = (rdlk_retnid_d1[1:0] == CH) & ~rdlk_retnid_d1[4] &
                           (bllk_actv | bhlk_actv);
    assign mindlk_vld[g] = ~rdlk_retnid_d2[4] & lkfifo_push_q[g];
    assign mindlk_num[g] = {{(2-LKFIFO_LENLOG2){1'b0}}, lkfifo_push_size_q[g]} + 1'b1;
    assign minlk_num[g] = ({3{minblk_vld[g]}} & {1'b0, chn_minblk_num}) |
                          ({3{mindlk_vld[g]}} & {1'b0, mindlk_num[g]});
    assign invld_tmp[g] =
      ((({(AXIM_CMD_RD_SIZE-4){pri0_arb_sel_d[g] & ~hwren[g]}} &
         pri0_size_d[AXIM_CMD_RD_SIZE-1:4]) |
        ({(AXIM_CMD_RD_SIZE-4){pri1_arb_sel_d[g]}} &
         pri1_size_d[AXIM_CMD_RD_SIZE-1:4])) - min_tnum_q[g]);
    assign invldlk_num[g] = invld_tmp[g][1:0] & {2{last_pls_d_q[g]}};

    assign slk_baddr[g] = slk_base_addr +
                          {{(AXIM_CMD_RD_AWID-21){1'b0}}, q_dout[g][29:9]} * 64'd16;
    assign hlk_addr[g] = hlk_base_addr +
                         {{(AXIM_CMD_RD_AWID-11){1'b0}}, q_dout[g][19:9]} * 64'd64;
    assign hwren_p0[g] = q_dout[g][8] & ~q_empty[g];
    assign hwren[g] = (hwren_p0[g] & pri0_req_next[g]) | hwren_p1_q[g];

    assign pop_slkcnd[g] = ~hwren[g] & (rdlk_retnid_d1[1:0] == CH) & reqiff_pop_slkcnd;
    assign pop_hlkcnd[g] = hwren[g] & (rdlk_retnid_d3[1:0] == CH) & reqiff_pop_hlkcnd;
    assign q_pop[g] = ~q_empty[g] & ~nlb_reg_vld_q[g] & (pop_slkcnd[g] | pop_hlkcnd[g]);

    assign sctrlk[g] = ((rdlk_retnid_d1 == {4'b0010, CH}) & rdlk_valid_d1) ?
                       (ctrl_llk_actv ? rdlk_data_d[127:0] :
                        ctrl_hlk_actv ? rdlk_data_d[255:128] : 128'h0) : 128'h0;
    assign need_pi[g] = sctrlk[g][0] | need_pi_p1_q[g];
    assign hlkpi_addr[g] = hlk_base_addr + ({53'h0, ctrllk_q[g][42:32]} * 64'd64);

    always @(posedge clk or negedge rst_n) begin
      if (!rst_n) begin
        q_push_req_q[g] <= 1'b0;
      end else if (q_push[g]) begin
        q_push_req_q[g] <= 1'b0;
      end else if (drbb_be_req_hdshk & ~drbb_be_req_hdshk_d &
                   (reqinfo_q[1:0] == CH)) begin
        q_push_req_q[g] <= 1'b1;
      end
    end

    always @(posedge clk or negedge rst_n) begin
      if (!rst_n) begin
        pri0_req_q[g] <= 1'b0;
      end else begin
        pri0_req_q[g] <= pri0_req_next[g];
      end
    end

    always @(posedge clk or negedge rst_n) begin
      if (!rst_n) begin
        min_tnum_q[g] <= 3'h0;
      end else if (rdlk_req_next_pos & (rdlk_reqid_next[1:0] == CH) &
                   ~(|rdlk_reqid_next[5:4]) & ~rdlk_reqid_next[2]) begin
        min_tnum_q[g] <= 3'h0;
      end else if (minblk_vld[g] | mindlk_vld[g]) begin
        min_tnum_q[g] <= min_tnum_q[g] + minlk_num[g];
      end
    end

    always @(posedge clk or negedge rst_n) begin
      if (!rst_n) begin
        last_pls_q[g] <= 1'b0;
      end else begin
        last_pls_q[g] <= (rdlk_retnid_d1[1:0] == CH) & dlk_fin_actv;
      end
    end

    always @(posedge clk or negedge rst_n) begin
      if (!rst_n) begin
        last_pls_d_q[g] <= 1'b0;
      end else begin
        last_pls_d_q[g] <= last_pls_q[g];
      end
    end

    always @(posedge clk or negedge rst_n) begin
      if (!rst_n) begin
        otlk_q[g] <= {(LKFIFO_DEPLOG2+1){1'b0}};
      end else if (resp_err_q[g]) begin
        otlk_q[g] <= {(LKFIFO_DEPLOG2+1){1'b0}};
      end else if (((pri0_arb_done_d & pri0_arb_sel[g] & ~hwren[g]) |
                    (pri1_arb_done_d & pri1_arb_sel[g])) &
                   (minblk_vld[g] | mindlk_vld[g])) begin
        otlk_q[g] <= otlk_q[g] + rdlk_req_size_q[g][AXIM_CMD_RD_SIZE-1:4] -
                     minlk_num[g];
      end else if ((pri0_arb_done_d & pri0_arb_sel[g] & ~hwren[g]) |
                   (pri1_arb_done_d & pri1_arb_sel[g])) begin
        otlk_q[g] <= otlk_q[g] + rdlk_req_size_q[g][AXIM_CMD_RD_SIZE-1:4];
      end else if (minblk_vld[g] | mindlk_vld[g]) begin
        otlk_q[g] <= otlk_q[g] - minlk_num[g];
      end else if (last_pls_d_q[g]) begin
        otlk_q[g] <= otlk_q[g] - invldlk_num[g];
      end
    end

    always @(posedge clk or negedge rst_n) begin
      if (!rst_n) begin
        hwren_p1_q[g] <= 1'b0;
      end else if (dlk_last_done_q[g] & ~dlk_last_done_d[g]) begin
        hwren_p1_q[g] <= 1'b0;
      end else if (~q_empty[g] & pri0_arb_done & pri0_arb_sel[g]) begin
        hwren_p1_q[g] <= q_dout[g][8];
      end
    end

    always @(posedge clk or negedge rst_n) begin
      if (!rst_n) begin
        slk_addr_q[g] <= {AXIM_CMD_RD_AWID{1'b0}};
      end else if (~hwren[g] & pri0_req_next[g] & ~pri0_req_q[g]) begin
        slk_addr_q[g] <= slk_baddr[g];
      end else if (~hwren[g] &
                   ((pri0_arb_done & pri0_arb_sel[g]) |
                    (pri1_arb_done & pri1_arb_sel[g]))) begin
        slk_addr_q[g] <= slk_addr_q[g] + rdlk_req_size_q[g];
      end
    end

    always @(posedge clk or negedge rst_n) begin
      if (!rst_n) begin
        rdlk_req_addr_q[g] <= {AXIM_CMD_RD_AWID{1'b0}};
      end else if (hwren[g]) begin
        rdlk_req_addr_q[g] <= hlk_addr[g];
      end else if (need_pi[g]) begin
        rdlk_req_addr_q[g] <= hlkpi_addr[g];
      end else begin
        rdlk_req_addr_q[g] <= slk_addr_q[g];
      end
    end

    always @(posedge clk or negedge rst_n) begin
      if (!rst_n) begin
        rdlk_req_size_q[g] <= {AXIM_CMD_RD_SIZE{1'b0}};
      end else if (pri0_req_next[g] & ~pri0_req_q[g]) begin
        rdlk_req_size_q[g] <= {AXIM_CMD_RD_SIZE{1'b0}};
      end else if (pri0_arb_done & pri0_arb_sel[g]) begin
        if (hwren[g]) begin
          rdlk_req_size_q[g] <= 10'd64;
        end else begin
          rdlk_req_size_q[g] <= 10'd32;
        end
      end else if (pri1_arb_done & pri1_arb_sel[g]) begin
        rdlk_req_size_q[g] <= 10'd64;
      end else if (need_pi[g]) begin
        rdlk_req_size_q[g] <= 10'd32;
      end
    end

    always @(posedge clk or negedge rst_n) begin
      if (!rst_n) begin
        q_dout_d[g] <= 30'h0;
      end else if (q_pop[g]) begin
        q_dout_d[g] <= q_dout[g];
      end
    end

    always @(posedge clk or negedge rst_n) begin
      if (!rst_n) begin
        nlb_reg_vld_q[g] <= 1'b0;
      end else if (nlb_reg_vld_q[g] & in_nlb_cnsm[g]) begin
        nlb_reg_vld_q[g] <= 1'b0;
      end else if (q_pop[g]) begin
        nlb_reg_vld_q[g] <= 1'b1;
      end
    end

    always @(posedge clk or negedge rst_n) begin
      if (!rst_n) begin
        last_lk_get_q[g] <= 1'b0;
      end else if (rdlk_dlk_last_actv & (rdlk_retnid_d1[5:3] == 3'b001) &
                   (rdlk_retnid_d1[1:0] == CH) & need_pi[g] &
                   ~rdlk_resp_err_indr) begin
        last_lk_get_q[g] <= 1'b1;
      end else if (rdlk_valid_d1_pos & (rdlk_retnid_d1[1:0] == CH)) begin
        last_lk_get_q[g] <= 1'b0;
      end
    end

    always @(posedge clk or negedge rst_n) begin
      if (!rst_n) begin
        resp_err_q[g] <= 1'b0;
      end else if (rdlk_retnid[1:0] == CH) begin
        resp_err_q[g] <= rdlk_resp_err_indr;
      end
    end

    always @(posedge clk or negedge rst_n) begin
      if (!rst_n) begin
        baselk_vld_q[g] <= 1'b0;
      end else if ((rdlk_retnid_d1[1:0] == CH) &
                   (rdlk_dlk_last_actv | last_lk_get_q[g] | resp_err_q[g])) begin
        baselk_vld_q[g] <= 1'b0;
      end else if (~need_pi[g] & (rdlk_retnid_d1 == {4'b0010, CH}) &
                   ctrlk_actv & ~dlk_last_done_q[g]) begin
        baselk_vld_q[g] <= 1'b1;
      end else if (need_pi[g] & (rdlk_retnid_d1 == {4'b1000, CH}) &
                   rdlk_valid_d1_pos & ~dlk_last_done_q[g]) begin
        baselk_vld_q[g] <= 1'b1;
      end
    end

    always @(posedge clk or negedge rst_n) begin
      if (!rst_n) begin
        baselk_await_q[g] <= 1'b0;
      end else if (pri0_arb_done & pri0_arb_sel[g]) begin
        baselk_await_q[g] <= 1'b1;
      end else if ((rdlk_retnid_d1[1:0] == CH) & ctrlk_actv & ~rdlk_retnid_d1[4]) begin
        baselk_await_q[g] <= 1'b0;
      end else if ((rdlk_retnid_d2[1:0] == CH) & rdlk_valid_d2_pos & rdlk_retnid_d2[4]) begin
        baselk_await_q[g] <= 1'b0;
      end
    end

    always @(posedge clk or negedge rst_n) begin
      if (!rst_n) begin
        need_pi_p1_q[g] <= 1'b0;
      end else if (sctrlk[g][0]) begin
        need_pi_p1_q[g] <= 1'b1;
      end else if (baselk_reg_vld_q[g]) begin
        need_pi_p1_q[g] <= 1'b0;
      end
    end

    always @(posedge clk or negedge rst_n) begin
      if (!rst_n) begin
        ctrllk_q[g] <= 128'h0;
      end else if ((rdlk_retnid_d1[1:0] == CH) & ~rdlk_retnid_d1[4]) begin
        if (ctrl_llk_actv) begin
          ctrllk_q[g] <= rdlk_data_d[127:0];
        end else if (ctrl_hlk_actv) begin
          ctrllk_q[g] <= rdlk_data_d[255:128];
        end
      end else if ((rdlk_retnid_d2[1:0] == CH) & rdlk_retnid_d2[4] & rdlk_valid_d2_pos) begin
        ctrllk_q[g] <= hctrlk_reg;
      end
    end

    always @(posedge clk or negedge rst_n) begin
      if (!rst_n) begin
        piflk_q[g] <= 128'h0;
      end else if ((rdlk_retnid_d1[1:0] == CH) & (rdlk_retnid_d1[5:4] == 2'b00)) begin
        if (pif_llk_actv) begin
          piflk_q[g] <= rdlk_data_d[127:0];
        end else if (pif_hlk_actv) begin
          piflk_q[g] <= rdlk_data_d[255:128];
        end
      end else if ((rdlk_retnid_d1[1:0] == CH) & (rdlk_retnid_d1[5:4] == 2'b10) & rdlk_valid_d1) begin
        piflk_q[g] <= hlk_pif_reg;
      end else if ((rdlk_retnid_d2[1:0] == CH) & (rdlk_retnid_d2[5:4] == 2'b01) & rdlk_valid_d2_pos) begin
        piflk_q[g] <= hpiflk_reg;
      end
    end

    always @(posedge clk or negedge rst_n) begin
      if (!rst_n) begin
        pislk_q[g] <= 128'h0;
      end else if ((rdlk_retnid_d1[1:0] == CH) & (rdlk_retnid_d1[5:4] == 2'b00)) begin
        if (pis_llk_actv) begin
          pislk_q[g] <= rdlk_data_d[127:0];
        end else if (pis_hlk_actv) begin
          pislk_q[g] <= rdlk_data_d[255:128];
        end
      end else if ((rdlk_retnid_d1[1:0] == CH) & (rdlk_retnid_d1[5:4] == 2'b10) & rdlk_valid_d1) begin
        pislk_q[g] <= hlk_pis_reg;
      end else if ((rdlk_retnid_d2[1:0] == CH) & (rdlk_retnid_d2[5:4] == 2'b01) & rdlk_valid_d2_pos) begin
        pislk_q[g] <= hpislk_reg;
      end
    end

    always @(posedge clk or negedge rst_n) begin
      if (!rst_n) begin
        baselk_reg_vld_q[g] <= 1'b0;
      end else if (baselk_reg_vld_q[g] & in_baselk_cnsm[g]) begin
        baselk_reg_vld_q[g] <= 1'b0;
      end else if ((rdlk_retnid_d1 == {4'b0011, CH}) & resp_err_q[g]) begin
        baselk_reg_vld_q[g] <= 1'b1;
      end else if ((rdlk_retnid_d1 == {4'b0010, CH}) &
                   ((~need_pi[g] & ctrlk_actv) | (need_pi[g] & resp_err_q[g]))) begin
        baselk_reg_vld_q[g] <= 1'b1;
      end else if (need_pi[g] & (rdlk_retnid_d1 == {4'b1000, CH}) & rdlk_valid_d1_pos) begin
        baselk_reg_vld_q[g] <= 1'b1;
      end else if ((rdlk_retnid_d2 == {4'b0110, CH}) & rdlk_valid_d2_pos) begin
        baselk_reg_vld_q[g] <= 1'b1;
      end
    end

    always @(posedge clk or negedge rst_n) begin
      if (!rst_n) begin
        dlk_last_done_q[g] <= 1'b0;
      end else if (rdlk_req_next_pos & (rdlk_reqid_next[1:0] == CH)) begin
        dlk_last_done_q[g] <= 1'b0;
      end else if ((rdlk_retnid_d1[1:0] == CH) & rdlk_dlk_last_actv & ~rdlk_retnid_d1[4]) begin
        dlk_last_done_q[g] <= 1'b1;
      end else if ((rdlk_retnid_d3[1:0] == CH) & rdlk_valid_d2n3 & rdlk_retnid_d3[4]) begin
        dlk_last_done_q[g] <= 1'b1;
      end
    end

    always @(posedge clk or negedge rst_n) begin
      if (!rst_n) begin
        lkfifo_push_q[g] <= 1'b0;
      end else begin
        lkfifo_push_q[g] <= ~dlk_last_done_q[g] & ~resp_err_q[g] &
          (((rdlk_retnid_d1[1:0] == CH) & ~rdlk_retnid_d1[4] & slkfifo_push_cnd) |
           ((rdlk_retnid_d2[1:0] == CH) & rdlk_retnid_d2[4] & hlkfifo_push_cnd));
      end
    end

    always @(posedge clk or negedge rst_n) begin
      if (!rst_n) begin
        lkfifo_push_addr_q[g] <= {LKFIFO_LENLOG2{1'b0}};
      end else if ((rdlk_retnid_d1[1:0] == CH) & ~rdlk_retnid_d1[4] &
                   dtm_hlk_actv & ~dtm_llk_actv & ~dlk_last_done_q[g]) begin
        lkfifo_push_addr_q[g] <= 1'b1;
      end else begin
        lkfifo_push_addr_q[g] <= {LKFIFO_LENLOG2{1'b0}};
      end
    end

    always @(posedge clk or negedge rst_n) begin
      if (!rst_n) begin
        lkfifo_push_size_q[g] <= {LKFIFO_LENLOG2{1'b0}};
      end else if ((rdlk_retnid_d1[1:0] == CH) & ~rdlk_retnid_d1[4] &
                   dtm_hlk_actv & dtm_llk_actv & ~rdlk_llk_last & ~dlk_last_done_q[g]) begin
        lkfifo_push_size_q[g] <= 1'b1;
      end else if ((rdlk_retnid_d2[1:0] == CH) & rdlk_retnid_d2[4] &
                   hlk_reg_actv2 & ~dlk_last_done_q[g]) begin
        lkfifo_push_size_q[g] <= 1'b1;
      end else begin
        lkfifo_push_size_q[g] <= {LKFIFO_LENLOG2{1'b0}};
      end
    end

    always @(posedge clk or negedge rst_n) begin
      if (!rst_n) begin
        lkfifo_din_q[g] <= {AXIM_CMD_RD_DWID{1'b0}};
      end else if ((rdlk_retnid_d1[1:0] == CH) & ~rdlk_retnid_d1[4] &
                   (|rdlk_req_strb_reg[1:0]) & ~dlk_last_done_q[g]) begin
        lkfifo_din_q[g] <= rdlk_data_d;
      end else if ((rdlk_retnid_d2[1:0] == CH) & rdlk_retnid_d2[4] &
                   ~dlk_last_done_q[g]) begin
        if (hmlk_reg_actv & hdlk0_reg_actv) begin
          lkfifo_din_q[g] <= {hdlk0_reg, hmlk_reg};
        end else if (hdlk1_reg_actv & hdlk0_reg_actv) begin
          lkfifo_din_q[g] <= {hdlk1_reg, hdlk0_reg};
        end else if (hdlk0_reg_actv) begin
          lkfifo_din_q[g] <= {128'h0, hdlk0_reg};
        end else if (hdlk1_reg_actv) begin
          lkfifo_din_q[g] <= {128'h0, hdlk1_reg};
        end
      end
    end
  end
endgenerate


assign pri0_req_any = |pri0_req_q;
assign pri0_arb_en = pri0_req_any & (rdlk_state == ST_IDLE);
assign pri1_req_any = |pri1_req;
assign pri1_arb_en = pri1_req_any & (rdlk_state == ST_IDLE) & ~pri0_req_any;

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    pri0_arb_done <= 1'b0;
  end else begin
    pri0_arb_done <= pri0_arb_en;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    pri1_arb_done <= 1'b0;
  end else begin
    pri1_arb_done <= pri1_arb_en;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    pri0_arb_sel_d <= 4'h0;
  end else if (pri0_arb_done) begin
    pri0_arb_sel_d <= pri0_arb_sel;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    pri1_arb_sel_d <= 4'h0;
  end else if (pri1_arb_done) begin
    pri1_arb_sel_d <= pri1_arb_sel;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    pri0_size_d <= {AXIM_CMD_RD_SIZE{1'b0}};
  end else begin
    pri0_size_d <= chn_pri0_req_size;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    pri1_size_d <= {AXIM_CMD_RD_SIZE{1'b0}};
  end else begin
    pri1_size_d <= chn_pri1_req_size;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    pri0_arb_done_d <= 1'b0;
  end else begin
    pri0_arb_done_d <= pri0_arb_done;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    pri1_arb_done_d <= 1'b0;
  end else begin
    pri1_arb_done_d <= pri1_arb_done;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    dlk_last_done_d <= 4'h0;
  end else begin
    dlk_last_done_d <= dlk_last_done_q;
  end
end


assign chn_pri0_reqid = ({2{pri0_arb_sel[0]}} & 2'b00) |
                        ({2{pri0_arb_sel[1]}} & 2'b01) |
                        ({2{pri0_arb_sel[2]}} & 2'b10) |
                        ({2{pri0_arb_sel[3]}} & 2'b11);
assign chn_pri1_reqid = ({2{pri1_arb_sel[0]}} & 2'b00) |
                        ({2{pri1_arb_sel[1]}} & 2'b01) |
                        ({2{pri1_arb_sel[2]}} & 2'b10) |
                        ({2{pri1_arb_sel[3]}} & 2'b11);
assign chn_pri0_req_addr = ({64{pri0_arb_sel[0]}} & rdlk_req_addr_q[0]) |
                           ({64{pri0_arb_sel[1]}} & rdlk_req_addr_q[1]) |
                           ({64{pri0_arb_sel[2]}} & rdlk_req_addr_q[2]) |
                           ({64{pri0_arb_sel[3]}} & rdlk_req_addr_q[3]);
assign chn_pri1_req_addr = ({64{pri1_arb_sel[0]}} & rdlk_req_addr_q[0]) |
                           ({64{pri1_arb_sel[1]}} & rdlk_req_addr_q[1]) |
                           ({64{pri1_arb_sel[2]}} & rdlk_req_addr_q[2]) |
                           ({64{pri1_arb_sel[3]}} & rdlk_req_addr_q[3]);
assign chn_pri0_req_size = ({10{pri0_arb_sel[0]}} & rdlk_req_size_q[0]) |
                           ({10{pri0_arb_sel[1]}} & rdlk_req_size_q[1]) |
                           ({10{pri0_arb_sel[2]}} & rdlk_req_size_q[2]) |
                           ({10{pri0_arb_sel[3]}} & rdlk_req_size_q[3]);
assign chn_pri1_req_size = ({10{pri1_arb_sel[0]}} & rdlk_req_size_q[0]) |
                           ({10{pri1_arb_sel[1]}} & rdlk_req_size_q[1]) |
                           ({10{pri1_arb_sel[2]}} & rdlk_req_size_q[2]) |
                           ({10{pri1_arb_sel[3]}} & rdlk_req_size_q[3]);
assign chn_req_hwren = (pri0_arb_sel[0] & hwren[0]) |
                       (pri0_arb_sel[1] & hwren[1]) |
                       (pri0_arb_sel[2] & hwren[2]) |
                       (pri0_arb_sel[3] & hwren[3]);
assign chn_need_pi = (pri0_arb_sel[0] & need_pi[0]) |
                     (pri0_arb_sel[1] & need_pi[1]) |
                     (pri0_arb_sel[2] & need_pi[2]) |
                     (pri0_arb_sel[3] & need_pi[3]);
assign chn_rd_hlkpi_addr = ({64{pri0_arb_sel[0]}} & hlkpi_addr[0]) |
                           ({64{pri0_arb_sel[1]}} & hlkpi_addr[1]) |
                           ({64{pri0_arb_sel[2]}} & hlkpi_addr[2]) |
                           ({64{pri0_arb_sel[3]}} & hlkpi_addr[3]);
assign chn_ctlk_lbaofs = ({12{pri0_arb_sel[0]}} & ctrllk_q[0][12:1]) |
                         ({12{pri0_arb_sel[1]}} & ctrllk_q[1][12:1]) |
                         ({12{pri0_arb_sel[2]}} & ctrllk_q[2][12:1]) |
                         ({12{pri0_arb_sel[3]}} & ctrllk_q[3][12:1]);

assign pri0_start_addr = chn_pri0_req_addr;
assign pri0_end_addr = pri0_start_addr +
                       {{(AXIM_CMD_RD_AWID-AXIM_CMD_RD_SIZE){1'b0}}, chn_pri0_req_size} - 1'b1;
assign pri0_4k_cross = pri0_start_addr[12] ^ pri0_end_addr[12];
assign pri1_start_addr = chn_pri1_req_addr;
assign pri1_end_addr = pri1_start_addr +
                       {{(AXIM_CMD_RD_AWID-AXIM_CMD_RD_SIZE){1'b0}}, chn_pri1_req_size} - 1'b1;
assign pri1_4k_cross = pri1_start_addr[12] ^ pri1_end_addr[12];

assign reqiff_pop_slkcnd = ~rdlk_retnid_d1[4] & ctrlk_actv;
assign reqiff_pop_hlkcnd = rdlk_retnid_d1[4] & rdlk_valid_d2n3;


assign rdlk_hlk_type = rdlk_data_d[159:157];
assign rdlk_llk_type = rdlk_data_d[31:29];
assign rdlk_hlk_last = rdlk_data_d[128];
assign rdlk_llk_last = rdlk_data_d[0];

assign lk_actv_cond = ~dlk_last_done_q[rdlk_retnid_d1[1:0]];
assign ctrllk_actv_cond = ~baselk_vld_q[rdlk_retnid_d1[1:0]];
assign ctrl_llk_actv = rdlk_req_strb_beatf[0] & lk_actv_cond & ctrllk_actv_cond &
                       ((rdlk_llk_type == 3'b000) | (rdlk_llk_type == 3'b101) |
                        (rdlk_llk_type == 3'b110) | (rdlk_llk_type == 3'b111));
assign ctrl_hlk_actv = rdlk_req_strb_beatf[1] & lk_actv_cond & ctrllk_actv_cond &
                       ((rdlk_hlk_type == 3'b000) | (rdlk_hlk_type == 3'b101) |
                        (rdlk_hlk_type == 3'b110) | (rdlk_hlk_type == 3'b111));
assign pif_llk_actv = rdlk_valid_d1 & rdlk_req_strb_reg[0] & lk_actv_cond &
                      rdlk_retnid_d1[3] & (rdlk_llk_type == 3'b001);
assign pif_hlk_actv = rdlk_valid_d1 & rdlk_req_strb_reg[1] & lk_actv_cond &
                      rdlk_retnid_d1[3] & (rdlk_hlk_type == 3'b001);
assign pis_llk_actv = rdlk_valid_d1 & rdlk_req_strb_reg[0] & lk_actv_cond &
                      rdlk_retnid_d1[3] & (rdlk_llk_type == 3'b010);
assign pis_hlk_actv = rdlk_valid_d1 & rdlk_req_strb_reg[1] & lk_actv_cond &
                      rdlk_retnid_d1[3] & (rdlk_hlk_type == 3'b010);
assign dtm_llk_actv = rdlk_valid_d1 & rdlk_req_strb_reg[0] & lk_actv_cond &
                      ((rdlk_llk_type == 3'b011) | (rdlk_llk_type == 3'b100));
assign dtm_hlk_actv = rdlk_valid_d1 & rdlk_req_strb_reg[1] & lk_actv_cond &
                      ((rdlk_hlk_type == 3'b011) | (rdlk_hlk_type == 3'b100));
assign dtmlk_actv = dtm_llk_actv | dtm_hlk_actv;
assign ctrlk_actv = ctrl_llk_actv | ctrl_hlk_actv;
assign bllk_actv = ctrl_llk_actv | pif_llk_actv | pis_llk_actv;
assign bhlk_actv = ctrl_hlk_actv | pif_hlk_actv | pis_hlk_actv;
assign chn_minblk_num = {1'b0, bllk_actv} + {1'b0, bhlk_actv};
assign rdlk_dlk_last_actv = (rdlk_llk_last & dtm_llk_actv) |
                            (rdlk_hlk_last & dtm_hlk_actv);
assign dlk_fin_actv = ~rdlk_retnid_d1[4] & rdlk_dlk_last_actv;
assign rdlk_req_fifo_pop = rdlk_req_fifo_pop_req & ~rdlk_req_fifo_empty;
assign rdlk_req_next_pos = rdlk_req_next & ~rdlk_req;
assign rdlk_valid_d1_pos = rdlk_valid_d1 & ~rdlk_valid_d2;
assign rdlk_valid_d2_pos = rdlk_valid_d2 & ~rdlk_valid_d3;
assign rdlk_valid_d2_neg = ~rdlk_valid_d2 & rdlk_valid_d3;
assign rdlk_valid_d2n3 = rdlk_valid_d2 & rdlk_valid_d3;

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    rdlk_valid_d1 <= 1'b0;
    rdlk_valid_d2 <= 1'b0;
    rdlk_valid_d3 <= 1'b0;
  end else begin
    rdlk_valid_d1 <= rdlk_valid;
    rdlk_valid_d2 <= rdlk_valid_d1;
    rdlk_valid_d3 <= rdlk_valid_d2;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    rdlk_data_d <= {AXIM_CMD_RD_DWID{1'b0}};
  end else if (rdlk_valid) begin
    rdlk_data_d <= rdlk_data;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    rdlk_retnid_d1 <= {AXIM_CMD_RD_AID{1'b0}};
    rdlk_retnid_d2 <= {AXIM_CMD_RD_AID{1'b0}};
    rdlk_retnid_d3 <= {AXIM_CMD_RD_AID{1'b0}};
  end else begin
    rdlk_retnid_d1 <= rdlk_retnid;
    rdlk_retnid_d2 <= rdlk_retnid_d1;
    rdlk_retnid_d3 <= rdlk_retnid_d2;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    rdlk_eop_d1 <= 1'b0;
    rdlk_eop_d2 <= 1'b0;
  end else begin
    rdlk_eop_d1 <= rdlk_eop;
    rdlk_eop_d2 <= rdlk_eop_d1;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    rdlk_req_fifo_pop_req <= 1'b0;
  end else if (rdlk_req_fifo_pop) begin
    rdlk_req_fifo_pop_req <= 1'b0;
  end else if (rdlk_valid & ~rdlk_valid_d1 & ~rdlk_retnid[5]) begin
    rdlk_req_fifo_pop_req <= 1'b1;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    rdlk_req_strb_reg <= 6'h0;
  end else if (rdlk_valid & ~rdlk_valid_d1 & ~rdlk_req_fifo_empty) begin
    rdlk_req_strb_reg <= rdlk_req_fifo_dout;
  end else if (rdlk_valid_d1) begin
    rdlk_req_strb_reg <= {rdlk_req_strb_reg[1:0], rdlk_req_strb_reg[5:2]};
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    rdlk_req_strb_beatf <= 2'b0;
  end else if (rdlk_valid & ~rdlk_valid_d1 & ~rdlk_req_fifo_empty) begin
    rdlk_req_strb_beatf <= rdlk_req_fifo_dout[1:0];
  end else begin
    rdlk_req_strb_beatf <= 2'b0;
  end
end


always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    rdlk_otsd_req_num <= 2'h0;
  end else if (rdlk_req_next & ~rdlk_req) begin
    rdlk_otsd_req_num <= 2'h0;
  end else if (rdlk_req & rdlk_ack & rdlk_valid & ~rdlk_valid_d1) begin
    rdlk_otsd_req_num <= rdlk_otsd_req_num;
  end else if (rdlk_req & rdlk_ack) begin
    rdlk_otsd_req_num <= rdlk_otsd_req_num + 1'b1;
  end else if (rdlk_valid & ~rdlk_valid_d1) begin
    rdlk_otsd_req_num <= rdlk_otsd_req_num - 1'b1;
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    rdlk_state     <= ST_IDLE;
    rdlk_req       <= 1'b0;
    rdlk_reqid     <= {AXIM_CMD_RD_AID{1'b0}};
    rdlk_req_addr  <= {AXIM_CMD_RD_AWID{1'b0}};
    rdlk_req_size  <= {AXIM_CMD_RD_SIZE{1'b0}};
  end else begin
    rdlk_state     <= rdlk_state_next;
    rdlk_req       <= rdlk_req_next;
    rdlk_reqid     <= rdlk_reqid_next;
    rdlk_req_addr  <= rdlk_req_addr_next;
    rdlk_req_size  <= rdlk_req_size_next;
  end
end

always @* begin
  case ({rdlk_req_addr[4], rdlk_req_size[6:4]})
    4'b0001: beat_strb = 6'b000001;
    4'b0010: beat_strb = 6'b000011;
    4'b0011: beat_strb = 6'b000111;
    4'b0100: beat_strb = 6'b001111;
    4'b1001: beat_strb = 6'b000010;
    4'b1010: beat_strb = 6'b000110;
    4'b1011: beat_strb = 6'b001110;
    4'b1100: beat_strb = 6'b011110;
    default: beat_strb = 6'b000000;
  endcase
end

always @* begin
  rdlk_state_next    = rdlk_state;
  rdlk_req_next      = rdlk_req;
  rdlk_reqid_next    = rdlk_reqid;
  rdlk_req_addr_next = rdlk_req_addr;
  rdlk_req_size_next = rdlk_req_size;
  rdlk_req_fifo_din  = 6'h0;
  rdlk_req_fifo_push = 1'b0;
  case (rdlk_state)
    ST_IDLE: begin
      if (~rdlk_req_fifo_full) begin
        if (pri0_req_any) begin
          rdlk_state_next = ST_P0_ARB;
        end else if (pri1_req_any) begin
          rdlk_state_next = ST_P1_ARB;
        end else begin
          rdlk_state_next = ST_IDLE;
        end
      end
    end
    ST_P0_ARB: begin
      rdlk_state_next = ST_P0_ARB_D1;
    end
    ST_P0_ARB_D1: begin
      rdlk_state_next = ST_P0_ARB_D2;
    end
    ST_P1_ARB: begin
      rdlk_state_next = ST_P1_ARB_D1;
    end
    ST_P1_ARB_D1: begin
      rdlk_state_next = ST_P1_ARB_D2;
    end
    ST_P0_ARB_D2: begin
      rdlk_state_next    = ST_REQ;
      rdlk_req_next      = 1'b1;
      rdlk_reqid_next    = {1'b0, chn_req_hwren, 1'b1, 1'b0, chn_pri0_reqid};
      rdlk_req_addr_next = chn_pri0_req_addr;
      if (pri0_4k_cross) begin
        rdlk_req_next      = 1'b1;
        rdlk_req_size_next = 13'h1000 - {1'b0, chn_pri0_req_addr[11:0]};
        rdlk_state_next    = ST_P0_SPLIT_REQ;
      end else begin
        rdlk_req_next      = 1'b1;
        rdlk_req_size_next = chn_pri0_req_size;
        rdlk_state_next    = ST_REQ;
      end
    end
    ST_P1_ARB_D2: begin
      rdlk_state_next    = ST_REQ;
      rdlk_req_next      = 1'b1;
      rdlk_reqid_next    = {4'b0000, chn_pri1_reqid};
      rdlk_req_addr_next = chn_pri1_req_addr;
      if (pri1_4k_cross) begin
        rdlk_req_next      = 1'b1;
        rdlk_req_size_next = 13'h1000 - {1'b0, chn_pri1_req_addr[11:0]};
        rdlk_state_next    = ST_P1_SPLIT_REQ;
      end else begin
        rdlk_req_next      = 1'b1;
        rdlk_req_size_next = chn_pri1_req_size;
        rdlk_state_next    = ST_REQ;
      end
    end
    ST_P0_SPLIT_REQ: begin
      if (rdlk_ack) begin
        rdlk_state_next    = ST_REQ;
        rdlk_req_next      = 1'b1;
        rdlk_reqid_next    = {1'b0, chn_req_hwren, 1'b1, 1'b1, chn_pri0_reqid};
        rdlk_req_addr_next = chn_pri0_req_addr +
                             {{(AXIM_CMD_RD_AWID-AXIM_CMD_RD_SIZE){1'b0}}, rdlk_req_size};
        rdlk_req_size_next = chn_pri0_req_size - rdlk_req_size;
        rdlk_req_fifo_push = 1'b1;
        rdlk_req_fifo_din  = beat_strb;
      end else begin
        rdlk_state_next = ST_P0_SPLIT_REQ;
      end
    end
    ST_P1_SPLIT_REQ: begin
      if (rdlk_ack) begin
        rdlk_state_next    = ST_REQ;
        rdlk_req_next      = 1'b1;
        rdlk_reqid_next    = {1'b0, 1'b0, 1'b0, 1'b1, chn_pri1_reqid};
        rdlk_req_addr_next = chn_pri1_req_addr +
                             {{(AXIM_CMD_RD_AWID-AXIM_CMD_RD_SIZE){1'b0}}, rdlk_req_size};
        rdlk_req_size_next = chn_pri1_req_size - rdlk_req_size;
        rdlk_req_fifo_push = 1'b1;
        rdlk_req_fifo_din  = beat_strb;
      end else begin
        rdlk_state_next = ST_P1_SPLIT_REQ;
      end
    end
    ST_REQ: begin
      if (rdlk_ack) begin
        rdlk_req_next      = 1'b0;
        rdlk_state_next    = ST_RESP;
        rdlk_req_fifo_push = 1'b1;
        rdlk_req_fifo_din  = beat_strb;
      end else begin
        rdlk_state_next = ST_REQ;
      end
    end
    ST_RESP: begin
      if ((~|rdlk_otsd_req_num) & rdlk_eop_d1) begin
        rdlk_state_next = ST_DONE;
      end else begin
        rdlk_state_next = ST_RESP;
      end
    end
    ST_DONE: begin
      if (chn_need_pi & ~rdlk_resp_err_indr) begin
        rdlk_state_next    = ST_PIINFO_REQ;
        rdlk_req_next      = 1'b1;
        rdlk_reqid_next    = {1'b1, 3'b000, chn_pri0_reqid};
        rdlk_req_addr_next = chn_rd_hlkpi_addr;
        rdlk_req_size_next = 10'd32;
      end else begin
        rdlk_state_next = ST_IDLE;
      end
    end
    ST_PIINFO_REQ: begin
      if (rdlk_ack) begin
        rdlk_state_next = ST_INFO_DONE;
        rdlk_req_next   = 1'b0;
      end else begin
        rdlk_state_next = ST_PIINFO_REQ;
      end
    end
    ST_INFO_DONE: begin
      if (rdlk_valid_d2 & rdlk_eop_d2) begin
        rdlk_state_next = ST_IDLE;
      end else begin
        rdlk_state_next = ST_INFO_DONE;
      end
    end
    default: begin
      rdlk_state_next = ST_IDLE;
    end
  endcase
end


always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    hlk_pi_reg <= 224'h0;
  end else if (rdlk_retnid[5] & rdlk_valid & ~rdlk_valid_d1) begin
    hlk_pi_reg <= rdlk_data[255:32];
  end
end

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    hlk_reg <= 512'h0;
  end else if (rdlk_retnid_d1[4] & rdlk_valid_d1_pos) begin
    hlk_reg <= {rdlk_data, rdlk_data_d};
  end
end

assign hlk_reg_val = rdlk_retnid_d2[4] & rdlk_valid_d2_pos;
assign e2e_pt_type = hlk_reg_val ? hlk_reg[237:236] : hlk_pi_reg[205:204];
assign e2e_pt_fmt = hlk_reg_val ? hlk_reg[239:238] : hlk_pi_reg[207:206];
assign e2e_sts = hlk_reg_val ? hlk_reg[230:224] : hlk_pi_reg[198:192];
assign lbst_lbrt = hlk_reg_val ?
                   {hlk_reg[143:128], hlk_reg[127:96], hlk_reg[95:64]} :
                   {hlk_pi_reg[111:96], hlk_pi_reg[95:64], hlk_pi_reg[63:32]};
assign lba_ofs = hlk_reg_val ? {2'h0, hlk_lba_ofs} : chn_ctlk_lbaofs;
assign hlk_ud_size = hlk_reg[0] ? 13'd512 : 13'd4096;
assign hlk_md_size = (hlk_reg[3:1] == 3'b000) ? 8'd0 :
                     (hlk_reg[3:1] == 3'b001) ? 8'd8 :
                     (hlk_reg[3:1] == 3'b010) ? 8'd16 :
                     (hlk_reg[3:1] == 3'b011) ? 8'd64 : 8'd8;
assign hlk_lba_size = hlk_ud_size + {5'h0, hlk_md_size};
assign hlk_reg_psdt = hlk_reg[14:13];
assign sgl_dblk_true = (hlk_reg_psdt == 2'b01);
assign pi_md_eq = (((hlk_reg[239:238] == 2'b00) | (hlk_reg[239:238] == 2'b11)) &
                   hlk_md_size[3]) |
                  (((hlk_reg[239:238] == 2'b01) | (hlk_reg[239:238] == 2'b10)) &
                   hlk_md_size[4]);
assign hlk_strip_mode = (|hlk_reg[237:236]) & hlk_reg[234] & pi_md_eq;
assign hlk_req_8k = hlk_req_nlb[1] | hlk_req_nlb[4];
assign hdlk_tr_num = sgl_dblk_true ? hlk_req_nlb[4:0] :
                     (hlk_req_8k ? (hlk_ud_size[9] ? 5'd8 : 5'd1) :
                      hlk_req_nlb[4:0]);
assign hmlk_tr_num = sgl_dblk_true ? hdlk_tr_num :
                     (hlk_req_8k ? (hdlk_tr_num << 1) : hdlk_tr_num);
assign hlk_slba = {hlk_reg[319:288], hlk_reg[287:256]} + {54'h0, hlk_lba_ofs};

always @* begin
  case (rdlk_retnid_d1[1:0])
    2'b00: begin
      hlk_uid = q_dout[0][19:9];
      hlk_lba_ofs = {10{~q_empty[0]}} & q_dout[0][29:20];
      hlk_req_nlb = {9{~q_empty[0]}} & {(~|q_dout[0][7:0]), q_dout[0][7:0]};
    end
    2'b01: begin
      hlk_uid = q_dout[1][19:9];
      hlk_lba_ofs = {10{~q_empty[1]}} & q_dout[1][29:20];
      hlk_req_nlb = {9{~q_empty[1]}} & {(~|q_dout[1][7:0]), q_dout[1][7:0]};
    end
    2'b10: begin
      hlk_uid = q_dout[2][19:9];
      hlk_lba_ofs = {10{~q_empty[2]}} & q_dout[2][29:20];
      hlk_req_nlb = {9{~q_empty[2]}} & {(~|q_dout[2][7:0]), q_dout[2][7:0]};
    end
    2'b11: begin
      hlk_uid = q_dout[3][19:9];
      hlk_lba_ofs = {10{~q_empty[3]}} & q_dout[3][29:20];
      hlk_req_nlb = {9{~q_empty[3]}} & {(~|q_dout[3][7:0]), q_dout[3][7:0]};
    end
    default: begin
      hlk_uid = 11'h0;
      hlk_lba_ofs = 10'h0;
      hlk_req_nlb = 9'h0;
    end
  endcase
end


assign hlk_pif_reg[31:0] = {27'h0, hlk_pi_reg[208], hlk_pi_reg[203],
                            hlk_pi_reg[207:206], hlk_pi_reg[202]};
assign hlk_pif_reg[63:32] = hlk_pi_reg[159:128];
assign hlk_pif_reg[95:64] = hlk_pi_reg[191:160];
assign hlk_pif_reg[127:96] = 32'h0;

assign hlk_pis_reg[31:0] = {3'b0, hlk_pi_reg[205:204], hlk_pi_reg[112],
                            hlk_pi_reg[201], hlk_pi_reg[200], hlk_pi_reg[199],
                            hlk_pi_reg[198:192], calc_lbst_lbrt[79:64]};
assign hlk_pis_reg[63:32] = calc_lbst_lbrt[31:0];
assign hlk_pis_reg[95:64] = calc_lbst_lbrt[63:32];
assign hlk_pis_reg[127:96] = hlk_pi_reg[31:0];


assign hctrlk_reg[31:0] = {3'b0, 1'b0, hlk_reg[242:241], hlk_reg[244:243],
                           {4'h0, hlk_reg[248:245]}, hlk_reg[249], 2'b0,
                           {2'b0, hlk_lba_ofs}, (|hlk_reg[237:236])};
assign hctrlk_reg[63:32] = {hlk_reg[11:5], hlk_reg[12], 1'b0, hlk_reg[3:1],
                            1'b0, hlk_reg[0], 1'b0, hlk_reg[4], 5'b0, hlk_uid};
assign hctrlk_reg[95:64] = hlk_slba[31:0];
assign hctrlk_reg[127:96] = hlk_slba[63:32];

assign hpiflk_reg[31:0] = {27'h0, hlk_reg[240], hlk_reg[235],
                           hlk_reg[239:238], hlk_reg[234]};
assign hpiflk_reg[63:32] = hlk_reg[191:160];
assign hpiflk_reg[95:64] = hlk_reg[223:192];
assign hpiflk_reg[127:96] = 32'h0;

assign hpislk_reg[31:0] = {3'b0, hlk_reg[237:236], hlk_reg[144], hlk_reg[233],
                           hlk_reg[232], hlk_reg[231], hlk_reg[230:224],
                           calc_lbst_lbrt[79:64]};
assign hpislk_reg[63:32] = calc_lbst_lbrt[31:0];
assign hpislk_reg[95:64] = calc_lbst_lbrt[63:32];
assign hpislk_reg[127:96] = hlk_reg[63:32];

assign hmlk_reg[31:0] = 32'h6000_0000;
assign hmlk_reg[63:32] = {27'h0, hmlk_tr_num};
assign hmlk_reg[95:64] = hlk_reg[479:448];
assign hmlk_reg[127:96] = hlk_reg[511:480];

assign hdlk0_reg[31:0] = 32'h8000_0000;
assign hdlk0_reg[63:32] = {27'h0, hdlk_tr_num};
assign hdlk0_reg[95:64] = hlk_reg[351:320];
assign hdlk0_reg[127:96] = hlk_reg[383:352];

assign hdlk1_reg[31:0] = 32'h8000_0000;
assign hdlk1_reg[63:32] = {27'h0, hdlk_tr_num};
assign hdlk1_reg[95:64] = hlk_reg[415:384];
assign hdlk1_reg[127:96] = hlk_reg[447:416];

assign hmlk_reg_actv = rdlk_valid_d2_pos & hlk_reg[4] & ~hlk_strip_mode;
assign hdlk0_reg_actv = rdlk_valid_d2_pos;
assign hdlk1_reg_actv = (hlk_req_8k & ~sgl_dblk_true) ?
                        (hlk_reg[4] ? rdlk_valid_d2n3 : rdlk_valid_d2_pos) : 1'b0;
assign hlk_reg_actv2 = (hmlk_reg_actv & hdlk0_reg_actv) |
                       (hdlk0_reg_actv & hdlk1_reg_actv);
assign hlkfifo_push_cnd = hmlk_reg_actv | hdlk0_reg_actv | hdlk1_reg_actv;
assign slkfifo_push_cnd = dtmlk_actv;


nvmc_drbb_arb4 u_pri0_arb (
  .clk     (clk),
  .rst_n   (rst_n),
  .req_sel (pri0_arb_sel),
  .a_req   (pri0_req_q[0]),
  .b_req   (pri0_req_q[1]),
  .c_req   (pri0_req_q[2]),
  .d_req   (pri0_req_q[3]),
  .arb_en  (pri0_arb_en)
);

nvmc_drbb_arb4 u_pri1_arb (
  .clk     (clk),
  .rst_n   (rst_n),
  .req_sel (pri1_arb_sel),
  .a_req   (pri1_req[0]),
  .b_req   (pri1_req[1]),
  .c_req   (pri1_req[2]),
  .d_req   (pri1_req[3]),
  .arb_en  (pri1_arb_en)
);

nvmc_sync_fifo #(
  .WIDTH    (RDLN_REQ_FIFO_WIDTH),
  .DEPTH    (RDLN_REQ_FIFO_DEPTH),
  .DEPTHLOG (RDLN_REQ_FIFO_DEPTHLOG2)
) u_rdlk_req_fifo (
  .clk      (clk),
  .rst_n    (rst_n),
  .push     (rdlk_req_fifo_push),
  .pop      (rdlk_req_fifo_pop),
  .flush    (1'b0),
  .data_in  (rdlk_req_fifo_din),
  .data_out (rdlk_req_fifo_dout),
  .empty    (rdlk_req_fifo_empty),
  .full     (rdlk_req_fifo_full),
  .avail    ()
);

nvmc_drbb_pi_calc u_pi_calc (
  .e2e_pt_fmt     (e2e_pt_fmt),
  .e2e_pt_type    (e2e_pt_type),
  .raw_lbst_lbrt  (lbst_lbrt),
  .e2e_sts        (e2e_sts),
  .lba_ofs        (lba_ofs),
  .calc_lbst_lbrt (calc_lbst_lbrt)
);

endmodule
